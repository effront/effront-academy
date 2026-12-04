# frozen_string_literal: true

class CreatePathItems < ActiveRecord::Migration[8.1]
  def change
    create_table :path_items, id: :uuid do |t|
      t.references :learning_path, null: false, foreign_key: true, type: :uuid
      t.references :lesson, null: false, foreign_key: true, type: :uuid
      t.integer :position, null: false
      t.boolean :required, default: true, null: false

      t.timestamps
    end

    add_index :path_items, %i[learning_path_id lesson_id], unique: true
  end
end
