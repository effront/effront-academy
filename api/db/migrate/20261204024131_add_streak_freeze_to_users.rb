# frozen_string_literal: true

class AddStreakFreezeToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :streak_freezes_available, :integer, default: 2, null: false
    add_column :users, :streak_freeze_used_on, :date
  end
end
