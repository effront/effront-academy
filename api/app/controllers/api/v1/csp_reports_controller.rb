# frozen_string_literal: true

module Api
  module V1
    # Coletor de violacoes de Content-Security-Policy.
    #
    # Publico por natureza: o navegador envia os relatorios sem sessao, entao
    # herdamos de ActionController::API (mesmo padrao de WebhooksController e
    # HealthController), sem authenticate_user!. O corpo chega como
    # application/csp-report (CSP nivel 2) ou application/reports+json
    # (Reporting API), por isso lemos o corpo cru e tratamos ambos os formatos.
    # So loga, nao persiste em banco, e sempre responde 204.
    class CspReportsController < ActionController::API
      skip_before_action :verify_authenticity_token, raise: false

      # POST /api/v1/csp_reports
      def create
        reports = parse_reports(request.body.read)
        reports.each { |report| log_violation(report) }
        head :no_content
      rescue StandardError => e
        # Nunca devolver 500 para um coletor de telemetria: apenas registra.
        Rails.logger.warn("[CSP] relatorio ignorado: #{e.class}: #{e.message}")
        head :no_content
      end

      private

      # Normaliza os dois formatos para uma lista de hashes de violacao.
      def parse_reports(raw)
        return [] if raw.blank?

        parsed = JSON.parse(raw)

        case parsed
        when Array
          # Reporting API: [{ "type": "csp-violation", "body": { ... } }, ...]
          parsed.filter_map { |entry| entry.is_a?(Hash) ? (entry["body"] || entry) : nil }
        when Hash
          # CSP nivel 2: { "csp-report": { ... } }
          [parsed["csp-report"] || parsed]
        else
          []
        end
      end

      def log_violation(report)
        return unless report.is_a?(Hash)

        Rails.logger.warn(
          "[CSP] violacao " \
          "directive=#{report['effectiveDirective'] || report['violated-directive']} " \
          "blocked=#{report['blockedURL'] || report['blocked-uri']} " \
          "document=#{report['documentURL'] || report['document-uri']} " \
          "source=#{report['sourceFile'] || report['source-file']} " \
          "line=#{report['lineNumber'] || report['line-number']}"
        )
      end
    end
  end
end
