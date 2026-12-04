# frozen_string_literal: true

class TaskSubmission < ApplicationRecord
  belongs_to :user
  belongs_to :lesson

  validates :task_id, presence: true
  validates :question_id, presence: true
  validates :question_id, uniqueness: { scope: %i[user_id lesson_id] }

  scope :for_lesson, ->(lesson_id) { where(lesson_id: lesson_id) }
  scope :correct_only, -> { where(correct: true) }
end
