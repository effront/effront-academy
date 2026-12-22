# frozen_string_literal: true

module Api
  module V1
    module Admin
      class ExamVouchersController < BaseController
        def index
          vouchers = ExamVoucher.includes(:user, :certification).order(created_at: :desc)
          render json: vouchers.map { |v| voucher_json(v) }
        end

        def grant
          user = User.find_by!(email: grant_params[:user_email])
          certification = Certification.find_by!(slug: grant_params[:certification_slug])
          source = grant_params[:source].presence || "admin"

          voucher = ExamVoucher.create!(
            user: user,
            certification: certification,
            source: source,
            max_attempts: certification.voucher_max_attempts,
            purchased_at: Time.current,
            expires_at: certification.voucher_validity_days.days.from_now
          )

          Rails.logger.info("[EXAM_VOUCHER] Admin #{current_user.email} granted voucher #{voucher.code} " \
                            "to #{user.email} for #{certification.abbreviation}")

          render json: ExamVoucherBlueprint.render(voucher), status: :created
        end

        private

        def voucher_json(voucher)
          json = JSON.parse(ExamVoucherBlueprint.render(voucher))
          json["user"] = { id: voucher.user.hashid, name: voucher.user.name, email: voucher.user.email }
          json
        end

        def grant_params
          params.expect(exam_voucher: %i[user_email certification_slug source])
        end
      end
    end
  end
end
