class CreateLsdLifeprofilehistories < ActiveRecord::Migration
  def self.up
    create_table :lsd_lifeprofilehistories do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_lifeprofilehistories
  end
end
