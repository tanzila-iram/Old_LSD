class CreateLsdDecisionlifematches < ActiveRecord::Migration
  def self.up
    create_table :lsd_decisionlifematches do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_decisionlifematches
  end
end
