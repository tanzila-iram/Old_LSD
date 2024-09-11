class CreateLsdCountries < ActiveRecord::Migration
  def self.up
    create_table :lsd_countries do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_countries
  end
end
