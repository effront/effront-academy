# frozen_string_literal: true

require "rails_helper"

RSpec.describe WaitlistMailer do
  let(:entry) do
    WaitlistEntry.create!(email: "lead@example.com", source: "google",
                          experience_level: "iniciante", consent_at: Time.current)
  end

  describe "#confirmation" do
    it "vai pro lead e menciona a lista de espera" do
      mail = described_class.confirmation(entry)
      expect(mail.to).to eq(["lead@example.com"])
      expect(mail.subject).to include("lista de espera")
      expect(mail.body.encoded).to include("lista de espera")
    end
  end

  describe "#invitation" do
    it "inclui o link de cadastro com o token do convite" do
      entry.invite!
      mail = described_class.invitation(entry)
      expect(mail.to).to eq(["lead@example.com"])
      link = "/register?code=#{entry.invite_code.token}"
      expect(mail.text_part.decoded).to include(link)
      expect(mail.html_part.decoded).to include(link)
    end
  end

  describe "#new_lead" do
    it "nao envia sem LEADS_NOTIFY_TO" do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with("LEADS_NOTIFY_TO").and_return(nil)
      expect(described_class.new_lead(entry).to).to be_nil
    end

    it "envia para LEADS_NOTIFY_TO quando setado" do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with("LEADS_NOTIFY_TO").and_return("equipe@effront.gg")
      mail = described_class.new_lead(entry)
      expect(mail.to).to eq(["equipe@effront.gg"])
      expect(mail.body.encoded).to include("lead@example.com")
    end
  end

  describe RedirectAllMailInterceptor do
    it "redireciona o destinatario quando MAIL_REDIRECT_TO esta setado" do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with("MAIL_REDIRECT_TO").and_return("inbox@teste.com")

      message = Mail.new(to: "real@user.com", subject: "Oi", body: "corpo")
      described_class.delivering_email(message)

      expect(message.to).to eq(["inbox@teste.com"])
      expect(message.subject).to eq("[para: real@user.com] Oi")
    end

    it "nao mexe no e-mail sem MAIL_REDIRECT_TO" do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with("MAIL_REDIRECT_TO").and_return(nil)

      message = Mail.new(to: "real@user.com", subject: "Oi", body: "corpo")
      described_class.delivering_email(message)

      expect(message.to).to eq(["real@user.com"])
    end
  end
end
