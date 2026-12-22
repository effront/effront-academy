# frozen_string_literal: true

class AddNestingToPathItemsAndOutcomes < ActiveRecord::Migration[8.1]
  def change
    add_column :path_items, :phase, :string
    add_column :path_items, :group_title, :string
    add_column :path_items, :group_description, :text

    add_column :learning_paths, :outcomes, :jsonb, null: false, default: []
  end
end
