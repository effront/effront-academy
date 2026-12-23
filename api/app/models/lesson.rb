# frozen_string_literal: true

class Lesson < ApplicationRecord
  include Hashable
  include PgSearch::Model

  pg_search_scope :search, against: %i[title slug], using: { tsearch: { prefix: true } }

  enum :access_level, { free: 0, essential: 1, complete: 2 }
  enum :status, { draft: 0, published: 1, archived: 2 }

  belongs_to :course_module
  belongs_to :content_pack, optional: true
  has_many :lesson_versions, dependent: :destroy
  has_many :path_items, dependent: :destroy
  has_many :learning_paths, through: :path_items
  has_many :lesson_progress, dependent: :destroy
  has_many :quizzes, dependent: :destroy
  has_many :prerequisites, dependent: :destroy
  has_many :required_lessons, through: :prerequisites
  has_many :task_submissions, dependent: :destroy

  validates :slug, presence: true, uniqueness: { scope: :course_module_id }
  validates :title, presence: true

  def current_version
    lesson_versions.where(status: :published).order(created_at: :desc).first
  end
end
