# frozen_string_literal: true

Rails.application.config.after_initialize do
  if defined?(Sidekiq::Server) || Rails.env.test?
    next if Rails.env.test?

    # ensure_running enfileira a cadeia de forma idempotente (ver SingletonRecurring):
    # se ja houver uma cadeia viva de um boot anterior, a run disparada aqui perde o
    # lock singleton e morre sem reagendar, entao boots repetidos nao acumulam
    # execucoes paralelas. Roda so no processo do Sidekiq server, nunca em puma/runner.
    LabCleanupJob.ensure_running
    Rails.logger.info("[LabCleanup] scheduled (singleton, self-rescheduling every 5 minutes)")
  end
end
