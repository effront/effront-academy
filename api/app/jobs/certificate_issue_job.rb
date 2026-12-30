# frozen_string_literal: true

class CertificateIssueJob < ApplicationJob
  queue_as :default

  def perform(user_id, learning_path_id)
    user = User.find(user_id)
    learning_path = LearningPath.find(learning_path_id)

    # So pula se ja existe o certificado DE TRILHA. Um certificado profissional
    # (ECWP) na mesma trilha nao impede a emissao do certificado de conclusao.
    return if Certificate.exists?(user: user, learning_path: learning_path, certification_id: nil)

    progress = Learning::ProgressCalculator.call(user, learning_path)
    return unless progress[:completed_path]

    return unless entitlement_covers_all_lessons?(user, learning_path)

    cert = Certificate.create!(
      user: user,
      learning_path: learning_path,
      issued_at: Time.current
    )

    begin
      CertificatePdfGenerator.new(cert).generate_and_upload!
    rescue StandardError => e
      Rails.logger.error("[CertificateIssueJob] PDF generation failed for #{cert.code}: #{e.message}")
    end

    XpGrantJob.perform_later(user.id, :path_complete, 500,
                             source_type: "LearningPath", source_id: learning_path.id)
  end

  private

  def entitlement_covers_all_lessons?(user, learning_path)
    return true if user.admin? || user.editor?

    paid_lessons = learning_path.lessons.where.not(access_level: :free)
    return true if paid_lessons.empty?

    paid_lessons.all? { |lesson| Entitlements::AccessChecker.can_access?(user: user, lesson: lesson) }
  end
end
