# frozen_string_literal: true

module Exam
  class StartService
    attr_reader :user, :voucher

    def initialize(user, voucher)
      @user = user
      @voucher = voucher
    end

    def call
      validate!
      attempt = create_attempt
      create_flags(attempt)
      voucher.update!(
        status: :redeemed,
        redeemed_at: voucher.redeemed_at || Time.current,
        attempts_used: voucher.attempts_used + 1
      )
      ExamLabProvisionJob.perform_later(attempt.id)
      record_audit_event(attempt)
      ExamMailer.exam_started(user, attempt).deliver_later
      attempt
    end

    private

    def validate!
      raise ServiceError, "Voucher não disponível" unless voucher.available?
      raise ServiceError, "Voucher não pertence a este usuário" unless voucher.user_id == user.id

      check_required_path
      check_active_attempt
    end

    def check_required_path
      required_path = voucher.certification.required_path
      return unless required_path

      progress = Learning::ProgressCalculator.call(user, required_path)
      raise ServiceError, "Trilha obrigatória não concluída" unless progress[:completed_path]
    end

    def check_active_attempt
      active = ExamAttempt.where(user: user, certification: voucher.certification)
                          .exists?(status: %i[pending active lab_completed report_submitted])
      raise ServiceError, "Já existe uma tentativa ativa" if active
    end

    def create_attempt
      certification = voucher.certification
      now = Time.current

      ExamAttempt.create!(
        user: user,
        certification: certification,
        exam_voucher: voucher,
        attempt_number: voucher.attempts_used + 1,
        status: :active,
        started_at: now,
        lab_expires_at: now + certification.exam_duration_days.days,
        report_deadline: now + (certification.exam_duration_days + certification.report_deadline_days).days,
        engagement_letter: generate_engagement_letter(certification, now)
      )
    end

    def create_flags(attempt)
      env = attempt.certification.exam_environments.active.first
      return unless env

      env.flags.each do |flag_def|
        flag_value = Digest::SHA256.hexdigest("#{attempt.id}-#{flag_def['label']}-#{user.id}")
        ExamFlag.create!(
          exam_attempt: attempt,
          flag_hash: Digest::SHA256.hexdigest(flag_value),
          label: flag_def["label"],
          points: flag_def["points"] || 10,
          order_position: flag_def["order"] || 0
        )
      end
    end

    def generate_engagement_letter(certification, started_at)
      env = certification.exam_environments.active.first
      apps_list = build_apps_list(env)
      lab_deadline = started_at + certification.exam_duration_days.days
      report_deadline = started_at + (certification.exam_duration_days + certification.report_deadline_days).days

      <<~LETTER
        # Carta de Engajamento - #{certification.abbreviation} Exam

        **Candidato**: #{user.name}
        **Data de início**: #{started_at.strftime('%d/%m/%Y %H:%M')}
        **Prazo do lab**: #{lab_deadline.strftime('%d/%m/%Y %H:%M')}
        **Prazo do relatório**: #{report_deadline.strftime('%d/%m/%Y %H:%M')}

        ## Escopo

        Você foi contratado para realizar um teste de penetração em aplicações web de uma organização fictícia.

        #{apps_list}

        ## Objetivos

        1. Identificar vulnerabilidades de segurança nas aplicações do escopo
        2. Explorar as vulnerabilidades para demonstrar impacto
        3. Submeter as flags encontradas no painel do exame
        4. Produzir relatório profissional documentando todos os achados

        ## Regras

        - Apenas ataques contra as aplicações do escopo
        - Não realizar ataques de negação de serviço (DoS)
        - Não acessar ou atacar infraestrutura fora do escopo
        - Flags devem ser submetidas no painel do exame
        - O relatório deve seguir o template fornecido

        ## Critérios de aprovação

        - Mínimo de #{certification.passing_score}% das flags submetidas
        - Relatório profissional com descrição, evidências e remediação
        - Relatório entregue dentro do prazo
      LETTER
    end

    def record_audit_event(attempt)
      AuditEvent.record(
        action: "exam.started",
        user: user,
        auditable: attempt,
        metadata: {
          certification_slug: voucher.certification.slug,
          attempt_number: attempt.attempt_number,
          voucher_code: voucher.code
        }
      )
    end

    def build_apps_list(env)
      return "" unless env

      (env.target_apps || []).map { |a| "- #{a['name']}: #{a['description']}" }.join("\n")
    end
  end
end
