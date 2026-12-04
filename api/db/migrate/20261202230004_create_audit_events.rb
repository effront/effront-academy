# frozen_string_literal: true

class CreateAuditEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :audit_events, id: :uuid do |t|
      t.references :user, foreign_key: true, type: :uuid
      t.string :action, null: false
      t.string :auditable_type
      t.uuid :auditable_id
      t.jsonb :metadata, default: {}
      t.string :ip_address

      t.timestamps
    end

    add_index :audit_events, %i[auditable_type auditable_id]
    add_index :audit_events, :action
    add_index :audit_events, :created_at
  end
end
