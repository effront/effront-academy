# frozen_string_literal: true

# Redireciona TODO e-mail pra uma caixa unica (MAIL_REDIRECT_TO), pra testar envio
# real sem atingir destinatarios de verdade. O assunto ganha um prefixo com os
# destinatarios originais.
#
# Gatilho e SO a presenca de MAIL_REDIRECT_TO: dev e staging ligam pondo a variavel
# (funciona mesmo que staging rode como RAILS_ENV=production); producao real NUNCA
# seta a variavel, entao nunca redireciona. O endereco fica no ambiente, nunca no
# codigo (o repo e publico).
class RedirectAllMailInterceptor
  def self.delivering_email(message)
    destino = ENV["MAIL_REDIRECT_TO"].presence
    return if destino.nil?

    originais = Array(message.to).join(", ")
    message.subject = "[para: #{originais}] #{message.subject}"
    message.to = [destino]
    message.cc = nil
    message.bcc = nil
  end
end

ActionMailer::Base.register_interceptor(RedirectAllMailInterceptor) if ENV["MAIL_REDIRECT_TO"].present?
