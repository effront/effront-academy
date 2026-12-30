# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Cerebro graph", type: :request do
  # Conta queries SQL reais (ignora SCHEMA e controle de transacao) para guardar
  # contra N+1: a chamada nao pode crescer em queries conforme os dados crescem.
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

  let(:user) { create(:user) }

  describe "GET /api/v1/cerebro/graph" do
    it "requires authentication" do
      get "/api/v1/cerebro/graph"
      expect(response).to have_http_status(:unauthorized)
    end

    context "when authenticated" do
      before { sign_in user }

      it "returns module, lesson and note nodes plus content and wikilink edges" do
        mod = create(:course_module)
        l1 = create(:lesson, course_module: mod, status: :published, slug: "aula-um")
        l2 = create(:lesson, course_module: mod, status: :published, slug: "aula-dois")
        Prerequisite.create!(lesson: l2, required_lesson: l1)
        path = create(:learning_path, status: :published)
        PathItem.create!(learning_path: path, lesson: l1, position: 1)
        PathItem.create!(learning_path: path, lesson: l2, position: 2)
        LessonProgress.create!(user: user, lesson: l1, status: :completed, completed_at: Time.current)
        quiz = Quiz.create!(lesson: l1, version: 1, passing_score: 70, status: :published)
        QuizAttempt.create!(user: user, quiz: quiz, score: 90, passed: true, submitted_at: Time.current)
        note = Note.create!(user: user, kind: :permanent, title: "Nota", body_raw: "ver [[aula-um]]")

        get "/api/v1/cerebro/graph"
        expect(response).to have_http_status(:ok)
        json = response.parsed_body

        expect(node(json, "module-#{mod.id}")["type"]).to eq("module")
        expect(node(json, "lesson-#{l1.id}")["stage"]).to eq("mastered")
        expect(node(json, "lesson-#{l2.id}")["stage"]).to eq("not_started")
        expect(node(json, "note-#{note.id}")["kind"]).to eq("permanent")

        expect(edge?(json, "module-#{mod.id}", "lesson-#{l1.id}", "module_lesson")).to be(true)
        expect(edge?(json, "lesson-#{l1.id}", "lesson-#{l2.id}", "prerequisite")).to be(true)
        expect(edge?(json, "lesson-#{l1.id}", "lesson-#{l2.id}", "path_sequence")).to be(true)
        expect(edge?(json, "note-#{note.id}", "lesson-#{l1.id}", "wikilink")).to be(true)
      end

      it "marks a completed lesson without a passed quiz as completed, not mastered" do
        lesson = create(:lesson, status: :published)
        LessonProgress.create!(user: user, lesson: lesson, status: :completed, completed_at: Time.current)

        get "/api/v1/cerebro/graph"
        expect(node(response.parsed_body, "lesson-#{lesson.id}")["stage"]).to eq("completed")
      end

      it "excludes archived notes from the graph" do
        note = Note.create!(user: user, kind: :permanent, title: "Arquivada", archived_at: Time.current)
        get "/api/v1/cerebro/graph"
        expect(node(response.parsed_body, "note-#{note.id}")).to be_nil
      end

      it "does not N+1 as the user's data volume grows" do
        mod = create(:course_module)
        lessons = Array.new(3) { |i| create(:lesson, course_module: mod, status: :published, slug: "l-#{i}") }
        lessons.each do |l|
          LessonProgress.create!(user: user, lesson: l, status: :completed, completed_at: Time.current)
        end
        3.times { |i| Note.create!(user: user, kind: :permanent, title: "n#{i}") }
        baseline = count_queries { get "/api/v1/cerebro/graph" }

        10.times { |i| Note.create!(user: user, kind: :permanent, title: "extra#{i}") }
        heavier = count_queries { get "/api/v1/cerebro/graph" }

        expect(heavier - baseline).to be <= 2
      end
    end
  end

  def node(json, id)
    json["nodes"].find { |n| n["id"] == id }
  end

  def edge?(json, from, to, type)
    json["edges"].any? { |e| e["from"] == from && e["to"] == to && e["type"] == type }
  end
end
