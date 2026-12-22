# frozen_string_literal: true

class ChallengePolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    true
  end

  def start?
    return false unless user

    record.is_free? || user.tier != "free"
  end

  def stop?
    user.present?
  end
end
