# frozen_string_literal: true

class CertificationPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    true
  end

  def eligibility?
    user.present?
  end
end
