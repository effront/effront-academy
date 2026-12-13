# frozen_string_literal: true

module Api
  module V1
    module Admin
      class EntitlementsController < BaseController
        def index
          entitlements = Entitlement.includes(:user).order(created_at: :desc)
          entitlements = entitlements.where(tier: params[:tier]) if params[:tier].present?
          entitlements = entitlements.active if params[:active] == "true"

          render json: entitlements.map { |e| entitlement_json(e) }
        end

        def show
          entitlement = Entitlement.find_by_hashid!(params.expect(:id))
          render json: entitlement_json(entitlement)
        end

        def create
          user = find_target_user!
          entitlement = user.entitlements.create!(entitlement_params)

          AuditEvent.create!(
            user: current_user,
            action: "entitlement.created",
            auditable_type: "Entitlement",
            auditable_id: entitlement.id,
            metadata: { tier: entitlement.tier, target_user: user.hashid }
          )

          render json: entitlement_json(entitlement), status: :created
        end

        def update
          entitlement = Entitlement.find_by_hashid!(params.expect(:id))
          entitlement.update!(entitlement_params)

          AuditEvent.create!(
            user: current_user,
            action: "entitlement.updated",
            auditable_type: "Entitlement",
            auditable_id: entitlement.id,
            metadata: { tier: entitlement.tier }
          )

          render json: entitlement_json(entitlement)
        end

        def destroy
          entitlement = Entitlement.find_by_hashid!(params.expect(:id))

          AuditEvent.create!(
            user: current_user,
            action: "entitlement.revoked",
            auditable_type: "Entitlement",
            auditable_id: entitlement.id,
            metadata: { tier: entitlement.tier, target_user: entitlement.user.hashid }
          )

          entitlement.destroy!
          head :no_content
        end

        private

        def find_target_user!
          if params[:user_id].present?
            User.find_by_hashid!(params[:user_id])
          elsif params.dig(:entitlement, :user_email).present?
            User.find_by!(email: params.dig(:entitlement, :user_email).downcase.strip)
          else
            raise ActiveRecord::RecordNotFound, "user_id or entitlement.user_email required"
          end
        end

        def entitlement_params
          params.expect(entitlement: %i[tier starts_at expires_at source])
        end

        def entitlement_json(entitlement)
          {
            id: entitlement.hashid,
            user: {
              id: entitlement.user.hashid,
              name: entitlement.user.name,
              email: entitlement.user.email,
              username: entitlement.user.username
            },
            tier: entitlement.tier,
            starts_at: entitlement.starts_at,
            expires_at: entitlement.expires_at,
            source: entitlement.source,
            active: entitlement.active?,
            created_at: entitlement.created_at
          }
        end
      end
    end
  end
end
