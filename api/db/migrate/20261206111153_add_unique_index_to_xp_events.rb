# frozen_string_literal: true

class AddUniqueIndexToXpEvents < ActiveRecord::Migration[8.1]
  def up
    execute <<~SQL.squish
      DELETE FROM xp_events
      WHERE id IN (
        SELECT id FROM (
          SELECT id, ROW_NUMBER() OVER (
            PARTITION BY user_id, event_type, source_type, source_id
            ORDER BY created_at ASC
          ) AS rn
          FROM xp_events
          WHERE source_type IS NOT NULL AND source_id IS NOT NULL
        ) dupes
        WHERE rn > 1
      )
    SQL

    add_index :xp_events, %i[user_id event_type source_type source_id],
              unique: true,
              where: "source_type IS NOT NULL AND source_id IS NOT NULL",
              name: "index_xp_events_unique_per_source"
  end

  def down
    remove_index :xp_events, name: "index_xp_events_unique_per_source"
  end
end
