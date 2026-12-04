# frozen_string_literal: true

require 'rails_helper'

RSpec.describe LearningPath, type: :model do
  subject { build(:learning_path) }

  describe 'validations' do
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:slug) }
    it { should validate_uniqueness_of(:slug) }
  end

  describe 'associations' do
    it { should have_many(:path_items).dependent(:destroy) }
    it { should have_many(:lessons).through(:path_items) }
    it { should have_many(:enrollments).dependent(:destroy) }
    it { should have_many(:users).through(:enrollments) }
  end
end
