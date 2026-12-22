# frozen_string_literal: true

class CreateExamLabSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :exam_lab_sessions, id: :uuid do |t|
      t.references :exam_attempt, type: :uuid, null: false, foreign_key: true
      t.references :exam_environment, type: :uuid, null: false, foreign_key: true
      t.string :container_group_id
      t.string :target_subnet, null: false
      t.jsonb :target_ips, null: false, default: {}
      t.integer :status, null: false, default: 0
      t.datetime :started_at
      t.datetime :expires_at
      t.integer :resets_count, null: false, default: 0
      t.integer :max_resets, null: false, default: 10
      t.timestamps
    end
  end
end
