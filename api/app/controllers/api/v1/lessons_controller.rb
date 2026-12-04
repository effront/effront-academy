# frozen_string_literal: true

module Api
  module V1
    class LessonsController < BaseController
      skip_before_action :authenticate_user!, only: [:show]

      def show
        lesson = Lesson.find_by!(hashid: params.expect(:hashid))
        authorize lesson
        version = lesson.current_version
        render json: LessonBlueprint.render(lesson, view: :detail, lesson_version: version)
      end

      def complete
        lesson = Lesson.find_by!(hashid: params.expect(:hashid))
        authorize lesson

        progress = LessonProgress.find_or_initialize_by(user: current_user, lesson: lesson)
        progress.update!(
          status: :completed,
          completed_at: Time.current,
          lesson_version: lesson.current_version
        )

        XpGrantJob.perform_later(current_user.id, :lesson_complete, 25,
                                 source_type: "Lesson", source_id: lesson.id)

        lesson.learning_paths.each do |path|
          next unless current_user.enrollments.exists?(learning_path: path)

          CertificateIssueJob.perform_later(current_user.id, path.id)
        end

        render json: { status: "completed", xp_earned: 25 }
      end
    end
  end
end
