# frozen_string_literal: true

Rails.application.config.after_initialize do
  LabCleanupJob.perform_later if (defined?(SolidQueue) || defined?(Sidekiq)) && !Rails.env.test?
end
