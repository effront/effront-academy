# frozen_string_literal: true

module Rack
  class Attack
    class Request < ::Rack::Request
      def remote_ip
        @remote_ip ||= env["action_dispatch.remote_ip"]&.to_s || ip
      end
    end
  end
end

module Rack
  class Attack
    Rack::Attack.enabled = false if Rails.env.test?

    Rack::Attack.cache.store = begin
      if Rails.env.production? && ENV["REDIS_URL"].present?
        ActiveSupport::Cache::RedisCacheStore.new(
          url: ENV["REDIS_URL"],
          reconnect_attempts: 3,
          error_handler: lambda { |_method:, _returning:, exception:|
            Rails.logger.warn "Rack::Attack Redis error: #{exception.message}"
          },
          namespace: "rack_attack"
        )
      else
        ActiveSupport::Cache::MemoryStore.new
      end
    rescue StandardError => e
      Rails.logger.warn("Rack::Attack Redis fallback to MemoryStore: #{e.message}")
      ActiveSupport::Cache::MemoryStore.new
    end

    HEALTH_PATHS = %w[/up /health /api/v1/health /api/v1/health/detailed].freeze
    SEO_PATHS = %w[/robots.txt /sitemap.xml /favicon.ico].freeze
    SAFELIST_PATHS = (HEALTH_PATHS + SEO_PATHS).freeze

    safelist("allow health and seo endpoints") do |req|
      SAFELIST_PATHS.any? { |p| req.path == p }
    end

    safelist("allow from localhost") do |req|
      next false unless Rails.env.local?

      ip = req.ip.to_s
      ip == "127.0.0.1" || ip == "::1" ||
        (ip.start_with?("172.") && ip.split(".")[1].to_i.between?(16, 31))
    end

    throttle("req/ip", limit: ENV.fetch("RACK_ATTACK_LIMIT", 300).to_i,
                       period: ENV.fetch("RACK_ATTACK_PERIOD", 300).to_i) do |req|
      req.remote_ip
    end

    throttle("logins/ip", limit: 5, period: 20.seconds) do |req|
      req.remote_ip if req.path.match?(%r{\A/api/v1/users/sign_in(\.\w+)?\z}) && req.post?
    end

    throttle("register/ip", limit: 10, period: 1.hour) do |req|
      req.remote_ip if req.path.match?(%r{\A/api/v1/users(\.\w+)?\z}) && req.post?
    end

    throttle("password_reset/ip", limit: 5, period: 1.hour) do |req|
      req.remote_ip if req.path.match?(%r{\A/api/v1/users/password(\.\w+)?\z}) && (req.post? || req.put?)
    end

    # Lista de espera: endpoint publico que grava no banco, alvo facil de flood.
    throttle("waitlist/ip", limit: 5, period: 1.hour) do |req|
      req.remote_ip if req.path.match?(%r{\A/api/v1/waitlist(\.\w+)?\z}) && req.post?
    end

    throttle("quiz_submit/user", limit: 10, period: 1.minute) do |req|
      if req.path.match?(%r{/api/v1/quizzes/.+/attempts}) && req.post?
        req.env["warden"]&.user&.id&.to_s || req.remote_ip
      end
    end

    throttle("lesson_complete/user", limit: 30, period: 1.minute) do |req|
      if req.path.match?(%r{/api/v1/lessons/.+/complete}) && req.post?
        req.env["warden"]&.user&.id&.to_s || req.remote_ip
      end
    end

    throttle("certificate_lookup/ip", limit: 3, period: 1.minute) do |req|
      req.remote_ip if req.path.match?(%r{/api/v1/certificates/}) && req.get?
    end

    # Perfil publico (/api/v1/u/:username): existe por design, mas o 200/404
    # permite enumerar contas. Throttle reduz o ritmo de enumeracao.
    throttle("profile_lookup/ip", limit: 30, period: 1.minute) do |req|
      req.remote_ip if req.path.match?(%r{\A/api/v1/u/[^/]+(\.\w+)?\z}) && req.get?
    end

    # Coletor de violacoes de CSP: throttle leve para nao virar flood de log
    throttle("csp_reports/ip", limit: 30, period: 1.minute) do |req|
      req.remote_ip if req.path.match?(%r{\A/api/v1/csp_reports(\.\w+)?\z}) && req.post?
    end

    throttle("exam_flag_submit/user", limit: 10, period: 1.minute) do |req|
      req.env["warden"]&.user&.id&.to_s || req.remote_ip if req.path.match?(%r{/api/v1/exam/submit_flag}) && req.post?
    end

    blocklist("block no user-agent") do |req|
      req.user_agent.blank? && req.request_method != "OPTIONS" &&
        SAFELIST_PATHS.none? { |p| req.path == p }
    end

    # Known malicious bots and scanners
    MALICIOUS_BOT_PATTERNS = %r{\b(
      nikto|sqlmap|nmap|masscan|dirbuster|gobuster|wfuzz|ffuf|
      havij|acunetix|nessus|openvas|w3af|arachni|burpsuite|
      zmeu|morfeus|scanner|exploit|wget/\d|libwww-perl|
      python-requests/|go-http-client|zgrab
    )\b}ix

    blocklist("block malicious bots") do |req|
      req.user_agent.present? && req.user_agent.match?(MALICIOUS_BOT_PATTERNS)
    end

    Rack::Attack.throttled_responder = lambda do |req|
      match_data  = req.env["rack.attack.match_data"]
      period      = match_data[:period].to_i
      epoch_time  = match_data[:epoch_time].to_i
      retry_after = period - (epoch_time % period)

      headers = {
        "Content-Type" => "application/json",
        "Retry-After" => retry_after.to_s
      }
      body = { error: { code: "RATE_LIMITED", message: "Too many requests. Please retry later." } }.to_json
      [429, headers, [body]]
    end

    ActiveSupport::Notifications.subscribe("rack.attack") do |_name, _start, _finish, _request_id, payload|
      req = payload[:request]

      if %i[throttle blocklist].include?(req.env["rack.attack.match_type"])
        discriminator = req.env["rack.attack.matched"]
        match_type = req.env["rack.attack.match_type"].to_s.capitalize
        Rails.logger.warn(
          "[Rack::Attack] #{match_type} #{discriminator}: " \
          "#{req.env['REQUEST_METHOD']} #{req.url} from #{req.remote_ip}"
        )
      end
    end
  end
end
