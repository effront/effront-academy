# frozen_string_literal: true

require "rails_helper"

RSpec.describe CertificateIssueJob, type: :job do
  let(:user) { create(:user) }
  let(:path) { create(:learning_path) }

  before do
    allow(Learning::ProgressCalculator).to receive(:call).and_return(completed_path: true)
    allow_any_instance_of(CertificatePdfGenerator).to receive(:generate_and_upload!) # rubocop:disable RSpec/AnyInstance
    allow(XpGrantJob).to receive(:perform_later)
  end

  it "emite o certificado de trilha quando a trilha esta concluida" do
    expect do
      described_class.perform_now(user.id, path.id)
    end.to change { user.certificates.where(certification_id: nil).count }.by(1)
  end

  it "emite o certificado de trilha mesmo quando ja existe um certificado profissional na mesma trilha" do
    certification = create(:certification, required_path: path)
    Certificate.create!(user:, learning_path: path, certification:, issued_at: Time.current)

    expect do
      described_class.perform_now(user.id, path.id)
    end.to change { user.certificates.where(certification_id: nil).count }.by(1)

    expect(user.certificates.count).to eq(2)
  end

  it "nao duplica o certificado de trilha em reexecucoes" do
    described_class.perform_now(user.id, path.id)

    expect do
      described_class.perform_now(user.id, path.id)
    end.not_to change(Certificate, :count)
  end

  it "concede o XP de conclusao de trilha ao emitir o certificado" do
    described_class.perform_now(user.id, path.id)

    expect(XpGrantJob).to have_received(:perform_later).with(
      user.id, :path_complete, 500, hash_including(source_type: "LearningPath", source_id: path.id)
    )
  end
end
