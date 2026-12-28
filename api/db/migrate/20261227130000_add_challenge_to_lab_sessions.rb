# frozen_string_literal: true

class AddChallengeToLabSessions < ActiveRecord::Migration[8.1]
  def change
    add_column :lab_sessions, :challenge, :jsonb, default: {}, null: false
  end
end
