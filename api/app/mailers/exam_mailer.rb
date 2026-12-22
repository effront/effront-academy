# frozen_string_literal: true

class ExamMailer < ApplicationMailer
  def voucher_acquired(user, voucher)
    @user = user
    @voucher = voucher
    @url = "#{base_url}/certificacoes/#{voucher.certification.slug}"

    mail(to: user.email, subject: "Seu voucher EWPT está disponível")
  end

  def exam_started(user, attempt)
    @user = user
    @attempt = attempt
    @url = "#{base_url}/exame"

    mail(to: user.email, subject: "Exame EWPT iniciado - boa sorte!")
  end

  def lab_expiring(user, attempt)
    @user = user
    @attempt = attempt
    @url = "#{base_url}/exame"

    mail(to: user.email, subject: "Seu lab de exame expira em 24 horas")
  end

  def report_deadline_approaching(user, attempt)
    @user = user
    @attempt = attempt
    @url = "#{base_url}/exame"

    mail(to: user.email, subject: "Prazo do relatório: 24 horas restantes")
  end

  def report_submitted(user, attempt, admin: false)
    @user = user
    @attempt = attempt
    @admin = admin
    @url = admin ? "#{base_url}/admin/exam-attempts" : "#{base_url}/exame"

    recipient = admin ? admin_emails : user.email
    mail(to: recipient, subject: "Relatório EWPT recebido")
  end

  def result_passed(user, attempt)
    @user = user
    @attempt = attempt
    @url = "#{base_url}/certificacoes/#{attempt.certification.slug}"

    mail(to: user.email, subject: "Parabéns! Você é EWPT certificado")
  end

  def result_failed(user, attempt)
    @user = user
    @attempt = attempt
    @url = "#{base_url}/certificacoes/#{attempt.certification.slug}"

    mail(to: user.email, subject: "Resultado do exame EWPT - feedback")
  end

  def retake_available(user, attempt)
    @user = user
    @attempt = attempt
    @url = "#{base_url}/certificacoes/#{attempt.certification.slug}"

    mail(to: user.email, subject: "Retake EWPT liberado")
  end

  def voucher_expiring(user, voucher)
    @user = user
    @voucher = voucher
    @url = "#{base_url}/certificacoes/#{voucher.certification.slug}"

    mail(to: user.email, subject: "Seu voucher EWPT expira em 30 dias")
  end

  private

  def base_url
    ENV.fetch("FRONTEND_URL", "https://academy.effront.gg")
  end

  def admin_emails
    User.where(role: :admin).pluck(:email)
  end
end
