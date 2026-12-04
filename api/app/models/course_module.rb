# frozen_string_literal: true

class CourseModule < ApplicationRecord
  include Hashable

  has_many :lessons, dependent: :destroy

  validates :slug, presence: true, uniqueness: true
  validates :title, presence: true
  validates :position, presence: true
end
