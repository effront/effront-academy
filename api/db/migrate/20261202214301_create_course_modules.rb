# frozen_string_literal: true

class CreateCourseModules < ActiveRecord::Migration[8.1]
  def change
    create_table :course_modules, id: :uuid do |t|
      t.string :slug, null: false
      t.string :title, null: false
      t.text :description
      t.integer :position, null: false

      t.timestamps
    end

    add_index :course_modules, :slug, unique: true
  end
end
