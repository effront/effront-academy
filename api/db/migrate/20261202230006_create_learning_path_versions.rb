# frozen_string_literal: true

class CreateLearningPathVersions < ActiveRecord::Migration[8.1]
  def change
    create_table :learning_path_versions, id: :uuid do |t|
      t.references :learning_path, null: false, foreign_key: true, type: :uuid
      t.jsonb :snapshot, null: false, default: {}
      t.datetime :published_at

      t.timestamps
    end

    add_index :learning_path_versions, %i[learning_path_id published_at]
  end
end
