# frozen_string_literal: true

require "rails_helper"

RSpec.describe VoucherGrantJob, type: :job do
  let(:user) { create(:user) }
  let(:certification) do
    Certification.create!(
      slug: "cert-vgj-test",
      title: "Cert VGJ Test",
      abbreviation: "CVT",
      voucher_max_attempts: 3,
      voucher_validity_days: 180
    )
  end

  it "cria o voucher com max_attempts e validade vindos da certification" do
    reference_id = "#{user.id}_#{certification.slug}_#{Time.current.to_i}"

    described_class.new.perform(txid: "tx_123", reference_id: reference_id)

    voucher = ExamVoucher.last
    expect(voucher.user).to eq(user)
    expect(voucher.certification).to eq(certification)
    expect(voucher.max_attempts).to eq(3)
    expect(voucher.expires_at).to be_within(1.minute).of(180.days.from_now)
  end

  it "usa os defaults (2 / 365) quando a certification nao customiza" do
    default_cert = Certification.create!(slug: "cert-default", title: "Default", abbreviation: "DEF")
    reference_id = "#{user.id}_#{default_cert.slug}_#{Time.current.to_i}"

    described_class.new.perform(txid: "tx_456", reference_id: reference_id)

    voucher = ExamVoucher.last
    expect(voucher.max_attempts).to eq(2)
    expect(voucher.expires_at).to be_within(1.minute).of(365.days.from_now)
  end
end
