# frozen_string_literal: true

require "net/http"

# Cliente minimo da API de Contatos do Resend. Adiciona o lead ao contact book
# global e, quando RESEND_SEGMENT_ID esta setado, atribui ao segmento pra o
# waitlist poder ser alvo de Broadcasts/Automations.
#
# Inerte (no-op) sem RESEND_API_KEY, pra nao fazer chamada externa em dev/test
# nem antes da configuracao. O segmento e opcional.
#
# A antiga Audiences API (/audiences/{id}/contacts) foi deprecada pelo Resend;
# o modelo atual e Contatos + Segmentos.
class ResendContactsClient
  class Error < StandardError; end

  API_BASE = "https://api.resend.com"

  def self.configured?
    ENV["RESEND_API_KEY"].present?
  end

  # Adiciona (ou reativa) um contato. Idempotente: contato ja existente nao e
  # tratado como erro. Levanta Error em falha transiente, pra o job repetir.
  def add_contact(email:, unsubscribed: false)
    return false unless self.class.configured?

    response = post_contact(email: email, unsubscribed: unsubscribed)
    code = response.code.to_i
    return true if response.is_a?(Net::HTTPSuccess)
    # Contato ja existe: idempotente, nao repete.
    return true if [409, 422].include?(code)

    raise Error, "Resend contacts error (#{code})"
  end

  private

  def post_contact(email:, unsubscribed:)
    uri = URI("#{API_BASE}/contacts")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.open_timeout = 5
    http.read_timeout = 15

    request = Net::HTTP::Post.new(uri.path, headers)
    request.body = contact_payload(email, unsubscribed).to_json
    http.request(request)
  end

  def contact_payload(email, unsubscribed)
    payload = { email: email, unsubscribed: unsubscribed }
    segment_id = ENV["RESEND_SEGMENT_ID"]
    payload[:segments] = [{ id: segment_id }] if segment_id.present?
    payload
  end

  def headers
    {
      "Authorization" => "Bearer #{ENV.fetch('RESEND_API_KEY')}",
      "Content-Type" => "application/json"
    }
  end
end
