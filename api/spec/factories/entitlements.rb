FactoryBot.define do
  factory :entitlement do
    user
    tier { :essential }
    starts_at { 1.day.ago }
    expires_at { nil }
  end
end
