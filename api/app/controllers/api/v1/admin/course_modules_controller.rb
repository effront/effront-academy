# frozen_string_literal: true

module Api
  module V1
    module Admin
      class CourseModulesController < BaseController
        def index
          modules = CourseModule.order(:position)
          render json: CourseModuleBlueprint.render(modules)
        end

        def show
          mod = CourseModule.find_by!(slug: params.expect(:slug))
          render json: CourseModuleBlueprint.render(mod, view: :detail)
        end

        def create
          mod = CourseModule.create!(module_params)
          render json: CourseModuleBlueprint.render(mod), status: :created
        end

        def update
          mod = CourseModule.find_by!(slug: params.expect(:slug))
          mod.update!(module_params)
          render json: CourseModuleBlueprint.render(mod)
        end

        def destroy
          mod = CourseModule.find_by!(slug: params.expect(:slug))
          mod.destroy!
          head :no_content
        end

        private

        def module_params
          params.expect(course_module: %i[title slug description position])
        end
      end
    end
  end
end
