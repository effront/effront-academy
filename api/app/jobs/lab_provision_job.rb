# frozen_string_literal: true

class LabProvisionJob < ApplicationJob
  queue_as :labs

  retry_on StandardError, wait: 5.seconds, attempts: 3 do |job, error|
    session = LabSession.find_by(id: job.arguments.first)
    session&.fail! if session&.provisioning?
    Rails.logger.error "[LabProvision] Failed after retries for session #{job.arguments.first}: #{error.message}"
  end

  def perform(session_id)
    session = LabSession.find_by(id: session_id)
    return if session.nil? || !session.provisioning?

    template = session.lab_template
    vpn = session.user.vpn_config
    subnet = vpn.assigned_ip.split(".")[2].to_i

    response = LabServerClient.new.create_session(
      user_id: subnet,
      template_image: template.resolved_image,
      template_ram: template.ram_limit,
      template_ports: template.exposed_ports,
      public_key: vpn.public_key,
      target_ip: session.target_ip,
      read_only: template.read_only,
      tmpfs_mounts: template.tmpfs_mounts,
      cap_add: template.cap_add,
      attacker_image: template.attacker_image,
      attacker_ram: template.attacker_ram,
      allow_privilege_escalation: template.allow_privilege_escalation,
      target_env: challenge_env(session)
    )

    session.update!(
      status: :running,
      container_id: response["container_id"]
    )
  end

  private

  # Para labs de cracking por sessao, injeta os hashes daquela sessao no alvo via
  # LAB_HASHES (so usuario:md5, nunca o plaintext). Demais labs vao sem target_env.
  def challenge_env(session)
    return nil unless session.cracking_challenge?

    { "LAB_HASHES" => session.challenge_hashes_env }
  end
end
