# frozen_string_literal: true

class LabTemplate < ApplicationRecord
  include Hashable

  DIFFICULTIES = %w[foundational easy medium hard master].freeze

  enum :access_level, { free: 0, essential: 1, complete: 2 }

  belongs_to :content_pack, optional: true
  has_many :lab_sessions, dependent: :restrict_with_error

  validates :name, presence: true
  validates :docker_image, presence: true, uniqueness: true
  validates :ram_limit, numericality: { greater_than: 0 }
  validates :difficulty, inclusion: { in: DIFFICULTIES }
end
