# frozen_string_literal: true

class CreateChallengeSolves < ActiveRecord::Migration[8.1]
  def change
    create_table :challenge_solves, id: :uuid do |t|
      t.references :user, type: :uuid, null: false, foreign_key: true
      t.references :challenge, type: :uuid, null: false, foreign_key: true
      t.datetime :solved_at
      t.timestamps
    end

    add_index :challenge_solves, %i[user_id challenge_id], unique: true
  end
end
