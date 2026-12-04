# frozen_string_literal: true

class CreateEntitlements < ActiveRecord::Migration[8.1]
  def change
    create_table :entitlements, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.integer :tier, null: false, default: 0
      t.datetime :starts_at, null: false
      t.datetime :expires_at
      t.string :source

      t.timestamps
    end

    add_index :entitlements, %i[user_id tier]
  end
end
