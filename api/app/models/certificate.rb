# frozen_string_literal: true

class Certificate < ApplicationRecord
  include Hashable

  belongs_to :user
  belongs_to :learning_path
  belongs_to :certification, optional: true
  belongs_to :exam_attempt, optional: true

  validates :code, presence: true, uniqueness: true
  validates :issued_at, presence: true
  validates :user_id, uniqueness: { scope: :learning_path_id, message: "already has a certificate for this path" }

  before_validation :generate_code, on: :create

  private

  def generate_code
    self.code ||= "EFA-#{SecureRandom.alphanumeric(12)}"
  end
end
