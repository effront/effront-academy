# frozen_string_literal: true

module Api
  module V1
    class QuizzesController < BaseController
      skip_before_action :authenticate_user!, only: [:show]

      def show
        quiz = Quiz.find_by!(hashid: params.expect(:hashid))
        authorize quiz
        render json: QuizBlueprint.render(quiz, view: :detail)
      end
    end
  end
end
