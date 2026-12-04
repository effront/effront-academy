FactoryBot.define do
  factory :lesson_version do
    lesson
    content_raw { '# Test\n\nContent here' }
    content_html { '<h1>Test</h1><p>Content here</p>' }
    checksum { SecureRandom.hex(16) }
    git_sha { SecureRandom.hex(20) }
    status { :published }
  end
end
