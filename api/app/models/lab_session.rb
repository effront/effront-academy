# frozen_string_literal: true

class LabSession < ApplicationRecord
  include Hashable

  belongs_to :user
  belongs_to :lab_template, counter_cache: true
  belongs_to :lesson, optional: true

  enum :status, { provisioning: 0, running: 1, expired: 2, terminated: 3, failed: 4 }

  scope :active, -> { where(status: %i[provisioning running]) }

  validates :server_region, presence: true
  validates :target_ip, presence: true
  validates :started_at, presence: true
  validates :expires_at, presence: true

  def time_expired?
    expires_at.present? && expires_at < Time.current
  end

  MAX_DURATION_HOURS = 4

  def max_expires_at
    started_at + MAX_DURATION_HOURS.hours
  end

  def extendable?
    running? && expires_at < max_expires_at
  end

  def extend_time!(hours = 1)
    return false unless extendable?

    new_expires = [expires_at + hours.hours, max_expires_at].min
    update!(expires_at: new_expires)
    true
  end

  def terminate!
    return if terminated? || expired?

    destroy_on_server unless provisioning?
    update!(status: :terminated)
  end

  def fail!
    update!(status: :failed)
  end

  private

  def destroy_on_server
    vpn = user.vpn_config
    return unless vpn

    subnet = vpn.assigned_ip.split(".")[2].to_i
    LabServerClient.new.destroy_session(subnet)
  rescue LabServerClient::RequestError, StandardError => e
    Rails.logger.error "[LabSession] Server error destroying #{id}: #{e.class}: #{e.message}"
  end
end
