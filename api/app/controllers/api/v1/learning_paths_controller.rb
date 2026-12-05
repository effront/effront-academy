# frozen_string_literal: true

module Api
  module V1
    class LearningPathsController < BaseController
      skip_before_action :authenticate_user!, only: %i[index show]

      def index
        paths = LearningPath.published.includes(path_items: :lesson).order(:title)
        render json: LearningPathBlueprint.render(paths)
      end

      def show
        path = LearningPath.published.find_by!(slug: params.expect(:slug))
        render json: LearningPathBlueprint.render(path)
      end

      def enroll
        path = LearningPath.published.find_by!(slug: params.expect(:slug))
        enrollment = current_user.enrollments.find_or_create_by!(learning_path: path)
        render json: EnrollmentBlueprint.render(enrollment), status: :created
      end

      def progress
        path = LearningPath.published.find_by!(slug: params.expect(:slug))
        result = Learning::ProgressCalculator.call(current_user, path)
        render json: result
      end

      def certificate
        path = LearningPath.published.find_by!(slug: params.expect(:slug))
        cert = Certificate.find_by(user: current_user, learning_path: path)
        if cert
          render json: CertificateBlueprint.render(cert, view: :detail)
        else
          render json: { certificate: nil }
        end
      end
    end
  end
end
