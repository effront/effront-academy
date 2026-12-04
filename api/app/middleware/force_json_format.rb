# frozen_string_literal: true

class ForceJsonFormat
  def initialize(app)
    @app = app
  end

  def call(env)
    if env["PATH_INFO"].start_with?("/api/")
      env["HTTP_ACCEPT"] = "application/json"
      Rails.logger.info "[FORCE_JSON] path=#{env['PATH_INFO']} accept_set=true"
    end
    @app.call(env)
  end
end
