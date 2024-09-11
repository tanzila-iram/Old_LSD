class CreateLsdDecisionfactors < ActiveRecord::Migration
  def self.up
    create_table :lsd_decisionfactors do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_decisionfactors
  end
end
