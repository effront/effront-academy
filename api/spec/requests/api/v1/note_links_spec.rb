# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Notes wikilinks and backlinks", type: :request do
  let(:user) { create(:user) }
  let!(:lesson) { create(:lesson, slug: "sql-injection") }

  context "when authenticated" do
    before { sign_in user }

    describe "wikilink recompute on save" do
      it "resolves [[titulo]] to a note of the same user by title (case-insensitive)" do
        target = Note.create!(user: user, kind: :permanent, title: "Burp Suite")
        source = Note.create!(user: user, kind: :permanent, body_raw: "ver [[burp suite]] depois")

        link = source.note_links.sole
        expect(link.target_type).to eq("Note")
        expect(link.target_id).to eq(target.id)
        expect(link.raw).to eq("burp suite")
      end

      it "resolves [[slug]] to a lesson when no note matches" do
        source = Note.create!(user: user, kind: :permanent, body_raw: "estudar [[sql-injection]]")

        link = source.note_links.sole
        expect(link.target_type).to eq("Lesson")
        expect(link.target_id).to eq(lesson.id)
      end

      it "resolves [[hashid]] to a lesson defensively" do
        source = Note.create!(user: user, kind: :permanent, body_raw: "aula [[#{lesson.hashid}]]")
        expect(source.note_links.sole.target_id).to eq(lesson.id)
      end

      it "ignores unresolved targets without breaking the save" do
        source = Note.create!(user: user, kind: :permanent, body_raw: "nada aqui [[inexistente]]")
        expect(source).to be_persisted
        expect(source.note_links).to be_empty
      end

      it "does not link a note to another user's note by title" do
        other = create(:user)
        Note.create!(user: other, kind: :permanent, title: "Segredo")
        source = Note.create!(user: user, kind: :permanent, body_raw: "[[Segredo]]")
        expect(source.note_links).to be_empty
      end

      it "recomputes links when body_raw changes" do
        Note.create!(user: user, kind: :permanent, title: "Alvo A")
        Note.create!(user: user, kind: :permanent, title: "Alvo B")
        source = Note.create!(user: user, kind: :permanent, body_raw: "[[Alvo A]]")
        expect(source.note_links.count).to eq(1)

        source.update!(body_raw: "[[Alvo B]]")
        expect(source.note_links.count).to eq(1)
        expect(source.note_links.sole.target_id).to eq(Note.find_by(title: "Alvo B").id)
      end

      it "dedups when two targets resolve to the same record" do
        Note.create!(user: user, kind: :permanent, title: "sql-injection")
        # [[sql-injection]] matches the note by title; [[SQL-Injection]] too.
        source = Note.create!(user: user, kind: :permanent, body_raw: "[[sql-injection]] e [[SQL-Injection]]")
        expect(source.note_links.count).to eq(1)
      end
    end

    describe "GET /api/v1/notes/:id/backlinks" do
      it "lists notes of the current user that point to the note" do
        target = Note.create!(user: user, kind: :permanent, title: "Pivoting")
        source = Note.create!(user: user, kind: :daily, note_date: Date.current, title: "Diario",
                              body_raw: "[[Pivoting]]")

        get "/api/v1/notes/#{target.hashid}/backlinks"
        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json.length).to eq(1)
        expect(json.first["note_hashid"]).to eq(source.hashid)
        expect(json.first["title"]).to eq("Diario")
        expect(json.first["kind"]).to eq("daily")
      end

      it "does not leak another user's backlinks" do
        target = Note.create!(user: user, kind: :permanent, title: "Pivoting")
        other = create(:user)
        Note.create!(user: other, kind: :permanent, title: "x", body_raw: "[[Pivoting]]")

        get "/api/v1/notes/#{target.hashid}/backlinks"
        expect(response.parsed_body).to eq([])
      end
    end

    describe "GET /api/v1/lessons/:hashid/backlinks" do
      it "lists notes of the current user that point to the lesson" do
        source = Note.create!(user: user, kind: :lesson_note, lesson: lesson, title: "minha",
                              body_raw: "revisar [[sql-injection]]")

        get "/api/v1/lessons/#{lesson.hashid}/backlinks"
        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json.length).to eq(1)
        expect(json.first["note_hashid"]).to eq(source.hashid)
        expect(json.first["lesson_hashid"]).to eq(lesson.hashid)
      end
    end

    describe "GET /api/v1/notes/suggest" do
      it "returns matching notes and lessons for autocomplete" do
        Note.create!(user: user, kind: :permanent, title: "Burp Suite")
        create(:lesson, title: "Burp basico", slug: "burp-basico")

        get "/api/v1/notes/suggest", params: { q: "burp" }
        expect(response).to have_http_status(:ok)
        json = response.parsed_body
        expect(json["notes"].pluck("title")).to include("Burp Suite")
        expect(json["lessons"].pluck("slug")).to include("burp-basico")
      end

      it "only suggests the current user's notes" do
        other = create(:user)
        Note.create!(user: other, kind: :permanent, title: "Secreto")
        get "/api/v1/notes/suggest", params: { q: "secreto" }
        expect(response.parsed_body["notes"]).to eq([])
      end
    end

    describe "GET /api/v1/notes/resolve" do
      it "resolves a target to a note of the current user" do
        note = Note.create!(user: user, kind: :permanent, title: "Pivoting")
        get "/api/v1/notes/resolve", params: { target: "pivoting" }
        expect(response).to have_http_status(:ok)
        expect(response.parsed_body).to eq("type" => "note", "hashid" => note.hashid)
      end

      it "resolves a target to a lesson by slug" do
        get "/api/v1/notes/resolve", params: { target: "sql-injection" }
        expect(response.parsed_body).to eq("type" => "lesson", "hashid" => lesson.hashid, "slug" => lesson.slug)
      end

      it "returns null when nothing resolves" do
        get "/api/v1/notes/resolve", params: { target: "inexistente-xyz" }
        expect(response.body).to eq("null")
      end

      it "does not resolve another user's note" do
        other = create(:user)
        Note.create!(user: other, kind: :permanent, title: "Secreto")
        get "/api/v1/notes/resolve", params: { target: "Secreto" }
        expect(response.body).to eq("null")
      end
    end

    describe "uniqueness of convenience notes" do
      it "rejects a second daily for the same user and date with 422" do
        Note.create!(user: user, kind: :daily, note_date: Date.current)
        dup = Note.new(user: user, kind: :daily, note_date: Date.current)
        expect(dup).not_to be_valid
        expect(dup.errors[:note_date]).to be_present
      end
    end
  end

  describe "authentication" do
    it "requires a signed-in user for backlinks" do
      note = Note.create!(user: user, kind: :permanent, title: "x")
      get "/api/v1/notes/#{note.hashid}/backlinks"
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
