# frozen_string_literal: true

module Api
  module V1
    class RankingController < BaseController
      skip_before_action :authenticate_user!

      def index
        users_with_xp = User.where.not(confirmed_at: nil)
                            .joins(:xp_events)
                            .group("users.id")
                            .select(
                              "users.id, users.name, users.username, users.avatar_url, " \
                              "SUM(xp_events.points) as total_xp"
                            )
                            .order(total_xp: :desc)
                            .limit(50)

        result = users_with_xp.each_with_index.map do |u, i|
          {
            id: u.hashid,
            name: u.name,
            username: u.username,
            avatar_url: u.avatar_url,
            total_xp: u.total_xp.to_i,
            level: u.total_xp.to_i / 1000,
            rank: i + 1
          }
        end

        render json: result
      end
    end
  end
end
