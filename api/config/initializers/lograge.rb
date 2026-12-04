# frozen_string_literal: true

Rails.application.configure do
  config.lograge.enabled = true
  config.lograge.formatter = Lograge::Formatters::Json.new

  config.lograge.custom_options = lambda do |event|
    {
      request_id: event.payload[:headers]&.[]("X-Request-Id"),
      remote_ip: event.payload[:headers]&.[]("REMOTE_ADDR"),
      params: event.payload[:params]
                   &.except("controller", "action", "format", "_method", "authenticity_token", "password", "password_confirmation")
    }.compact
  end
end
