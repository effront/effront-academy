# frozen_string_literal: true

class AddShowCertBadgesToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :show_cert_badges, :boolean, default: false, null: false
  end
end
