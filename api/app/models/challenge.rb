# frozen_string_literal: true

class Challenge < ApplicationRecord
  include Hashable

  DIFFICULTIES = %w[foundational easy medium hard master].freeze

  enum :status, { draft: 0, published: 1, archived: 2 }

  validates :slug, presence: true, uniqueness: true
  validates :name, presence: true
  validates :category, presence: true
  validates :difficulty, inclusion: { in: DIFFICULTIES }
  validates :xp_reward, numericality: { greater_than_or_equal_to: 0 }

  scope :visible, -> { where(status: :published) }

  def ephemeral_ttl
    2.hours
  end
end
