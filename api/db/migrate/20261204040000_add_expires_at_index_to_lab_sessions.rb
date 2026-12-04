# frozen_string_literal: true

class AddExpiresAtIndexToLabSessions < ActiveRecord::Migration[8.1]
  def change
    add_index :lab_sessions, :expires_at
    add_index :lab_sessions, :created_at
  end
end
