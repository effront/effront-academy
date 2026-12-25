# frozen_string_literal: true

class AddHardeningToLabTemplates < ActiveRecord::Migration[8.1]
  def change
    # Rootfs read-only por padrao (defense-in-depth no orquestrador de labs).
    add_column :lab_templates, :read_only, :boolean, null: false, default: true
    # Caminhos graváveis montados como tmpfs quando read_only esta ativo (ex: ["/tmp", "/run"]).
    add_column :lab_templates, :tmpfs_mounts, :jsonb, null: false, default: []
    # Capabilities extras alem da baseline minima do orquestrador (vazio = baseline).
    add_column :lab_templates, :cap_add, :jsonb, null: false, default: []
    # Digest sha256 para fixar a imagem (imutavel), em vez de confiar numa tag mutavel.
    add_column :lab_templates, :image_digest, :string
  end
end
