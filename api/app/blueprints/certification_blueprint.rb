# frozen_string_literal: true

class CertificationBlueprint < Blueprinter::Base
  identifier :hashid

  fields :slug, :title, :abbreviation, :description, :exam_duration_days,
         :report_deadline_days, :passing_score, :voucher_price, :voucher_max_attempts,
         :voucher_validity_days, :status, :badge_image_url

  field :required_path do |cert|
    rp = cert.required_path
    rp ? { hashid: rp.hashid, title: rp.title, slug: rp.slug } : nil
  end
end
