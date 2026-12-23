# frozen_string_literal: true

class ContentPackBlueprint < Blueprinter::Base
  identifier :hashid

  fields :slug, :name, :description, :author, :access_level, :status,
         :created_at, :updated_at

  view :detail do
    field :metadata
    association :content_pack_versions, blueprint: ContentPackVersionBlueprint
  end
end
