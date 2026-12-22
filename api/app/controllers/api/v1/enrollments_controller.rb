# frozen_string_literal: true

module Api
  module V1
    class EnrollmentsController < BaseController
      def index
        enrollments = current_user.enrollments.includes(:learning_path)
        with_lessons = params[:include].to_s.include?("lessons")
        summary = Learning::EnrollmentProgressSummary.for(
          current_user, enrollments.map(&:learning_path), with_lessons: with_lessons
        )
        render json: EnrollmentBlueprint.render(enrollments, progress: summary)
      end
    end
  end
end
