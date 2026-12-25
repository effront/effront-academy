# frozen_string_literal: true

module Api
  module V1
    class BaseController < ActionController::API
      include Pundit::Authorization
      include ForceJson

      before_action :authenticate_user!
      before_action :validate_session_token!

      rescue_from Pundit::NotAuthorizedError, with: :forbidden
      rescue_from ActiveRecord::RecordNotFound, with: :not_found
      rescue_from ActiveRecord::RecordInvalid, with: :unprocessable

      private

      def forbidden
        render json: { error: { code: "FORBIDDEN", message: "Not authorized" } }, status: :forbidden
      end

      def unprocessable(exception)
        render json: {
          error: {
            code: "VALIDATION_ERROR",
            message: exception.record.errors.full_messages.to_sentence,
            details: exception.record.errors.full_messages
          }
        }, status: :unprocessable_content
      end

      def not_found
        render json: { error: { code: "NOT_FOUND", message: "Resource not found" } }, status: :not_found
      end

      def validate_session_token!
        return unless current_user
        return if session[:session_token].blank?

        return if session[:session_token] == current_user.session_token

        sign_out(current_user)
        reset_session
        render json: { error: { code: "SESSION_EXPIRED", message: "Sessao expirada, faca login novamente" } },
               status: :unauthorized
      end
    end
  end
end
