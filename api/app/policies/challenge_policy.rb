# frozen_string_literal: true

class ChallengePolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    true
  end

  def start?
    gated_access?
  end

  def session?
    gated_access?
  end

  def submit?
    gated_access?
  end

  def stop?
    user.present?
  end

  private

  def gated_access?
    return false unless user

    Entitlements::AccessChecker.can_access?(user: user, record: record)
  end
end
