# frozen_string_literal: true

class ExamReminderJob < ApplicationJob
  include SingletonRecurring

  queue_as :exams

  INTERVAL = 1.hour

  def perform
    notify_lab_expiring
    notify_report_deadline
    notify_voucher_expiring
  ensure
    # No ensure para a cadeia recorrente sobreviver a um erro transitorio no
    # corpo (senao a proxima execucao so seria reagendada no proximo boot).
    reschedule(INTERVAL)
  end

  private

  def notify_lab_expiring
    ExamAttempt.where(status: :active)
               .where(lab_expires_at: 23.hours.from_now..25.hours.from_now)
               .where(lab_expiring_reminded_at: nil)
               .includes(:user, :certification)
               .find_each do |attempt|
      next unless claim(attempt, :lab_expiring_reminded_at)

      ExamMailer.lab_expiring(attempt.user, attempt).deliver_later
      Rails.logger.info("[EXAM_REMINDER] Lab expiring notification sent for attempt #{attempt.id}")
    end
  end

  def notify_report_deadline
    ExamAttempt.where(status: %i[active lab_completed])
               .where(report_deadline: 23.hours.from_now..25.hours.from_now)
               .where(report_deadline_reminded_at: nil)
               .includes(:user, :certification)
               .find_each do |attempt|
      next unless claim(attempt, :report_deadline_reminded_at)

      ExamMailer.report_deadline_approaching(attempt.user, attempt).deliver_later
      Rails.logger.info("[EXAM_REMINDER] Report deadline notification sent for attempt #{attempt.id}")
    end
  end

  def notify_voucher_expiring
    ExamVoucher.where(status: :unused)
               .where(expires_at: 29.days.from_now..31.days.from_now)
               .where(expiring_reminded_at: nil)
               .includes(:user, :certification)
               .find_each do |voucher|
      next unless claim(voucher, :expiring_reminded_at)

      ExamMailer.voucher_expiring(voucher.user, voucher).deliver_later
      Rails.logger.info("[EXAM_REMINDER] Voucher expiring notification sent for voucher #{voucher.code}")
    end
  end

  # Marca o lembrete como enviado de forma atomica: o UPDATE condicional
  # garante que, mesmo com varias cadeias rodando em paralelo, apenas uma
  # reivindica o registro e dispara o e-mail (evita duplicata).
  def claim(record, column)
    record.class.where(id: record.id, column => nil)
          .update_all(column => Time.current) == 1
  end
end
