# frozen_string_literal: true

class InviteCode < ApplicationRecord
  has_many :users, dependent: :nullify

  before_validation :generate_token, on: :create

  validates :max_uses, numericality: { only_integer: true, greater_than: 0 }

  scope :active, -> { where(revoked_at: nil) }
  scope :revoked, -> { where.not(revoked_at: nil) }
  scope :recent_first, -> { order(created_at: :desc) }

  class << self
    def claimable(token)
      codigo = active.find_by(token: token&.downcase)
      codigo if codigo&.available?
    end

    def claim!(token)
      claimable(token).present?
    end

    def generate!(max_uses: 1)
      create!(max_uses: max_uses).token
    end
  end

  def available?
    !revoked? && uses_count < max_uses
  end

  def revoked?
    revoked_at.present?
  end

  def exhausted?
    uses_count >= max_uses
  end

  def revoke!
    update!(revoked_at: Time.current)
  end

  def mark_used!(user)
    consumido = self.class
                    .active
                    .where(id: id)
                    .where("uses_count < max_uses")
                    .update_all("uses_count = uses_count + 1") == 1 # rubocop:disable Rails/SkipsModelValidations

    user.update!(invite_code: self) if consumido
    consumido
  end

  private

  def generate_token
    loop do
      self.token = SecureRandom.urlsafe_base64(16)
      break token unless self.class.exists?(token: token)
    end
  end
end
