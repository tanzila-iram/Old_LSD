class CreateLsdSimonclarities < ActiveRecord::Migration
  def self.up
    create_table :lsd_simonclarities do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_simonclarities
  end
end
