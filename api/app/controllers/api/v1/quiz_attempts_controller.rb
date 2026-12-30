# frozen_string_literal: true

module Api
  module V1
    class QuizAttemptsController < BaseController
      before_action :set_quiz

      def index
        attempts = current_user.quiz_attempts.where(quiz: @quiz).order(created_at: :desc)
        render json: QuizAttemptBlueprint.render(attempts)
      end

      def create
        policy = Assessment::AttemptPolicy.new(user: current_user, quiz: @quiz)
        return render_attempt_blocked(policy) unless policy.can_attempt?

        attempt = build_attempt(params.require(:answers))
        # A gradacao (score/passed), o XP de aprovacao e a marcacao da aula ficam
        # no QuizGrader: so tentativa aprovada concede quiz_pass e conclui a aula.
        Assessment::QuizGrader.call(attempt)

        render json: QuizAttemptBlueprint.render(attempt), status: :created
      end

      private

      def render_attempt_blocked(policy)
        message = if policy.remaining_attempts <= 0
                    "Tentativas esgotadas para este quiz"
                  else
                    "Aguarde o cooldown antes de tentar novamente"
                  end
        render json: { error: message }, status: :too_many_requests
      end

      def build_attempt(answers_params)
        attempt = current_user.quiz_attempts.build(quiz: @quiz)
        ActiveRecord::Base.transaction do
          answers_params.each { |answer_param| build_answer(attempt, answer_param) }
          attempt.save!
        end
        attempt
      end

      def build_answer(attempt, answer_param)
        question = @quiz.questions.find(answer_param[:question_id])
        choice = question.choices.find_by(id: answer_param[:choice_id])
        attempt.answers.build(
          question: question,
          choice: choice,
          text_answer: answer_param[:text_answer],
          correct: choice&.correct? || false
        )
      end

      def set_quiz
        @quiz = Quiz.find_by_hashid!(params.expect(:quiz_hashid))
      end
    end
  end
end
