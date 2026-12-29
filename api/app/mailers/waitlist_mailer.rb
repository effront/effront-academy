# frozen_string_literal: true

# E-mails da lista de espera. Enviados via o mesmo SMTP do app (Resend em prod).
# Fora de producao, o RedirectAllMailInterceptor redireciona tudo pra MAIL_REDIRECT_TO.
class WaitlistMailer < ApplicationMailer
  # Aviso pro lead de que entrou na fila (double opt-in leve).
  def confirmation(entry)
    @entry = entry
    mail(to: entry.email, subject: "Você entrou na lista de espera - Effront Academy")
  end

  # Convite pro lead quando o admin libera o acesso (fecha o funil).
  def invitation(entry)
    @entry = entry
    @token = entry.invite_code&.token
    @register_url = "#{app_base_url}/register?code=#{@token}"
    mail(to: entry.email, subject: "Seu convite para a Effront Academy chegou")
  end

  # Aviso interno pra equipe quando entra um lead novo. Destino em LEADS_NOTIFY_TO;
  # sem a variavel, nao envia (NullMail inofensivo).
  def new_lead(entry)
    to = ENV["LEADS_NOTIFY_TO"].presence
    return if to.nil?

    @entry = entry
    mail(to: to, subject: "Novo lead na lista de espera: #{entry.email}")
  end

  private

  def app_base_url
    "https://#{ENV.fetch('APP_HOST', 'academy.effront.gg')}"
  end
end
