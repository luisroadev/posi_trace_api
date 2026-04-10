class Geolocation < ApplicationRecord
	validates :ip_or_url, presence: true, uniqueness: true
	validates :city, presence: true
	validates :country, presence: true
	validates :latitude, presence: true
	validates :longitude, presence: true
end
