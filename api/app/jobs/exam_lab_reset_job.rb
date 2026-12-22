# frozen_string_literal: true

class ExamLabResetJob < ApplicationJob
  queue_as :exams

  retry_on StandardError, wait: 10.seconds, attempts: 3 do |job, error|
    lab_session = ExamLabSession.find_by(id: job.arguments.first)
    lab_session&.update!(status: :failed) if lab_session&.provisioning?
    Rails.logger.error("[EXAM_LAB] Reset failed after retries for session #{job.arguments.first}: #{error.message}")
  end

  def perform(lab_session_id)
    lab_session = ExamLabSession.find(lab_session_id)
    return unless lab_session.exam_attempt.active?

    service = Exam::LabProvisionService.new(lab_session.exam_attempt)
    service.reset(lab_session)

    Rails.logger.info("[EXAM_LAB] Reset lab session #{lab_session_id}")
  end
end
