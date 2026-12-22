# frozen_string_literal: true

module Api
  module V1
    class WebhooksController < ActionController::API
      before_action :verify_github_signature, only: [:github]
      skip_before_action :verify_authenticity_token, raise: false

      def github
        payload = JSON.parse(request.body.read)
        git_sha = payload.dig("head_commit", "id")
        branch = payload["ref"]&.sub("refs/heads/", "")

        allowed_branches = ENV.fetch("GITHUB_ALLOWED_BRANCHES", "main").split(",")

        unless allowed_branches.include?(branch)
          render json: { status: "ignored", reason: "branch not allowed" }, status: :ok
          return
        end

        ContentImportJob.perform_later(git_sha: git_sha)
        render json: { status: "queued", git_sha: git_sha }, status: :accepted
      end

      def propay
        payload = JSON.parse(request.body.read)
        verify_propay_signature!(payload)

        txid = payload["txid"]
        status = payload["status"]
        reference_type = payload["reference_type"]
        reference_id = payload["reference_id"]

        if status == "paid" && reference_type == "exam_voucher"
          VoucherGrantJob.perform_later(
            txid: txid,
            reference_id: reference_id
          )
        end

        render json: { status: "received" }, status: :ok
      rescue JSON::ParserError
        render json: { error: "Invalid JSON" }, status: :bad_request
      end

      def hotmart
        process_entitlement_webhook("hotmart")
      end

      def kiwify
        process_entitlement_webhook("kiwify")
      end

      private

      def process_entitlement_webhook(provider)
        payload = JSON.parse(request.body.read)
        signature = request.headers["X-Hotmart-Hottok"] || request.headers["X-Webhook-Signature"] || ""

        entitlement = Entitlements::WebhookHandler.process(
          payload: payload,
          provider: provider,
          signature: signature
        )

        render json: { status: "processed", tier: entitlement.tier }, status: :ok
      rescue ArgumentError => e
        render json: { error: e.message }, status: :unprocessable_content
      rescue ActiveRecord::RecordNotFound
        render json: { error: "User not found" }, status: :not_found
      rescue JSON::ParserError
        render json: { error: "Invalid JSON" }, status: :bad_request
      end

      def verify_propay_signature!(_payload)
        secret = ENV["PROPAY_JWT_SECRET"]
        return head(:unauthorized) if secret.blank?

        header = request.headers["Authorization"]
        return head(:unauthorized) unless header&.start_with?("Bearer ")

        token = header.split(" ", 2).last
        JWT.decode(token, secret, true, algorithm: "HS256")
      rescue JWT::DecodeError
        head :unauthorized
      end

      def verify_github_signature
        secret = ENV["GITHUB_WEBHOOK_SECRET"]
        return head :unauthorized if secret.blank?

        signature = request.headers["X-Hub-Signature-256"]
        return head :unauthorized if signature.blank?

        body = request.body.read
        request.body.rewind

        expected = "sha256=#{OpenSSL::HMAC.hexdigest('SHA256', secret, body)}"
        return if ActiveSupport::SecurityUtils.secure_compare(expected, signature)

        head :unauthorized
      end
    end
  end
end
