# frozen_string_literal: true

require "rails_helper"

RSpec.describe ExamVoucher, type: :model do
  describe "associations" do
    it { should belong_to(:user) }
    it { should belong_to(:certification) }
  end

  describe "#attempts_remaining" do
    it "subtrai attempts_used de max_attempts" do
      voucher = build(:exam_voucher, max_attempts: 2, attempts_used: 1)
      expect(voucher.attempts_remaining).to eq(1)
    end
  end

  describe "#available?" do
    it "disponivel quando unused, com tentativas e nao expirado" do
      voucher = build(:exam_voucher, status: :unused, attempts_used: 0, expires_at: 10.days.from_now)
      expect(voucher).to be_available
    end

    it "continua disponivel depois de redimido enquanto ha tentativas (retake)" do
      voucher = build(:exam_voucher, :redeemed, max_attempts: 2, attempts_used: 1, expires_at: 10.days.from_now)
      expect(voucher).to be_available
    end

    it "indisponivel quando as tentativas acabaram" do
      voucher = build(:exam_voucher, :exhausted, max_attempts: 2, expires_at: 10.days.from_now)
      expect(voucher).not_to be_available
    end

    it "indisponivel quando expirado" do
      voucher = build(:exam_voucher, :expired, status: :unused, attempts_used: 0)
      expect(voucher).not_to be_available
    end

    it "indisponivel quando revogado" do
      voucher = build(:exam_voucher, :revoked, attempts_used: 0, expires_at: 10.days.from_now)
      expect(voucher).not_to be_available
    end
  end
end
