class CreateLsdUsers < ActiveRecord::Migration
  def self.up
    create_table :lsd_users do |t|

      t.timestamps
    end
  end

  def self.down
    drop_table :lsd_users
  end
end
