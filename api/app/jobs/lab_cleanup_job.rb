# frozen_string_literal: true

class LabCleanupJob < ApplicationJob
  include SingletonRecurring

  queue_as :labs

  INTERVAL = 5.minutes
  STALE_PROVISIONING_AFTER = 10.minutes

  def perform
    expire_running_sessions
    fail_stale_provisioning
  ensure
    reschedule(INTERVAL)
  end

  private

  # Sessoes expiradas: derruba os containers no servidor e marca como expired.
  # So reaproveita o slot do usuario se o container de fato sumir, entao um lab
  # vencido nunca fica de pe orfao bloqueando o proximo start.
  def expire_running_sessions
    LabSession.running.where(expires_at: ...Time.current).find_each do |session|
      session.send(:destroy_on_server)
      session.update!(status: :expired)
    rescue StandardError => e
      Rails.logger.error "[LabCleanup] Failed to expire session #{session.id}: #{e.message}"
    end
  end

  # Sessoes presas em provisioning (job de provisionamento morreu) viram failed.
  def fail_stale_provisioning
    LabSession.provisioning.where(created_at: ...STALE_PROVISIONING_AFTER.ago).find_each do |session|
      session.fail!
    rescue StandardError => e
      Rails.logger.error "[LabCleanup] Failed to mark stale session #{session.id}: #{e.message}"
    end
  end
end
