# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User, type: :model do
  subject { build(:user) }

  describe 'validations' do
    it { should validate_presence_of(:email) }
    it { should validate_uniqueness_of(:email).case_insensitive }
  end

  describe 'associations' do
    it { should have_many(:enrollments).dependent(:destroy) }
    it { should have_many(:learning_paths).through(:enrollments) }
    it { should have_many(:lesson_progress).dependent(:destroy) }
    it { should have_many(:quiz_attempts).dependent(:destroy) }
  end

  describe 'roles' do
    it 'defaults to student' do
      user = described_class.new
      expect(user.role).to eq('student')
    end

    it 'has admin role' do
      user = build(:user, :admin)
      expect(user.admin?).to be true
    end
  end
end
