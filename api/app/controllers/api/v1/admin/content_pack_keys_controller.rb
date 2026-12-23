# frozen_string_literal: true

module Api
  module V1
    module Admin
      class ContentPackKeysController < BaseController
        def index
          authorize ContentPackKey
          keys = ContentPackKey.order(created_at: :desc)
          render json: ContentPackKeyBlueprint.render(keys)
        end

        def create
          authorize ContentPackKey
          key = ContentPackKey.create!(key_params.merge(created_by: current_user))
          AuditEvent.record(action: "content_pack_key.created", user: current_user, auditable: key,
                            metadata: { fingerprint: key.fingerprint })
          render json: ContentPackKeyBlueprint.render(key), status: :created
        end

        def revoke
          key = ContentPackKey.find_by_hashid!(params.expect(:id))
          authorize key, :revoke?
          key.revoke!
          AuditEvent.record(action: "content_pack_key.revoked", user: current_user, auditable: key,
                            metadata: { fingerprint: key.fingerprint })
          render json: ContentPackKeyBlueprint.render(key)
        end

        private

        def key_params
          params.expect(content_pack_key: %i[name public_key owner_email])
        end
      end
    end
  end
end
