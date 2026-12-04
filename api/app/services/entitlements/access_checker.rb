# frozen_string_literal: true

module Entitlements
  class AccessChecker
    TIER_HIERARCHY = %w[free essential complete].freeze

    attr_reader :user, :lesson

    def initialize(user:, lesson:)
      @user = user
      @lesson = lesson
    end

    def can_access?
      return true if lesson.access_level == "free"
      return false unless user
      return true if user.admin? || user.editor?

      entitlement = Entitlement.active.where(user: user).order(tier: :desc).first
      return false if entitlement.nil?

      tier_sufficient?(entitlement.tier, lesson.access_level)
    end

    def self.can_access?(user:, lesson:)
      new(user: user, lesson: lesson).can_access?
    end

    private

    def tier_sufficient?(user_tier, required_tier)
      user_index = TIER_HIERARCHY.index(user_tier) || -1
      required_index = TIER_HIERARCHY.index(required_tier) || TIER_HIERARCHY.length

      user_index >= required_index
    end
  end
end
