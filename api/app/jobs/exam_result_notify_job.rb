# frozen_string_literal: true

class ExamResultNotifyJob < ApplicationJob
  queue_as :default

  def perform(attempt_id)
    attempt = ExamAttempt.includes(:user, :certification, :exam_voucher).find(attempt_id)

    if attempt.passed?
      ExamMailer.result_passed(attempt.user, attempt).deliver_later
    elsif attempt.failed?
      ExamMailer.result_failed(attempt.user, attempt).deliver_later
      notify_retake_available(attempt)
    end

    Rails.logger.info("[EXAM_RESULT] Result notification sent for attempt #{attempt.id} (#{attempt.status})")
  end

  private

  def notify_retake_available(attempt)
    return unless attempt.exam_voucher.attempts_remaining.positive?

    ExamMailer.retake_available(attempt.user, attempt).deliver_later
  end
end
