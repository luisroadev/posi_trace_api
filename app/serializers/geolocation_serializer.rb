class GeolocationSerializer
  include JSONAPI::Serializer
  attributes :ip_or_url, :city, :country, :latitude, :longitude
end
