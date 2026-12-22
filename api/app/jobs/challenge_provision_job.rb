# frozen_string_literal: true

class ChallengeProvisionJob < ApplicationJob
  queue_as :labs

  retry_on StandardError, wait: 5.seconds, attempts: 3 do |job, error|
    session = ChallengeSession.find_by(id: job.arguments.first)
    session&.fail! if session&.provisioning?
    Rails.logger.error "[ChallengeProvision] Failed after retries for session #{job.arguments.first}: #{error.message}"
  end

  def perform(session_id)
    session = ChallengeSession.find_by(id: session_id)
    return if session.nil? || !session.provisioning?

    challenge = session.challenge
    ttl_seconds = (session.expires_at - Time.current).to_i

    response = LabServerClient.new.create_challenge_container(
      slug: challenge.slug,
      image: challenge.docker_image,
      port: challenge.exposed_port,
      ttl_seconds: ttl_seconds
    )

    session.update!(
      status: :running,
      container_id: response["container_id"],
      subdomain: response["subdomain"],
      url: response["url"]
    )
  end
end
