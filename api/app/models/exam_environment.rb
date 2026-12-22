# frozen_string_literal: true

class ExamEnvironment < ApplicationRecord
  include Hashable

  enum :status, { active: 0, maintenance: 1, retired: 2 }

  belongs_to :certification

  has_many :exam_lab_sessions, dependent: :destroy

  validates :name, presence: true
  validates :docker_compose_file, presence: true
end
