# frozen_string_literal: true

class ExamReminderJob < ApplicationJob
  queue_as :default

  def perform
    notify_lab_expiring
    notify_report_deadline
    notify_voucher_expiring

    self.class.set(wait: 1.hour).perform_later
  end

  private

  def notify_lab_expiring
    window_start = 23.hours.from_now
    window_end = 25.hours.from_now

    ExamAttempt.where(status: :active)
               .where(lab_expires_at: window_start..window_end)
               .includes(:user, :certification)
               .find_each do |attempt|
      ExamMailer.lab_expiring(attempt.user, attempt).deliver_later
      Rails.logger.info("[EXAM_REMINDER] Lab expiring notification sent for attempt #{attempt.id}")
    end
  end

  def notify_report_deadline
    window_start = 23.hours.from_now
    window_end = 25.hours.from_now

    ExamAttempt.where(status: %i[active lab_completed])
               .where(report_deadline: window_start..window_end)
               .includes(:user, :certification)
               .find_each do |attempt|
      ExamMailer.report_deadline_approaching(attempt.user, attempt).deliver_later
      Rails.logger.info("[EXAM_REMINDER] Report deadline notification sent for attempt #{attempt.id}")
    end
  end

  def notify_voucher_expiring
    window_start = 29.days.from_now
    window_end = 31.days.from_now

    ExamVoucher.where(status: :unused)
               .where(expires_at: window_start..window_end)
               .includes(:user, :certification)
               .find_each do |voucher|
      ExamMailer.voucher_expiring(voucher.user, voucher).deliver_later
      Rails.logger.info("[EXAM_REMINDER] Voucher expiring notification sent for voucher #{voucher.code}")
    end
  end
end
