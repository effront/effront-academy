# frozen_string_literal: true

Rails.application.config.after_initialize do
  if defined?(Sidekiq::Server) || Rails.env.test?
    next if Rails.env.test?

    # ensure_running enfileira a cadeia de forma idempotente: se ja houver uma
    # cadeia viva (de um boot anterior), a run disparada aqui perde o lock
    # singleton e morre sem reagendar, entao boots repetidos nao acumulam
    # execucoes paralelas. Ver SingletonRecurring.
    ExamExpirationCheckJob.ensure_running
    ExamReminderJob.ensure_running
    Rails.logger.info("[EXAM] ExamExpirationCheckJob + ExamReminderJob scheduled (singleton, self-rescheduling every 1 hour)")
  end
end
