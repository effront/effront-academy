# frozen_string_literal: true

class CreateVpnConfigs < ActiveRecord::Migration[8.1]
  def change
    create_table :vpn_configs, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid, index: { unique: true }
      t.string :public_key, null: false
      t.text :private_key_encrypted, null: false
      t.string :assigned_ip, null: false
      t.text :config_data, null: false
      t.boolean :active, default: true, null: false

      t.timestamps
    end

    add_index :vpn_configs, :assigned_ip, unique: true
  end
end
