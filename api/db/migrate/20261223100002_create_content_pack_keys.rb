# frozen_string_literal: true

class CreateContentPackKeys < ActiveRecord::Migration[8.1]
  def change
    create_table :content_pack_keys, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :name, null: false
      t.text :public_key, null: false
      t.string :fingerprint, null: false
      t.string :owner_email
      t.datetime :revoked_at
      t.uuid :created_by_id
      t.timestamps
    end

    add_index :content_pack_keys, :fingerprint, unique: true
    add_index :content_pack_keys, :created_by_id
    add_foreign_key :content_pack_keys, :users, column: :created_by_id, on_delete: :nullify
  end
end
