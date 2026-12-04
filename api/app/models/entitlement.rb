# frozen_string_literal: true

class Entitlement < ApplicationRecord
  include Hashable

  enum :tier, { free: 0, essential: 1, complete: 2 }

  belongs_to :user

  validates :starts_at, presence: true

  scope :active, -> { where("starts_at <= ? AND (expires_at IS NULL OR expires_at > ?)", Time.current, Time.current) }
  scope :for_tier, ->(tier) { where(tier: tier) }

  def active?
    starts_at <= Time.current && (expires_at.nil? || expires_at > Time.current)
  end
end
