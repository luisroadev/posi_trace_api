class CreateGeolocations < ActiveRecord::Migration[8.0]
  def change
    create_table :geolocations do |t|
      t.string :ip_or_url
      t.string :city
      t.string :country
      t.float :latitude
      t.float :longitude

      t.timestamps
    end
    add_index :geolocations, :ip_or_url
  end
end
