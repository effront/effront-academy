# frozen_string_literal: true

require "rails_helper"

RSpec.describe "API::V1::Waitlist" do
  let(:path) { "/api/v1/waitlist" }

  def post_waitlist(payload)
    post path, params: { waitlist: payload }, as: :json
  end

  it "cadastra um lead valido e responde generico" do
    expect do
      post_waitlist(email: "novo@lead.com", consent: true, source: "google")
    end.to change(WaitlistEntry, :count).by(1)

    expect(response).to have_http_status(:created)
    expect(response.parsed_body["message"]).to include("lista de espera")
    entry = WaitlistEntry.last
    expect(entry.email).to eq("novo@lead.com")
    expect(entry.consent_at).to be_present
  end

  it "responde identico pra e-mail ja na lista, sem criar outro nem revelar" do
    WaitlistEntry.create!(email: "ja@lead.com", consent_at: Time.current)

    expect do
      post_waitlist(email: "JA@lead.com", consent: true)
    end.not_to change(WaitlistEntry, :count)

    expect(response).to have_http_status(:created)
    expect(response.parsed_body["message"]).to include("lista de espera")
  end

  it "exige consentimento" do
    expect do
      post_waitlist(email: "semconsent@lead.com")
    end.not_to change(WaitlistEntry, :count)

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.parsed_body.dig("error", "code")).to eq("CONSENT_REQUIRED")
  end

  it "ignora silenciosamente quando o honeypot e preenchido" do
    expect do
      post_waitlist(email: "bot@lead.com", consent: true, website: "http://spam")
    end.not_to change(WaitlistEntry, :count)

    expect(response).to have_http_status(:created)
    expect(WaitlistEntry.exists?(email: "bot@lead.com")).to be(false)
  end

  it "recusa e-mail invalido com mensagem em PT" do
    post_waitlist(email: "naoeemail", consent: true)
    expect(response).to have_http_status(:unprocessable_content)
    expect(response.parsed_body.dig("error", "message")).to eq("Email não parece um e-mail válido")
  end
end
