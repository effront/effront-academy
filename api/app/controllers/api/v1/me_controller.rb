# frozen_string_literal: true

module Api
  module V1
    class MeController < BaseController
      def show
        render json: { user: user_blueprint }
      end

      def update
        if current_user.update(preferences_params)
          render json: { user: user_blueprint }
        else
          render json: {
            error: {
              code: "VALIDATION_ERROR",
              message: "Update failed",
              details: current_user.errors.full_messages
            }
          }, status: :unprocessable_content
        end
      end

      def send_password_reset
        current_user.send_reset_password_instructions
        render json: { message: "Link de redefinição enviado para #{current_user.email}" }
      end

      def update_email
        new_email = params[:email]&.strip&.downcase

        if new_email.blank?
          return render json: {
            error: { code: "VALIDATION_ERROR", message: "Email não pode ser vazio" }
          }, status: :unprocessable_content
        end

        if new_email == current_user.email
          return render json: {
            error: { code: "VALIDATION_ERROR", message: "Este já é seu email atual" }
          }, status: :unprocessable_content
        end

        if User.exists?(email: new_email)
          return render json: {
            error: { code: "VALIDATION_ERROR", message: "Este email já está em uso" }
          }, status: :unprocessable_content
        end

        if current_user.update(email: new_email)
          render json: { user: user_blueprint, message: "Email de confirmação enviado para o novo endereço" }
        else
          render json: {
            error: {
              code: "VALIDATION_ERROR",
              message: "Falha ao alterar email",
              details: current_user.errors.full_messages
            }
          }, status: :unprocessable_content
        end
      end

      def activate_freeze
        if current_user.streak_freezes_available <= 0
          return render json: {
            error: { code: "NO_FREEZES", message: "Você não tem freezes disponíveis" }
          }, status: :unprocessable_content
        end

        if current_user.last_activity_date == Date.current
          return render json: {
            error: { code: "ALREADY_ACTIVE", message: "Você já tem atividade hoje, não precisa de freeze" }
          }, status: :unprocessable_content
        end

        if current_user.check_streak_freeze!
          render json: { user: user_blueprint, message: "Streak freeze ativado" }
        else
          render json: {
            error: { code: "STREAK_BROKEN", message: "Sua streak já foi perdida, freeze não se aplica" }
          }, status: :unprocessable_content
        end
      end

      private

      def preferences_params
        params.permit(
          :theme, :locale, :notify_progress, :notify_new_content,
          :vm_region, :vm_persistence, :name, :username, :bio, :avatar_url,
          :hat_color, :profile_banner, :show_cert_badges,
          :github_url, :linkedin_url, :twitter_url, :youtube_url, :reddit_url, :website_url
        )
      end

      def user_blueprint
        JSON.parse(UserBlueprint.render(current_user, view: :full))
      end
    end
  end
end
