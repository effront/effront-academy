# frozen_string_literal: true

class LessonPolicy < ApplicationPolicy
  def show?
    return true if record.free?
    return false unless user

    user.admin? || user.editor? || Entitlements::AccessChecker.can_access?(user: user, lesson: record)
  end

  def complete?
    return false unless user

    record.free? || user.admin? || user.editor? || Entitlements::AccessChecker.can_access?(user: user, lesson: record)
  end
end
