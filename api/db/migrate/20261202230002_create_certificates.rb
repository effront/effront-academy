# frozen_string_literal: true

class CreateCertificates < ActiveRecord::Migration[8.1]
  def change
    create_table :certificates, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.references :learning_path, null: false, foreign_key: true, type: :uuid
      t.string :code, null: false
      t.datetime :issued_at, null: false
      t.string :pdf_url

      t.timestamps
    end

    add_index :certificates, :code, unique: true
    add_index :certificates, %i[user_id learning_path_id], unique: true
  end
end
