# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Progress summary", type: :request do
  let(:sp) { ActiveSupport::TimeZone["America/Sao_Paulo"] }

  # Conta queries SQL reais (ignora SCHEMA e controle de transacao) para guardar
  # contra N+1: a chamada nao pode crescer em queries conforme os dados do usuario crescem.
  def count_queries(&)
    count = 0
    counter = lambda do |_name, _start, _finish, _id, payload|
      next if payload[:name].to_s =~ /SCHEMA|TRANSACTION/
      next if payload[:sql] =~ /\A\s*(BEGIN|COMMIT|SAVEPOINT|RELEASE)/i

      count += 1
    end
    ActiveSupport::Notifications.subscribed(counter, "sql.active_record", &)
    count
  end

  def path_with_lessons(count)
    path = create(:learning_path, status: :published)
    lessons = Array.new(count) { create(:lesson, status: :published) }
    lessons.each_with_index { |lesson, i| PathItem.create!(learning_path: path, lesson: lesson, position: i + 1) }
    [path, lessons]
  end

  def complete(user, lesson, at: Time.current)
    LessonProgress.create!(user: user, lesson: lesson, status: :completed, completed_at: at)
  end

  describe "GET /api/v1/progress/summary" do
    it "requires authentication" do
      get "/api/v1/progress/summary"
      expect(response).to have_http_status(:unauthorized)
    end

    context "when authenticated" do
      let(:user) { create(:user) }

      before { sign_in user }

      it "returns 200 with the full summary contract" do
        get "/api/v1/progress/summary"

        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json.keys).to include(
          "period", "range", "streak", "activity", "lessons",
          "xp", "quizzes", "paths", "certifications", "ranking", "next_step"
        )
        expect(json["range"]["tz"]).to eq("America/Sao_Paulo")
      end

      it "defaults to week and accepts week/month/total, falling back on invalid" do
        get "/api/v1/progress/summary"
        expect(response.parsed_body["period"]).to eq("week")

        %w[week month total].each do |period|
          get "/api/v1/progress/summary", params: { period: period }
          expect(response.parsed_body["period"]).to eq(period)
        end

        get "/api/v1/progress/summary", params: { period: "nonsense" }
        expect(response.parsed_body["period"]).to eq("week")
      end

      it "reflects the user's streak fields" do
        user.update!(current_streak: 12, longest_streak: 21, streak_freezes_available: 2,
                     last_activity_date: Date.current)
        get "/api/v1/progress/summary"

        streak = response.parsed_body["streak"]
        expect(streak["current"]).to eq(12)
        expect(streak["longest"]).to eq(21)
        expect(streak["freezes_available"]).to eq(2)
        expect(streak["status"]).to eq("active")
      end

      it "computes xp in_period vs previous_period with delta" do
        XpEvent.create!(user: user, event_type: :lesson_complete, points: 100, created_at: 2.days.ago)
        XpEvent.create!(user: user, event_type: :lesson_complete, points: 100, created_at: 10.days.ago)

        get "/api/v1/progress/summary", params: { period: "week" }
        xp = response.parsed_body["xp"]
        expect(xp["total"]).to eq(200)
        expect(xp["in_period"]).to eq(100)
        expect(xp["previous_period"]).to eq(100)
        expect(xp["delta_pct"]).to eq(0)
      end

      it "computes quiz pass_rate from quiz_attempts, not from xp_events" do
        _path, lessons = path_with_lessons(1)
        quiz = Quiz.create!(lesson: lessons.first, version: 1, passing_score: 70, status: :published)
        QuizAttempt.create!(user: user, quiz: quiz, score: 90, passed: true, submitted_at: 1.day.ago)
        QuizAttempt.create!(user: user, quiz: quiz, score: 40, passed: false, submitted_at: 1.day.ago)
        # Nenhum xp_event quiz_pass criado de proposito: o pass_rate vem dos attempts.

        get "/api/v1/progress/summary", params: { period: "week" }
        quizzes = response.parsed_body["quizzes"]
        expect(quizzes["attempts_in_period"]).to eq(2)
        expect(quizzes["pass_rate"]).to eq(0.5)
      end

      it "returns per-path progress with next_lesson for enrolled paths" do
        path, lessons = path_with_lessons(4)
        create(:enrollment, user: user, learning_path: path)
        complete(user, lessons[0])
        complete(user, lessons[1])

        get "/api/v1/progress/summary"
        paths = response.parsed_body["paths"]
        entry = paths.find { |p| p["slug"] == path.slug }
        expect(entry["total"]).to eq(4)
        expect(entry["completed"]).to eq(2)
        expect(entry["percentage"]).to eq(50)
        expect(entry["next_lesson"]["title"]).to eq(lessons[2].title)
      end

      it "returns pursued certifications with how much is missing" do
        path, lessons = path_with_lessons(2)
        create(:enrollment, user: user, learning_path: path)
        complete(user, lessons[0])
        cert = create(:certification, status: :published, required_path: path)

        get "/api/v1/progress/summary"
        certs = response.parsed_body["certifications"]
        entry = certs.find { |c| c["slug"] == cert.slug }
        expect(entry["percentage"]).to eq(50)
        expect(entry["missing_count"]).to eq(1)
        expect(entry["eligible"]).to be(false)
      end

      it "ranks a user with xp and returns nil rank for a user without xp" do
        XpEvent.create!(user: user, event_type: :lesson_complete, points: 500, created_at: 1.day.ago)
        get "/api/v1/progress/summary"
        ranking = response.parsed_body["ranking"]
        expect(ranking["rank"]).to eq(1)
        expect(ranking["total_xp"]).to eq(500)
        expect(ranking["level"]).to eq(0)

        fresh = create(:user)
        sign_in fresh
        get "/api/v1/progress/summary"
        expect(response.parsed_body["ranking"]["rank"]).to be_nil
      end

      it "points next_step at the next lesson of the hero path" do
        path, lessons = path_with_lessons(3)
        create(:enrollment, user: user, learning_path: path)
        complete(user, lessons[0])

        get "/api/v1/progress/summary"
        next_step = response.parsed_body["next_step"]
        expect(next_step["type"]).to eq("lesson")
        expect(next_step["slug"]).to eq(path.slug)
        expect(next_step["lesson_title"]).to eq(lessons[1].title)
        expect(next_step["lesson_hashid"]).to be_present
      end

      it "groups activity by the America/Sao_Paulo day, not UTC" do
        # Ontem 23:00 em Sao_Paulo = hoje 02:00 em UTC; o dia local correto e ontem.
        boundary = sp.now.beginning_of_day - 1.hour
        XpEvent.create!(user: user, event_type: :lesson_complete, points: 10, created_at: boundary)

        get "/api/v1/progress/summary"
        activity = response.parsed_body["activity"]
        local_day = (sp.now.to_date - 1).to_s
        utc_day = boundary.utc.to_date.to_s

        expect(activity[local_day]).to eq(1)
        expect(activity[utc_day]).to be_nil if utc_day != local_day
      end

      it "returns a valid, empty-ish summary for a user without enrollments" do
        get "/api/v1/progress/summary"
        json = response.parsed_body
        expect(json["paths"]).to eq([])
        expect(json["certifications"]).to eq([])
        expect(json["lessons"]).to eq({ "completed_total" => 0, "completed_in_period" => 0 })
        expect(json["activity"]).to eq({})
      end

      it "does not N+1 as the user's data volume grows" do
        # Trilhas/certs compartilhadas e constantes entre os dois cenarios.
        path, lessons = path_with_lessons(4)
        quiz = Quiz.create!(lesson: lessons.first, version: 1, passing_score: 70, status: :published)
        create(:certification, status: :published, required_path: path)
        create(:enrollment, user: user, learning_path: path)

        # Baseline ja "aquecido" (varios eventos/tentativas), para que todos os
        # caminhos de query ja estejam exercitados antes de medir.
        complete(user, lessons[0])
        5.times do |i|
          XpEvent.create!(user: user, event_type: :lesson_complete, points: 10, created_at: (i + 1).days.ago)
        end
        3.times { QuizAttempt.create!(user: user, quiz: quiz, score: 80, passed: true, submitted_at: 1.day.ago) }
        baseline = count_queries { get "/api/v1/progress/summary" }

        # Mesmo progresso/hero (nao completa mais aulas, para nao mudar a
        # recomendacao), so muito mais eventos e tentativas: as agregacoes
        # (GROUP BY) nao podem gerar query a mais conforme o volume cresce.
        # Adiciona 50 registros ao usuario. Um N+1 real adicionaria ~50 queries
        # (uma por registro); as agregacoes sao GROUP BY, entao o crescimento tem
        # que ser um pequeno constante, muito abaixo do volume adicionado.
        30.times { |i| XpEvent.create!(user: user, event_type: :lesson_complete, points: 5, created_at: i.hours.ago) }
        20.times { QuizAttempt.create!(user: user, quiz: quiz, score: 80, passed: true, submitted_at: 2.hours.ago) }
        heavier = count_queries { get "/api/v1/progress/summary" }

        expect(heavier - baseline).to be <= 2
      end
    end

    context "when the feature flag is off" do
      let(:user) { create(:user) }

      before do
        sign_in user
        allow(ENV).to receive(:fetch).and_call_original
        allow(ENV).to receive(:fetch).with("PROGRESS_SUMMARY_ENABLED", "true").and_return("false")
      end

      it "returns 404" do
        get "/api/v1/progress/summary"
        expect(response).to have_http_status(:not_found)
        expect(response.parsed_body.dig("error", "code")).to eq("FEATURE_DISABLED")
      end
    end
  end
end
