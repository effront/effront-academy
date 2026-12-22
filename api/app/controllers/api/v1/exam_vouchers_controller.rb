# frozen_string_literal: true

module Api
  module V1
    class ExamVouchersController < BaseController
      def index
        authorize ExamVoucher
        vouchers = current_user.exam_vouchers.includes(:certification).order(created_at: :desc)
        render json: ExamVoucherBlueprint.render(vouchers)
      end

      def show
        voucher = current_user.exam_vouchers.includes(:certification).find_by!(code: params.expect(:code))
        authorize voucher
        render json: ExamVoucherBlueprint.render(voucher)
      end
    end
  end
end
