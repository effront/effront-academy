# frozen_string_literal: true

require "rails_helper"

RSpec.describe "API::V1::Admin::WaitlistEntries" do
  let(:admin) { create(:user, :admin) }
  let!(:pendente) { WaitlistEntry.create!(email: "p@lead.com", source: "google", consent_at: Time.current) }
  let!(:convidada) do
    WaitlistEntry.create!(email: "c@lead.com", status: :invited, invited_at: Time.current, consent_at: Time.current)
  end

  it "exige admin" do
    get "/api/v1/admin/waitlist_entries"
    expect(response).to have_http_status(:unauthorized).or have_http_status(:forbidden)

    sign_in create(:user)
    get "/api/v1/admin/waitlist_entries"
    expect(response).to have_http_status(:forbidden)
  end

  context "como admin" do
    before { sign_in admin }

    around do |example|
      prev = ActiveJob::Base.queue_adapter
      ActiveJob::Base.queue_adapter = :test
      example.run
      ActiveJob::Base.queue_adapter = prev
    end

    it "lista as entradas e filtra por status" do
      get "/api/v1/admin/waitlist_entries"
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.size).to eq(2)

      get "/api/v1/admin/waitlist_entries", params: { status: "pending" }
      emails = response.parsed_body.pluck("email")
      expect(emails).to contain_exactly("p@lead.com")
    end

    it "gera um convite a partir de uma entrada, a marca como convidada e envia o convite" do
      expect do
        post "/api/v1/admin/waitlist_entries/#{pendente.id}/invite"
      end.to have_enqueued_mail(WaitlistMailer, :invitation)

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body["status"]).to eq("invited")
      expect(body["invite_token"]).to be_present
      expect(pendente.reload).to be_invited
      expect(InviteCode.find_by(token: body["invite_token"]).max_uses).to eq(1)
    end

    it "rejeita uma entrada" do
      post "/api/v1/admin/waitlist_entries/#{pendente.id}/reject"
      expect(response).to have_http_status(:ok)
      expect(pendente.reload).to be_rejected
    end
  end
end
