# frozen_string_literal: true

class LearningPath < ApplicationRecord
  include Hashable
  include PgSearch::Model

  pg_search_scope :search, against: %i[title slug description], using: { tsearch: { prefix: true } }

  enum :difficulty, { beginner: 0, intermediate: 1, advanced: 2 }
  enum :status, { draft: 0, published: 1, archived: 2 }

  has_many :path_items, dependent: :destroy
  has_many :lessons, through: :path_items
  has_many :enrollments, dependent: :destroy
  has_many :users, through: :enrollments
  has_many :certificates, dependent: :destroy
  has_many :learning_path_versions, dependent: :destroy

  validates :slug, presence: true, uniqueness: true
  validates :title, presence: true

  default_scope { order(:position) }
end
