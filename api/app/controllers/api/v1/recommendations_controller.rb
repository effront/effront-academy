# frozen_string_literal: true

module Api
  module V1
    class RecommendationsController < BaseController
      def index
        render json: Learning::RecommendationService.call(current_user)
      end
    end
  end
end
