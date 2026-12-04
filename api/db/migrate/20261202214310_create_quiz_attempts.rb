# frozen_string_literal: true

class CreateQuizAttempts < ActiveRecord::Migration[8.1]
  def change
    create_table :quiz_attempts, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.references :quiz, null: false, foreign_key: true, type: :uuid
      t.integer :score
      t.boolean :passed, default: false, null: false
      t.datetime :submitted_at

      t.timestamps
    end
  end
end
