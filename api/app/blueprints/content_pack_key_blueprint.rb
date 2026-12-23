# frozen_string_literal: true

# NUNCA expor material secreto. Chaves de pack sao publicas (Ed25519), mas o
# blueprint fica restrito a metadados de identificacao e estado de revogacao.
class ContentPackKeyBlueprint < Blueprinter::Base
  identifier :hashid

  fields :name, :fingerprint, :owner_email, :revoked_at, :created_at

  field :revoked do |key, _options|
    key.revoked?
  end
end
