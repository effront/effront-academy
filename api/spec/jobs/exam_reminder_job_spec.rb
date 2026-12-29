# frozen_string_literal: true

require "rails_helper"

RSpec.describe ExamReminderJob, type: :job do
  let(:user) { create(:user) }
  let(:certification) { create(:certification) }
  let(:voucher) { create(:exam_voucher, user:, certification:) }

  # Lock singleton do Redis neutralizado (sempre vence) por padrao, para os
  # testes de notificacao nao dependerem do Redis.
  let(:redis_conn) { instance_double(Redis, set: true) }

  before { allow(Sidekiq).to receive(:redis).and_yield(redis_conn) }

  def mailer_double
    instance_double(ActionMailer::MessageDelivery, deliver_later: true)
  end

  describe "lembrete de voucher expirando" do
    let!(:voucher) do
      create(:exam_voucher, user:, certification:, status: :unused, expires_at: 30.days.from_now)
    end

    it "envia uma vez e marca expiring_reminded_at" do
      allow(ExamMailer).to receive(:voucher_expiring).and_return(mailer_double)

      described_class.new.perform

      expect(ExamMailer).to have_received(:voucher_expiring).once
      expect(voucher.reload.expiring_reminded_at).to be_present
    end

    it "nao reenvia em execucoes seguintes (dedup)" do
      allow(ExamMailer).to receive(:voucher_expiring).and_return(mailer_double)

      3.times { described_class.new.perform }

      expect(ExamMailer).to have_received(:voucher_expiring).once
    end

    it "ignora voucher fora da janela de 29-31 dias" do
      allow(ExamMailer).to receive(:voucher_expiring).and_return(mailer_double)
      voucher.update!(expires_at: 10.days.from_now)

      described_class.new.perform

      expect(ExamMailer).not_to have_received(:voucher_expiring)
    end

    it "ignora voucher ja redimido" do
      allow(ExamMailer).to receive(:voucher_expiring).and_return(mailer_double)
      voucher.update!(status: :redeemed)

      described_class.new.perform

      expect(ExamMailer).not_to have_received(:voucher_expiring)
    end
  end

  describe "lembrete de lab expirando" do
    let!(:attempt) do
      ExamAttempt.create!(user:, certification:, exam_voucher: voucher, status: :active,
                          attempt_number: 1, lab_expires_at: 24.hours.from_now)
    end

    it "envia uma vez e marca lab_expiring_reminded_at" do
      allow(ExamMailer).to receive(:lab_expiring).and_return(mailer_double)

      2.times { described_class.new.perform }

      expect(ExamMailer).to have_received(:lab_expiring).once
      expect(attempt.reload.lab_expiring_reminded_at).to be_present
    end
  end

  describe "lembrete de prazo de relatorio" do
    let!(:attempt) do
      ExamAttempt.create!(user:, certification:, exam_voucher: voucher, status: :lab_completed,
                          attempt_number: 1, report_deadline: 24.hours.from_now)
    end

    it "envia uma vez e marca report_deadline_reminded_at" do
      allow(ExamMailer).to receive(:report_deadline_approaching).and_return(mailer_double)

      2.times { described_class.new.perform }

      expect(ExamMailer).to have_received(:report_deadline_approaching).once
      expect(attempt.reload.report_deadline_reminded_at).to be_present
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
