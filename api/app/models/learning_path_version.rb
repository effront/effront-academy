# frozen_string_literal: true

class LearningPathVersion < ApplicationRecord
  include Hashable

  belongs_to :learning_path

  validates :snapshot, presence: true

  scope :published, -> { where.not(published_at: nil) }
  scope :latest, -> { order(created_at: :desc) }
end
