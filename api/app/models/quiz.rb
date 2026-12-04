# frozen_string_literal: true

class Quiz < ApplicationRecord
  include Hashable

  enum :status, { draft: 0, published: 1, archived: 2 }

  belongs_to :lesson
  has_many :questions, dependent: :destroy
  has_many :quiz_attempts, dependent: :destroy

  validates :version, presence: true, uniqueness: { scope: :lesson_id }
  validates :passing_score, inclusion: { in: 0..100 }
end
