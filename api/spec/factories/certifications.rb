FactoryBot.define do
  factory :certification do
    sequence(:title) { |n| "Certification #{n}" }
    sequence(:slug) { |n| "cert-#{n}" }
    sequence(:abbreviation) { |n| "C#{n}" }
    exam_duration_days { 7 }
    report_deadline_days { 7 }
    passing_score { 70 }
    retake_start_deadline_days { 14 }
    voucher_price { 299.00 }
  end
end
