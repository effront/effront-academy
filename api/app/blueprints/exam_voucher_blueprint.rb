# frozen_string_literal: true

class ExamVoucherBlueprint < Blueprinter::Base
  identifier :hashid

  fields :code, :status, :max_attempts, :attempts_used, :source,
         :purchased_at, :expires_at, :redeemed_at

  field :certification do |voucher|
    cert = voucher.certification
    { hashid: cert.hashid, title: cert.title, abbreviation: cert.abbreviation }
  end

  field :attempts_remaining do |voucher|
    voucher.attempts_remaining
  end

  field :available do |voucher|
    voucher.available?
  end
end
