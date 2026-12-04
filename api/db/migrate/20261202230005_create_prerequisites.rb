# frozen_string_literal: true

class CreatePrerequisites < ActiveRecord::Migration[8.1]
  def change
    create_table :prerequisites, id: :uuid do |t|
      t.references :lesson, null: false, foreign_key: true, type: :uuid
      t.references :required_lesson, null: false, foreign_key: { to_table: :lessons }, type: :uuid

      t.timestamps
    end

    add_index :prerequisites, %i[lesson_id required_lesson_id], unique: true
  end
end
