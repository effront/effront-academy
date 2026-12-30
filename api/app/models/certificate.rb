# frozen_string_literal: true

class Certificate < ApplicationRecord
  include Hashable

  belongs_to :user
  belongs_to :learning_path
  belongs_to :certification, optional: true
  belongs_to :exam_attempt, optional: true

  validates :code, presence: true, uniqueness: true
  validates :issued_at, presence: true
  # Escopo inclui certification_id para o certificado de trilha (certification_id
  # NULL) poder coexistir com o certificado profissional de exame da mesma trilha.
  # A unicidade e garantida no banco por dois indices parciais
  # (idx_certificates_trilha_unique e idx_certificates_professional_unique); o cop
  # nao reconhece indices parciais como cobertura, dai o disable.
  # rubocop:disable-next Rails/UniqueValidationWithoutIndex
  validates :user_id, uniqueness: { scope: %i[learning_path_id certification_id],
                                    message: "already has a certificate for this path" }

  before_validation :generate_code, on: :create

  private

  def generate_code
    self.code ||= "EFA-#{SecureRandom.alphanumeric(12)}"
  end
end
