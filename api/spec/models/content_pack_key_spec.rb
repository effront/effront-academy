# frozen_string_literal: true

require "rails_helper"

RSpec.describe ContentPackKey, type: :model do
  let(:keypair) { OpenSSL::PKey.generate_key("ED25519") }
  let(:public_pem) { keypair.public_to_pem }
  let(:private_pem) { keypair.private_to_pem }

  it "aceita uma chave publica PEM valida e calcula o fingerprint" do
    key = described_class.new(name: "Plataforma", public_key: public_pem)
    expect(key).to be_valid
    expect(key.fingerprint).to eq(Digest::SHA256.hexdigest(keypair.public_to_der))
  end

  it "rejeita PEM de chave privada colada por engano (B1)" do
    key = described_class.new(name: "Erro", public_key: private_pem)
    expect(key).not_to be_valid
    expect(key.errors[:public_key].join).to include("chave publica")
  end

  it "rejeita PEM invalido com erro legivel" do
    key = described_class.new(name: "Lixo", public_key: "nao e pem")
    expect(key).not_to be_valid
    expect(key.errors[:public_key].join).to include("PEM valida")
  end

  it "nao reabre a validacao de chave em update (so on: :create)" do
    key = described_class.create!(name: "OK", public_key: public_pem)
    key.name = "Renomeada"
    expect(key).to be_valid
  end
end
