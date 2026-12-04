# frozen_string_literal: true

class CreateEnrollments < ActiveRecord::Migration[8.1]
  def change
    create_table :enrollments, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.references :learning_path, null: false, foreign_key: true, type: :uuid
      t.integer :status, default: 0, null: false
      t.datetime :completed_at

      t.timestamps
    end

    add_index :enrollments, %i[user_id learning_path_id], unique: true
  end
end
