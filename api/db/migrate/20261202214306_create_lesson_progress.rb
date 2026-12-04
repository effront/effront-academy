# frozen_string_literal: true

class CreateLessonProgress < ActiveRecord::Migration[8.1]
  def change
    create_table :lesson_progress, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.references :lesson, null: false, foreign_key: true, type: :uuid
      t.references :lesson_version, foreign_key: true, type: :uuid
      t.integer :status, default: 0, null: false
      t.datetime :completed_at
      t.jsonb :checklist_state, default: {}

      t.timestamps
    end

    add_index :lesson_progress, %i[user_id lesson_id], unique: true
  end
end
