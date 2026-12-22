# frozen_string_literal: true

class LabTemplate < ApplicationRecord
  include Hashable

  DIFFICULTIES = %w[foundational easy medium hard master].freeze

  has_many :lab_sessions, dependent: :restrict_with_error

  validates :name, presence: true
  validates :docker_image, presence: true, uniqueness: true
  validates :ram_limit, numericality: { greater_than: 0 }
  validates :difficulty, inclusion: { in: DIFFICULTIES }
end
