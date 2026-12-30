# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::QuizAttempts", type: :request do
  include Devise::Test::IntegrationHelpers
  include ActiveJob::TestHelper
  include ActiveSupport::Testing::TimeHelpers

  let(:user) { create(:user) }
  let(:lesson) { create(:lesson) }
  let(:quiz) { Quiz.create!(lesson: lesson, version: 1, passing_score: 70, status: :published) }

  # Duas questoes de multipla escolha, cada uma com uma alternativa certa e uma
  # errada. Reusadas entre tentativas para que o quiz nao mude.
  def questions_with_choices
    Array.new(2) do |i|
      question = quiz.questions.create!(body: "Q#{i}", position: i + 1, question_type: :multiple_choice)
      right = question.choices.create!(body: "certo", position: 1, correct: true)
      wrong = question.choices.create!(body: "errado", position: 2, correct: false)
      { question: question, right: right, wrong: wrong }
    end
  end

  # Params de resposta acertando `correct_count` das questoes (score = n/total).
  def answers_payload(questions, correct_count)
    questions.each_with_index.map do |entry, i|
      choice = i < correct_count ? entry[:right] : entry[:wrong]
      { question_id: entry[:question].id, choice_id: choice.id }
    end
  end

  def post_attempt(questions, correct_count)
    perform_enqueued_jobs do
      post "/api/v1/quizzes/#{quiz.hashid}/attempts",
           params: { answers: answers_payload(questions, correct_count) }
    end
  end

  def quiz_pass_count
    user.xp_events.where(event_type: :quiz_pass).count
  end

  before { sign_in user }

  describe "POST /api/v1/quizzes/:hashid/attempts" do
    it "requires authentication" do
      sign_out user
      post "/api/v1/quizzes/#{quiz.hashid}/attempts", params: { answers: [] }
      expect(response).to have_http_status(:unauthorized)
    end

    it "grants quiz_pass XP and completes the lesson on a passing attempt" do
      questions = questions_with_choices

      expect { post_attempt(questions, 2) }.to change { quiz_pass_count }.by(1)

      expect(response).to have_http_status(:created)
      expect(response.parsed_body["passed"]).to be(true)
      expect(response.parsed_body["score"]).to eq(100)
      expect(LessonProgress.find_by(user: user, lesson: lesson)).to be_completed
    end

    it "does not grant XP nor complete the lesson on a failing attempt" do
      questions = questions_with_choices

      expect { post_attempt(questions, 0) }.not_to(change { user.xp_events.count })

      expect(response).to have_http_status(:created)
      expect(response.parsed_body["passed"]).to be(false)
      expect(LessonProgress.find_by(user: user, lesson: lesson)).to be_nil
    end

    it "is idempotent: a second passing attempt does not duplicate quiz_pass XP" do
      questions = questions_with_choices
      post_attempt(questions, 2)
      expect(response).to have_http_status(:created)

      # Avanca alem do cooldown da AttemptPolicy para a segunda tentativa passar.
      travel 31.minutes do
        expect { post_attempt(questions, 2) }.not_to(change { quiz_pass_count })
        expect(response).to have_http_status(:created)
        expect(response.parsed_body["passed"]).to be(true)
      end

      expect(quiz_pass_count).to eq(1)
    end

    it "blocks a second attempt during the cooldown window" do
      questions = questions_with_choices
      post_attempt(questions, 0)
      expect(response).to have_http_status(:created)

      post_attempt(questions, 2)
      expect(response).to have_http_status(:too_many_requests)
      expect(response.parsed_body["error"]).to match(/cooldown/i)
    end

    it "blocks once the maximum number of attempts is exhausted" do
      questions = questions_with_choices
      3.times do |i|
        travel((i * 31).minutes) { post_attempt(questions, 0) }
      end

      travel 200.minutes do
        post_attempt(questions, 2)
        expect(response).to have_http_status(:too_many_requests)
        expect(response.parsed_body["error"]).to match(/esgotadas/i)
      end
    end
  end
end
