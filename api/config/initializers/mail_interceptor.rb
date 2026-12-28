# frozen_string_literal: true

# Fora de producao, redireciona TODO e-mail pra uma caixa unica (MAIL_REDIRECT_TO),
# pra testar envio real sem atingir destinatarios de verdade. O assunto ganha um
# prefixo com os destinatarios originais. Em producao nunca intercepta.
#
# Ativa so quando MAIL_REDIRECT_TO esta setado e o ambiente nao e producao, entao
# dev/staging ligam pondo a variavel no .env (ex.: MAIL_REDIRECT_TO=voce@exemplo.com).
# O endereco fica no ambiente, nunca no codigo (o repo e publico).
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

if !Rails.env.production? && ENV["MAIL_REDIRECT_TO"].present?
  ActionMailer::Base.register_interceptor(RedirectAllMailInterceptor)
end
