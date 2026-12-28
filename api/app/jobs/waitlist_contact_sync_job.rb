# frozen_string_literal: true

# Sincroniza um lead da lista de espera como contato no Resend (segmento "Lista
# de espera" quando RESEND_SEGMENT_ID esta setado), pra Broadcasts/Automations.
# No-op se o Resend nao estiver configurado.
class WaitlistContactSyncJob < ApplicationJob
  queue_as :low

  retry_on ResendContactsClient::Error, wait: 30.seconds, attempts: 5

  def perform(entry_id)
    return unless ResendContactsClient.configured?

    entry = WaitlistEntry.find_by(id: entry_id)
    return if entry.nil?

    ResendContactsClient.new.add_contact(email: entry.email)
  end
end
