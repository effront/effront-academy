# frozen_string_literal: true

module Api
  module V1
    class LearningPathsController < BaseController
      skip_before_action :authenticate_user!, only: %i[index show]

      def index
        paths = LearningPath.published.includes(path_items: :lesson).order(:title)
        render json: LearningPathListBlueprint.render(paths)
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

        return issue_certificate(path) if request.post?

        cert = Certificate.find_by(user: current_user, learning_path: path)
        if cert
          render json: CertificateBlueprint.render(cert, view: :detail)
        else
          render json: { certificate: nil }
        end
      end

      private

      def issue_certificate(path)
        enrollment = current_user.enrollments.find_by(learning_path: path)
        unless enrollment
          return render json: {
            error: { code: "NOT_ENROLLED", message: "Voce precisa estar matriculado nesta trilha" }
          }, status: :unprocessable_entity
        end

        progress = Learning::ProgressCalculator.call(current_user, path)
        unless progress[:completed_path]
          return render json: {
            error: { code: "INCOMPLETE", message: "Complete todas as aulas para receber o certificado" }
          }, status: :unprocessable_entity
        end

        existing = Certificate.find_by(user: current_user, learning_path: path)
        return render json: CertificateBlueprint.render(existing, view: :detail) if existing

        CertificateIssueJob.perform_later(current_user.id, path.id)
        render json: { message: "Certificado sendo emitido, aguarde alguns segundos" }, status: :accepted
      end
    end
  end
end
