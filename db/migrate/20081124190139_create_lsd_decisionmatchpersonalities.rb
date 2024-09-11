class CreateLsdDecisionmatchpersonalities < ActiveRecord::Migration
  def self.up
    create_table :lsd_decisionmatchpersonalities do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_decisionmatchpersonalities
  end
end
