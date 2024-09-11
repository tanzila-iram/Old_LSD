class CreateLsdDecisionmatchgoals < ActiveRecord::Migration
  def self.up
    create_table :lsd_decisionmatchgoals do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_decisionmatchgoals
  end
end
