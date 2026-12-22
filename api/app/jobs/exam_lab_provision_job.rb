# frozen_string_literal: true

class ExamLabProvisionJob < ApplicationJob
  queue_as :exams

  retry_on StandardError, wait: 10.seconds, attempts: 3 do |job, error|
    attempt = ExamAttempt.find_by(id: job.arguments.first)
    if attempt
      lab_session = attempt.exam_lab_session
      lab_session&.update!(status: :failed) if lab_session&.provisioning?
    end
    Rails.logger.error("[EXAM_LAB] Provision failed after retries for attempt #{job.arguments.first}: #{error.message}")
  end

  def perform(attempt_id)
    attempt = ExamAttempt.find(attempt_id)
    return unless attempt.active?
    return if attempt.exam_lab_session&.running?

    service = Exam::LabProvisionService.new(attempt)
    lab_session = service.call

    Rails.logger.info("[EXAM_LAB] Provisioned lab session #{lab_session.id} for attempt #{attempt_id}")
  end
end
