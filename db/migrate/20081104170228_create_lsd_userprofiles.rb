class CreateLsdUserprofiles < ActiveRecord::Migration
  def self.up
    create_table :lsd_userprofiles do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_userprofiles
  end
end
