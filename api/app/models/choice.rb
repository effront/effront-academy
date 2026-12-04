# frozen_string_literal: true

class Choice < ApplicationRecord
  belongs_to :question

  validates :body, presence: true
  validates :position, presence: true
end
