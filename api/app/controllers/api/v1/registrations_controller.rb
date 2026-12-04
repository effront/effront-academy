# frozen_string_literal: true

module Api
  module V1
    class RegistrationsController < Devise::RegistrationsController
      include ForceJson

      respond_to :json

      private

      def respond_with(resource, _opts = {})
        if resource.persisted?
          render json: {
            user: {
              id: resource.hashid,
              email: resource.email,
              name: resource.name,
              role: resource.role
            },
            message: "Confirmation email sent to #{resource.email}"
          }, status: :created
        else
          render json: {
            error: {
              code: "VALIDATION_ERROR",
              message: "Registration failed",
              details: resource.errors.full_messages
            }
          }, status: :unprocessable_content
        end
      end

      def sign_up_params
        params.expect(user: %i[email password password_confirmation name])
      end
    end
  end
end
