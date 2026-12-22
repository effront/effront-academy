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

    def initialize
      @base_url = ENV.fetch("PROPAY_URL", "http://localhost:5555")
      @jwt_secret = ENV.fetch("PROPAY_JWT_SECRET")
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

      response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: uri.scheme == "https") do |http|
        http.request(req)
      end

      parse_response(response)
    end

    def get(path, user_id:)
      uri = URI("#{@base_url}#{path}")
      req = Net::HTTP::Get.new(uri)
      req["Authorization"] = "Bearer #{jwt_token(user_id: user_id)}"

      response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: uri.scheme == "https") do |http|
        http.request(req)
      end

      parse_response(response)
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
