# frozen_string_literal: true

class CreateQuestions < ActiveRecord::Migration[8.1]
  def change
    create_table :questions, id: :uuid do |t|
      t.references :quiz, null: false, foreign_key: true, type: :uuid
      t.text :body, null: false
      t.integer :question_type, default: 0, null: false
      t.integer :position, null: false
      t.text :explanation

      t.timestamps
    end
  end
end
