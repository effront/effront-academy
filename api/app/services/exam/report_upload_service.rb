# frozen_string_literal: true

module Exam
  class ReportUploadService
    MAX_SIZE_BYTES = 50 * 1024 * 1024
    ALLOWED_TYPES = %w[application/pdf].freeze

    def initialize(attempt, file)
      @attempt = attempt
      @file = file
    end

    def call
      validate!
      key = upload_to_s3
      @attempt.update!(
        report_key: key,
        report_submitted_at: Time.current,
        status: :report_submitted
      )
      ExamGradingNotifyJob.perform_later(@attempt.id)

      AuditEvent.record(
        action: "exam.report_uploaded",
        user: @attempt.user,
        auditable: @attempt,
        metadata: { file_size: @file.size, submitted_at: @attempt.report_submitted_at }
      )

      { submitted_at: @attempt.report_submitted_at }
    end

    private

    def validate!
      raise ServiceError, "Tentativa não permite envio de relatório" unless can_submit?
      raise ServiceError, "Prazo do relatório expirado" if report_deadline_passed?
      raise ServiceError, "Formato não permitido, envie um PDF" unless ALLOWED_TYPES.include?(@file.content_type)
      raise ServiceError, "Arquivo muito grande, maximo 50MB" if @file.size > MAX_SIZE_BYTES
    end

    def can_submit?
      @attempt.active? || @attempt.lab_completed?
    end

    def report_deadline_passed?
      @attempt.report_deadline.present? && @attempt.report_deadline < Time.current
    end

    # Sobe o relatorio pro bucket PRIVADO e devolve apenas a key do objeto.
    # O download e feito depois via signed URL (Exam::ReportDownloadService),
    # nunca por URL publica, por ser dado sensivel do candidato.
    def upload_to_s3
      bucket = ENV.fetch("EXAM_REPORTS_BUCKET", "exam-reports")
      key = "reports/#{@attempt.certification.slug}/#{@attempt.user_id}/#{@attempt.id}.pdf"

      SupabaseStorage.client.put_object(
        bucket: bucket, key: key, body: @file.read, content_type: "application/pdf"
      )
      @file.rewind

      key
    end
  end
end
