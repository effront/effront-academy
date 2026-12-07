# frozen_string_literal: true

module Api
  module V1
    class SessionsController < Devise::SessionsController
      include ForceJson

      respond_to :json

      def create
        user = User.find_by(email: sign_in_params[:email]&.downcase&.strip)

        authenticated = user&.valid_for_authentication? { user.valid_password?(sign_in_params[:password]) }

        if authenticated
          if user.confirmed_at.blank?
            return render json: {
              error: { code: "UNCONFIRMED", message: "Confirme seu email antes de acessar" }
            }, status: :unauthorized
          end

          user.generate_session_token if user.session_token.blank?
          user.save! if user.changed?
          sign_in(:user, user)
          session[:session_token] = user.session_token
          respond_with(user)
        elsif user&.access_locked?
          render json: {
            error: { code: "LOCKED",
                     message: "Conta bloqueada por excesso de tentativas, tente novamente em 30 minutos" }
          }, status: :forbidden
        else
          render json: {
            error: { code: "UNAUTHORIZED", message: "Email ou senha incorretos" }
          }, status: :unauthorized
        end
      end

      def destroy
        current_user&.rotate_session_token!
        signed_out = (Devise.sign_out_all_scopes ? sign_out : sign_out(resource_name))
        reset_session
        Rails.logger.info("[AUTH] Session destroyed, sign_out=#{signed_out}")
        render json: { message: "Signed out" }, status: :ok
      end

      private

      def respond_with(resource, _opts = {})
        render json: {
          user: JSON.parse(UserBlueprint.render(resource, view: :full))
        }, status: :ok
      end
    end
  end
end
