# frozen_string_literal: true

class ChallengeBlueprint < Blueprinter::Base
  identifier :hashid

  fields :slug, :name, :category, :difficulty, :is_free,
         :xp_reward, :total_solves, :image_url, :tags, :technologies,
         :released_at

  view :detail do
    fields :description, :target_url
  end
end
