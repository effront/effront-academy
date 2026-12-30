# frozen_string_literal: true

class NotePolicy < ApplicationPolicy
  def show?
    owner?
  end

  def create?
    user.present?
  end

  def update?
    owner?
  end

  def destroy?
    owner?
  end

  def archive?
    owner?
  end

  def unarchive?
    owner?
  end

  private

  def owner?
    user.present? && record.user_id == user.id
  end

  class Scope
    attr_reader :user, :scope

    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      scope.where(user: user)
    end
  end
end
