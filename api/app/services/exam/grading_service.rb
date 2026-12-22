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

      cert = Certificate.find_or_initialize_by(
        user: @attempt.user,
        learning_path: path
      )
      cert.assign_attributes(
        certification: @attempt.certification,
        exam_attempt: @attempt,
        code: cert.code || SecureRandom.hex(8).upcase,
        issued_at: Time.current
      )
      cert.save!
      CertificateIssueJob.perform_later(cert.user_id, cert.learning_path_id)
    end
  end
end
