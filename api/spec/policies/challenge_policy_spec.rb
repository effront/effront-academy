# frozen_string_literal: true

require "rails_helper"

RSpec.describe ChallengePolicy, type: :policy do
  subject(:policy) { described_class.new(user, challenge) }

  let(:user) { create(:user) }

  def build_challenge(access_level:)
    Challenge.create!(slug: "c-#{SecureRandom.hex(4)}", name: "Desafio", category: "web",
                      difficulty: "easy", access_level: access_level)
  end

  def grant(tier)
    create(:entitlement, user: user, tier: tier, starts_at: 1.day.ago)
  end

  describe "#start? (gating por tier via AccessChecker)" do
    it "nega acesso sem usuario, mesmo em desafio gratuito" do
      policy = described_class.new(nil, build_challenge(access_level: :free))
      expect(policy.start?).to be(false)
    end

    it "libera desafio gratuito para qualquer usuario logado" do
      challenge = build_challenge(access_level: :free)
      expect(described_class.new(user, challenge).start?).to be(true)
    end

    it "nega desafio complete para usuario com tier essential (fecha o vazamento)" do
      challenge = build_challenge(access_level: :complete)
      grant(:essential)
      expect(described_class.new(user, challenge).start?).to be(false)
    end

    it "libera desafio complete para usuario com tier complete" do
      challenge = build_challenge(access_level: :complete)
      grant(:complete)
      expect(described_class.new(user, challenge).start?).to be(true)
    end

    it "resolve o tier pelo content_pack quando presente" do
      pack = create(:content_pack, access_level: :complete)
      challenge = Challenge.create!(slug: "c-#{SecureRandom.hex(4)}", name: "Desafio", category: "web",
                                    difficulty: "easy", access_level: :free, content_pack: pack)
      grant(:essential)
      expect(described_class.new(user, challenge).start?).to be(false)
    end
  end
end
