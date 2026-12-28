# frozen_string_literal: true

require "rails_helper"

RSpec.describe ResendAudienceClient do
  def configure(key: "test_key", aud: "aud_123")
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:fetch).and_call_original
    { "RESEND_API_KEY" => key, "RESEND_AUDIENCE_ID" => aud }.each do |name, value|
      allow(ENV).to receive(:[]).with(name).and_return(value)
      allow(ENV).to receive(:fetch).with(name).and_return(value)
    end
  end

  def stub_http(response)
    http = instance_double(Net::HTTP)
    allow(Net::HTTP).to receive(:new).and_return(http)
    allow(http).to receive(:use_ssl=)
    allow(http).to receive(:open_timeout=)
    allow(http).to receive(:read_timeout=)
    allow(http).to receive(:request).and_return(response)
  end

  describe ".configured?" do
    it "e false sem as variaveis" do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with("RESEND_API_KEY").and_return(nil)
      expect(described_class).not_to be_configured
    end

    it "e true com as duas setadas" do
      configure
      expect(described_class).to be_configured
    end
  end

  describe "#add_contact" do
    it "faz no-op (sem HTTP) quando nao configurado" do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with("RESEND_API_KEY").and_return(nil)
      expect(Net::HTTP).not_to receive(:new)
      expect(described_class.new.add_contact(email: "a@b.com")).to be(false)
    end

    it "posta e retorna true no sucesso" do
      configure
      stub_http(Net::HTTPCreated.new("1.1", "201", "Created"))
      expect(described_class.new.add_contact(email: "a@b.com")).to be(true)
    end

    it "trata contato ja existente (422) como sucesso idempotente" do
      configure
      stub_http(Net::HTTPUnprocessableEntity.new("1.1", "422", "Unprocessable"))
      expect(described_class.new.add_contact(email: "a@b.com")).to be(true)
    end

    it "levanta Error em falha transiente (pro job repetir)" do
      configure
      stub_http(Net::HTTPInternalServerError.new("1.1", "500", "Error"))
      expect { described_class.new.add_contact(email: "a@b.com") }
        .to raise_error(ResendAudienceClient::Error)
    end
  end
end
