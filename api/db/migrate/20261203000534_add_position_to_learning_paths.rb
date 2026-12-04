# frozen_string_literal: true

class AddPositionToLearningPaths < ActiveRecord::Migration[8.1]
  def change
    add_column :learning_paths, :position, :integer, default: 0, null: false

    reversible do |dir|
      dir.up do
        execute <<~SQL.squish
          UPDATE learning_paths SET position = CASE slug
            WHEN 'fundamentos-ti-seguranca' THEN 1
            WHEN 'seguranca-ofensiva-essencial' THEN 2
            WHEN 'do-zero-ao-pentest' THEN 3
            WHEN 'pentest-web' THEN 4
            WHEN 'red-team-fundamentals' THEN 5
            ELSE 99
          END
        SQL
      end
    end
  end
end
