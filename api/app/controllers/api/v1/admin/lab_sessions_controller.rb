# frozen_string_literal: true

module Api
  module V1
    module Admin
      class LabSessionsController < BaseController
        def index
          scope = LabSession.includes(:user, :lab_template).order(created_at: :desc)
          scope = scope.where(status: params[:status]) if params[:status].present?
          scope = scope.limit(100)

          render json: scope.map { |s| session_json(s) }
        end

        def destroy
          session = LabSession.find_by!(hashid: params.expect(:id))
          session.terminate!
          render json: { status: "terminated" }
        end

        private

        def session_json(s)
          {
            id: s.hashid,
            user: { name: s.user&.name, email: s.user&.email, username: s.user&.username },
            template: { name: s.lab_template&.name, docker_image: s.lab_template&.docker_image },
            target_ip: s.target_ip,
            status: s.status,
            started_at: s.started_at,
            expires_at: s.expires_at,
            server_region: s.server_region
          }
        end
      end
    end
  end
end
