# frozen_string_literal: true

class AddBannerToLabTemplates < ActiveRecord::Migration[8.1]
  def change
    add_column :lab_templates, :banner, :string
  end
end
