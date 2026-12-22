# frozen_string_literal: true

class ExamPolicy < ApplicationPolicy
  def current?
    user.present?
  end

  def history?
    user.present?
  end

  def start?
    user.present?
  end

  def submit_flag?
    user.present? && record.user_id == user.id
  end

  def upload_report?
    user.present? && record.user_id == user.id
  end

  def flags?
    user.present? && record.user_id == user.id
  end

  def lab_status?
    user.present? && record.user_id == user.id
  end

  def lab_reset?
    user.present? && record.user_id == user.id
  end

  def retake?
    user.present?
  end
end
