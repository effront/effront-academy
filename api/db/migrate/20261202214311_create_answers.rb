# frozen_string_literal: true

class CreateAnswers < ActiveRecord::Migration[8.1]
  def change
    create_table :answers, id: :uuid do |t|
      t.references :quiz_attempt, null: false, foreign_key: true, type: :uuid
      t.references :question, null: false, foreign_key: true, type: :uuid
      t.references :choice, foreign_key: true, type: :uuid
      t.text :text_answer
      t.boolean :correct, default: false, null: false

      t.timestamps
    end
  end
end
