# frozen_string_literal: true

class Question < ApplicationRecord
  enum :question_type, { multiple_choice: 0, true_false: 1, code: 2 }

  belongs_to :quiz
  has_many :choices, dependent: :destroy

  validates :body, presence: true
  validates :position, presence: true
end
