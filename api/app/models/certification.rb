# frozen_string_literal: true

class Certification < ApplicationRecord
  include Hashable

  enum :status, { draft: 0, published: 1, archived: 2 }

  belongs_to :required_path, class_name: "LearningPath", optional: true

  has_many :exam_vouchers, dependent: :destroy
  has_many :exam_attempts, dependent: :destroy
  has_many :exam_environments, dependent: :destroy

  validates :slug, presence: true, uniqueness: true
  validates :title, presence: true
  validates :abbreviation, presence: true
end
