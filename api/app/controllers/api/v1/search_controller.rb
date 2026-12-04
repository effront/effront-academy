# frozen_string_literal: true

module Api
  module V1
    class SearchController < BaseController
      skip_before_action :authenticate_user!

      def index
        query = params[:q].to_s.strip
        return render json: { lessons: [], learning_paths: [] } if query.blank?

        lessons = Lesson.published.search(query).limit(20)
        paths = LearningPath.published.search(query).limit(10)

        render json: {
          lessons: LessonBlueprint.render_as_hash(lessons),
          learning_paths: LearningPathBlueprint.render_as_hash(paths)
        }
      end
    end
  end
end
