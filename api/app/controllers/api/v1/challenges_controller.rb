# frozen_string_literal: true

module Api
  module V1
    class ChallengesController < BaseController
      skip_before_action :authenticate_user!, only: %i[index show]

      CHALLENGE_TTL = 2.hours

      def index
        challenges = Challenge.visible.order(:category, :difficulty, :name)
        render json: ChallengeBlueprint.render_as_hash(challenges, current_user: current_user)
      end

      def show
        challenge = find_challenge!
        render json: ChallengeBlueprint.render_as_hash(challenge, view: :detail, current_user: current_user)
      end

      def start
        challenge = find_challenge!
        authorize challenge, :start?
        return render_env_unavailable unless orchestration_enabled?
        return render_session_active if active_session_for(challenge)

        session = build_session(challenge)
        ChallengeProvisionJob.perform_later(session.id)
        render json: { session: session_json(session) }, status: :created
      end

      def session
        challenge = find_challenge!
        authorize challenge, :session?
        active = active_session_for(challenge)
        render json: { session: active ? session_json(active) : nil }
      end

      def stop
        challenge = find_challenge!
        authorize challenge, :stop?

        active = active_session_for(challenge)
        if active
          destroy_container(active)
          active.terminate!
        end

        render json: { status: "stopped" }
      end

      def submit
        challenge = find_challenge!
        authorize challenge, :submit?

        correct = challenge.verify_flag(flag_param)
        already_solved = challenge.solved_by?(current_user)
        awarded = correct && !already_solved
        award_solve(challenge) if awarded

        render json: { correct: correct, already_solved: already_solved, xp_awarded: awarded }
      end

      private

      def find_challenge!
        Challenge.visible.find_by!(slug: params.expect(:slug))
      end

      def orchestration_enabled?
        ActiveModel::Type::Boolean.new.cast(ENV["CHALLENGE_ORCHESTRATION_ENABLED"])
      end

      def render_env_unavailable
        render json: {
          error: { code: "ENV_UNAVAILABLE", message: "Ambiente sob demanda ainda não disponível" }
        }, status: :service_unavailable
      end

      def render_session_active
        render json: {
          error: { code: "SESSION_ACTIVE", message: "Você já possui um ambiente ativo para este challenge" }
        }, status: :unprocessable_content
      end

      def active_session_for(challenge)
        current_user.challenge_sessions.active.find_by(challenge: challenge)
      end

      def build_session(challenge)
        current_user.challenge_sessions.create!(
          challenge: challenge,
          status: :provisioning,
          started_at: Time.current,
          expires_at: CHALLENGE_TTL.from_now,
          subdomain: "#{challenge.slug}-#{SecureRandom.hex(4)}"
        )
      end

      def destroy_container(session)
        return if session.container_id.blank?

        LabServerClient.new.destroy_challenge_container(session.container_id)
      rescue LabServerClient::RequestError, StandardError => e
        Rails.logger.error "[Challenge] Error destroying container #{session.container_id}: #{e.message}"
      end

      def award_solve(challenge)
        ChallengeSolve.create!(user: current_user, challenge: challenge, solved_at: Time.current)
        XpGrantJob.perform_later(current_user.id, :challenge_solve, challenge.xp_reward,
                                 source_type: "Challenge", source_id: challenge.id)
        challenge.increment!(:total_solves) # rubocop:disable Rails/SkipsModelValidations
      end

      def flag_param
        params.expect(:flag)
      end

      def session_json(session)
        {
          id: session.hashid,
          status: session.status,
          subdomain: session.subdomain,
          url: session.url,
          expires_at: session.expires_at
        }
      end
    end
  end
end
