# frozen_string_literal: true

class ExamLabSession < ApplicationRecord
  include Hashable

  enum :status, { provisioning: 0, running: 1, stopped: 2, expired: 3, failed: 4 }

  belongs_to :exam_attempt
  belongs_to :exam_environment

  validates :target_subnet, presence: true
end
