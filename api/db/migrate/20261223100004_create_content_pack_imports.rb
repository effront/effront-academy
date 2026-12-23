# frozen_string_literal: true

class CreateContentPackImports < ActiveRecord::Migration[8.1]
  def change
    create_table :content_pack_imports, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.uuid :content_pack_version_id, null: false
      t.integer :status, default: 0, null: false
      t.jsonb :logs, default: [], null: false
      t.datetime :started_at
      t.datetime :finished_at
      t.timestamps
    end

    add_index :content_pack_imports, :content_pack_version_id
    add_index :content_pack_imports, :status
    add_foreign_key :content_pack_imports, :content_pack_versions, on_delete: :cascade
  end
end
