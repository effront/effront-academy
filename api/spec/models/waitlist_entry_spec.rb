# frozen_string_literal: true

require "rails_helper"

RSpec.describe WaitlistEntry do
  it "normaliza o e-mail (strip + downcase)" do
    entry = described_class.create!(email: "  Lead@Example.COM ", consent_at: Time.current)
    expect(entry.email).to eq("lead@example.com")
  end

  it "exige e-mail e valida o formato" do
    expect(described_class.new(email: nil)).not_to be_valid
    expect(described_class.new(email: "naoeemail")).not_to be_valid
    expect(described_class.new(email: "ok@example.com")).to be_valid
  end

  it "impede e-mail duplicado ignorando maiuscula/minuscula" do
    described_class.create!(email: "dup@example.com", consent_at: Time.current)
    dup = described_class.new(email: "DUP@example.com")
    expect(dup).not_to be_valid
    expect(dup.errors.of_kind?(:email, :taken)).to be(true)
  end

  it "valida source e nivel contra a lista conhecida, mas aceita em branco" do
    expect(described_class.new(email: "a@b.com", source: "youtube")).to be_valid
    expect(described_class.new(email: "a@b.com", source: "canal-x")).not_to be_valid
    expect(described_class.new(email: "a@b.com", experience_level: "")).to be_valid
    expect(described_class.new(email: "a@b.com", experience_level: "ninja")).not_to be_valid
  end

  describe "#invite!" do
    let(:entry) { described_class.create!(email: "inv@example.com", consent_at: Time.current) }

    it "gera um convite de uso unico e marca como convidada" do
      code = entry.invite!
      expect(code).to be_a(InviteCode)
      expect(code.max_uses).to eq(1)
      expect(entry.reload).to be_invited
      expect(entry.invited_at).to be_present
      expect(entry.invite_code).to eq(code)
    end

    it "e idempotente (nao gera convite novo se ja convidada)" do
      first = entry.invite!
      expect(entry.invite!.id).to eq(first.id)
    end
  end

  it "#reject! marca como rejeitada" do
    entry = described_class.create!(email: "rej@example.com", consent_at: Time.current)
    entry.reject!
    expect(entry.reload).to be_rejected
  end
end
