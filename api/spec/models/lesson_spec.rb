# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Lesson, type: :model do
  subject { build(:lesson) }

  describe 'validations' do
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:slug) }
    it { should validate_uniqueness_of(:slug).scoped_to(:course_module_id) }
  end

  describe 'associations' do
    it { should belong_to(:course_module) }
    it { should have_many(:lesson_versions).dependent(:destroy) }
    it { should have_many(:path_items).dependent(:destroy) }
    it { should have_many(:quizzes).dependent(:destroy) }
  end

  describe '#current_version' do
    it 'returns the latest published version' do
      lesson = create(:lesson)
      _old = create(:lesson_version, lesson: lesson, status: :superseded)
      current = create(:lesson_version, lesson: lesson, status: :published)

      expect(lesson.current_version).to eq(current)
    end

    it 'returns nil when no published version exists' do
      lesson = create(:lesson)
      expect(lesson.current_version).to be_nil
    end
  end

  describe '.search' do
    it 'finds lessons by title' do
      create(:lesson, title: 'SQL Injection', status: :published)
      create(:lesson, title: 'XSS Basics', status: :published)

      results = described_class.published.search('SQL')
      expect(results.map(&:title)).to include('SQL Injection')
      expect(results.map(&:title)).not_to include('XSS Basics')
    end
  end
end
