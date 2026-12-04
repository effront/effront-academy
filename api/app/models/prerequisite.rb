# frozen_string_literal: true

class Prerequisite < ApplicationRecord
  belongs_to :lesson
  belongs_to :required_lesson, class_name: "Lesson"

  validates :required_lesson_id, uniqueness: { scope: :lesson_id }
  validate :no_self_reference

  private

  def no_self_reference
    errors.add(:required_lesson_id, "cannot be the same as the lesson") if lesson_id == required_lesson_id
  end
end
