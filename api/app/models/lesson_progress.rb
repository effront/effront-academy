# frozen_string_literal: true

class LessonProgress < ApplicationRecord
  self.table_name = "lesson_progress"

  enum :status, { not_started: 0, in_progress: 1, completed: 2 }

  belongs_to :user
  belongs_to :lesson
  belongs_to :lesson_version, optional: true

  validates :user_id, uniqueness: { scope: :lesson_id }
end
