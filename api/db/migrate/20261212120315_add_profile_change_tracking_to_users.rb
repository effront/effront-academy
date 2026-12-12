# frozen_string_literal: true

class AddProfileChangeTrackingToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :name_changed_at, :datetime
    add_column :users, :username_changed_at, :datetime
  end
end
