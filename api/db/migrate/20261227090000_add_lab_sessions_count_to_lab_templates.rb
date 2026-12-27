# frozen_string_literal: true

class AddLabSessionsCountToLabTemplates < ActiveRecord::Migration[8.1]
  def up
    add_column :lab_templates, :lab_sessions_count, :integer, default: 0, null: false

    # Backfill do counter cache a partir das sessions existentes.
    LabTemplate.reset_column_information
    LabTemplate.find_each do |template|
      LabTemplate.reset_counters(template.id, :lab_sessions)
    end
  end

  def down
    remove_column :lab_templates, :lab_sessions_count
  end
end
