# frozen_string_literal: true

module Api
  module V1
    module Admin
      class ExamAttemptsController < BaseController
        rescue_from ServiceError, with: :render_service_error

        def index
          authorize ExamAttempt
          attempts = ExamAttempt.includes(:user, :certification).order(created_at: :desc)
          attempts = attempts.where(status: params[:status]) if params[:status].present?
          render json: admin_render(attempts)
        end

        def show
          attempt = ExamAttempt.includes(:user, :certification, :exam_flags).find_by_hashid!(params.expect(:id))
          authorize attempt
          render json: admin_render_detail(attempt)
        end

        def grade
          attempt = ExamAttempt.find_by_hashid!(params.expect(:id))
          authorize attempt
          result = Exam::GradingService.new(
            attempt,
            grader: current_user,
            score: grade_params[:score].to_i,
            feedback: grade_params[:feedback]
          ).call

          Rails.logger.info("[EXAM] Admin #{current_user.email} graded attempt #{attempt.id}: " \
                            "score=#{result[:score]} passed=#{result[:passed]}")
          render json: result
        end

        def report
          attempt = ExamAttempt.find_by_hashid!(params.expect(:id))
          authorize attempt
          raise ServiceError, "Nenhum relatório enviado" if attempt.report_url.blank?

          render json: { report_url: attempt.report_url, submitted_at: attempt.report_submitted_at }
        end

        private

        def grade_params
          params.expect(exam_attempt: %i[score feedback])
        end

        def admin_render(attempts)
          attempts.map { |a| attempt_summary(a) }
        end

        def admin_render_detail(attempt)
          attempt_summary(attempt).merge(
            engagement_letter: attempt.engagement_letter,
            instructor_feedback: attempt.instructor_feedback,
            report_url: attempt.report_url,
            report_submitted_at: attempt.report_submitted_at,
            flags: attempt.exam_flags.order(:order_position).map { |f| flag_data(f) }
          )
        end

        def attempt_summary(attempt)
          {
            hashid: attempt.hashid,
            attempt_number: attempt.attempt_number,
            status: attempt.status,
            score: attempt.score,
            current_score: attempt.current_score,
            max_score: attempt.max_score,
            started_at: attempt.started_at,
            created_at: attempt.created_at,
            user: { hashid: attempt.user.hashid, email: attempt.user.email, name: attempt.user.name },
            certification: {
              hashid: attempt.certification.hashid,
              title: attempt.certification.title,
              abbreviation: attempt.certification.abbreviation
            }
          }
        end

        def flag_data(flag)
          {
            hashid: flag.hashid,
            label: flag.label,
            points: flag.points,
            submitted: flag.submitted,
            submitted_at: flag.submitted_at
          }
        end

        def render_service_error(exception)
          render json: { error: { code: "SERVICE_ERROR", message: exception.message } },
                 status: :unprocessable_entity
        end
      end
    end
  end
end
