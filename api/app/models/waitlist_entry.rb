# frozen_string_literal: true

# Lead que chegou sem convite e pediu pra entrar na lista de espera. Guarda o
# minimo (e-mail + de onde veio + nivel, os dois ultimos opcionais) e a prova de
# consentimento. Quando o admin convida, gera um InviteCode e liga aqui.
class WaitlistEntry < ApplicationRecord
  belongs_to :invite_code, optional: true

  EMAIL_FORMAT = URI::MailTo::EMAIL_REGEXP

  # De onde a pessoa diz que chegou (opcional, select curto no front). Guardado
  # como string livre mas validado contra a lista conhecida quando preenchido.
  SOURCES = %w[google youtube instagram tiktok linkedin amigo evento outro].freeze
  EXPERIENCE_LEVELS = %w[iniciante intermediario avancado].freeze

  enum :status, { pending: 0, invited: 1, rejected: 2 }

  before_validation :normalize_email

  # Mensagens em PT explicitas: o app roda em pt-BR sem locale generico de erros
  # do ActiveRecord, entao sem message: a validacao renderiza "Translation missing".
  validates :email, presence: { message: "é obrigatório" },
                    format: { with: EMAIL_FORMAT, message: "não parece um e-mail válido" }
  validates :email, uniqueness: { case_sensitive: false, message: "já está na lista" }
  validates :source, inclusion: { in: SOURCES, message: "inválido" }, allow_blank: true
  validates :experience_level, inclusion: { in: EXPERIENCE_LEVELS, message: "inválido" }, allow_blank: true

  scope :recent_first, -> { order(created_at: :desc) }

  # Converte a entrada num convite de uso unico e marca como convidada. Idempotente
  # o suficiente: se ja foi convidada, reaproveita o convite existente.
  def invite!
    return invite_code if invited? && invite_code.present?

    code = InviteCode.create!(max_uses: 1)
    update!(status: :invited, invite_code: code, invited_at: Time.current)
    code
  end

  def reject!
    update!(status: :rejected)
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase.presence
  end
end
