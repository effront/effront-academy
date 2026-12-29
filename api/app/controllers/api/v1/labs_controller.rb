# frozen_string_literal: true

module Api
  module V1
    class LabsController < BaseController
      skip_before_action :authenticate_user!, only: %i[templates filters]

      MAX_SUBNET = 254

      def templates
        templates = LabTemplate.order(:difficulty, :name)
        render json: {
          templates: templates.map { |t| template_json(t) }
        }
      end

      def filters
        templates = LabTemplate.all
        render json: {
          tags: distinct_values(templates, :tags),
          technologies: distinct_values(templates, :technologies),
          difficulties: LabTemplate::DIFFICULTIES,
          categories: templates.where.not(category: nil).distinct.pluck(:category).compact.sort
        }
      end

      def show
        session = find_user_session!(params.expect(:id))
        render json: { session: session_json(session) }
      end

      # Grant consumido pelo proxy websocket do Nitro: devolve o subnet do agente
      # e o box do terminal real so se o usuario e dono da sessao, ela esta ativa e
      # a flag esta ligada. box "auto" = o agente escolhe atacante (recon) se existir,
      # senao o target (privesc).
      def terminal
        return render_terminal_unavailable unless weblab_terminal_enabled?

        session = find_user_session!(params.expect(:id))

        unless session.running?
          return render json: {
            error: { code: "NOT_RUNNING", message: "Sessão não está ativa" }
          }, status: :unprocessable_content
        end

        vpn = current_user.vpn_config
        if vpn.blank?
          return render json: {
            error: { code: "NO_SLOT", message: "Lab sem slot de rede alocado" }
          }, status: :unprocessable_content
        end

        template = session.lab_template
        render json: {
          user_id: vpn.assigned_ip.split(".")[2].to_i,
          box: template.terminal_box,
          user: template.shell_user
        }.compact
      end

      def create
        template = LabTemplate.find_by_hashid!(params.expect(:template_id))

        unless Entitlements::AccessChecker.can_access?(user: current_user, record: template)
          return render json: {
            error: { code: "FORBIDDEN", message: "Seu plano nao da acesso a este laboratorio" }
          }, status: :forbidden
        end

        if current_user.vpn_config.blank?
          return render json: {
            error: { code: "VPN_REQUIRED", message: "Configure sua VPN antes de iniciar um lab" }
          }, status: :unprocessable_content
        end

        if over_session_limit?
          return render json: {
            error: { code: "SESSION_LIMIT", message: session_limit_message }
          }, status: :unprocessable_content
        end

        subnet = current_user.vpn_config.assigned_ip.split(".")[2].to_i
        target_octet = rand(2..254)

        session = current_user.lab_sessions.create!(
          lab_template: template,
          lesson_id: resolve_lesson_id,
          status: :provisioning,
          started_at: Time.current,
          expires_at: 1.hour.from_now,
          server_region: "sa-east-1",
          target_ip: "10.13.#{subnet}.#{target_octet}"
        )

        assign_session_challenge(session, template)

        LabProvisionJob.perform_later(session.id)

        render json: { session: session_json(session) }, status: :created
      end

      def active
        sessions = current_user.lab_sessions.active.includes(:lab_template)
        render json: {
          sessions: sessions.map { |s| session_json(s) }
        }
      end

      def extend_time
        session = find_user_session!(params.expect(:id))

        unless session.running?
          return render json: {
            error: { code: "NOT_RUNNING", message: "Sessão não está ativa" }
          }, status: :unprocessable_content
        end

        unless session.extend_time!
          return render json: {
            error: {
              code: "LIMIT_REACHED",
              message: "Limite de #{LabSession::MAX_DURATION_HOURS} horas por sessão atingido"
            }
          }, status: :unprocessable_content
        end

        render json: { session: session_json(session) }
      end

      def destroy
        session = find_user_session!(params.expect(:id))

        unless session.provisioning? || session.running?
          return render json: {
            error: { code: "NOT_ACTIVE", message: "Sessão já foi encerrada" }
          }, status: :unprocessable_content
        end

        session.terminate!
        render json: { session: session_json(session) }
      end

      def vpn_setup
        current_user.reload_vpn_config
        if current_user.vpn_config.present?
          return render json: {
            vpn: vpn_json(current_user.vpn_config),
            config: sanitize_vpn_config(current_user.vpn_config),
            filename: "effront-labs.conf"
          }
        end

        keypair = generate_wireguard_keypair
        subnet = next_available_subnet
        assigned_ip = "10.13.#{subnet}.1"
        config_data = build_vpn_config(keypair[:private_key], assigned_ip)

        vpn = current_user.create_vpn_config!(
          public_key: keypair[:public_key],
          private_key_encrypted: keypair[:private_key],
          assigned_ip: assigned_ip,
          config_data: config_data
        )

        begin
          register_wireguard_peer(keypair[:public_key], subnet)
        rescue LabServerClient::RequestError, StandardError => e
          Rails.logger.warn "[VPN Setup] Peer registration deferred: #{e.message}"
        end

        render json: {
          vpn: vpn_json(vpn),
          config: config_data,
          filename: "effront-labs.conf"
        }, status: :created
      rescue ActiveRecord::RecordNotUnique
        retry if (retries = (retries || 0) + 1) <= 3
        render json: {
          error: { code: "VPN_CONFLICT", message: "Erro ao gerar VPN, tente novamente" }
        }, status: :conflict
      end

      def vpn_config
        vpn = current_user.vpn_config

        unless vpn
          return render json: {
            error: { code: "NO_VPN", message: "Configure sua VPN primeiro" }
          }, status: :not_found
        end

        render json: {
          config: sanitize_vpn_config(vpn),
          filename: "effront-labs.conf"
        }
      end

      def vpn_status
        vpn = current_user.vpn_config
        render json: {
          configured: vpn.present?,
          active: vpn&.active || false,
          assigned_ip: vpn&.assigned_ip
        }
      end

      private

      def weblab_terminal_enabled?
        ActiveModel::Type::Boolean.new.cast(ENV["WEBLAB_TERMINAL_ENABLED"])
      end

      def render_terminal_unavailable
        render json: {
          error: { code: "TERMINAL_DISABLED", message: "Terminal real indisponível neste ambiente" }
        }, status: :service_unavailable
      end

      def find_user_session!(hashid)
        current_user.lab_sessions.find_by_hashid!(hashid)
      end

      def distinct_values(scope, column)
        scope.pluck(column).flatten.compact.uniq.sort
      end

      def template_json(t)
        {
          id: t.hashid,
          name: t.name,
          docker_image: t.docker_image,
          ram_limit: t.ram_limit,
          exposed_ports: t.exposed_ports,
          description: t.description,
          difficulty: t.difficulty,
          category: t.category,
          tags: t.tags,
          technologies: t.technologies,
          xp_reward: t.xp_reward,
          total_solves: t.total_solves,
          released_at: t.released_at,
          banner: t.banner,
          learning_objectives: t.learning_objectives,
          lab_info: t.lab_info,
          story: t.story
        }
      end

      def session_json(s)
        {
          id: s.hashid,
          template: {
            id: s.lab_template.hashid,
            name: s.lab_template.name,
            exposed_ports: s.lab_template.exposed_ports
          },
          target_ip: s.target_ip,
          status: s.status,
          started_at: s.started_at,
          expires_at: s.expires_at,
          server_region: s.server_region,
          server_time: Time.current,
          vpn_connected: vpn_connected?(s),
          extendable: s.extendable?,
          max_duration_hours: LabSession::MAX_DURATION_HOURS,
          terminal_box: s.lab_template.terminal_box,
          shell_user: s.lab_template.shell_user
        }
      end

      def vpn_connected?(session)
        return false unless session.running?
        return false if session.target_ip.blank?

        session.user.vpn_config&.active == true
      end

      def vpn_json(vpn)
        {
          id: vpn.hashid,
          assigned_ip: vpn.assigned_ip,
          active: vpn.active,
          created_at: vpn.created_at
        }
      end

      def over_session_limit?
        active_count = current_user.lab_sessions.active.count
        active_count >= max_sessions
      end

      def max_sessions
        case current_user.tier
        when "complete" then 3
        when "essential" then 2
        else 1
        end
      end

      def session_limit_message
        limit = max_sessions
        "Limite de #{limit} lab(s) simultâneo(s) atingido. Encerre um lab ativo antes de iniciar outro."
      end

      def resolve_lesson_id
        return nil if params[:lesson_id].blank?

        Lesson.find_by_hashid(params[:lesson_id])&.id
      end

      # Labs com desafio por sessao (ex.: cracking anti-cola) ganham um gabarito
      # unico, gerado a partir do id da sessao. Os demais ficam com challenge {}.
      def assign_session_challenge(session, template)
        info = template.lab_info
        return unless info.is_a?(Hash) && info["challenge_kind"] == Learning::CrackingChallenge::KIND

        session.update!(challenge: Learning::CrackingChallenge.generate(session_id: session.id))
      end

      def next_available_subnet
        last = VpnConfig.order(created_at: :desc).lock.first
        last_num = last ? last.assigned_ip.split(".")[2].to_i : 0
        next_num = last_num + 1

        if next_num > MAX_SUBNET
          taken = VpnConfig.pluck(:assigned_ip).to_set { |ip| ip.split(".")[2].to_i }
          next_num = (1..MAX_SUBNET).find { |n| taken.exclude?(n) }
          raise "No available subnets" unless next_num
        end

        next_num
      end

      def generate_wireguard_keypair
        key = OpenSSL::PKey.generate_key("X25519")
        {
          private_key: Base64.strict_encode64(key.raw_private_key),
          public_key: Base64.strict_encode64(key.raw_public_key)
        }
      end

      def register_wireguard_peer(public_key, user_id)
        LabServerClient.new.add_peer(public_key: public_key, user_id: user_id)
      end

      def build_vpn_config(private_key, assigned_ip)
        server_pubkey = ENV.fetch("WIREGUARD_SERVER_PUBLIC_KEY", "PLACEHOLDER_SERVER_PUBLIC_KEY")
        endpoint = ENV.fetch("WIREGUARD_ENDPOINT", "labs.effront.gg:51820")
        subnet = assigned_ip.split(".")[2]

        <<~CONF
          [Interface]
          PrivateKey = #{private_key}
          Address = #{assigned_ip}/32

          [Peer]
          PublicKey = #{server_pubkey}
          Endpoint = #{endpoint}
          AllowedIPs = 10.13.#{subnet}.0/24
          PersistentKeepalive = 25
        CONF
      end

      def sanitize_vpn_config(vpn)
        subnet = vpn.assigned_ip.split(".")[2]
        config = vpn.config_data
        config = config.gsub("AllowedIPs = 10.13.0.0/16", "AllowedIPs = 10.13.#{subnet}.0/24")
        config = config.gsub(/^\s*ListenPort\s*=\s*\d+\n/, "")
        config.gsub(/^\s*DNS\s*=\s*[^\n]+\n/, "")
      end
    end
  end
end
