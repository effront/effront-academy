# frozen_string_literal: true

module ForceJson
  extend ActiveSupport::Concern

  included do
    before_action :force_json_format
  end

  private

  def force_json_format
    request.format = :json
  end
end
