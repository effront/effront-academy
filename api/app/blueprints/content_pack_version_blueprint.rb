# frozen_string_literal: true

class ContentPackVersionBlueprint < Blueprinter::Base
  identifier :hashid

  fields :version, :status, :signature_algo, :min_platform_version,
         :api_version, :files_digest, :error_message,
         :verified_at, :imported_at, :created_at, :updated_at

  field :manifest

  field :key_fingerprint do |version, _options|
    version.content_pack_key&.fingerprint
  end
end
