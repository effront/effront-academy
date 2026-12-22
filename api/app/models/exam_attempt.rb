# frozen_string_literal: true

class ExamAttempt < ApplicationRecord
  include Hashable

  enum :status, {
    pending: 0,
    active: 1,
    lab_completed: 2,
    report_submitted: 3,
    grading: 4,
    passed: 5,
    failed: 6,
    expired: 7
  }

  belongs_to :user
  belongs_to :certification
  belongs_to :exam_voucher
  belongs_to :graded_by, class_name: "User", optional: true

  has_many :exam_flags, dependent: :destroy
  has_one :exam_lab_session, dependent: :destroy

  validates :attempt_number, presence: true,
                             uniqueness: { scope: %i[user_id exam_voucher_id] }

  def lab_active?
    active? && lab_expires_at.present? && lab_expires_at > Time.current
  end

  def current_score
    exam_flags.where(submitted: true).sum(:points)
  end

  def max_score
    exam_flags.sum(:points)
  end
end
