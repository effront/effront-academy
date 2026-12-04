# frozen_string_literal: true

class QuizPolicy < ApplicationPolicy
  def show?
    record.published? || user&.admin? || user&.editor?
  end
end
