# frozen_string_literal: true

module Api
  module V1
    class ChallengesController < BaseController
      skip_before_action :authenticate_user!, only: %i[index show]

      CHALLENGE_TTL = 2.hours

      def index
        challenges = Challenge.visible.order(:category, :difficulty, :name)
        render json: ChallengeBlueprint.render_as_hash(challenges)
      end

      def show
        challenge = find_challenge!
        render json: ChallengeBlueprint.render_as_hash(challenge, view: :detail)
      end

      # Stub: ainda nao orquestra container. Retorna um alvo efemero simulado
      # (subdominio + url + expiracao) para destravar o fluxo de frontend.
      # A provisao real sera feita por um job dedicado numa etapa posterior.
      def start
        challenge = find_challenge!
        authorize challenge, :start?

        subdomain = "#{challenge.slug}-#{SecureRandom.hex(4)}"
        render json: {
          subdomain: subdomain,
          url: "https://#{subdomain}.challenges.effront.gg",
          expires_at: CHALLENGE_TTL.from_now,
          stub: true
        }, status: :created
      end

      # Stub: encerramento simulado, sem orquestracao real de container.
      def stop
        challenge = find_challenge!
        authorize challenge, :stop?

        render json: { status: "stopped", stub: true }
      end

      private

      def find_challenge!
        Challenge.visible.find_by!(slug: params.expect(:slug))
      end
    end
  end
end
