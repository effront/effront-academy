# frozen_string_literal: true

module Api
  module V1
    class ExamsController < BaseController
      rescue_from ServiceError, with: :render_service_error

      def current
        attempt = find_active_attempt
        return render_no_active_attempt unless attempt

        render json: ExamAttemptBlueprint.render(attempt, view: :detail)
      end

      def history
        attempts = current_user.exam_attempts
                               .includes(:certification, :exam_flags)
                               .order(created_at: :desc)
        render json: ExamAttemptBlueprint.render(attempts)
      end

      def start
        voucher = current_user.exam_vouchers.find_by!(code: params.expect(:voucher_code))
        attempt = Exam::StartService.new(current_user, voucher).call

        Rails.logger.info("[EXAM] User #{current_user.id} started exam attempt #{attempt.id}")
        render json: ExamAttemptBlueprint.render(attempt, view: :detail), status: :created
      end

      def submit_flag
        attempt = find_active_attempt!
        authorize attempt, policy_class: ExamPolicy
        flag = attempt.exam_flags.find_by_hashid!(params.expect(:flag_id))
        result = Exam::FlagSubmissionService.new(attempt, flag, params.expect(:value)).call

        outcome = result[:correct] ? "correct" : "incorrect"
        Rails.logger.info("[EXAM] Flag submission for attempt #{attempt.id}: #{outcome}")
        render json: result
      end

      def upload_report
        attempt = find_reportable_attempt!
        authorize attempt, policy_class: ExamPolicy
        result = Exam::ReportUploadService.new(attempt, params.expect(:report)).call

        Rails.logger.info("[EXAM] Report uploaded for attempt #{attempt.id}")
        render json: result
      end

      def flags
        attempt = find_active_attempt!
        authorize attempt, policy_class: ExamPolicy
        flags = attempt.exam_flags.order(:order_position)

        render json: flags.map { |f| flag_json(f) }
      end

      def lab_status
        attempt = find_active_attempt!
        authorize attempt, policy_class: ExamPolicy
        lab_session = attempt.exam_lab_session

        return render json: { status: "no_session" } unless lab_session

        render json: {
          status: lab_session.status,
          target_subnet: lab_session.target_subnet,
          target_ips: lab_session.target_ips,
          started_at: lab_session.started_at,
          expires_at: lab_session.expires_at,
          resets_count: lab_session.resets_count,
          max_resets: lab_session.max_resets
        }
      end

      def lab_reset
        attempt = find_active_attempt!
        authorize attempt, policy_class: ExamPolicy
        lab_session = attempt.exam_lab_session
        raise ServiceError, "Nenhuma sessão de lab ativa" unless lab_session
        raise ServiceError, "Limite de resets atingido" if lab_session.resets_count >= lab_session.max_resets
        raise ServiceError, "Lab não está em execução" unless lab_session.running?

        lab_session.update!(resets_count: lab_session.resets_count + 1)
        ExamLabResetJob.perform_later(lab_session.id)

        AuditEvent.record(
          action: "exam.lab_reset",
          user: current_user,
          auditable: attempt,
          metadata: { resets_count: lab_session.resets_count, lab_session_id: lab_session.id }
        )

        Rails.logger.info("[EXAM] Lab reset for attempt #{attempt.id}, reset ##{lab_session.resets_count}")

        render json: { resets_count: lab_session.resets_count, max_resets: lab_session.max_resets }
      end

      def retake
        voucher = current_user.exam_vouchers.find_by!(code: params.expect(:voucher_code))
        validate_retake!(voucher)

        attempt = Exam::StartService.new(current_user, voucher).call
        Rails.logger.info("[EXAM] User #{current_user.id} started retake attempt #{attempt.id}")

        render json: ExamAttemptBlueprint.render(attempt, view: :detail), status: :created
      end

      def report_template
        render json: { content: Exam::ReportTemplateContent.call }
      end

      private

      def find_active_attempt
        current_user.exam_attempts
                    .includes(:certification, :exam_flags)
                    .where(status: %i[pending active lab_completed report_submitted grading])
                    .order(created_at: :desc)
                    .first
      end

      def find_active_attempt!
        attempt = current_user.exam_attempts
                              .includes(:certification, :exam_flags, :exam_lab_session)
                              .where(status: %i[active])
                              .order(created_at: :desc)
                              .first
        raise ServiceError, "Nenhuma tentativa ativa encontrada" unless attempt

        attempt
      end

      def find_reportable_attempt!
        attempt = current_user.exam_attempts
                              .where(status: %i[active lab_completed])
                              .order(created_at: :desc)
                              .first
        raise ServiceError, "Nenhuma tentativa disponível para envio de relatório" unless attempt

        attempt
      end

      def validate_retake!(voucher)
        certification = voucher.certification
        previous = current_user.exam_attempts
                               .where(certification: certification, status: :failed)
                               .order(created_at: :desc)
                               .first
        raise ServiceError, "Nenhuma tentativa anterior reprovada encontrada" unless previous
        raise ServiceError, "Voucher sem tentativas restantes" if voucher.attempts_remaining <= 0

        retake_deadline = previous.graded_at + certification.retake_start_deadline_days.days
        return unless Time.current > retake_deadline

        raise ServiceError, "Prazo para retake expirado"
      end

      def render_no_active_attempt
        render json: { error: { code: "NOT_FOUND", message: "Nenhuma tentativa ativa encontrada" } },
               status: :not_found
      end

      def render_service_error(exception)
        render json: { error: { code: "SERVICE_ERROR", message: exception.message } },
               status: :unprocessable_entity
      end

      def flag_json(flag)
        {
          hashid: flag.hashid,
          label: flag.label,
          points: flag.points,
          submitted: flag.submitted,
          submitted_at: flag.submitted_at,
          order_position: flag.order_position
        }
      end
    end
  end
end
