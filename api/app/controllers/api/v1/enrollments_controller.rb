# frozen_string_literal: true

module Api
  module V1
    class EnrollmentsController < BaseController
      def index
        enrollments = current_user.enrollments.includes(:learning_path)
        render json: EnrollmentBlueprint.render(enrollments)
      end
    end
  end
end
