# frozen_string_literal: true

require "net/http"
require "uri"
require "json"
require "jwt"

module Propay
  class Client
    class Error < StandardError
      attr_reader :status, :body

      def initialize(msg, status: nil, body: nil)
        @status = status
        @body = body
        super(msg)
      end
    end

    # Erros de conexao com o ProPay (fora do ar / nao provisionado) mapeados para
    # indisponibilidade (503), em vez de estourar 500 no controller.
    CONNECTION_ERRORS = [
      SocketError, Errno::ECONNREFUSED, Errno::EHOSTUNREACH, Errno::ETIMEDOUT,
      Net::OpenTimeout, Net::ReadTimeout, Timeout::Error, IOError
    ].freeze

    def initialize
      @base_url = ENV.fetch("PROPAY_URL", "http://localhost:5555")
      # Sem fetch!: se o secret nao esta configurado, nao estouramos aqui; o
      # chamador checa configured? e degrada para 503.
      @jwt_secret = ENV["PROPAY_JWT_SECRET"]
    end

    # true quando o gateway esta minimamente configurado para ser chamado.
    def configured?
      @base_url.present? && @jwt_secret.present?
    end

    def ensure_customer(user)
      post("/v1/customers", {
             full_name: user.name,
             email: user.email
           }, user_id: user.id.to_s)
    end

    def create_charge(user:, amount_cents:, description:, reference_type:, reference_id:, expires_in_seconds: 3600)
      ensure_customer(user)

      post("/v1/charges", {
             amount_cents: amount_cents,
             description: description,
             reference_type: reference_type,
             reference_id: reference_id,
             expires_in_seconds: expires_in_seconds
           }, user_id: user.id.to_s, idempotency_key: "#{reference_type}_#{reference_id}")
    end

    def charge_status(user:, txid:)
      get("/v1/charges/#{txid}", user_id: user.id.to_s)
    end

    private

    def jwt_token(user_id:, role: "user")
      payload = {
        user_id: user_id,
        role: role,
        iat: Time.now.to_i,
        exp: Time.now.to_i + 300
      }
      JWT.encode(payload, @jwt_secret, "HS256")
    end

    def post(path, body, user_id:, idempotency_key: nil)
      uri = URI("#{@base_url}#{path}")
      req = Net::HTTP::Post.new(uri)
      req["Content-Type"] = "application/json"
      req["Authorization"] = "Bearer #{jwt_token(user_id: user_id)}"
      req["Idempotency-Key"] = idempotency_key || SecureRandom.uuid
      req.body = body.to_json

      parse_response(perform(uri, req))
    end

    def get(path, user_id:)
      uri = URI("#{@base_url}#{path}")
      req = Net::HTTP::Get.new(uri)
      req["Authorization"] = "Bearer #{jwt_token(user_id: user_id)}"

      parse_response(perform(uri, req))
    end

    def perform(uri, req)
      Net::HTTP.start(uri.hostname, uri.port, use_ssl: uri.scheme == "https") do |http|
        http.request(req)
      end
    rescue *CONNECTION_ERRORS => e
      raise Error.new("Serviço de pagamento indisponível", status: 503, body: { reason: e.class.name })
    end

    def parse_response(response)
      body = begin
        JSON.parse(response.body)
      rescue StandardError
        {}
      end

      unless response.is_a?(Net::HTTPSuccess)
        raise Error.new(
          body["error"] || "ProPay request failed (#{response.code})",
          status: response.code.to_i,
          body: body
        )
      end

      body["data"] || body
    end
  end
end
