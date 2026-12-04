# frozen_string_literal: true

class CreateLessonVersions < ActiveRecord::Migration[8.1]
  def change
    create_table :lesson_versions, id: :uuid do |t|
      t.references :lesson, null: false, foreign_key: true, type: :uuid
      t.string :git_sha, null: false
      t.string :checksum, null: false
      t.text :content_html, null: false
      t.text :content_raw, null: false
      t.jsonb :front_matter, default: {}
      t.integer :status, default: 0, null: false

      t.timestamps
    end

    add_index :lesson_versions, %i[lesson_id git_sha], unique: true
  end
end
