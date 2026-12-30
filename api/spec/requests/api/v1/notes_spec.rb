# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Notes", type: :request do
  let(:user) { create(:user) }
  let(:lesson) { create(:lesson) }

  describe "authentication" do
    it "returns 401 without a signed-in user" do
      get "/api/v1/notes"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  context "when authenticated" do
    before { sign_in user }

    describe "POST /api/v1/notes" do
      it "creates a permanent note and returns the blueprint" do
        post "/api/v1/notes", params: { note: { kind: "permanent", title: "Minha nota", body_raw: "# Olá" } }

        expect(response).to have_http_status(:created)
        json = response.parsed_body
        expect(json["kind"]).to eq("permanent")
        expect(json["title"]).to eq("Minha nota")
        expect(json["hashid"]).to be_present
        expect(json["body_html"]).to include("Olá")
        expect(user.notes.count).to eq(1)
      end

      it "sanitizes malicious markdown into body_html on save" do
        post "/api/v1/notes",
             params: { note: { kind: "permanent", body_raw: "texto <script>alert(1)</script> fim" } }

        expect(response).to have_http_status(:created)
        body_html = response.parsed_body["body_html"]
        expect(body_html).not_to include("<script>")
        expect(body_html).not_to include("alert(1)")
      end

      it "requires lesson_id for a lesson_note" do
        post "/api/v1/notes", params: { note: { kind: "lesson_note", body_raw: "x" } }
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.parsed_body.dig("error", "code")).to eq("VALIDATION_ERROR")
      end

      it "resolves lesson_hashid into the lesson association" do
        post "/api/v1/notes",
             params: { note: { kind: "lesson_note", lesson_hashid: lesson.hashid, body_raw: "x" } }

        expect(response).to have_http_status(:created)
        expect(response.parsed_body["lesson_hashid"]).to eq(lesson.hashid)
      end
    end

    describe "GET /api/v1/notes" do
      it "lists only the current user's notes and filters by kind" do
        Note.create!(user: user, kind: :permanent, body_raw: "a")
        Note.create!(user: user, kind: :daily, note_date: Date.current, body_raw: "b")

        get "/api/v1/notes", params: { kind: "daily" }
        expect(response).to have_http_status(:ok)
        expect(response.parsed_body.length).to eq(1)
        expect(response.parsed_body.first["kind"]).to eq("daily")
      end

      it "searches notes by content" do
        Note.create!(user: user, kind: :permanent, title: "SQL injection", body_raw: "payload")
        Note.create!(user: user, kind: :permanent, title: "XSS", body_raw: "outro")

        get "/api/v1/notes", params: { q: "injection" }
        expect(response.parsed_body.length).to eq(1)
        expect(response.parsed_body.first["title"]).to eq("SQL injection")
      end
    end

    describe "GET /api/v1/notes/:id" do
      it "shows the note" do
        note = Note.create!(user: user, kind: :permanent, body_raw: "a")
        get "/api/v1/notes/#{note.hashid}"
        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["hashid"]).to eq(note.hashid)
      end
    end

    describe "PATCH /api/v1/notes/:id" do
      it "updates the note and re-renders body_html" do
        note = Note.create!(user: user, kind: :permanent, body_raw: "velho")
        patch "/api/v1/notes/#{note.hashid}", params: { note: { body_raw: "**novo**" } }

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["body_raw"]).to eq("**novo**")
        expect(response.parsed_body["body_html"]).to include("<strong>novo</strong>")
      end
    end

    describe "DELETE /api/v1/notes/:id" do
      it "destroys the note" do
        note = Note.create!(user: user, kind: :permanent, body_raw: "a")
        delete "/api/v1/notes/#{note.hashid}"
        expect(response).to have_http_status(:no_content)
        expect(Note.exists?(note.id)).to be(false)
      end
    end

    describe "ownership (dono-only)" do
      let(:other) { create(:user) }
      let(:other_note) { Note.create!(user: other, kind: :permanent, body_raw: "secreto") }

      it "does not show another user's note (404)" do
        get "/api/v1/notes/#{other_note.hashid}"
        expect(response).to have_http_status(:not_found)
      end

      it "does not update another user's note (404)" do
        patch "/api/v1/notes/#{other_note.hashid}", params: { note: { body_raw: "hack" } }
        expect(response).to have_http_status(:not_found)
        expect(other_note.reload.body_raw).to eq("secreto")
      end

      it "does not destroy another user's note (404)" do
        delete "/api/v1/notes/#{other_note.hashid}"
        expect(response).to have_http_status(:not_found)
        expect(Note.exists?(other_note.id)).to be(true)
      end
    end

    describe "GET /api/v1/lessons/:hashid/note" do
      it "returns null when there is no note for the lesson" do
        get "/api/v1/lessons/#{lesson.hashid}/note"
        expect(response).to have_http_status(:ok)
        expect(response.body).to eq("null")
      end

      it "returns the lesson note when it exists" do
        note = Note.create!(user: user, kind: :lesson_note, lesson: lesson, body_raw: "nota da aula")
        get "/api/v1/lessons/#{lesson.hashid}/note"
        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["hashid"]).to eq(note.hashid)
      end
    end

    describe "PUT /api/v1/lessons/:hashid/note (upsert)" do
      it "creates the lesson note on first call and updates on the second (no duplicate)" do
        put "/api/v1/lessons/#{lesson.hashid}/note", params: { body_raw: "primeira" }
        expect(response).to have_http_status(:created)
        first_hashid = response.parsed_body["hashid"]

        put "/api/v1/lessons/#{lesson.hashid}/note", params: { body_raw: "segunda" }
        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["hashid"]).to eq(first_hashid)
        expect(response.parsed_body["body_raw"]).to eq("segunda")

        expect(user.notes.lesson_note.where(lesson: lesson).count).to eq(1)
      end
    end
  end
end
