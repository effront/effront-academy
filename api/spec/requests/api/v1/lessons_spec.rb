# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Lessons', type: :request do
  describe 'GET /api/v1/lessons/:hashid' do
    it 'returns a free lesson without auth' do
      lesson = create(:lesson, access_level: :free, status: :published)
      create(:lesson_version, lesson: lesson, status: :published)

      get "/api/v1/lessons/#{lesson.hashid}"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['title']).to eq(lesson.title)
      expect(json['content_html']).to be_present
    end

    it 'returns 404 for nonexistent lesson' do
      get '/api/v1/lessons/nonexistent'
      expect(response).to have_http_status(:not_found)
    end
  end
end
