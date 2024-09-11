class CreateLsdDecisions < ActiveRecord::Migration
  def self.up
    create_table :lsd_decisions do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_decisions
  end
end
