class CreateLsdLifeprofiles < ActiveRecord::Migration
  def self.up
    create_table :lsd_lifeprofiles do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_lifeprofiles
  end
end
