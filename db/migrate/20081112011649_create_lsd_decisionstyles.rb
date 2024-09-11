class CreateLsdDecisionstyles < ActiveRecord::Migration
  def self.up
    create_table :lsd_decisionstyles do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_decisionstyles
  end
end
