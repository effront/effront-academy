# frozen_string_literal: true

module Api
  module V1
    class CertificatesController < BaseController
      def index
        certificates = current_user.certificates.includes(:learning_path)
        render json: CertificateBlueprint.render(certificates)
      end

      def show
        certificate = Certificate.find_by!(code: params.expect(:code))
        render json: CertificateBlueprint.render(certificate, view: :detail)
      end
    end
  end
end
