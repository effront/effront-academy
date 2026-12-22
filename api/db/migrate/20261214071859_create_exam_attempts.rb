# frozen_string_literal: true

class CreateExamAttempts < ActiveRecord::Migration[8.1]
  def change
    create_table :exam_attempts, id: :uuid do |t|
      t.references :user, type: :uuid, null: false, foreign_key: true
      t.references :certification, type: :uuid, null: false, foreign_key: true
      t.references :exam_voucher, type: :uuid, null: false, foreign_key: true
      t.integer :attempt_number, null: false, default: 1
      t.integer :status, null: false, default: 0
      t.integer :score
      t.datetime :started_at
      t.datetime :lab_expires_at
      t.datetime :report_deadline
      t.datetime :report_submitted_at
      t.string :report_url
      t.text :engagement_letter
      t.text :instructor_feedback
      t.references :graded_by, type: :uuid, foreign_key: { to_table: :users }
      t.datetime :graded_at
      t.timestamps
    end

    add_index :exam_attempts, %i[user_id exam_voucher_id attempt_number],
              unique: true, name: "idx_exam_attempts_unique"
  end
end
