class CreateLsdDecisionmatchsituations < ActiveRecord::Migration
  def self.up
    create_table :lsd_decisionmatchsituations do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_decisionmatchsituations
  end
end
