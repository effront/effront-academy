# frozen_string_literal: true

class CreateQuizzes < ActiveRecord::Migration[8.1]
  def change
    create_table :quizzes, id: :uuid do |t|
      t.references :lesson, null: false, foreign_key: true, type: :uuid
      t.integer :version, default: 1, null: false
      t.integer :passing_score, default: 70, null: false
      t.integer :max_attempts, default: 3, null: false
      t.integer :cooldown_hours, default: 24, null: false
      t.integer :status, default: 0, null: false

      t.timestamps
    end

    add_index :quizzes, %i[lesson_id version], unique: true
  end
end
