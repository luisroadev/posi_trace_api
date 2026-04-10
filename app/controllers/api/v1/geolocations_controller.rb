class Api::V1::GeolocationsController < ApplicationController
  before_action :authenticate_api_key!
  before_action :set_geolocation, only: %i[ show destroy ]

  def index
    @geolocations = Geolocation.all

    render json: geolocation_serialized(@geolocations)
  end

  def show
    render json: geolocation_serialized(@geolocation)
  end

  def create
    target = geolocation_params[:ip_or_url]
    
    if target.blank? # make sure the target is not blank
      return render json: { error: "Param 'ip_or_url' is required" }, status: :bad_request
    end

    unless valid_ip_format?(target) || valid_hostname_or_url?(target) # make sure is a valid format
      return render json: { error: "Invalid IP or URL format" }, status: :unprocessable_entity
    end

    @geolocation = Geolocation.find_by(ip_or_url: target)# try to find the Geolation if already exists
    
    if @geolocation
      return render json: geolocation_serialized(@geolocation), status: :ok #return the geolocation founded if exists
    end

    begin
      external_data = GeolocationProvider.client.fetch(target) # call fetch action for the geolocaiton provider base on rails credentials file
      @geolocation = Geolocation.new(external_data.merge(ip_or_url: target)) #create a new Geolocation object with the new data

      if @geolocation.save
        render json: geolocation_serialized(@geolocation), status: :created
      else
        render json: { errors: @geolocation.errors.full_messages }, status: :unprocessable_entity
      end

    rescue GeolocationProvider::ApiError => e
      render json: { error: "Error by external provider: #{e.message}" }, status: :service_unavailable
    rescue StandardError => e
      render json: { error: "Internal error: #{e.message}" }, status: :internal_server_error
    end
  end

  def destroy
    if @geolocation.destroy
      head :no_content
    else
      render json: { error: "Failed to delete geolocation" }, status: :internal_server_error
    end
  end

  private

  def set_geolocation
    @geolocation = Geolocation.find_by!(ip_or_url: params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Location not found" }, status: :not_found
  end

  def geolocation_params
    params.require(:data).require(:attributes).permit(:ip_or_url)
  end

  def geolocation_serialized(geolocation)
    #this is to serialize the result and get the data as expected
    GeolocationSerializer.new(geolocation).serializable_hash
  end

  def valid_ip_format?(value)
    #ip validation
    is_ip = value =~ Resolv::IPv4::Regex || value =~ Resolv::IPv6::Regex
    is_ip
  end

  def valid_hostname_or_url?(value)
    #url or hostname validation
    return false if value.blank?

    uri = URI.parse(value)
    return true if uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)

    hostname_regex = /\A[a-z0-9]+([\-\.]{1}[a-z0-9]+)*\.[a-z]{2,5}\z/i
    return true if value =~ hostname_regex

    false
  end

  def authenticate_api_key!
    header = request.headers['Authorization']
    token = header.split(' ').last if header

    # remember to add api_auth_token into rails credentials
    unless token == Rails.application.credentials.api_auth_token
      render json: { error: "Unauthorized" }, status: :unauthorized
    end
  end
end
