module GeolocationProvider
  def self.client
    # Easy way to switch providers by changing the geolocation_service on the credencials file
    service = Rails.application.credentials.geolocation_service || 'ipstack'

    case service.to_s
    when 'ipstack' then IpStackAdapter
    # when 'new_provider' then NewProvider
    else
      IpStackAdapter
    end
  end
end