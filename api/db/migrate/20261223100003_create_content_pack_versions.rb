# frozen_string_literal: true

class CreateContentPackVersions < ActiveRecord::Migration[8.1]
  def change
    create_table :content_pack_versions, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.uuid :content_pack_id, null: false
      t.string :version, null: false
      t.jsonb :manifest, default: {}, null: false
      t.string :files_digest
      t.text :signature
      t.string :signature_algo, default: "ed25519", null: false
      t.uuid :content_pack_key_id
      t.string :min_platform_version
      t.integer :api_version
      t.integer :status, default: 0, null: false
      t.text :error_message
      t.datetime :verified_at
      t.datetime :imported_at
      t.timestamps
    end

    add_index :content_pack_versions, %i[content_pack_id version], unique: true
    add_index :content_pack_versions, :status
    add_index :content_pack_versions, :content_pack_key_id
    add_foreign_key :content_pack_versions, :content_packs, on_delete: :cascade
    add_foreign_key :content_pack_versions, :content_pack_keys, column: :content_pack_key_id,
                                                                on_delete: :restrict
  end
end
