# frozen_string_literal: true

class ChallengeSession < ApplicationRecord
  include Hashable

  belongs_to :user
  belongs_to :challenge

  enum :status, { provisioning: 0, running: 1, expired: 2, terminated: 3, failed: 4 }

  scope :active, -> { where(status: %i[provisioning running]) }

  validates :started_at, presence: true
  validates :expires_at, presence: true

  def time_expired?
    expires_at.present? && expires_at < Time.current
  end

  def extend_time!(hours = 1)
    return false unless running?

    max_expires = started_at + 4.hours
    new_expires = expires_at + hours.hours
    update!(expires_at: [new_expires, max_expires].min)
  end

  def terminate!
    return if terminated? || expired?

    update!(status: :terminated)
  end

  def fail!
    update!(status: :failed)
  end
end
