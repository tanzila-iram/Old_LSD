class CreateLsdPersonalitytypes < ActiveRecord::Migration
  def self.up
    create_table :lsd_personalitytypes do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_personalitytypes
  end
end
