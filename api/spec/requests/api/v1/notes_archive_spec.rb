# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Notes tags, archiving and export", type: :request do
  let(:user) { create(:user) }

  context "when authenticated" do
    before { sign_in user }

    describe "GET /api/v1/notes with ?tag=" do
      it "filters notes by a tag in the jsonb array" do
        Note.create!(user: user, kind: :permanent, title: "A", body_raw: "x", tags: %w[web xss])
        Note.create!(user: user, kind: :permanent, title: "B", body_raw: "y", tags: %w[crypto])

        get "/api/v1/notes", params: { tag: "web" }
        expect(response.parsed_body.length).to eq(1)
        expect(response.parsed_body.first["title"]).to eq("A")
      end
    end

    describe "archiving" do
      it "excludes archived notes from the default index and lists them with ?archived=true" do
        active = Note.create!(user: user, kind: :permanent, title: "ativa", body_raw: "a")
        archived = Note.create!(user: user, kind: :permanent, title: "velha", body_raw: "b")

        patch "/api/v1/notes/#{archived.hashid}/archive"
        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["archived_at"]).to be_present

        get "/api/v1/notes"
        expect(response.parsed_body.pluck("hashid")).to eq([active.hashid])

        get "/api/v1/notes", params: { archived: "true" }
        expect(response.parsed_body.pluck("hashid")).to eq([archived.hashid])
      end

      it "unarchives a note" do
        note = Note.create!(user: user, kind: :permanent, title: "x", body_raw: "a", archived_at: Time.current)
        patch "/api/v1/notes/#{note.hashid}/unarchive"
        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["archived_at"]).to be_nil
      end

      it "does not archive another user's note (404)" do
        other = create(:user)
        note = Note.create!(user: other, kind: :permanent, title: "x", body_raw: "a")
        patch "/api/v1/notes/#{note.hashid}/archive"
        expect(response).to have_http_status(:not_found)
      end

      it "excludes archived notes from backlinks" do
        target = Note.create!(user: user, kind: :permanent, title: "Alvo")
        source = Note.create!(user: user, kind: :permanent, title: "fonte", body_raw: "[[Alvo]]")
        source.update!(archived_at: Time.current)

        get "/api/v1/notes/#{target.hashid}/backlinks"
        expect(response.parsed_body).to eq([])
      end
    end

    describe "GET /api/v1/notes/export" do
      it "returns markdown of the scoped notes, excluding archived" do
        Note.create!(user: user, kind: :daily, note_date: Date.new(2026, 1, 1), title: "Dia 1", body_raw: "corpo 1")
        Note.create!(user: user, kind: :daily, note_date: Date.new(2026, 2, 1), title: "Dia 2", body_raw: "corpo 2")
        Note.create!(user: user, kind: :daily, note_date: Date.new(2025, 1, 1), title: "Velho", body_raw: "antigo",
                     archived_at: Time.current)

        get "/api/v1/notes/export", params: { kind: "daily", year: "2026" }
        expect(response).to have_http_status(:ok)
        expect(response.media_type).to eq("text/markdown")
        body = response.body
        expect(body).to include("# Dia 1").and include("corpo 1").and include("# Dia 2")
        expect(body).to include("---")
        expect(body).not_to include("Velho")
      end
    end
  end
end
