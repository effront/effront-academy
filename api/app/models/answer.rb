# frozen_string_literal: true

class Answer < ApplicationRecord
  belongs_to :quiz_attempt
  belongs_to :question
  belongs_to :choice, optional: true
end
