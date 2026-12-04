# frozen_string_literal: true

module Api
  module V1
    module Admin
      class AuditEventsController < BaseController
        def index
          events = AuditEvent.recent.includes(:user).limit(100)
          render json: events.as_json(include: { user: { only: %i[id email name] } })
        end
      end
    end
  end
end
