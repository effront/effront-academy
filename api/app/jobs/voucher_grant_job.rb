# frozen_string_literal: true

class VoucherGrantJob < ApplicationJob
  queue_as :default

  def perform(txid:, reference_id:)
    user_id, cert_slug, _ts = reference_id.split("_", 3)

    user = User.find(user_id)
    cert = Certification.find_by!(slug: cert_slug)

    existing = ExamVoucher.find_by(
      user: user,
      certification: cert,
      status: %i[unused redeemed]
    )
    return if existing

    voucher = ExamVoucher.create!(
      user: user,
      certification: cert,
      code: SecureRandom.alphanumeric(16).upcase,
      status: :unused,
      source: "purchase",
      max_attempts: 2,
      attempts_used: 0,
      purchased_at: Time.current,
      expires_at: 365.days.from_now
    )
    AuditEvent.record(
      action: "exam.voucher_granted",
      user: user,
      auditable: voucher,
      metadata: { txid: txid, certification_slug: cert_slug }
    )

    ExamMailer.voucher_acquired(user, voucher).deliver_later
  end
end
