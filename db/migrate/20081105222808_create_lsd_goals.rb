class CreateLsdGoals < ActiveRecord::Migration
  def self.up
    create_table :lsd_goals do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_goals
  end
end
