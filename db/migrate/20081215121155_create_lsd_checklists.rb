class CreateLsdChecklists < ActiveRecord::Migration
  def self.up
    create_table :lsd_checklists do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_checklists
  end
end
