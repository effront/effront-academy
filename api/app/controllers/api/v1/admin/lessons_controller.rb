# frozen_string_literal: true

module Api
  module V1
    module Admin
      class LessonsController < BaseController
        def index
          lessons = Lesson.includes(:course_module).order(:title)
          render json: LessonBlueprint.render(lessons)
        end

        def show
          lesson = Lesson.find_by!(hashid: params.expect(:hashid))
          render json: LessonBlueprint.render(lesson, view: :detail, lesson_version: lesson.current_version)
        end

        def create
          lesson = Lesson.create!(lesson_params)
          render json: LessonBlueprint.render(lesson), status: :created
        end

        def update
          lesson = Lesson.find_by!(hashid: params.expect(:hashid))
          lesson.update!(lesson_params)

          if params[:front_matter].present?
            version = lesson.current_version || lesson.lesson_versions.order(created_at: :desc).first
            if version
              fm = (version.front_matter || {}).merge(params[:front_matter].to_unsafe_h)
              version.update!(front_matter: fm)
            end
          end

          render json: LessonBlueprint.render(lesson, view: :detail, lesson_version: lesson.current_version)
        end

        def destroy
          lesson = Lesson.find_by!(hashid: params.expect(:hashid))
          lesson.destroy!
          head :no_content
        end

        private

        def lesson_params
          params.expect(lesson: %i[title slug course_module_id position status access_level
                                   duration_minutes xp lab_type])
        end
      end
    end
  end
end
