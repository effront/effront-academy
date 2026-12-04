# frozen_string_literal: true

class ApplicationPolicy
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def index?
    true
  end

  def show?
    true
  end

  def create?
    user&.admin? || user&.editor?
  end

  def update?
    user&.admin? || user&.editor?
  end

  def destroy?
    user&.admin?
  end
end
