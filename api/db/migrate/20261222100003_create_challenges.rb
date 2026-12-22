# frozen_string_literal: true

class CreateChallenges < ActiveRecord::Migration[8.1]
  def change
    create_table :challenges, id: :uuid do |t|
      t.string :slug, null: false
      t.string :name, null: false
      t.string :category, null: false
      t.string :difficulty, null: false, default: "easy"
      t.text :description
      t.boolean :is_free, null: false, default: true
      t.integer :xp_reward, null: false, default: 0
      t.integer :total_solves, null: false, default: 0
      t.string :image_url
      t.string :target_url
      t.integer :status, null: false, default: 0
      t.jsonb :tags, null: false, default: []
      t.jsonb :technologies, null: false, default: []
      t.datetime :released_at
      t.timestamps
    end

    add_index :challenges, :slug, unique: true
    add_index :challenges, :category
    add_index :challenges, :tags, using: :gin
  end
end
