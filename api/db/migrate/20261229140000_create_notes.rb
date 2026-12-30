# frozen_string_literal: true

class CreateNotes < ActiveRecord::Migration[8.1]
  def change
    create_table :notes, id: :uuid do |t|
      t.references :user, type: :uuid, foreign_key: true, null: false, index: false
      t.integer :kind, null: false, default: 0
      t.references :lesson, type: :uuid, foreign_key: true, null: true, index: false
      t.date :note_date
      t.string :title
      t.text :body_raw
      t.text :body_html
      t.jsonb :tags, null: false, default: []
      t.timestamps
    end

    add_index :notes, %i[user_id kind]
    add_index :notes, %i[user_id lesson_id]
    add_index :notes, :tags, using: :gin

    # Uma nota de aula (kind=lesson_note) por aula por usuario.
    add_index :notes, %i[user_id lesson_id], unique: true,
                                             where: "kind = 0", name: "index_notes_unique_lesson_note"
    # Uma daily (kind=daily) por data por usuario.
    add_index :notes, %i[user_id note_date], unique: true,
                                             where: "kind = 1", name: "index_notes_unique_daily"
  end
end
