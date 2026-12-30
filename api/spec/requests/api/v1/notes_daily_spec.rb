# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Notes daily", type: :request do
  let(:user) { create(:user) }
  let(:today) { Time.current.in_time_zone("America/Sao_Paulo").to_date }

  context "when authenticated" do
    before { sign_in user }

    describe "GET /api/v1/notes/daily" do
      it "returns null when there is no daily for the date" do
        get "/api/v1/notes/daily", params: { date: "2026-01-01" }
        expect(response).to have_http_status(:ok)
        expect(response.body).to eq("null")
      end

      it "returns the daily for the given date" do
        note = Note.create!(user: user, kind: :daily, note_date: Date.new(2026, 1, 1), body_raw: "entrada")
        get "/api/v1/notes/daily", params: { date: "2026-01-01" }
        expect(response.parsed_body["hashid"]).to eq(note.hashid)
      end

      it "defaults to today in America/Sao_Paulo" do
        note = Note.create!(user: user, kind: :daily, note_date: today, body_raw: "hoje")
        get "/api/v1/notes/daily"
        expect(response.parsed_body["hashid"]).to eq(note.hashid)
      end
    end

    describe "PUT /api/v1/notes/daily" do
      it "creates the daily on first call and updates on the second (no duplicate)" do
        put "/api/v1/notes/daily", params: { date: "2026-02-02", body_raw: "primeira", title: "Dia" }
        expect(response).to have_http_status(:created)
        first = response.parsed_body["hashid"]

        put "/api/v1/notes/daily", params: { date: "2026-02-02", body_raw: "segunda" }
        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["hashid"]).to eq(first)
        expect(response.parsed_body["body_raw"]).to eq("segunda")
        expect(user.notes.daily.where(note_date: Date.new(2026, 2, 2)).count).to eq(1)
      end
    end

    describe "GET /api/v1/notes?kind=daily" do
      it "lists dailies ordered by note_date desc" do
        Note.create!(user: user, kind: :daily, note_date: Date.new(2026, 1, 1), body_raw: "a")
        Note.create!(user: user, kind: :daily, note_date: Date.new(2026, 3, 3), body_raw: "b")
        Note.create!(user: user, kind: :daily, note_date: Date.new(2026, 2, 2), body_raw: "c")

        get "/api/v1/notes", params: { kind: "daily" }
        dates = response.parsed_body.pluck("note_date")
        expect(dates).to eq(%w[2026-03-03 2026-02-02 2026-01-01])
      end
    end

    describe "POST /api/v1/notes with kind=permanent and tags" do
      it "creates a permanent note with tags (distillation target)" do
        post "/api/v1/notes",
             params: { note: { kind: "permanent", title: "Conceito", body_raw: "corpo", tags: %w[web xss] } }
        expect(response).to have_http_status(:created)
        expect(response.parsed_body["tags"]).to eq(%w[web xss])
      end
    end
  end
end
