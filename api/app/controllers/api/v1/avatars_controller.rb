# frozen_string_literal: true

module Api
  module V1
    class AvatarsController < BaseController
      def create
        unless params[:file]
          return render json: {
            error: { code: "VALIDATION_ERROR", message: "Nenhum arquivo enviado" }
          }, status: :unprocessable_content
        end

        result = S3UploadService.new.upload(params[:file], prefix: "avatars/#{current_user.id}")
        current_user.update!(avatar_url: result[:url])

        render json: { user: user_json }, status: :ok
      rescue ArgumentError => e
        render json: { error: { code: "VALIDATION_ERROR", message: e.message } }, status: :unprocessable_content
      rescue Aws::S3::Errors::ServiceError => e
        Rails.logger.error("[AvatarsController] S3 error: #{e.class} - #{e.message}")
        render json: { error: { code: "UPLOAD_ERROR", message: "Erro no upload. Tente novamente." } },
               status: :bad_gateway
      end

      def destroy
        current_user.update!(avatar_url: nil)
        render json: { user: user_json }, status: :ok
      end

      private

      def user_json
        {
          id: current_user.hashid,
          email: current_user.email,
          name: current_user.name,
          username: current_user.username,
          role: current_user.role,
          confirmed: current_user.confirmed?,
          created_at: current_user.created_at,
          avatar_url: current_user.avatar_url,
          theme: current_user.theme,
          locale: current_user.locale,
          notify_progress: current_user.notify_progress,
          notify_new_content: current_user.notify_new_content,
          vm_region: current_user.vm_region,
          vm_persistence: current_user.vm_persistence
        }
      end
    end
  end
end
