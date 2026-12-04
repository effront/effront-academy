# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Enrollment, type: :model do
  describe 'associations' do
    it { should belong_to(:user) }
    it { should belong_to(:learning_path) }
  end

  describe 'uniqueness' do
    it 'prevents duplicate enrollment' do
      enrollment = create(:enrollment)
      duplicate = build(:enrollment, user: enrollment.user, learning_path: enrollment.learning_path)
      expect(duplicate).not_to be_valid
    end
  end
end
