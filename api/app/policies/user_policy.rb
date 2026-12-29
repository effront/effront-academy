# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  def index?
    user&.admin?
  end

  def show?
    user&.admin?
  end

  def update?
    user&.admin?
  end

  # Resumo de progresso: so o proprio usuario le os seus dados.
  def progress_summary?
    record == user
  end
end
