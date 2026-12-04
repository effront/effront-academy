# frozen_string_literal: true

class AuditEvent < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :auditable, polymorphic: true, optional: true

  validates :action, presence: true

  scope :recent, -> { order(created_at: :desc) }
  scope :by_action, ->(action) { where(action: action) }

  def self.record(action:, user: nil, auditable: nil, metadata: {}, ip_address: nil)
    create!(
      action: action,
      user: user,
      auditable: auditable,
      metadata: metadata,
      ip_address: ip_address
    )
  end
end
