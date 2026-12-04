# frozen_string_literal: true

class CreateLabSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :lab_sessions, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.references :lab_template, null: false, foreign_key: true, type: :uuid
      t.references :lesson, null: true, foreign_key: true, type: :uuid
      t.string :container_id
      t.string :target_ip
      t.integer :status, default: 0, null: false
      t.datetime :started_at
      t.datetime :expires_at
      t.string :server_region, default: "sa-east-1", null: false

      t.timestamps
    end

    add_index :lab_sessions, %i[user_id status]
  end
end
