# frozen_string_literal: true

# Deteccao de N+1 em desenvolvimento. API-only, entao nao usamos o footer HTML;
# os avisos vao pro log do Rails, pro console e pra log/bullet.log.
if defined?(Bullet) && Rails.env.development?
  Rails.application.config.after_initialize do
    Bullet.enable = true
    Bullet.rails_logger = true
    Bullet.bullet_logger = true
    Bullet.console = true
  end
end
