FactoryBot.define do
  factory :learning_path do
    sequence(:title) { |n| "Path #{n}" }
    sequence(:slug) { |n| "path-#{n}" }
    description { 'A learning path' }
    difficulty { :beginner }
    status { :published }
    estimated_hours { 10 }
  end
end
