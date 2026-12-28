# frozen_string_literal: true

module Api
  module V1
    # Endpoint PUBLICO (sem auth) da lista de espera. Captura o lead que chegou
    # sem convite. Protecoes: honeypot contra bot, consentimento obrigatorio e
    # resposta sempre generica (nunca revela se o e-mail ja estava na lista, pra
    # nao virar oraculo de enumeracao). O rate limit fica no Rack::Attack.
    class WaitlistController < ActionController::API
      include ForceJson

      GENERIC_MESSAGE = "Pronto, você está na lista de espera. " \
                        "A gente avisa por e-mail assim que abrir vaga."

      def create
        # Bot que preencheu o campo-armadilha: finge sucesso e nao grava nada.
        return render_ok if honeypot_tripped?

        unless consent_given?
          return render_error("CONSENT_REQUIRED",
                              "É preciso aceitar o aviso por e-mail para entrar na lista")
        end

        entry = WaitlistEntry.new(entry_params.merge(consent_at: Time.current))

        if entry.save
          notify_new_entry(entry)
          render_ok
        elsif entry.errors.of_kind?(:email, :taken)
          # E-mail ja na lista: mesma resposta, nao revela que existe nem reenvia
          # confirmacao (anti-enumeracao).
          render_ok
        else
          render_error("VALIDATION_ERROR", entry.errors.full_messages.to_sentence)
        end
      rescue ActiveRecord::RecordNotUnique
        # Corrida entre a checagem e o indice unico: trata como ja inscrito.
        render_ok
      end

      private

      def notify_new_entry(entry)
        WaitlistMailer.confirmation(entry).deliver_later
        WaitlistMailer.new_lead(entry).deliver_later if ENV["LEADS_NOTIFY_TO"].present?
        WaitlistAudienceSyncJob.perform_later(entry.id) if ResendAudienceClient.configured?
      end

      def entry_params
        params.expect(waitlist: %i[email source experience_level])
      end

      def honeypot_tripped?
        params.dig(:waitlist, :website).present?
      end

      def consent_given?
        ActiveModel::Type::Boolean.new.cast(params.dig(:waitlist, :consent))
      end

      def render_ok
        render json: { message: GENERIC_MESSAGE }, status: :created
      end

      def render_error(code, message, status = :unprocessable_content)
        render json: { error: { code: code, message: message } }, status: status
      end
    end
  end
end
