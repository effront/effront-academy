# frozen_string_literal: true

# Gera e sobe o PDF do certificado profissional (certificacao de exame, ex: ECWP).
# Separado do CertificateIssueJob (que e do certificado de trilha e sai cedo quando
# o certificado ja existe - caso dos certificados de exame, criados no grading).
class ProfessionalCertificateIssueJob < ApplicationJob
  queue_as :default

  def perform(certificate_id)
    certificate = Certificate.find_by(id: certificate_id)
    return unless certificate&.certification

    ProfessionalCertificatePdfGenerator.new(certificate).generate_and_upload!
  rescue StandardError => e
    Rails.logger.error("[ProfessionalCertificateIssueJob] PDF failed for #{certificate_id}: #{e.message}")
  end
end
