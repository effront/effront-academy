# frozen_string_literal: true

module Api
  module V1
    class ToolsController < BaseController
      skip_before_action :authenticate_user!
      skip_before_action :validate_session_token!

      ALLOWED_REPOS = {
        "ohmz" => "effront/OhmZ",
        "bullet-vpn" => "bulletdev/bullet-vpn"
      }.freeze

      def release
        repo = ALLOWED_REPOS[params[:tool]]
        return head(:not_found) unless repo

        data = Rails.cache.fetch("tool_release_#{params[:tool]}", expires_in: 1.hour) do
          fetch_github_release(repo)
        end

        if data
          render json: data
        else
          render json: { error: { code: "UPSTREAM_ERROR", message: "Could not fetch release" } },
                 status: :service_unavailable
        end
      end

      private

      def fetch_github_release(repo)
        uri = URI("https://api.github.com/repos/#{repo}/releases/latest")
        req = Net::HTTP::Get.new(uri)
        req["Accept"] = "application/vnd.github+json"
        req["User-Agent"] = "effront-academy-api"

        resp = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 5) do |http|
          http.request(req)
        end

        return nil unless resp.is_a?(Net::HTTPSuccess)

        payload = JSON.parse(resp.body)
        {
          tag_name: payload["tag_name"],
          assets: payload.fetch("assets", []).map do |a|
            { name: a["name"], browser_download_url: a["browser_download_url"] }
          end
        }
      rescue StandardError
        nil
      end
    end
  end
end
