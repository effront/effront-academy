# frozen_string_literal: true

class AddHatColorToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :hat_color, :string, default: "white", null: false
  end
end
