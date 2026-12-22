# frozen_string_literal: true

class ExamAttemptPolicy < ApplicationPolicy
  def index?
    user&.admin?
  end

  def show?
    user&.admin?
  end

  def grade?
    user&.admin?
  end

  def report?
    user&.admin?
  end
end
