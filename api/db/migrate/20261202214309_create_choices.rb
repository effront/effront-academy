# frozen_string_literal: true

class CreateChoices < ActiveRecord::Migration[8.1]
  def change
    create_table :choices, id: :uuid do |t|
      t.references :question, null: false, foreign_key: true, type: :uuid
      t.text :body, null: false
      t.boolean :correct, default: false, null: false
      t.integer :position, null: false

      t.timestamps
    end
  end
end
