# frozen_string_literal: true

module Api
  module V1
    class PasswordsController < Devise::PasswordsController
      include ForceJson

      respond_to :json

      def create
        self.resource = resource_class.send_reset_password_instructions(resource_params)

        successfully_sent?(resource)
        render json: { message: "Reset instructions sent if the email exists" }, status: :ok
      end

      def update
        self.resource = resource_class.reset_password_by_token(resource_params)

        if resource.errors.empty?
          render json: { message: "Password updated" }, status: :ok
        else
          render json: {
            error: {
              code: "VALIDATION_ERROR",
              message: "Password reset failed",
              details: resource.errors.full_messages
            }
          }, status: :unprocessable_content
        end
      end

      private

      def resource_params
        params.expect(user: %i[email password password_confirmation reset_password_token])
      end
    end
  end
end
