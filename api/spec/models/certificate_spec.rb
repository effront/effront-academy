# frozen_string_literal: true

require "rails_helper"

RSpec.describe Certificate, type: :model do
  let(:user) { create(:user) }
  let(:path) { create(:learning_path) }

  it "permite o certificado de trilha e o profissional coexistirem na mesma trilha" do
    create(:certification, required_path: path).tap do |certification|
      Certificate.create!(user:, learning_path: path, issued_at: Time.current)
      professional = Certificate.new(user:, learning_path: path, certification:, issued_at: Time.current)

      expect(professional).to be_valid
      expect { professional.save! }.not_to raise_error
    end

    expect(user.certificates.count).to eq(2)
    expect(user.certificates.where(certification_id: nil).count).to eq(1)
  end

  it "rejeita dois certificados de trilha para a mesma trilha" do
    Certificate.create!(user:, learning_path: path, issued_at: Time.current)
    duplicate = Certificate.new(user:, learning_path: path, issued_at: Time.current)

    expect(duplicate).not_to be_valid
  end

  it "rejeita dois certificados da mesma certificacao profissional para o mesmo usuario" do
    certification = create(:certification, required_path: path)
    Certificate.create!(user:, learning_path: path, certification:, issued_at: Time.current)
    duplicate = Certificate.new(user:, learning_path: path, certification:, issued_at: Time.current)

    expect(duplicate).not_to be_valid
  end
end
