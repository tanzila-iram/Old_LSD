class CreateLsdAlternatives < ActiveRecord::Migration
  def self.up
    create_table :lsd_alternatives do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_alternatives
  end
end
