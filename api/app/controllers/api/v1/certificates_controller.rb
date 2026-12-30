# frozen_string_literal: true

module Api
  module V1
    class CertificatesController < BaseController
      skip_before_action :authenticate_user!, only: [:show]

      def index
        certificates = current_user.certificates.includes(:learning_path, :certification).order(issued_at: :desc)
        render json: CertificateBlueprint.render(certificates)
      end

      def show
        certificate = Certificate.find_by!(code: params.expect(:code))
        render json: CertificateBlueprint.render(certificate, view: :detail, current_user: current_user)
      end
    end
  end
end
