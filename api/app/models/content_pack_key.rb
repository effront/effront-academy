# frozen_string_literal: true

class ContentPackKey < ApplicationRecord
  include Hashable

  belongs_to :created_by, class_name: "User", optional: true
  has_many :content_pack_versions, dependent: :restrict_with_error

  validates :name, presence: true
  validates :public_key, presence: true
  validates :fingerprint, presence: true, uniqueness: true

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
end
