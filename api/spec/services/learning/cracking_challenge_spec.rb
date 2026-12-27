# frozen_string_literal: true

require "rails_helper"

RSpec.describe Learning::CrackingChallenge do
  let(:challenge) { described_class.generate(session_id: "sessao-1") }

  it "gera o tipo cracking-md5 com os 10 usuarios esperados" do
    expect(challenge["kind"]).to eq("cracking-md5")
    expect(challenge["users"].keys).to eq(described_class::USERS)
  end

  it "e deterministico para o mesmo session_id" do
    expect(described_class.generate(session_id: "sessao-1")).to eq(challenge)
  end

  it "difere entre sessoes (anti-cola)" do
    expect(described_class.generate(session_id: "sessao-2")).not_to eq(challenge)
  end

  it "so guarda md5 e answer_sha por usuario, nunca o plaintext" do
    challenge["users"].each_value do |data|
      expect(data.keys).to contain_exactly("md5", "answer_sha")
      expect(data["md5"]).to match(/\A[0-9a-f]{32}\z/)
      expect(data["answer_sha"]).to match(/\A[0-9a-f]{64}\z/)
    end
  end

  it "escolhe senhas que estao na wordlist (quebraveis) e com answer_sha coerente" do
    by_md5 = described_class::POOL.to_h { |p| [Digest::MD5.hexdigest(p), p] }
    challenge["users"].each_value do |data|
      plaintext = by_md5[data["md5"]]
      expect(plaintext).to be_present
      expect(data["answer_sha"]).to eq(Digest::SHA256.hexdigest(plaintext.downcase))
    end
  end
end
