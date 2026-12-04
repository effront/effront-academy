# frozen_string_literal: true

class CreateLabTemplates < ActiveRecord::Migration[8.1]
  def change
    create_table :lab_templates, id: :uuid do |t|
      t.string :name, null: false
      t.string :docker_image, null: false
      t.integer :ram_limit, default: 300, null: false
      t.jsonb :exposed_ports, default: [], null: false
      t.text :description
      t.string :difficulty, default: "beginner", null: false
      t.string :category

      t.timestamps
    end

    add_index :lab_templates, :docker_image, unique: true
  end
end
