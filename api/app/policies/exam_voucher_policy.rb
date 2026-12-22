# frozen_string_literal: true

class ExamVoucherPolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def show?
    user.present? && record.user_id == user.id
  end
end
