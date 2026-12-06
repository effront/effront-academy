# frozen_string_literal: true

class LabCleanupJob < ApplicationJob
  queue_as :labs

  def perform
    LabSession.running.where(expires_at: ...Time.current).find_each do |session|
      session.send(:destroy_on_server)
      session.update!(status: :expired)
    rescue StandardError => e
      Rails.logger.error "[LabCleanup] Failed to expire session #{session.id}: #{e.message}"
    end

    LabSession.provisioning.where(created_at: ...10.minutes.ago).find_each do |session|
      session.fail!
    rescue StandardError => e
      Rails.logger.error "[LabCleanup] Failed to mark stale session #{session.id}: #{e.message}"
    end
  ensure
    begin
      self.class.set(wait: 5.minutes).perform_later
    rescue StandardError => e
      Rails.logger.error "[LabCleanup] Requeue failed: #{e.class} - #{e.message}. " \
                         "Run LabCleanupJob.perform_later manually to restart the cleanup loop."
    end
  end
end
