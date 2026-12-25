# frozen_string_literal: true

module Entitlements
  # Resolve se um usuario pode acessar um recurso conforme o tier exigido.
  # O tier efetivo do recurso e o do content_pack (fonte da verdade quando
  # presente) ou o access_level proprio do recurso. Mantem a assinatura antiga
  # (user:, lesson:) por retrocompatibilidade, alem da generica (user:, record:).
  class AccessChecker
    TIER_HIERARCHY = %w[free essential complete].freeze

    attr_reader :user, :record

    def initialize(user:, record: nil, lesson: nil)
      @user = user
      @record = record || lesson
    end

    def can_access?
      required = required_level
      return true if required == "free"
      return false unless user
      return true if user.admin? || user.editor?

      entitlement = Entitlement.active.where(user: user).order(tier: :desc).first
      return false if entitlement.nil?

      tier_sufficient?(entitlement.tier, required)
    end

    def self.can_access?(user:, record: nil, lesson: nil)
      new(user: user, record: record, lesson: lesson).can_access?
    end

    # Tier efetivo: content_pack tem prioridade sobre o access_level do recurso.
    def required_level
      pack = record.respond_to?(:content_pack) ? record.content_pack : nil
      pack&.access_level || resource_level
    end

    private

    def resource_level
      return record.access_level if record.respond_to?(:access_level) && record.access_level.present?

      # Compat com recursos que so tem is_free (ex: Challenge legado sem access_level)
      return "free" if record.respond_to?(:is_free) && record.is_free?

      "free"
    end

    def tier_sufficient?(user_tier, required_tier)
      user_index = TIER_HIERARCHY.index(user_tier) || -1
      required_index = TIER_HIERARCHY.index(required_tier) || TIER_HIERARCHY.length

      user_index >= required_index
    end
  end
end
