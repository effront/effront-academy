# frozen_string_literal: true

class CreateCertifications < ActiveRecord::Migration[8.1]
  def change
    create_table :certifications, id: :uuid do |t|
      t.string :slug, null: false
      t.string :title, null: false
      t.string :abbreviation, null: false
      t.text :description
      t.references :required_path, type: :uuid, foreign_key: { to_table: :learning_paths }
      t.integer :exam_duration_days, null: false, default: 7
      t.integer :report_deadline_days, null: false, default: 7
      t.integer :passing_score, null: false, default: 70
      t.integer :retake_start_deadline_days, null: false, default: 14
      t.decimal :voucher_price, precision: 8, scale: 2
      t.string :badge_image_url
      t.integer :status, null: false, default: 0
      t.timestamps
    end

    add_index :certifications, :slug, unique: true
  end
end
