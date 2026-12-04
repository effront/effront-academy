# frozen_string_literal: true

module Api
  module V1
    class XpEventsController < BaseController
      def index
        events = current_user.xp_events.recent.limit(50)
        render json: XpEventBlueprint.render(events)
      end
    end
  end
end
