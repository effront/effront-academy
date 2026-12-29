# frozen_string_literal: true

class CreateWaitlistEntries < ActiveRecord::Migration[8.1]
  def change
    create_table :waitlist_entries, id: :uuid do |t|
      t.string :email, null: false
      t.string :source
      t.string :experience_level
      t.integer :status, null: false, default: 0
      t.references :invite_code, type: :uuid, foreign_key: true, null: true
      t.datetime :invited_at
      # Prova de consentimento (LGPD): quando a pessoa aceitou receber o aviso.
      t.datetime :consent_at
      t.timestamps
    end

    # E-mail unico sem diferenciar maiuscula/minuscula.
    add_index :waitlist_entries, "lower(email)", unique: true,
                                                 name: "index_waitlist_entries_on_lower_email"
    add_index :waitlist_entries, :status
  end
end
