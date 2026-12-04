FactoryBot.define do
  factory :lesson do
    course_module
    sequence(:title) { |n| "Lesson #{n}" }
    sequence(:slug) { |n| "lesson-#{n}" }
    access_level { :free }
    status { :published }
    duration_minutes { 30 }
    xp { 50 }
  end
end
