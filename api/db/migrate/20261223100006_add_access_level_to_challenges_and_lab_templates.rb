# frozen_string_literal: true

class AddAccessLevelToChallengesAndLabTemplates < ActiveRecord::Migration[8.1]
  def change
    add_column :challenges, :access_level, :integer, default: 0, null: false
    add_column :lab_templates, :access_level, :integer, default: 0, null: false
  end
end
