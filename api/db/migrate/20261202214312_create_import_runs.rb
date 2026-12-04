# frozen_string_literal: true

class CreateImportRuns < ActiveRecord::Migration[8.1]
  def change
    create_table :import_runs, id: :uuid do |t|
      t.string :git_sha, null: false
      t.integer :status, default: 0, null: false
      t.jsonb :logs, default: []
      t.datetime :started_at
      t.datetime :finished_at

      t.timestamps
    end

    add_index :import_runs, :git_sha
  end
end
