# frozen_string_literal: true

bind "tcp://0.0.0.0:#{ENV.fetch('PORT', 3000)}"

environment ENV.fetch("RAILS_ENV", "production")

pidfile ENV.fetch("PIDFILE", "tmp/pids/server.pid")

max_threads = ENV.fetch("RAILS_MAX_THREADS", 5).to_i
min_threads = ENV.fetch("RAILS_MIN_THREADS", max_threads).to_i
threads min_threads, max_threads

workers ENV.fetch("WEB_CONCURRENCY", 2).to_i

preload_app!

plugin :tmp_restart

if ENV["RAILS_ENV"] == "production"
  worker_timeout ENV.fetch("PUMA_WORKER_TIMEOUT", 60).to_i
  worker_boot_timeout ENV.fetch("PUMA_WORKER_BOOT_TIMEOUT", 60).to_i
  worker_shutdown_timeout ENV.fetch("PUMA_WORKER_SHUTDOWN_TIMEOUT", 30).to_i

  nakayoshi_fork if respond_to?(:nakayoshi_fork)

  before_fork do
    ActiveRecord::Base.connection_pool.disconnect! if defined?(ActiveRecord)
  end

  on_worker_boot do
    ActiveRecord::Base.establish_connection if defined?(ActiveRecord)
  end
end

workers 0 if ENV["RAILS_ENV"] == "development"

stdout_redirect nil, nil, true
