# frozen_string_literal: true

require "rails_helper"

# Troca de senha autenticada via PATCH /api/v1/users (registrations#update).
# O fix N1b gira o session_token e invalida TODAS as sessoes; o override mantem
# APENAS a sessao que trocou a senha valida (re-sync do session[:session_token]).
RSpec.describe "Api::V1::Registrations password change", type: :request do
  let(:password) { "Str0ng!Pass" }
  let(:new_password) { "N3w!Str0ngPass" }
  let(:user) { create(:user, password: password, password_confirmation: password) }

  def login(sess, email, pwd)
    sess.post("/api/v1/users/sign_in", params: { user: { email: email, password: pwd } }, as: :json)
  end

  it "keeps the acting session valid and invalidates other sessions" do
    acting = open_session
    other = open_session
    login(acting, user.email, password)
    login(other, user.email, password)
    expect(acting.response).to have_http_status(:ok)
    expect(other.response).to have_http_status(:ok)

    acting.patch(
      "/api/v1/users",
      params: { user: { current_password: password, password: new_password, password_confirmation: new_password } },
      as: :json
    )
    expect(acting.response).to have_http_status(:ok)

    # A sessao que trocou a senha continua autenticada (sem re-login).
    acting.get("/api/v1/me")
    expect(acting.response).to have_http_status(:ok)

    # As outras sessoes (token antigo) morrem (N1b preservado).
    other.get("/api/v1/me")
    expect(other.response).to have_http_status(:unauthorized)
  end

  it "requires the current password to change it" do
    acting = open_session
    login(acting, user.email, password)

    acting.patch(
      "/api/v1/users",
      params: { user: { current_password: "wrong-password", password: new_password,
                        password_confirmation: new_password } },
      as: :json
    )
    expect(acting.response).to have_http_status(:unprocessable_content)
    expect(user.reload.valid_password?(password)).to be(true)
  end

  it "does not rotate the session on a non-password update" do
    acting = open_session
    login(acting, user.email, password)
    token_before = user.reload.session_token

    # Troca de email (com current_password) nao altera encrypted_password, entao
    # NAO gira o session_token nem invalida a sessao.
    acting.patch(
      "/api/v1/users",
      params: { user: { current_password: password, email: "novo-#{user.email}" } },
      as: :json
    )
    expect(acting.response).to have_http_status(:ok)
    expect(user.reload.session_token).to eq(token_before)
    acting.get("/api/v1/me")
    expect(acting.response).to have_http_status(:ok)
  end
end
