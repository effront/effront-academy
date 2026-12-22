# frozen_string_literal: true

Rails.application.config.after_initialize do
  if defined?(Sidekiq::Server) || Rails.env.test?
    next if Rails.env.test?

    ExamExpirationCheckJob.perform_later
    ExamReminderJob.perform_later
    Rails.logger.info("[EXAM] ExamExpirationCheckJob + ExamReminderJob scheduled (self-rescheduling every 1 hour)")
  end
end
