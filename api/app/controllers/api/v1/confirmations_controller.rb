# frozen_string_literal: true

module Api
  module V1
    class ConfirmationsController < Devise::ConfirmationsController
      include ForceJson

      respond_to :json

      def show
        self.resource = resource_class.confirm_by_token(params[:confirmation_token])

        if resource.errors.empty?
          render json: { message: "Email confirmed" }, status: :ok
        else
          render json: {
            error: {
              code: "CONFIRMATION_ERROR",
              message: "Confirmation failed",
              details: resource.errors.full_messages
            }
          }, status: :unprocessable_content
        end
      end

      # POST /api/v1/users/confirmation - resend confirmation instructions
      # Always returns a generic message to prevent user enumeration (F-06).
      def create
        self.resource = resource_class.send_confirmation_instructions(resource_params)
        render json: {
          message: "Se o email existir no sistema, enviaremos instrucoes de confirmacao"
        }, status: :ok
      end
    end
  end
end
