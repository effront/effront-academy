# frozen_string_literal: true

module Api
  module V1
    class HealthController < ActionController::API
      APP_BOOT_TIME = Time.current.freeze

      before_action :authenticate_admin!, only: :detailed

      # GET /api/v1/health
      # Public lightweight liveness check - no auth required
      def show
        render json: { status: "ok", timestamp: Time.current.iso8601 }, status: :ok
      end

      # GET /api/v1/health/detailed
      # Admin-only deep health check with subsystem status
      def detailed
        checks = {
          database: database_check,
          redis: redis_check,
          sidekiq: sidekiq_check
        }

        all_ok = checks.values.all? { |c| c[:status] == "ok" }

        render json: {
          status: all_ok ? "ok" : "degraded",
          timestamp: Time.current.iso8601,
          version: ENV.fetch("APP_VERSION", "dev"),
          uptime_seconds: (Time.current - APP_BOOT_TIME).to_i,
          checks: checks
        }, status: all_ok ? :ok : :service_unavailable
      end

      private

      def authenticate_admin!
        # Reuse Devise/Warden authentication from the request
        user = request.env["warden"]&.user
        return if user&.admin?

        render json: { error: { code: "FORBIDDEN", message: "Admin access required" } }, status: :forbidden
      end

      def database_check
        ActiveRecord::Base.connection.execute("SELECT 1")
        { status: "ok" }
      rescue StandardError => e
        { status: "error", message: e.message }
      end

      def redis_check
        Sidekiq.redis { |conn| conn.call("PING") }
        { status: "ok" }
      rescue StandardError => e
        { status: "error", message: e.message }
      end

      def sidekiq_check
        require "sidekiq/api"
        stats = Sidekiq::Stats.new
        queues = Sidekiq::Queue.all.map { |q| { name: q.name, size: q.size, latency: q.latency.round(2) } }

        {
          status: "ok",
          processed: stats.processed,
          failed: stats.failed,
          enqueued: stats.enqueued,
          scheduled: stats.scheduled_size,
          retry_size: stats.retry_size,
          dead_size: stats.dead_size,
          queues: queues
        }
      rescue StandardError => e
        { status: "error", message: e.message }
      end
    end
  end
end
