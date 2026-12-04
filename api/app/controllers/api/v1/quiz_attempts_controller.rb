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
        unless policy.can_attempt?
          remaining = policy.remaining_attempts
          if remaining <= 0
            return render json: { error: "Tentativas esgotadas para este quiz" }, status: :too_many_requests
          end

          return render json: { error: "Aguarde o cooldown antes de tentar novamente" }, status: :too_many_requests

        end

        attempt = current_user.quiz_attempts.build(quiz: @quiz)
        answers_params = params.require(:answers)

        correct_count = 0
        total = @quiz.questions.count

        ActiveRecord::Base.transaction do
          answers_params.each do |answer_param|
            question = @quiz.questions.find(answer_param[:question_id])
            choice = question.choices.find_by(id: answer_param[:choice_id])
            is_correct = choice&.correct? || false

            attempt.answers.build(
              question: question,
              choice: choice,
              text_answer: answer_param[:text_answer],
              correct: is_correct
            )

            correct_count += 1 if is_correct
          end

          attempt.score = total.positive? ? (correct_count.to_f / total * 100).round : 0
          attempt.passed = attempt.score >= @quiz.passing_score
          attempt.submitted_at = Time.current
          attempt.save!
        end

        render json: QuizAttemptBlueprint.render(attempt), status: :created
      end

      private

      def set_quiz
        @quiz = Quiz.find_by!(hashid: params.expect(:quiz_hashid))
      end
    end
  end
end
