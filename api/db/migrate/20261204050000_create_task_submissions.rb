# frozen_string_literal: true

class CreateTaskSubmissions < ActiveRecord::Migration[8.1]
  def change
    create_table :task_submissions, id: :uuid do |t|
      t.uuid :user_id, null: false
      t.uuid :lesson_id, null: false
      t.string :task_id, null: false
      t.string :question_id, null: false
      t.string :submitted_answer
      t.boolean :correct, default: false, null: false
      t.datetime :answered_at

      t.timestamps
    end

    add_index :task_submissions, %i[user_id lesson_id question_id],
              unique: true, name: "idx_task_subs_unique"
    add_index :task_submissions, %i[user_id lesson_id]
    add_foreign_key :task_submissions, :users
    add_foreign_key :task_submissions, :lessons
  end
end
