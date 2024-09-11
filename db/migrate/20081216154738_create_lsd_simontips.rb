class CreateLsdSimontips < ActiveRecord::Migration
  def self.up
    create_table :lsd_simontips do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_simontips
  end
end
