# frozen_string_literal: true

class CreateNoteLinks < ActiveRecord::Migration[8.1]
  def change
    create_table :note_links, id: :uuid do |t|
      t.references :source_note, type: :uuid, null: false,
                                 foreign_key: { to_table: :notes }, index: true
      t.string :target_type, null: false
      t.uuid :target_id, null: false
      t.string :raw
      t.timestamps
    end

    add_index :note_links, %i[target_type target_id]
    add_index :note_links, %i[source_note_id target_type target_id],
              unique: true, name: "index_note_links_unique_target"
  end
end
