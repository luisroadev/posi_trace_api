require 'rails_helper'
require 'pry'

RSpec.describe "Api::V1::Geolocations", type: :request do
  let(:valid_token) { Rails.application.credentials.api_auth_token }
  let(:headers) { { "Authorization" => "Bearer #{valid_token}" } }

  let!(:geo_record) do 
    Geolocation.create!(
      ip_or_url: "google.com", 
      city: "Mountain View", 
      country: "United States", 
      latitude: 37.4223, 
      longitude: -122.084
    )
  end

  describe "GET /api/v1/geolocations" do
    it "returns the list of geolocations in JSON API format" do
      get api_v1_geolocations_path, headers: headers
      
      expect(response).to have_http_status(:ok)
      json_response = JSON.parse(response.body)
      expect(json_response['data']).to be_an(Array)
      expect(json_response['data'].first['attributes']['ip_or_url']).to eq("google.com")
    end

    it "returns 401 if the token is invalid" do
      get api_v1_geolocations_path, headers: { "Authorization" => "Bearer invalid_token" }
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST /api/v1/geolocations" do

    context "with a new IP address or url" do
      it "creates a record by calling the external service with mocked data" do
        ip_params = { data: { attributes: { ip_or_url: "8.8.8.8" } } }

        mock_data = { 
          city: "Toronto", 
          country: "Canada", 
          latitude: 43.65, 
          longitude: -79.38 
        }
        allow(GeolocationProvider::IpStackAdapter).to receive(:fetch).with("8.8.8.8").and_return(mock_data)

        expect {
          post api_v1_geolocations_path, params: ip_params, headers: headers
        }.to change(Geolocation, :count).by(1)

        expect(response).to have_http_status(:created)
      end

      it "creates a record by calling the external service without mocked data" do
        url_params = { data: { attributes: { ip_or_url: "youtube.com" } } }

        expect {
          post api_v1_geolocations_path, params: url_params, headers: headers
        }.to change(Geolocation, :count).by(1)

        new_geolocation = Geolocation.last
        expect(new_geolocation).to have_attributes(
          ip_or_url: "youtube.com",
          city: "Mountain View",
          country: "United States",
          latitude: 37.388,
          longitude: -122.074
        )

        expect(response).to have_http_status(:created)
      end

      it "does not create a record when using a bad param" do
        invalid_params = { data: { attributes: { ip_or_url: "not-a-valid-ip-or-url" } } }

        expect {
          post api_v1_geolocations_path, params: invalid_params, headers: headers
        }.to_not change(Geolocation, :count)

        expect(response).to have_http_status(:unprocessable_entity)

        json_response = JSON.parse(response.body)
        expect(json_response['error']).to eq("Invalid IP or URL format")
      end
    end

    context "when the IP already exists in the database" do
      it "returns the existing record without creating a new one" do
        post api_v1_geolocations_path, params: { data: { attributes: { ip_or_url: "google.com" } } }, headers: headers
        
        expect(response).to have_http_status(:ok)
        expect(Geolocation.count).to eq(1) # Count remains 1
      end
    end

    it "returns 400 if ip_or_url is not provided" do
      post api_v1_geolocations_path, params: { data: { attributes: { ip_or_url: "" } } }, headers: headers
      expect(response).to have_http_status(:bad_request)
    end
  end

  describe "GET /api/v1/geolocations/:id" do
    it "finds the record by IP or URL" do
      get api_v1_geolocation_path("google.com"), headers: headers
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)['data']['attributes']['ip_or_url']).to eq("google.com")
    end

    it "returns 404 if the IP does not exist" do
      get api_v1_geolocation_path("8.8.4.4"), headers: headers
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /api/v1/geolocations/:id" do
    it "successfully deletes the record" do
      expect {
        delete api_v1_geolocation_path("google.com"), headers: headers
      }.to change(Geolocation, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end
  end
end
