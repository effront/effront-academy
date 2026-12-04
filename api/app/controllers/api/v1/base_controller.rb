# frozen_string_literal: true

module Api
  module V1
    class BaseController < ActionController::API
      include Pundit::Authorization
      include ForceJson

      before_action :authenticate_user!

      rescue_from Pundit::NotAuthorizedError, with: :forbidden
      rescue_from ActiveRecord::RecordNotFound, with: :not_found

      private

      def forbidden
        render json: { error: { code: "FORBIDDEN", message: "Not authorized" } }, status: :forbidden
      end

      def not_found
        render json: { error: { code: "NOT_FOUND", message: "Resource not found" } }, status: :not_found
      end
    end
  end
end
