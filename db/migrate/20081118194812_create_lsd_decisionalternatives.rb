class CreateLsdDecisionalternatives < ActiveRecord::Migration
  def self.up
    create_table :lsd_decisionalternatives do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_decisionalternatives
  end
end
