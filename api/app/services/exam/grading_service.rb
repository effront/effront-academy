# frozen_string_literal: true

module Exam
  class GradingService
    def initialize(attempt, grader:, score:, feedback:)
      @attempt = attempt
      @grader = grader
      @score = score
      @feedback = feedback
    end

    def call
      validate!

      @attempt.update!(
        score: @score,
        instructor_feedback: @feedback,
        graded_by: @grader,
        graded_at: Time.current,
        status: passed? ? :passed : :failed
      )

      issue_certificate if passed?
      record_audit_event
      ExamResultNotifyJob.perform_later(@attempt.id)

      { passed: passed?, score: @score, status: @attempt.status }
    end

    private

    def validate!
      return if @attempt.report_submitted? || @attempt.grading?

      raise ServiceError, "Tentativa não está aguardando avaliação"
    end

    def passed?
      @score >= @attempt.certification.passing_score
    end

    def record_audit_event
      AuditEvent.record(
        action: "exam.graded",
        user: @grader,
        auditable: @attempt,
        metadata: {
          score: @score,
          passed: passed?,
          candidate_id: @attempt.user_id
        }
      )
    end

    def issue_certificate
      path = @attempt.certification.required_path
      return unless path

      # A chave natural do certificado profissional e (user, certification), nao
      # (user, trilha): assim ele nunca sobrescreve o certificado de conclusao de
      # trilha (certification_id NULL) da mesma trilha, deixando os dois coexistir.
      cert = Certificate.find_or_initialize_by(
        user: @attempt.user,
        certification: @attempt.certification
      )
      cert.assign_attributes(
        learning_path: path,
        exam_attempt: @attempt,
        code: cert.code || SecureRandom.hex(8).upcase,
        issued_at: Time.current
      )
      cert.save!
      ProfessionalCertificateIssueJob.perform_later(cert.id)
    end
  end
end
