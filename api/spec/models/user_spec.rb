# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  subject { build(:user) }

  describe "validations" do
    it { should validate_presence_of(:email) }
    it { should validate_uniqueness_of(:email).case_insensitive }
  end

  describe "associations" do
    it { should have_many(:enrollments).dependent(:destroy) }
    it { should have_many(:learning_paths).through(:enrollments) }
    it { should have_many(:lesson_progress).dependent(:destroy) }
    it { should have_many(:quiz_attempts).dependent(:destroy) }
  end

  describe "roles" do
    it "defaults to student" do
      user = described_class.new
      expect(user.role).to eq("student")
    end

    it "has admin role" do
      user = build(:user, :admin)
      expect(user.admin?).to be true
    end
  end

  describe "session invalidation on password change (N1b)" do
    let(:user) { create(:user) }

    it "rotates session_token when the password changes" do
      original = user.session_token
      expect(original).to be_present

      user.update!(password: "NewStr0ng!Pass", password_confirmation: "NewStr0ng!Pass")

      expect(user.reload.session_token).not_to eq(original)
    end

    it "keeps session_token when other attributes change" do
      original = user.session_token

      user.update!(bio: "pentest grey-box")

      expect(user.reload.session_token).to eq(original)
    end

    it "invalidates a pre-change session_token so old cookies fail validation" do
      stale = user.session_token
      user.update!(password: "An0ther!Pass", password_confirmation: "An0ther!Pass")

      # validate_session_token! compara session[:session_token] com o atual;
      # com o token rotacionado, o valor pre-troca deixa de bater.
      expect(stale).not_to eq(user.reload.session_token)
    end
  end
end
