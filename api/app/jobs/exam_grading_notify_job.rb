# frozen_string_literal: true

class ExamGradingNotifyJob < ApplicationJob
  queue_as :default

  def perform(attempt_id)
    attempt = ExamAttempt.includes(:user, :certification, :exam_flags).find(attempt_id)

    ExamMailer.report_submitted(attempt.user, attempt).deliver_later
    ExamMailer.report_submitted(attempt.user, attempt, admin: true).deliver_later

    Rails.logger.info("[EXAM_GRADING] Notification sent for attempt #{attempt.id}")
  end
end
