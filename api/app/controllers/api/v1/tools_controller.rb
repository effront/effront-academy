# frozen_string_literal: true

module Api
  module V1
    class ToolsController < BaseController
      skip_before_action :authenticate_user!
      skip_before_action :validate_session_token!

      def release
        repo, cache_key = resolve_tool
        return head(:not_found) unless repo

        data = Rails.cache.fetch(cache_key, expires_in: 1.hour) do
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

      def resolve_tool
        {
          "ohmz" => ["effront/OhmZ", "tool_release_ohmz"],
          "zatchbuster" => ["effront/ZatchBuster", "tool_release_zatchbuster"],
          "anarcry" => ["effront/anarcry", "tool_release_anarcry"],
          "bullet-vpn" => ["bulletdev/bullet-vpn", "tool_release_bullet_vpn"]
        }[params[:tool]]
      end

      # nosemgrep: ssrf - repo arg comes from hardcoded allowlist in resolve_tool, not user input
      def fetch_github_release(repo)
        uri = URI("https://api.github.com/repos/#{repo}/releases/latest")
        req = Net::HTTP::Get.new(uri)
        req["Accept"] = "application/vnd.github+json"
        req["User-Agent"] = "effront-academy-api"

        resp = Net::HTTP.start(
          uri.hostname, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 5
        ) { |http| http.request(req) }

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
