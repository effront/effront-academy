# frozen_string_literal: true

class CreateExamFlags < ActiveRecord::Migration[8.1]
  def change
    create_table :exam_flags, id: :uuid do |t|
      t.references :exam_attempt, type: :uuid, null: false, foreign_key: true
      t.string :flag_hash, null: false
      t.string :label, null: false
      t.integer :points, null: false, default: 10
      t.integer :order_position, null: false
      t.boolean :submitted, null: false, default: false
      t.datetime :submitted_at
      t.timestamps
    end
  end
end
