class CreateLsdDecisionmatchpointofviews < ActiveRecord::Migration
  def self.up
    create_table :lsd_decisionmatchpointofviews do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_decisionmatchpointofviews
  end
end
