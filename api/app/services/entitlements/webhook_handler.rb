# frozen_string_literal: true

module Entitlements
  class WebhookHandler
    PROVIDERS = %w[hotmart kiwify].freeze

    attr_reader :payload, :provider, :signature

    def initialize(payload:, provider:, signature:)
      @payload = payload
      @provider = provider
      @signature = signature
    end

    def process
      validate_provider!
      validate_signature!

      user = find_user
      entitlement = create_or_extend_entitlement(user)
      create_audit_event(user, entitlement)

      entitlement
    end

    def self.process(payload:, provider:, signature:)
      new(payload: payload, provider: provider, signature: signature).process
    end

    private

    def validate_provider!
      return if provider.in?(PROVIDERS)

      Rails.logger.warn("[WEBHOOK] Unsupported provider attempted: #{provider}")
      raise ArgumentError, "Webhook configuration error"
    end

    def validate_signature!
      secret = webhook_secret
      if secret.blank?
        Rails.logger.warn("[WEBHOOK] Secret not configured for provider: #{provider}")
        raise ArgumentError, "Webhook configuration error"
      end

      expected = OpenSSL::HMAC.hexdigest("SHA256", secret, payload.to_json)

      unless ActiveSupport::SecurityUtils.secure_compare(expected.to_s, signature.to_s)
        Rails.logger.warn("[WEBHOOK] Invalid signature for provider: #{provider}")
        raise ArgumentError, "Webhook configuration error"
      end

      true
    end

    def webhook_secret
      Rails.application.credentials.dig(provider.to_sym, :webhook_secret)
    end

    def find_user
      email = buyer_email
      raise ArgumentError, "Missing buyer email in payload" if email.blank?

      User.find_by!(email: email)
    end

    def buyer_email
      case provider
      when "hotmart" then payload.dig("data", "buyer", "email") || payload.dig("buyer", "email")
      when "kiwify" then payload.dig("Customer", "email")
      end
    end

    def create_or_extend_entitlement(user)
      tier = resolve_tier
      entitlement = Entitlement.find_or_initialize_by(user: user, tier: tier)

      entitlement.assign_attributes(
        active: true,
        starts_at: Time.current,
        expires_at: 1.year.from_now
      )
      entitlement.save!
      entitlement
    end

    def resolve_tier
      product_id = case provider
                   when "hotmart" then payload.dig("data", "product", "id")&.to_s
                   when "kiwify" then payload.dig("Product", "product_id")&.to_s
                   end

      tier_map = Rails.application.config.x.product_tiers || {}
      tier_map[product_id] || "essential"
    end

    def create_audit_event(user, entitlement)
      AuditEvent.create!(
        user: user,
        action: "entitlement_granted",
        resource_type: "Entitlement",
        resource_id: entitlement.id,
        metadata: {
          provider: provider,
          tier: entitlement.tier,
          payload_summary: payload.except("signature", "token", "hottok")
        }
      )
    end
  end
end
