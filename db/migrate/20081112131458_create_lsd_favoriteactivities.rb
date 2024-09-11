class CreateLsdFavoriteactivities < ActiveRecord::Migration
  def self.up
    create_table :lsd_favoriteactivities do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_favoriteactivities
  end
end
