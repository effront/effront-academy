# frozen_string_literal: true

class CreateExamEnvironments < ActiveRecord::Migration[8.1]
  def change
    create_table :exam_environments, id: :uuid do |t|
      t.references :certification, type: :uuid, null: false, foreign_key: true
      t.string :name, null: false
      t.string :docker_compose_file, null: false
      t.jsonb :target_apps, null: false, default: []
      t.jsonb :flags, null: false, default: []
      t.integer :ram_limit_mb, null: false, default: 4096
      t.integer :status, null: false, default: 0
      t.timestamps
    end
  end
end
