# frozen_string_literal: true

module Api
  module V1
    module Admin
      class LearningPathsController < BaseController
        def index
          paths = LearningPath.order(:title)
          render json: LearningPathBlueprint.render(paths)
        end

        def show
          path = LearningPath.find_by!(slug: params.expect(:slug))
          render json: LearningPathBlueprint.render(path, view: :detail)
        end

        def create
          path = LearningPath.create!(path_params)
          render json: LearningPathBlueprint.render(path), status: :created
        end

        def update
          path = LearningPath.find_by!(slug: params.expect(:slug))
          path.update!(path_params)
          render json: LearningPathBlueprint.render(path)
        end

        def destroy
          path = LearningPath.find_by!(slug: params.expect(:slug))
          path.destroy!
          head :no_content
        end

        private

        def path_params
          params.expect(learning_path: %i[title slug description difficulty status estimated_hours])
        end
      end
    end
  end
end
