# frozen_string_literal: true

module Api
  module V1
    class SubscriptionsController < BaseController
      def show
        entitlement = current_user.active_entitlement

        render json: {
          tier: current_user.tier,
          entitlement: entitlement ? entitlement_json(entitlement) : nil
        }
      end

      private

      def entitlement_json(entitlement)
        {
          id: entitlement.hashid,
          tier: entitlement.tier,
          starts_at: entitlement.starts_at,
          expires_at: entitlement.expires_at,
          source: entitlement.source,
          active: entitlement.active?
        }
      end
    end
  end
end
