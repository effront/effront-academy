# frozen_string_literal: true

class ExamExpirationCheckJob < ApplicationJob
  include SingletonRecurring

  queue_as :exams

  INTERVAL = 1.hour

  def perform
    expire_lab_sessions
    expire_report_deadlines
    expire_vouchers
  ensure
    # No ensure para a cadeia recorrente sobreviver a um erro transitorio no
    # corpo (senao a proxima execucao so seria reagendada no proximo boot).
    reschedule(INTERVAL)
  end

  private

  def expire_lab_sessions
    ExamAttempt.where(status: :active)
               .where(lab_expires_at: ...Time.current)
               .find_each do |attempt|
      attempt.update!(status: :lab_completed)
      Rails.logger.info("[EXAM] Lab expired for attempt #{attempt.id}")
    end
  end

  def expire_report_deadlines
    ExamAttempt.where(status: %i[active lab_completed])
               .where(report_deadline: ...Time.current)
               .find_each do |attempt|
      attempt.update!(status: :expired)
      Rails.logger.info("[EXAM] Report deadline expired for attempt #{attempt.id}")
    end
  end

  def expire_vouchers
    ExamVoucher.where(status: :unused)
               .where(expires_at: ...Time.current)
               .find_each do |voucher|
      voucher.update!(status: :expired)
      Rails.logger.info("[EXAM] Voucher #{voucher.code} expired")
    end
  end
end
