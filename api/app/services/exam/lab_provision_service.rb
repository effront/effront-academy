# frozen_string_literal: true

module Exam
  class LabProvisionService
    EXAM_SUBNET_PREFIX = "10.14"

    attr_reader :attempt

    def initialize(attempt)
      @attempt = attempt
    end

    def call
      environment = find_environment
      subnet = assign_subnet
      lab_session = create_lab_session(environment, subnet)
      provision_containers(lab_session, environment)
      configure_vpn(subnet)
      lab_session
    end

    def destroy(lab_session)
      destroy_containers(lab_session)
      lab_session.update!(status: :stopped)
      Rails.logger.info("[EXAM_LAB] Destroyed lab session #{lab_session.id}")
    end

    def reset(lab_session)
      destroy_containers(lab_session)
      lab_session.update!(status: :provisioning)
      provision_containers(lab_session, lab_session.exam_environment)
      Rails.logger.info("[EXAM_LAB] Reset lab session #{lab_session.id}")
    end

    private

    def find_environment
      env = attempt.certification.exam_environments.active.first
      raise ServiceError, "Nenhum ambiente de exame ativo encontrado" unless env

      env
    end

    def assign_subnet
      user_octet = (attempt.user_id.hash.abs % 253) + 1
      "#{EXAM_SUBNET_PREFIX}.#{user_octet}.0/24"
    end

    def create_lab_session(environment, subnet)
      ExamLabSession.create!(
        exam_attempt: attempt,
        exam_environment: environment,
        target_subnet: subnet,
        target_ips: build_target_ips(environment, subnet),
        status: :provisioning,
        started_at: Time.current,
        expires_at: attempt.lab_expires_at
      )
    end

    def build_target_ips(environment, subnet)
      base = subnet.sub(%r{\.0/24\z}, "")
      (environment.target_apps || []).each_with_index.to_h do |app, idx|
        [app["name"] || "app_#{idx}", "#{base}.#{idx + 10}"]
      end
    end

    def provision_containers(lab_session, environment)
      response = lab_server_client.post("/api/v1/exam-labs", {
                                          session_id: lab_session.id,
                                          compose_file: environment.docker_compose_file,
                                          subnet: lab_session.target_subnet,
                                          target_ips: lab_session.target_ips,
                                          ram_limit_mb: environment.ram_limit_mb
                                        })

      lab_session.update!(
        status: :running,
        container_group_id: response["container_group_id"]
      )
    rescue StandardError => e
      Rails.logger.error("[EXAM_LAB] Provision failed for session #{lab_session.id}: #{e.message}")
      lab_session.update!(status: :failed)
      raise
    end

    def destroy_containers(lab_session)
      return if lab_session.container_group_id.blank?

      lab_server_client.delete("/api/v1/exam-labs/#{lab_session.container_group_id}")
    rescue StandardError => e
      Rails.logger.warn("[EXAM_LAB] Destroy request failed for group #{lab_session.container_group_id}: #{e.message}")
    end

    def configure_vpn(subnet)
      vpn = attempt.user.vpn_config
      return unless vpn

      lab_server_client.post("/api/v1/vpn/exam-route", {
                               public_key: vpn.public_key,
                               exam_subnet: subnet
                             })
    rescue StandardError => e
      Rails.logger.warn("[EXAM_LAB] VPN route config deferred for subnet #{subnet}: #{e.message}")
    end

    def lab_server_client
      @lab_server_client ||= lab_http_client
    end

    def lab_http_client
      base_url = ENV.fetch("LAB_SERVER_URL", "http://189.12.99.116:8080")
      token = ENV.fetch("LAB_SERVER_TOKEN", "")

      LabServerHttpClient.new(base_url: base_url, token: token)
    end
  end

  class LabServerHttpClient
    def initialize(base_url:, token:)
      @base_url = base_url
      @token = token
    end

    def post(path, body)
      uri = URI.join(@base_url, path)
      request = Net::HTTP::Post.new(uri)
      request["Content-Type"] = "application/json"
      request["Authorization"] = "Bearer #{@token}" if @token.present?
      request.body = body.to_json

      execute(uri, request)
    end

    def delete(path)
      uri = URI.join(@base_url, path)
      request = Net::HTTP::Delete.new(uri)
      request["Authorization"] = "Bearer #{@token}" if @token.present?

      execute(uri, request)
    end

    private

    def execute(uri, request)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == "https"
      http.open_timeout = 10
      http.read_timeout = 30

      response = http.request(request)

      unless response.is_a?(Net::HTTPSuccess)
        raise ServiceError, "Lab server responded with #{response.code}: #{response.body}"
      end

      JSON.parse(response.body)
    rescue JSON::ParserError
      {}
    end
  end
end
