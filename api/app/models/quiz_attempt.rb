# frozen_string_literal: true

class QuizAttempt < ApplicationRecord
  belongs_to :user
  belongs_to :quiz
  has_many :answers, dependent: :destroy
end
