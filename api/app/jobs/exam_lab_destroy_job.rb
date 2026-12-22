# frozen_string_literal: true

class ExamLabDestroyJob < ApplicationJob
  queue_as :exams

  retry_on StandardError, wait: 5.seconds, attempts: 3 do |job, error|
    Rails.logger.error("[EXAM_LAB] Destroy failed after retries for session #{job.arguments.first}: #{error.message}")
  end

  def perform(lab_session_id)
    lab_session = ExamLabSession.find_by(id: lab_session_id)
    return unless lab_session
    return if lab_session.stopped?

    service = Exam::LabProvisionService.new(lab_session.exam_attempt)
    service.destroy(lab_session)

    Rails.logger.info("[EXAM_LAB] Destroyed lab session #{lab_session_id}")
  end
end
