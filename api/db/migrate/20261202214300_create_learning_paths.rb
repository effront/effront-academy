# frozen_string_literal: true

class CreateLearningPaths < ActiveRecord::Migration[8.1]
  def change
    create_table :learning_paths, id: :uuid do |t|
      t.string :slug, null: false
      t.string :title, null: false
      t.text :description
      t.integer :difficulty, default: 0, null: false
      t.integer :status, default: 0, null: false
      t.integer :estimated_hours

      t.timestamps
    end

    add_index :learning_paths, :slug, unique: true
  end
end
