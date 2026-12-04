# frozen_string_literal: true

module Api
  module V1
    module Admin
      class UsersController < BaseController
        def index
          users = User.order(created_at: :desc)
          users = users.where("email ILIKE ?", "%#{params[:q]}%") if params[:q].present?
          render json: UserBlueprint.render(users)
        end

        def show
          user = User.find_by!(hashid: params.expect(:id))
          render json: UserBlueprint.render(user)
        end

        def update
          user = User.find_by!(hashid: params.expect(:id))
          allowed = params.expect(user: %i[name role])

          if allowed[:role].present? && !User.roles.key?(allowed[:role])
            return render json: { error: "Role invalido" }, status: :unprocessable_entity
          end

          user.update!(allowed.to_h.compact_blank)
          render json: UserBlueprint.render(user)
        end
      end
    end
  end
end
