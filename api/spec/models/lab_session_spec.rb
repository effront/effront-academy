# frozen_string_literal: true

require "rails_helper"

RSpec.describe LabSession, type: :model do
  let(:user) { create(:user) }
  let(:template) { create(:lab_template) }

  def build_session(challenge:)
    user.lab_sessions.create!(
      lab_template: template,
      status: :running,
      started_at: Time.current,
      expires_at: 1.hour.from_now,
      server_region: "sa-east-1",
      target_ip: "10.13.9.9",
      challenge: challenge
    )
  end

  describe "desafio de cracking por sessao" do
    let(:challenge) { Learning::CrackingChallenge.generate(session_id: "abc") }
    let(:session) { build_session(challenge: challenge) }

    it "reconhece uma sessao de cracking" do
      expect(session.cracking_challenge?).to be(true)
      expect(build_session(challenge: {}).cracking_challenge?).to be(false)
    end

    it "monta LAB_HASHES com uma linha usuario:md5 por usuario, sem plaintext" do
      env = session.challenge_hashes_env
      expect(env.lines.size).to eq(Learning::CrackingChallenge::USERS.size)
      expect(env).to match(/\Aana:[0-9a-f]{32}\n/)
      expect(env).not_to include("answer_sha")
    end

    it "devolve o answer_sha do usuario cobrado por uma question" do
      expect(session.challenge_answer_sha("ana")).to eq(challenge.dig("users", "ana", "answer_sha"))
      expect(session.challenge_answer_sha("inexistente")).to be_nil
    end
  end
end
