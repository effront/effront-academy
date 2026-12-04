# frozen_string_literal: true

module Api
  module V1
    class SessionsController < Devise::SessionsController
      include ForceJson

      respond_to :json

      def create
        user = User.find_by(email: sign_in_params[:email]&.downcase&.strip)

        if user&.valid_password?(sign_in_params[:password])
          sign_in(:user, user)
          respond_with(user)
        else
          render json: {
            error: { code: "UNAUTHORIZED", message: "Email ou senha incorretos" }
          }, status: :unauthorized
        end
      end

      private

      def respond_with(resource, _opts = {})
        render json: {
          user: {
            id: resource.hashid,
            email: resource.email,
            name: resource.name,
            username: resource.username,
            role: resource.role,
            confirmed: resource.confirmed?,
            created_at: resource.created_at,
            avatar_url: resource.avatar_url,
            theme: resource.theme,
            locale: resource.locale,
            notify_progress: resource.notify_progress,
            notify_new_content: resource.notify_new_content,
            vm_region: resource.vm_region,
            vm_persistence: resource.vm_persistence,
            current_streak: resource.current_streak,
            longest_streak: resource.longest_streak,
            last_activity_date: resource.last_activity_date,
            streak_status: resource.streak_status,
            streak_freezes_available: resource.streak_freezes_available
          }
        }, status: :ok
      end

      def respond_to_on_destroy(_opts = {})
        render json: { message: "Signed out" }, status: :ok
      end
    end
  end
end
