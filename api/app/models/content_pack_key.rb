# frozen_string_literal: true

class ContentPackKey < ApplicationRecord
  include Hashable

  belongs_to :created_by, class_name: "User", optional: true
  has_many :content_pack_versions, dependent: :restrict_with_error

  validates :name, presence: true
  validates :public_key, presence: true
  validates :fingerprint, presence: true, uniqueness: true
  validate :public_key_is_public_pem, on: :create

  before_validation :compute_fingerprint, on: :create

  scope :active, -> { where(revoked_at: nil) }

  def revoked?
    revoked_at.present?
  end

  def revoke!
    update!(revoked_at: Time.current)
  end

  # Fingerprint canonico da chave publica: SHA256 hex do DER SubjectPublicKeyInfo.
  def self.fingerprint_for(pem)
    key = OpenSSL::PKey.read(pem.to_s)
    Digest::SHA256.hexdigest(key.public_to_der)
  end

  private

  def compute_fingerprint
    return if public_key.blank? || fingerprint.present?

    self.fingerprint = self.class.fingerprint_for(public_key)
  rescue OpenSSL::PKey::PKeyError, ArgumentError
    nil
  end

  # Aceita so chave publica PEM. Rejeita material privado colado por engano
  # (que ficaria em claro na coluna) e da um erro de parse legivel.
  def public_key_is_public_pem
    return if public_key.blank?

    if public_key.to_s.include?("PRIVATE KEY")
      errors.add(:public_key, "deve ser uma chave publica; PEM de chave privada detectada")
      return
    end

    OpenSSL::PKey.read(public_key.to_s)
  rescue OpenSSL::PKey::PKeyError, ArgumentError
    errors.add(:public_key, "nao e uma chave PEM valida")
  end
end
