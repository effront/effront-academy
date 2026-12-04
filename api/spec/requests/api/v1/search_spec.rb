# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Search', type: :request do
  describe 'GET /api/v1/search' do
    it 'returns empty when no query' do
      get '/api/v1/search'
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['lessons']).to eq([])
      expect(json['learning_paths']).to eq([])
    end

    it 'finds lessons by title' do
      mod = create(:course_module)
      create(:lesson, title: 'SQL Injection', course_module: mod, status: :published)
      create(:lesson, title: 'XSS Basics', course_module: mod, status: :published)

      get '/api/v1/search', params: { q: 'SQL' }
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['lessons'].length).to eq(1)
      expect(json['lessons'].first['title']).to eq('SQL Injection')
    end

    it 'finds learning paths by title' do
      create(:learning_path, title: 'Pentest Web', status: :published)

      get '/api/v1/search', params: { q: 'Pentest' }
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['learning_paths'].length).to eq(1)
    end

    it 'does not require authentication' do
      get '/api/v1/search', params: { q: 'test' }
      expect(response).not_to have_http_status(:unauthorized)
    end
  end
end
