# frozen_string_literal: true

class CreateChallengeSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :challenge_sessions, id: :uuid do |t|
      t.references :user, type: :uuid, null: false, foreign_key: true
      t.references :challenge, type: :uuid, null: false, foreign_key: true
      t.integer :status, null: false, default: 0
      t.string :subdomain
      t.string :url
      t.string :container_id
      t.datetime :started_at
      t.datetime :expires_at
      t.timestamps
    end

    add_index :challenge_sessions, %i[user_id status]
  end
end
