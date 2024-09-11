class CreateLsdDecisionpointofviews < ActiveRecord::Migration
  def self.up
    create_table :lsd_decisionpointofviews do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_decisionpointofviews
  end
end
