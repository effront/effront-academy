# frozen_string_literal: true

module Api
  module V1
    module Admin
      class WaitlistEntriesController < BaseController
        def index
          entries = WaitlistEntry.includes(:invite_code).recent_first
          entries = entries.where(status: params[:status]) if WaitlistEntry.statuses.key?(params[:status])
          render json: entries.map { |e| serialize(e) }
        end

        # Gera um convite de uso unico pra entrada e marca como convidada. Devolve
        # o token pro admin repassar a pessoa (o envio por e-mail fica pra depois).
        def invite
          entry = WaitlistEntry.find(params.expect(:id))
          was_pending = entry.pending?
          entry.invite!
          # So manda o convite por e-mail na transicao (nao reenvia se ja convidada).
          WaitlistMailer.invitation(entry).deliver_later if was_pending
          render json: serialize(entry.reload)
        end

        def reject
          entry = WaitlistEntry.find(params.expect(:id))
          entry.reject!
          render json: serialize(entry)
        end

        private

        def serialize(entry)
          {
            id: entry.id,
            email: entry.email,
            source: entry.source,
            experience_level: entry.experience_level,
            status: entry.status,
            invite_token: entry.invite_code&.token,
            invited_at: entry.invited_at,
            consent_at: entry.consent_at,
            created_at: entry.created_at
          }
        end
      end
    end
  end
end
