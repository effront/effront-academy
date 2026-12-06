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
        render json: { message: "Link de redefinicao enviado para #{current_user.email}" }
      end

      def update_email
        new_email = params[:email]&.strip&.downcase

        if new_email.blank?
          return render json: {
            error: { code: "VALIDATION_ERROR", message: "Email nao pode ser vazio" }
          }, status: :unprocessable_content
        end

        if new_email == current_user.email
          return render json: {
            error: { code: "VALIDATION_ERROR", message: "Este ja e seu email atual" }
          }, status: :unprocessable_content
        end

        if User.exists?(email: new_email)
          return render json: {
            error: { code: "VALIDATION_ERROR", message: "Este email ja esta em uso" }
          }, status: :unprocessable_content
        end

        if current_user.update(email: new_email)
          render json: { user: user_blueprint, message: "Email de confirmacao enviado para o novo endereco" }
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
            error: { code: "NO_FREEZES", message: "Voce nao tem freezes disponiveis" }
          }, status: :unprocessable_content
        end

        if current_user.last_activity_date == Date.current
          return render json: {
            error: { code: "ALREADY_ACTIVE", message: "Voce ja tem atividade hoje, nao precisa de freeze" }
          }, status: :unprocessable_content
        end

        if current_user.check_streak_freeze!
          render json: { user: user_blueprint, message: "Streak freeze ativado" }
        else
          render json: {
            error: { code: "STREAK_BROKEN", message: "Sua streak ja foi perdida, freeze nao se aplica" }
          }, status: :unprocessable_content
        end
      end

      private

      def preferences_params
        params.permit(
          :theme, :locale, :notify_progress, :notify_new_content,
          :vm_region, :vm_persistence, :name, :username, :bio, :avatar_url
        )
      end

      def user_blueprint
        JSON.parse(UserBlueprint.render(current_user, view: :full))
      end
    end
  end
end
