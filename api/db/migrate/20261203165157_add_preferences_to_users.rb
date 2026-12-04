# frozen_string_literal: true

class AddPreferencesToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :theme, :string, default: "dark", null: false
    add_column :users, :locale, :string, default: "pt-BR", null: false
    add_column :users, :notify_progress, :boolean, default: false, null: false
    add_column :users, :notify_new_content, :boolean, default: false, null: false
    add_column :users, :vm_region, :string, default: "sa-east-1", null: false
    add_column :users, :vm_persistence, :boolean, default: false, null: false
  end
end
