# frozen_string_literal: true

class ExamFlag < ApplicationRecord
  include Hashable

  belongs_to :exam_attempt

  validates :flag_hash, presence: true
  validates :label, presence: true
  validates :points, presence: true
  validates :order_position, presence: true
end
