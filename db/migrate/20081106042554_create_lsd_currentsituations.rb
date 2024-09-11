class CreateLsdCurrentsituations < ActiveRecord::Migration
  def self.up
    create_table :lsd_currentsituations do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_currentsituations
  end
end
