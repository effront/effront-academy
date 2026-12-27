# frozen_string_literal: true

module Api
  module V1
    class CertificationsController < BaseController
      skip_before_action :authenticate_user!, only: %i[index show verify]

      def index
        authorize Certification
        certifications = Certification.published.order(:title)
        render json: CertificationBlueprint.render(certifications)
      end

      def show
        certification = Certification.published.find_by!(slug: params.expect(:slug))
        authorize certification
        render json: CertificationBlueprint.render(certification)
      end

      def verify
        certificate = Certificate.includes(:user, :certification, :exam_attempt)
                                 .find_by(code: params.expect(:code))

        # Valida certificacao de exame (ECWP). Certificado de trilha retorna
        # valid:false pro cliente seguir pro fluxo de certificado de trilha.
        return render json: { valid: false } unless certificate&.certification

        render json: {
          valid: true,
          holder_name: holder_display_name(certificate.user),
          certification_title: certificate.certification.title,
          abbreviation: certificate.certification.abbreviation,
          badge_image_url: certificate.certification.badge_image_url,
          description: certificate.certification.description,
          pdf_url: certificate.pdf_url,
          qr_data_uri: verification_qr_data_uri(certificate.code),
          score: certificate.exam_attempt&.score,
          issued_at: certificate.issued_at,
          code: certificate.code
        }
      end

      def eligibility
        certification = Certification.published.find_by!(slug: params.expect(:slug))
        authorize certification
        required_path = certification.required_path

        unless required_path
          return render json: {
            eligible: true, percentage: 100,
            completed_count: 0, total_count: 0, missing_lessons: []
          }
        end

        progress = Learning::ProgressCalculator.call(current_user, required_path)

        missing = progress[:lessons]
                  .reject { |l| l[:status] == "completed" }
                  .map { |l| { lesson_id: l[:lesson_id], title: l[:lesson_title] } }

        certificate = Certificate.find_by(user_id: current_user.id, certification_id: certification.id)

        render json: {
          eligible: progress[:completed_path],
          percentage: progress[:percentage],
          completed_count: progress[:completed],
          total_count: progress[:total],
          missing_lessons: missing,
          certified: certificate.present?,
          certificate_code: certificate&.code
        }
      end

      private

      def holder_display_name(user)
        name = user.name
        return user.username || "Aluno Effront" if name.blank?

        parts = name.strip.split
        return parts.first if parts.size == 1

        "#{parts.first} #{parts.last[0].upcase}."
      end

      # QR da verificacao como data URI (PNG base64), pro front exibir sem lib.
      def verification_qr_data_uri(code)
        url = "https://academy.effront.gg/certificados/#{code}"
        png = RQRCode::QRCode.new(url, level: :m)
                             .as_png(size: 240, border_modules: 0, color: "0A0F1E", fill: "FFFFFF")
        "data:image/png;base64,#{Base64.strict_encode64(png.to_s)}"
      end
    end
  end
end
