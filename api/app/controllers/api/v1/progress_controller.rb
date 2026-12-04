# frozen_string_literal: true

module Api
  module V1
    class ProgressController < BaseController
      def show
        progresses = current_user.lesson_progress.includes(:lesson)
        render json: {
          lessons: JSON.parse(LessonProgressBlueprint.render(progresses)),
          total_xp: current_user.total_xp
        }
      end

      def update
        lesson = Lesson.find_by!(hashid: params.expect(:lesson_hashid))
        progress = current_user.lesson_progress.find_or_initialize_by(lesson: lesson)
        progress.status = params[:status] if params[:status].present?
        progress.save!
        current_user.bump_streak! if progress.status == "completed"
        render json: LessonProgressBlueprint.render(progress)
      end
    end
  end
end
