# frozen_string_literal: true

require "rails_helper"

RSpec.describe WaitlistContactSyncJob do
  let(:entry) { WaitlistEntry.create!(email: "lead@ex.com", consent_at: Time.current) }

  it "faz no-op quando o Resend nao esta configurado" do
    allow(ResendContactsClient).to receive(:configured?).and_return(false)
    expect(ResendContactsClient).not_to receive(:new)
    described_class.perform_now(entry.id)
  end

  it "sincroniza o contato quando configurado" do
    allow(ResendContactsClient).to receive(:configured?).and_return(true)
    client = instance_double(ResendContactsClient)
    allow(ResendContactsClient).to receive(:new).and_return(client)
    expect(client).to receive(:add_contact).with(email: entry.email)
    described_class.perform_now(entry.id)
  end
end
