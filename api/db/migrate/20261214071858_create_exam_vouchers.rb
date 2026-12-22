# frozen_string_literal: true

class CreateExamVouchers < ActiveRecord::Migration[8.1]
  def change
    create_table :exam_vouchers, id: :uuid do |t|
      t.references :user, type: :uuid, null: false, foreign_key: true
      t.references :certification, type: :uuid, null: false, foreign_key: true
      t.string :code, null: false
      t.integer :status, null: false, default: 0
      t.integer :max_attempts, null: false, default: 2
      t.integer :attempts_used, null: false, default: 0
      t.string :source, null: false
      t.string :payment_reference
      t.datetime :purchased_at, null: false
      t.datetime :expires_at, null: false
      t.datetime :redeemed_at
      t.timestamps
    end

    add_index :exam_vouchers, :code, unique: true
  end
end
