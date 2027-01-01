# frozen_string_literal: true

require "rails_helper"

RSpec.describe LabCleanupJob, type: :job do
  let(:user) { create(:user) }
  let(:template) { create(:lab_template) }
  let(:lab_client) { instance_double(LabServerClient, destroy_session: true) }

  # Lock singleton do Redis neutralizado (sempre vence) por padrao, para os
  # testes de expiracao nao dependerem do Redis.
  let(:redis_conn) { instance_double(Redis, set: true) }

  before do
    allow(Sidekiq).to receive(:redis).and_yield(redis_conn)
    allow(LabServerClient).to receive(:new).and_return(lab_client)
    user.create_vpn_config!(
      public_key: "pk", private_key_encrypted: "sk",
      assigned_ip: "10.13.3.1", config_data: "cfg"
    )
  end

  def build_session(status:, expires_at:, started_at: 1.hour.ago, created_at: Time.current)
    LabSession.create!(
      user:, lab_template: template, status:, target_ip: "10.13.3.40",
      server_region: "sa-east-1", started_at:, expires_at:, created_at:
    )
  end

  describe "sessoes expiradas" do
    it "derruba o container no servidor e marca expired" do
      session = build_session(status: :running, expires_at: 5.minutes.ago)

      described_class.new.perform

      expect(lab_client).to have_received(:destroy_session).with(3)
      expect(session.reload).to be_expired
    end

    it "nao mexe em sessao running ainda dentro do prazo" do
      session = build_session(status: :running, expires_at: 30.minutes.from_now)

      described_class.new.perform

      expect(lab_client).not_to have_received(:destroy_session)
      expect(session.reload).to be_running
    end
  end

  describe "provisioning preso" do
    it "marca como failed depois de 10 minutos" do
      session = build_session(status: :provisioning, expires_at: 1.hour.from_now,
                              started_at: 15.minutes.ago, created_at: 15.minutes.ago)

      described_class.new.perform

      expect(session.reload).to be_failed
    end

    it "nao falha provisioning recente" do
      session = build_session(status: :provisioning, expires_at: 1.hour.from_now,
                              started_at: 2.minutes.ago, created_at: 2.minutes.ago)

      described_class.new.perform

      expect(session.reload).to be_provisioning
    end
  end

  describe "reagendamento singleton" do
    it "reagenda a proxima execucao quando vence o lock NX" do
      allow(redis_conn).to receive(:set).and_return(true)

      expect { described_class.new.perform }.to have_enqueued_job(described_class)
    end

    it "nao reagenda quando perde o lock NX (cadeia paralela morre)" do
      allow(redis_conn).to receive(:set).and_return(false)

      expect { described_class.new.perform }.not_to have_enqueued_job(described_class)
    end
  end
end
