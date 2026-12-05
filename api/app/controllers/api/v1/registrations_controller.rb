# frozen_string_literal: true

module Api
  module V1
    class RegistrationsController < Devise::RegistrationsController
      include ForceJson

      respond_to :json

      def create
        invite = InviteCode.claimable(sign_up_params[:invite_code])
        unless invite
          render json: {
            error: {
              code: "INVALID_INVITE",
              message: "Código de convite inválido ou esgotado"
            }
          }, status: :unprocessable_content
          return
        end

        build_resource(sign_up_params.except(:invite_code))
        resource.save

        if resource.persisted?
          invite.mark_used!(resource)
        end

        respond_with(resource)
      end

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
        params.expect(user: %i[email password password_confirmation name invite_code])
      end
    end
  end
end
