# frozen_string_literal: true

module Api
  module V1
    class ContentPacksController < BaseController
      skip_before_action :authenticate_user!, only: %i[index show]

      def index
        packs = ContentPack.visible.order(:name)
        render json: packs.map { |pack| catalog_entry(pack) }
      end

      def show
        pack = ContentPack.visible.find_by_hashid!(params.expect(:id))
        render json: catalog_entry(pack, detail: true)
      end

      private

      def catalog_entry(pack, detail: false)
        view = detail ? :detail : :default
        ContentPackBlueprint.render_as_hash(pack, view: view).merge(
          accessible: Entitlements::AccessChecker.can_access?(user: current_user, record: pack)
        )
      end
    end
  end
end
