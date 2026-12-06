# frozen_string_literal: true

class AddUniqueIndexToXpEvents < ActiveRecord::Migration[8.1]
  def change
    add_index :xp_events, %i[user_id event_type source_type source_id],
              unique: true,
              where: "source_type IS NOT NULL AND source_id IS NOT NULL",
              name: "index_xp_events_unique_per_source"
  end
end
