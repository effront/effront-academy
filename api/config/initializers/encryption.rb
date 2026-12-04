# frozen_string_literal: true

Rails.application.configure do
  config.active_record.encryption.primary_key = ENV.fetch("AR_ENCRYPTION_PRIMARY_KEY") do
    Rails.application.credentials.dig(:active_record_encryption, :primary_key) || "dev-primary-key-change-in-production"
  end
  config.active_record.encryption.deterministic_key = ENV.fetch("AR_ENCRYPTION_DETERMINISTIC_KEY") do
    Rails.application.credentials.dig(:active_record_encryption, :deterministic_key) || "dev-deterministic-key-change-in-production"
  end
  config.active_record.encryption.key_derivation_salt = ENV.fetch("AR_ENCRYPTION_KEY_DERIVATION_SALT") do
    Rails.application.credentials.dig(:active_record_encryption, :key_derivation_salt) || "dev-key-derivation-salt-change-in-production"
  end
end
