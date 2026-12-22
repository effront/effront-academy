# frozen_string_literal: true

module Exam
  # Gera um signed URL de curta duracao pro relatorio (bucket privado).
  # So quem passa pela autorizacao (admin) chega aqui.
  class ReportDownloadService
    EXPIRES_IN = 300 # 5 minutos

    def initialize(attempt)
      @attempt = attempt
    end

    def call
      raise ServiceError, "Nenhum relatório enviado" if @attempt.report_key.blank?

      SupabaseStorage.presigned_get(
        bucket: ENV.fetch("EXAM_REPORTS_BUCKET", "exam-reports"),
        key: @attempt.report_key,
        expires_in: EXPIRES_IN
      )
    end
  end
end
