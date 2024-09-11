class CreateLsdDecisionactionplans < ActiveRecord::Migration
  def self.up
    create_table :lsd_decisionactionplans do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_decisionactionplans
  end
end
