# frozen_string_literal: true

module Api
  module V1
    class ConfirmationsController < Devise::ConfirmationsController
      include ForceJson

      respond_to :json

      def show
        self.resource = resource_class.confirm_by_token(params[:confirmation_token])

        if resource.errors.empty?
          render json: { message: "Email confirmed" }, status: :ok
        else
          render json: {
            error: {
              code: "CONFIRMATION_ERROR",
              message: "Confirmation failed",
              details: resource.errors.full_messages
            }
          }, status: :unprocessable_content
        end
      end
    end
  end
end
