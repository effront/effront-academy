# frozen_string_literal: true

class CreateContentPacks < ActiveRecord::Migration[8.1]
  def change
    create_table :content_packs, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :slug, null: false
      t.string :name, null: false
      t.text :description
      t.string :author
      t.integer :access_level, default: 0, null: false
      t.integer :status, default: 0, null: false
      t.jsonb :metadata, default: {}, null: false
      t.timestamps
    end

    add_index :content_packs, :slug, unique: true
    add_index :content_packs, :status
  end
end
