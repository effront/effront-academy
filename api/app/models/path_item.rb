# frozen_string_literal: true

class PathItem < ApplicationRecord
  belongs_to :learning_path
  belongs_to :lesson

  validates :position, presence: true
  validates :lesson_id, uniqueness: { scope: :learning_path_id }
end
