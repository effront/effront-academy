# frozen_string_literal: true

class AddArchivedAtToNotes < ActiveRecord::Migration[8.1]
  def change
    add_column :notes, :archived_at, :datetime
    add_index :notes, %i[user_id archived_at]
  end
end
