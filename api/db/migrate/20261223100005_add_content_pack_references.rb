# frozen_string_literal: true

class AddContentPackReferences < ActiveRecord::Migration[8.1]
  def change
    add_reference :lessons, :content_pack, type: :uuid, null: true, index: true
    add_reference :challenges, :content_pack, type: :uuid, null: true, index: true
    add_reference :lab_templates, :content_pack, type: :uuid, null: true, index: true

    add_foreign_key :lessons, :content_packs, on_delete: :nullify
    add_foreign_key :challenges, :content_packs, on_delete: :nullify
    add_foreign_key :lab_templates, :content_packs, on_delete: :nullify
  end
end
