# frozen_string_literal: true

class XpGrantJob < ApplicationJob
  queue_as :default

  def perform(user_id, event_type, points, source_type: nil, source_id: nil)
    user = User.find(user_id)

    if source_type.present? && source_id.present? && XpEvent.exists?(user: user, event_type: event_type,
                                                                     source_type: source_type, source_id: source_id)
      return
    end

    XpEvent.create!(
      user: user,
      event_type: event_type,
      points: points,
      source_type: source_type,
      source_id: source_id
    )
  end
end
