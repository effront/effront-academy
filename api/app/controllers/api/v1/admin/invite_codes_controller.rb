# frozen_string_literal: true

module Api
  module V1
    module Admin
      class InviteCodesController < BaseController
        def index
          codes = InviteCode.includes(:users).recent_first
          render json: codes.map { |c| serialize(c) }
        end

        def create
          max_uses = params[:max_uses]&.to_i || 1
          code = InviteCode.create!(max_uses: max_uses)
          render json: serialize(code), status: :created
        end

        def revoke
          code = InviteCode.find(params.expect(:id))
          code.revoke!
          render json: serialize(code)
        end

        private

        def serialize(code)
          {
            id: code.id,
            token: code.token,
            max_uses: code.max_uses,
            uses_count: code.uses_count,
            available: code.available?,
            revoked: code.revoked?,
            created_at: code.created_at,
            revoked_at: code.revoked_at,
            users: code.users.map { |u| { id: u.hashid, name: u.name, email: u.email } }
          }
        end
      end
    end
  end
end
