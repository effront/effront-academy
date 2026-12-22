# frozen_string_literal: true

class ExamVoucher < ApplicationRecord
  include Hashable

  VALID_SOURCES = %w[purchase subscription promotional admin].freeze

  enum :status, { unused: 0, redeemed: 1, expired: 2, revoked: 3 }

  belongs_to :user
  belongs_to :certification

  has_many :exam_attempts, dependent: :destroy

  validates :code, presence: true, uniqueness: true
  validates :source, presence: true, inclusion: { in: VALID_SOURCES }
  validates :purchased_at, presence: true
  validates :expires_at, presence: true

  before_validation :generate_code, on: :create

  def available?
    # Um voucher com multiplas tentativas continua disponivel depois de
    # redimido na 1a tentativa, enquanto houver tentativas restantes e nao
    # estiver expirado - exigir apenas unused? barrava o retake (2a tentativa).
    (unused? || redeemed?) && attempts_remaining.positive? && expires_at > Time.current
  end

  def attempts_remaining
    max_attempts - attempts_used
  end

  private

  def generate_code
    self.code ||= SecureRandom.alphanumeric(16).upcase
  end
end
