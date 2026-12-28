# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::TaskSubmissions (desafio por sessao)", type: :request do
  let(:user) { create(:user) }
  let(:template) { create(:lab_template) }

  let(:lesson) do
    lesson = create(:lesson)
    create(
      :lesson_version,
      lesson: lesson,
      status: :published,
      front_matter: {
        "room_mode" => true,
        "session_challenge" => "cracking-md5",
        "tasks" => [
          {
            "id" => "task-1",
            "title" => "Quebra",
            "questions" => [
              { "id" => "q1", "text" => "senha da ana?", "type" => "text", "challenge_key" => "ana" }
            ]
          }
        ]
      }
    )
    lesson
  end

  def start_cracking_session!
    session = user.lab_sessions.create!(
      lab_template: template,
      lesson_id: lesson.id,
      status: :running,
      started_at: Time.current,
      expires_at: 1.hour.from_now,
      server_region: "sa-east-1",
      target_ip: "10.13.9.9"
    )
    session.update!(challenge: Learning::CrackingChallenge.generate(session_id: session.id))
    session
  end

  def plaintext_for(session, key)
    by_md5 = Learning::CrackingChallenge::POOL.to_h { |p| [Digest::MD5.hexdigest(p), p] }
    by_md5[session.challenge.dig("users", key, "md5")]
  end

  def submit(answer)
    post "/api/v1/lessons/#{lesson.hashid}/tasks/submit",
         params: { task_id: "task-1", question_id: "q1", answer: answer }
  end

  before { sign_in user }

  it "responde 409 quando nao ha lab de cracking ativo" do
    submit("qualquer")
    expect(response).to have_http_status(:conflict)
    expect(JSON.parse(response.body).dig("error", "code")).to eq("LAB_NOT_STARTED")
  end

  it "aceita a senha correta da sessao (ignorando caixa e espacos)" do
    session = start_cracking_session!
    submit("  #{plaintext_for(session, 'ana').upcase}  ")
    expect(response).to have_http_status(:ok)
    expect(JSON.parse(response.body)["correct"]).to be(true)
  end

  it "recusa a senha errada" do
    start_cracking_session!
    submit("batata-que-nao-e-a-senha")
    expect(response).to have_http_status(:ok)
    expect(JSON.parse(response.body)["correct"]).to be(false)
  end

  it "anti-cola: a senha de outra sessao nao passa" do
    session = start_cracking_session!
    other = Learning::CrackingChallenge.generate(session_id: "sessao-de-outro-aluno")
    by_md5 = Learning::CrackingChallenge::POOL.to_h { |p| [Digest::MD5.hexdigest(p), p] }
    other_answer = by_md5[other.dig("users", "ana", "md5")]

    # Se por acaso a senha da ana coincidir entre as duas sessoes, o teste nao se aplica.
    skip "colisao rara de senha entre sessoes" if other_answer == plaintext_for(session, "ana")

    submit(other_answer)
    expect(JSON.parse(response.body)["correct"]).to be(false)
  end
end
