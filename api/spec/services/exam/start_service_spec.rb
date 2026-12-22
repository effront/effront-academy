# frozen_string_literal: true

require "rails_helper"

RSpec.describe Exam::StartService, type: :service do
  let(:user) { create(:user) }
  let(:certification) { create(:certification) }
  let(:voucher) do
    create(:exam_voucher, user: user, certification: certification, max_attempts: 2)
  end

  it "inicia a 1a tentativa e redime o voucher" do
    attempt = described_class.new(user, voucher).call

    expect(attempt.attempt_number).to eq(1)
    expect(attempt.status).to eq("active")
    voucher.reload
    expect(voucher.status).to eq("redeemed")
    expect(voucher.attempts_used).to eq(1)
    expect(voucher.attempts_remaining).to eq(1)
  end

  it "permite a 2a tentativa (retake) depois de uma reprovacao" do
    first = described_class.new(user, voucher).call
    first.update!(status: :failed)

    second = nil
    expect { second = described_class.new(user.reload, voucher.reload).call }.not_to raise_error
    expect(second.attempt_number).to eq(2)
    voucher.reload
    expect(voucher.attempts_used).to eq(2)
    expect(voucher.attempts_remaining).to eq(0)
  end

  it "preserva o redeemed_at original na 2a tentativa" do
    described_class.new(user, voucher).call
    original_redeemed_at = voucher.reload.redeemed_at
    voucher.exam_attempts.first.update!(status: :failed)

    described_class.new(user.reload, voucher.reload).call
    expect(voucher.reload.redeemed_at).to be_within(1.second).of(original_redeemed_at)
  end

  it "bloqueia a 3a tentativa quando as tentativas acabam" do
    a1 = described_class.new(user, voucher).call
    a1.update!(status: :failed)
    a2 = described_class.new(user.reload, voucher.reload).call
    a2.update!(status: :failed)

    expect { described_class.new(user.reload, voucher.reload).call }
      .to raise_error(ServiceError, /disponível/)
  end
end
