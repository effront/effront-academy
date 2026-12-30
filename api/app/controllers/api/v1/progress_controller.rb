# frozen_string_literal: true

module Api
  module V1
    class ProgressController < BaseController
      def summary
        authorize current_user, :progress_summary?
        return feature_disabled unless progress_summary_enabled?

        render json: Learning::ProgressSummary.call(current_user, period: summary_period)
      end

      def show
        progresses = current_user.lesson_progress.includes(:lesson)
        render json: {
          lessons: JSON.parse(LessonProgressBlueprint.render(progresses)),
          total_xp: current_user.total_xp
        }
      end

      def update
        lesson = Lesson.find_by_hashid!(params.expect(:lesson_hashid))
        progress = current_user.lesson_progress.find_or_initialize_by(lesson: lesson)

        if params[:status] == "completed"
          complete_lesson(lesson, progress)
        else
          progress.status = params[:status] if params[:status].present?
          progress.save!
          render json: LessonProgressBlueprint.render(progress)
        end
      end

      private

      def progress_summary_enabled?
        ActiveModel::Type::Boolean.new.cast(ENV.fetch("PROGRESS_SUMMARY_ENABLED", "true"))
      end

      def summary_period
        raw = params[:period].to_s.to_sym
        %i[week month total].include?(raw) ? raw : :week
      end

      def feature_disabled
        render json: { error: { code: "FEATURE_DISABLED", message: "Recurso indisponível" } }, status: :not_found
      end

      def complete_lesson(lesson, progress)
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

        lesson.learning_paths.each do |path|
          current_user.enrollments.find_or_create_by!(learning_path: path)
          CertificateIssueJob.perform_later(current_user.id, path.id)
        end

        current_user.bump_streak!

        render json: { status: "completed", xp_earned: xp_earned }
      end
    end
  end
end
