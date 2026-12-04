FactoryBot.define do
  factory :course_module do
    sequence(:title) { |n| "Module #{n}" }
    sequence(:slug) { |n| "module-#{n}" }
    sequence(:position) { |n| n }
  end
end
