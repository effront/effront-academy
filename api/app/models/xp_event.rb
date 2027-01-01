# frozen_string_literal: true

class XpEvent < ApplicationRecord
  include Hashable

  enum :event_type, { lesson_complete: 0, quiz_pass: 1, path_complete: 2, streak_bonus: 3, challenge_solve: 4,
                      room_complete: 5 }

  belongs_to :user
  belongs_to :source, polymorphic: true, optional: true

  validates :points, presence: true, numericality: { greater_than: 0 }

  scope :for_user, ->(user) { where(user: user) }
  scope :recent, -> { order(created_at: :desc) }
end
