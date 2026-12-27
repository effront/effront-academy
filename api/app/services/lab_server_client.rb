# frozen_string_literal: true

class LabServerClient
  class RequestError < StandardError; end

  def self.request(method, path, body = nil)
    new.request(method, path, body)
  end

  def request(method, path, body = nil)
    uri = URI("#{base_url}#{path}")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == "https"
    http.open_timeout = 5
    http.read_timeout = 30

    req = build_request(method, uri.path, body)
    response = http.request(req)

    raise RequestError, "Lab server error (#{response.code}): #{response.body}" unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(response.body)
  end

  def generate_keypair
    request(:post, "/api/wireguard/keypair")
  end

  def add_peer(public_key:, user_id:)
    request(:post, "/api/wireguard/peers", { public_key: public_key, user_id: user_id })
  end

  def remove_peer_by_user(user_id:)
    request(:delete, "/api/wireguard/peers/#{user_id}")
  end

  def create_session(user_id:, template_image:, template_ram:, template_ports:, public_key:, target_ip: nil,
                     read_only: nil, tmpfs_mounts: nil, cap_add: nil, attacker_image: nil, attacker_ram: nil,
                     allow_privilege_escalation: nil, target_env: nil)
    request(:post, "/api/sessions", {
      user_id: user_id,
      template_image: template_image,
      template_ram: template_ram,
      template_ports: template_ports,
      public_key: public_key,
      target_ip: target_ip,
      read_only: read_only,
      tmpfs_mounts: tmpfs_mounts,
      cap_add: cap_add,
      attacker_image: attacker_image,
      attacker_ram: attacker_ram,
      allow_privilege_escalation: allow_privilege_escalation,
      target_env: target_env
    }.compact)
  end

  def extend_session(user_id, hours: 1)
    request(:post, "/api/sessions/#{user_id}/extend", { hours: hours })
  end

  def destroy_session(user_id)
    request(:delete, "/api/sessions/#{user_id}")
  end

  def session_status(user_id)
    request(:get, "/api/sessions/#{user_id}")
  end

  def create_challenge_container(slug:, image:, port:, ttl_seconds:)
    body = { slug: slug, image: image, port: port, ttl_seconds: ttl_seconds }
    request(:post, "/challenges", body)
  end

  def destroy_challenge_container(container_id)
    request(:delete, "/challenges/#{container_id}")
  end

  private

  def base_url
    url = ENV.fetch("LAB_SERVER_URL")
    if Rails.env.production? && url.start_with?("http://")
      Rails.logger.warn(
        "[LabServerClient] SECURITY: LAB_SERVER_URL uses plain HTTP. " \
        "Bearer token is transmitted in cleartext. Use HTTPS in production."
      )
    end
    url
  end

  def auth_headers
    {
      "Authorization" => "Bearer #{ENV.fetch('LAB_SERVER_TOKEN')}",
      "Content-Type" => "application/json"
    }
  end

  def build_request(method, path, body)
    klass = case method
            when :post then Net::HTTP::Post
            when :delete then Net::HTTP::Delete
            when :get then Net::HTTP::Get
            when :put then Net::HTTP::Put
            end

    req = klass.new(path, auth_headers)
    req.body = body.to_json if body && method != :get
    req
  end
end
