# frozen_string_literal: true

FactoryBot.define do
  factory :lab_template do
    sequence(:name) { |n| "Lab #{n}" }
    sequence(:docker_image) { |n| "vendor/target-#{n}" }
    ram_limit { 256 }
    exposed_ports { [80] }
    difficulty { "easy" }
    read_only { true }
    tmpfs_mounts { [] }
    cap_add { [] }

    trait :pinned do
      image_digest { "sha256:#{'a' * 64}" }
    end
  end
end
