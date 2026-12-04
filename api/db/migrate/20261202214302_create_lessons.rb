# frozen_string_literal: true

class CreateLessons < ActiveRecord::Migration[8.1]
  def change
    create_table :lessons, id: :uuid do |t|
      t.references :course_module, null: false, foreign_key: true, type: :uuid
      t.string :slug, null: false
      t.string :title, null: false
      t.integer :access_level, default: 0, null: false
      t.integer :status, default: 0, null: false
      t.integer :duration_minutes
      t.integer :xp, default: 0
      t.string :lab_type

      t.timestamps
    end

    add_index :lessons, %i[course_module_id slug], unique: true
  end
end
