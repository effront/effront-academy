FactoryBot.define do
  factory :user do
    name { Faker::Name.name }
    email { Faker::Internet.unique.email }
    password { 'Str0ng!Pass' }
    password_confirmation { 'Str0ng!Pass' }
    role { :student }
    confirmed_at { Time.current }

    trait :admin do
      role { :admin }
    end

    trait :editor do
      role { :editor }
    end

    trait :unconfirmed do
      confirmed_at { nil }
    end
  end
end
