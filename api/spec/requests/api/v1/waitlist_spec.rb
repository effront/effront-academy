# frozen_string_literal: true

require "rails_helper"

RSpec::Matchers.define_negated_matcher :avoid_changing, :change
RSpec::Matchers.define_negated_matcher :avoid_enqueuing_mail, :have_enqueued_mail

RSpec.describe "API::V1::Waitlist" do
  let(:path) { "/api/v1/waitlist" }

  around do |example|
    prev = ActiveJob::Base.queue_adapter
    ActiveJob::Base.queue_adapter = :test
    example.run
    ActiveJob::Base.queue_adapter = prev
  end

  def post_waitlist(payload)
    post path, params: { waitlist: payload }, as: :json
  end

  it "cadastra um lead valido, responde generico e dispara a confirmacao" do
    expect do
      post_waitlist(email: "novo@lead.com", consent: true, source: "google")
    end.to change(WaitlistEntry, :count).by(1)
                                        .and have_enqueued_mail(WaitlistMailer, :confirmation)

    expect(response).to have_http_status(:created)
    expect(response.parsed_body["message"]).to include("lista de espera")
    entry = WaitlistEntry.last
    expect(entry.email).to eq("novo@lead.com")
    expect(entry.consent_at).to be_present
  end

  it "sincroniza o lead na audiencia do Resend quando configurado" do
    allow(ResendAudienceClient).to receive(:configured?).and_return(true)

    expect do
      post_waitlist(email: "aud@lead.com", consent: true)
    end.to have_enqueued_job(WaitlistAudienceSyncJob)
  end

  it "avisa a equipe quando LEADS_NOTIFY_TO esta setado" do
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:[]).with("LEADS_NOTIFY_TO").and_return("equipe@effront.gg")

    expect do
      post_waitlist(email: "outro@lead.com", consent: true)
    end.to have_enqueued_mail(WaitlistMailer, :new_lead)
  end

  it "responde identico pra e-mail ja na lista, sem criar outro, revelar nem reenviar" do
    WaitlistEntry.create!(email: "ja@lead.com", consent_at: Time.current)

    expect do
      post_waitlist(email: "JA@lead.com", consent: true)
    end.to avoid_changing(WaitlistEntry, :count)
      .and avoid_enqueuing_mail(WaitlistMailer, :confirmation)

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

  it "ignora silenciosamente quando o honeypot e preenchido, sem e-mail" do
    expect do
      post_waitlist(email: "bot@lead.com", consent: true, website: "http://spam")
    end.to avoid_changing(WaitlistEntry, :count)
      .and avoid_enqueuing_mail(WaitlistMailer, :confirmation)

    expect(response).to have_http_status(:created)
    expect(WaitlistEntry.exists?(email: "bot@lead.com")).to be(false)
  end

  it "recusa e-mail invalido com mensagem em PT" do
    post_waitlist(email: "naoeemail", consent: true)
    expect(response).to have_http_status(:unprocessable_content)
    expect(response.parsed_body.dig("error", "message")).to eq("Email não parece um e-mail válido")
  end
end
