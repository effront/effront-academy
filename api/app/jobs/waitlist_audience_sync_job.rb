# frozen_string_literal: true

# Sincroniza um lead da lista de espera na audiencia do Resend (pra Broadcasts/
# Automations). No-op se o Resend nao estiver configurado.
class WaitlistAudienceSyncJob < ApplicationJob
  queue_as :low

  retry_on ResendAudienceClient::Error, wait: 30.seconds, attempts: 5

  def perform(entry_id)
    return unless ResendAudienceClient.configured?

    entry = WaitlistEntry.find_by(id: entry_id)
    return if entry.nil?

    ResendAudienceClient.new.add_contact(email: entry.email)
  end
end
