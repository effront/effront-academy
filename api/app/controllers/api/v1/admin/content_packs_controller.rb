# frozen_string_literal: true

module Api
  module V1
    module Admin
      class ContentPacksController < BaseController
        def index
          packs = ContentPack.order(:name)
          authorize ContentPack
          render json: ContentPackBlueprint.render(packs)
        end

        def show
          pack = find_pack
          authorize pack
          render json: ContentPackBlueprint.render(pack, view: :detail)
        end

        def create
          authorize ContentPack
          pack = ContentPack.create!(pack_params)
          AuditEvent.record(action: "content_pack.created", user: current_user, auditable: pack,
                            metadata: { slug: pack.slug })
          render json: ContentPackBlueprint.render(pack), status: :created
        end

        def update
          pack = find_pack
          authorize pack
          pack.update!(pack_params)
          render json: ContentPackBlueprint.render(pack)
        end

        def destroy
          pack = find_pack
          authorize pack
          pack.destroy!
          head :no_content
        end

        private

        def find_pack
          ContentPack.find_by_hashid!(params.expect(:id))
        end

        def pack_params
          params.expect(content_pack: %i[slug name description author access_level status])
        end
      end
    end
  end
end
