# frozen_string_literal: true

class Challenge < ApplicationRecord
  include Hashable

  DIFFICULTIES = %w[foundational easy medium hard master].freeze

  enum :status, { draft: 0, published: 1, archived: 2 }
  enum :access_level, { free: 0, essential: 1, complete: 2 }

  belongs_to :content_pack, optional: true

  validates :slug, presence: true, uniqueness: true
  validates :name, presence: true
  validates :category, presence: true
  validates :difficulty, inclusion: { in: DIFFICULTIES }
  validates :xp_reward, numericality: { greater_than_or_equal_to: 0 }

  scope :visible, -> { where(status: :published) }

  has_many :challenge_sessions, dependent: :destroy
  has_many :challenge_solves, class_name: "ChallengeSolve", dependent: :destroy

  def ephemeral_ttl
    2.hours
  end

  def verify_flag(raw)
    return false if flag_digest.blank?

    candidate = Digest::SHA256.hexdigest(raw.to_s.strip)
    ActiveSupport::SecurityUtils.secure_compare(candidate, flag_digest)
  end

  def solved_by?(user)
    return false unless user

    challenge_solves.exists?(user: user)
  end
end
