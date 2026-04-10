module GeolocationProvider
  class IpStackAdapter
    BASE_URL = "https://api.ipstack.com"

    def self.fetch(query)
      access_key = Rails.application.credentials.ip_stack_api_key
      # remember to add the ip_stack_api_key into rails credentials
      response = HTTParty.get("#{BASE_URL}/#{query}?access_key=#{access_key}")
      
      raise StandardError, "External API Error" unless response.success?
      
      parsed = response.parsed_response
      {
        country: parsed['country_name'],
        city: parsed['city'],
        latitude: parsed['latitude'],
        longitude: parsed['longitude']
      }
    end
  end
end
