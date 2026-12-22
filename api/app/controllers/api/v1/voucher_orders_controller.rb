# frozen_string_literal: true

module Api
  module V1
    class VoucherOrdersController < BaseController
      before_action :authenticate_user!

      def create
        cert = Certification.find_by!(slug: order_params[:certification_slug])

        base_cents = (cert.voucher_price * 100).to_i
        discount_cents = 0

        promo = order_params[:promo_code]
        if promo.present? && promo.strip.upcase == "MAX" && current_user.tier == "complete"
          discount_cents = (base_cents * 0.25).to_i
        end

        total_cents = base_cents - discount_cents
        reference_id = "#{current_user.id}_#{cert.slug}_#{Time.current.to_i}"

        client = Propay::Client.new
        charge = client.create_charge(
          user: current_user,
          amount_cents: total_cents,
          description: "EWPT Exam Voucher - #{cert.title}",
          reference_type: "exam_voucher",
          reference_id: reference_id
        )

        render json: {
          txid: charge["txid"],
          status: charge["status"],
          amount_cents: total_cents,
          qr_code: charge["qr_code"],
          qr_code_url: charge["qr_code_url"],
          expires_at: charge["expires_at"]
        }, status: :created
      rescue Propay::Client::Error => e
        render json: { error: { code: "PAYMENT_ERROR", message: e.message } }, status: :unprocessable_entity
      end

      def status
        client = Propay::Client.new
        charge = client.charge_status(user: current_user, txid: params[:id])

        render json: {
          txid: charge["txid"],
          status: charge["status"],
          paid_at: charge["paid_at"]
        }
      rescue Propay::Client::Error => e
        render json: { error: { code: "PAYMENT_ERROR", message: e.message } }, status: :unprocessable_entity
      end

      private

      def order_params
        params.expect(voucher_order: %i[certification_slug promo_code])
      end
    end
  end
end
