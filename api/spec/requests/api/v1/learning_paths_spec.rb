# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::LearningPaths', type: :request do
  describe 'GET /api/v1/learning_paths' do
    it 'returns published learning paths' do
      create(:learning_path, status: :published)
      create(:learning_path, status: :draft)

      get '/api/v1/learning_paths'
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.length).to eq(1)
    end
  end

  describe 'GET /api/v1/learning_paths/:slug' do
    it 'returns a learning path with lessons' do
      path = create(:learning_path, status: :published)

      get "/api/v1/learning_paths/#{path.slug}"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['title']).to eq(path.title)
    end

    it 'returns 404 for missing path' do
      get '/api/v1/learning_paths/nonexistent'
      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'POST /api/v1/learning_paths/:slug/enroll' do
    it 'requires authentication' do
      path = create(:learning_path, status: :published)
      post "/api/v1/learning_paths/#{path.slug}/enroll"
      expect(response).to have_http_status(:unauthorized)
    end

    it 'enrolls an authenticated user' do
      user = create(:user)
      path = create(:learning_path, status: :published)

      sign_in user
      post "/api/v1/learning_paths/#{path.slug}/enroll"
      expect(response).to have_http_status(:created)
      expect(user.enrollments.count).to eq(1)
    end
  end
end
