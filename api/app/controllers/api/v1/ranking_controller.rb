# frozen_string_literal: true

module Api
  module V1
    class RankingController < BaseController
      skip_before_action :authenticate_user!, only: [:index]
      before_action :authenticate_user!, only: [:me]

      def index
        period = params[:period]&.to_sym || :all_time
        entries = build_ranking(period)

        render json: entries
      end

      def me
        period = params[:period]&.to_sym || :all_time
        all_entries = build_ranking(period, limit: nil)
        total_users = User.where.not(confirmed_at: nil).count

        my_entry = all_entries.find { |e| e[:id] == current_user.hashid }

        if my_entry
          position = my_entry[:rank]
          percentile = ((1.0 - (position.to_f / total_users)) * 100).round(1)
          percentile = [percentile, 0.1].max

          render json: {
            rank: position,
            total_xp: my_entry[:total_xp],
            level: my_entry[:level],
            total_users: total_users,
            percentile: percentile,
            top_percent: (position.to_f / total_users * 100).round(1)
          }
        else
          render json: {
            rank: nil,
            total_xp: 0,
            level: 0,
            total_users: total_users,
            percentile: 0,
            top_percent: 100
          }
        end
      end

      private

      def build_ranking(period, limit: 50)
        scope = User.where.not(confirmed_at: nil)
                    .joins(:xp_events)

        scope = apply_period_filter(scope, period)

        scope = scope.group("users.id")
                     .select(
                       "users.id, users.name, users.username, users.avatar_url, " \
                       "SUM(xp_events.points) as total_xp"
                     )
                     .order(total_xp: :desc)

        scope = scope.limit(limit) if limit

        scope.each_with_index.map do |u, i|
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
      end

      def apply_period_filter(scope, period)
        case period
        when :weekly
          scope.where(xp_events: { created_at: 7.days.ago.beginning_of_day.. })
        when :monthly
          scope.where(xp_events: { created_at: 30.days.ago.beginning_of_day.. })
        else
          scope
        end
      end
    end
  end
end
