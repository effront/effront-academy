# frozen_string_literal: true

require "rails_helper"

RSpec.describe Entitlements::AccessChecker, type: :service do
  let(:user) { create(:user) }

  def grant(tier)
    create(:entitlement, user: user, tier: tier, starts_at: 1.day.ago)
  end

  it "mantem a assinatura antiga por aula (free liberada)" do
    lesson = create(:lesson, access_level: :free)
    expect(described_class.can_access?(user: nil, lesson: lesson)).to be(true)
  end

  it "resolve o tier pelo content_pack quando presente (prioridade sobre o recurso)" do
    pack = create(:content_pack, access_level: :complete)
    lesson = create(:lesson, access_level: :free, content_pack: pack)
    grant(:essential)
    expect(described_class.can_access?(user: user, record: lesson)).to be(false)
  end

  it "libera quando o entitlement cobre o tier do pack" do
    pack = create(:content_pack, access_level: :essential)
    challenge = Challenge.create!(slug: "x", name: "X", category: "web", difficulty: "easy",
                                  content_pack: pack, access_level: :essential)
    grant(:complete)
    expect(described_class.can_access?(user: user, record: challenge)).to be(true)
  end

  it "trata recurso free sem entitlement como acessivel" do
    lab = LabTemplate.create!(name: "Lab", docker_image: "org/lab:free", ram_limit: 128, access_level: :free)
    expect(described_class.can_access?(user: nil, record: lab)).to be(true)
  end
end
