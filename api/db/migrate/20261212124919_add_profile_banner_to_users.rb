# frozen_string_literal: true

class AddProfileBannerToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :profile_banner, :string, default: "cyber-map", null: false
  end
end
