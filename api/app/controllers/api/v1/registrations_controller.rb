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

        invite.mark_used!(resource) if resource.persisted?

        respond_with(resource)
      end

      # PATCH /api/v1/users - atualiza a conta (perfil/email/senha). Exige
      # current_password para trocar senha ou email (Devise update_with_password).
      def update
        self.resource = current_user
        update_params = account_update_params
        password_changed = update_params[:password].present?

        unless update_resource(resource, update_params)
          render json: {
            error: {
              code: "VALIDATION_ERROR",
              message: "Update failed",
              details: resource.errors.full_messages
            }
          }, status: :unprocessable_content
          return
        end

        # N1b: a troca de senha gira o session_token (after_update), invalidando
        # TODAS as sessoes. Mantem valida APENAS a sessao atual (quem trocou a
        # senha) re-sincronizando o token; as outras, com o token antigo, seguem
        # mortas. reset_session = protecao contra session fixation.
        if password_changed
          reset_session
          bypass_sign_in(resource)
          session[:session_token] = resource.reload.session_token
        end

        render json: {
          user: {
            id: resource.hashid,
            email: resource.email,
            name: resource.name,
            role: resource.role
          }
        }, status: :ok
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
