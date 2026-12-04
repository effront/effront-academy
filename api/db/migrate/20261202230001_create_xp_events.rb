# frozen_string_literal: true

class CreateXpEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :xp_events, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.integer :event_type, null: false, default: 0
      t.integer :points, null: false
      t.string :source_type
      t.uuid :source_id

      t.timestamps
    end

    add_index :xp_events, %i[source_type source_id]
    add_index :xp_events, %i[user_id created_at]
  end
end
