# frozen_string_literal: true

class ChallengeBlueprint < Blueprinter::Base
  identifier :hashid

  fields :slug, :name, :category, :difficulty, :is_free,
         :xp_reward, :total_solves, :image_url, :tags, :technologies,
         :released_at

  view :detail do
    fields :description, :target_url

    field :environment_available do |_challenge, _options|
      ActiveModel::Type::Boolean.new.cast(ENV["CHALLENGE_ORCHESTRATION_ENABLED"]) || false
    end

    field :solved do |challenge, options|
      user = options[:current_user]
      user.present? && challenge.solved_by?(user)
    end
  end
end
