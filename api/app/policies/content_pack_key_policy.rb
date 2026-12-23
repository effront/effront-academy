# frozen_string_literal: true

class ContentPackKeyPolicy < ApplicationPolicy
  def index?
    user&.admin?
  end

  def show?
    user&.admin?
  end

  def create?
    user&.admin?
  end

  def revoke?
    user&.admin?
  end
end
