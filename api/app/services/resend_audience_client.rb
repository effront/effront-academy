# frozen_string_literal: true

require "net/http"

# Cliente minimo da API de Audiences do Resend. Sincroniza o e-mail do lead numa
# audiencia pra habilitar Broadcasts/Automations no painel do Resend.
#
# Inerte (no-op) quando RESEND_API_KEY ou RESEND_AUDIENCE_ID nao estao setados, pra
# nao fazer chamada externa em dev/test nem antes da configuracao.
class ResendAudienceClient
  class Error < StandardError; end

  API_BASE = "https://api.resend.com"

  def self.configured?
    ENV["RESEND_API_KEY"].present? && ENV["RESEND_AUDIENCE_ID"].present?
  end

  # Adiciona (ou reativa) um contato na audiencia. Idempotente: contato ja existente
  # nao e tratado como erro. Levanta Error em falha transiente, pra o job repetir.
  def add_contact(email:, unsubscribed: false)
    return false unless self.class.configured?

    response = post_contact(email: email, unsubscribed: unsubscribed)
    return true if response.is_a?(Net::HTTPSuccess)
    # Contato ja na audiencia: idempotente, nao repete.
    return true if response.code.to_i == 422

    raise Error, "Resend audience error (#{response.code})"
  end

  private

  def post_contact(email:, unsubscribed:)
    uri = URI("#{API_BASE}/audiences/#{ENV.fetch('RESEND_AUDIENCE_ID')}/contacts")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.open_timeout = 5
    http.read_timeout = 15

    request = Net::HTTP::Post.new(uri.path, headers)
    request.body = { email: email, unsubscribed: unsubscribed }.to_json
    http.request(request)
  end

  def headers
    {
      "Authorization" => "Bearer #{ENV.fetch('RESEND_API_KEY')}",
      "Content-Type" => "application/json"
    }
  end
end
