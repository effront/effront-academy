# frozen_string_literal: true

module Exam
  class FlagSubmissionService
    def initialize(attempt, flag, submitted_value)
      @attempt = attempt
      @flag = flag
      @submitted_value = submitted_value
    end

    def call
      validate!

      expected = Digest::SHA256.hexdigest("#{@attempt.id}-#{@flag.label}-#{@attempt.user_id}")

      correct = @submitted_value == expected

      @flag.update!(submitted: true, submitted_at: Time.current) if correct

      record_audit_event(correct)

      build_result(correct: correct, points: correct ? @flag.points : 0)
    end

    private

    def validate!
      raise ServiceError, "Tentativa não está ativa" unless @attempt.active?
      raise ServiceError, "Lab expirado" unless @attempt.lab_active?
      raise ServiceError, "Flag já submetida" if @flag.submitted?
    end

    def record_audit_event(correct)
      AuditEvent.record(
        action: "exam.flag_submitted",
        user: @attempt.user,
        auditable: @attempt,
        metadata: {
          flag_label: @flag.label,
          correct: correct,
          points: correct ? @flag.points : 0
        }
      )
    end

    def build_result(correct:, points:)
      {
        correct: correct,
        points: points,
        current_score: @attempt.current_score,
        max_score: @attempt.max_score
      }
    end
  end
end
