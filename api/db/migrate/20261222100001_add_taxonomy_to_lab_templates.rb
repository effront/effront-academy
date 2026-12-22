# frozen_string_literal: true

class AddTaxonomyToLabTemplates < ActiveRecord::Migration[8.1]
  def change
    add_column :lab_templates, :tags, :jsonb, null: false, default: []
    add_column :lab_templates, :technologies, :jsonb, null: false, default: []
    add_column :lab_templates, :xp_reward, :integer, null: false, default: 0
    add_column :lab_templates, :total_solves, :integer, null: false, default: 0
    add_column :lab_templates, :learning_objectives, :jsonb, null: false, default: []
    add_column :lab_templates, :lab_info, :jsonb, null: false, default: {}
    add_column :lab_templates, :story, :text
    add_column :lab_templates, :released_at, :datetime

    add_index :lab_templates, :tags, using: :gin
    add_index :lab_templates, :technologies, using: :gin
    add_index :lab_templates, :released_at
  end
end
