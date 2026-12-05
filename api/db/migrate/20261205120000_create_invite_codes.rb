# frozen_string_literal: true

class CreateInviteCodes < ActiveRecord::Migration[8.1]
  def change
    create_table :invite_codes, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :token, null: false
      t.integer :max_uses, default: 1, null: false
      t.integer :uses_count, default: 0, null: false
      t.datetime :revoked_at
      t.timestamps
    end

    add_index :invite_codes, :token, unique: true
    add_reference :users, :invite_code, type: :uuid, foreign_key: true, null: true
  end
end
