# frozen_string_literal: true

module Api
  module V1
    class LessonsController < BaseController
      skip_before_action :authenticate_user!, only: [:show]

      def show
        lesson = Lesson.find_by_hashid!(params.expect(:hashid))
        authorize lesson
        version = lesson.current_version
        render json: LessonBlueprint.render(lesson, view: :detail, lesson_version: version, path_slug: params[:path])
      end

      def complete
        lesson = Lesson.find_by_hashid!(params.expect(:hashid))
        authorize lesson

        progress = LessonProgress.find_or_initialize_by(user: current_user, lesson: lesson)
        already_completed = progress.persisted? && progress.completed?

        progress.update!(
          status: :completed,
          completed_at: progress.completed_at || Time.current,
          lesson_version: lesson.current_version
        )

        xp_earned = 0
        unless already_completed
          xp_earned = lesson.xp.positive? ? lesson.xp : 25
          XpGrantJob.perform_later(current_user.id, :lesson_complete, xp_earned,
                                   source_type: "Lesson", source_id: lesson.id)
        end

        completed_paths = []
        lesson.learning_paths.each do |path|
          enrollment = current_user.enrollments.find_or_create_by!(learning_path: path)
          progress = Learning::ProgressCalculator.call(current_user, path)
          if progress[:completed_path] && enrollment.status != "completed"
            enrollment.update!(status: :completed)
            completed_paths << { slug: path.slug, title: path.title }
          end
          CertificateIssueJob.perform_later(current_user.id, path.id)
        end

        current_user.bump_streak!

        response = { status: "completed", xp_earned: xp_earned }
        response[:path_completed] = completed_paths.first if completed_paths.any?
        render json: response
      end
    end
  end
end
