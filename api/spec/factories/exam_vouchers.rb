FactoryBot.define do
  factory :exam_voucher do
    user
    certification
    source { "purchase" }
    status { :unused }
    max_attempts { 2 }
    attempts_used { 0 }
    purchased_at { Time.current }
    expires_at { 365.days.from_now }

    # 1a tentativa ja consumida, ainda com tentativa(s) restante(s).
    trait :redeemed do
      status { :redeemed }
      attempts_used { 1 }
      redeemed_at { Time.current }
    end

    # Todas as tentativas usadas.
    trait :exhausted do
      status { :redeemed }
      attempts_used { 2 }
      redeemed_at { Time.current }
    end

    trait :expired do
      expires_at { 1.day.ago }
    end

    trait :revoked do
      status { :revoked }
    end
  end
end
