# frozen_string_literal: true

class UserBlueprint < Blueprinter::Base
  identifier :hashid

  fields :email, :name, :created_at
  field :role, name: :role
  field :confirmed, name: :confirmed do |user, _options|
    user.confirmed?
  end

  view :full do
    fields :username, :bio, :avatar_url, :theme, :locale,
           :notify_progress, :notify_new_content,
           :vm_region, :vm_persistence,
           :current_streak, :longest_streak,
           :last_activity_date, :streak_freezes_available,
           :hat_color, :profile_banner, :show_cert_badges,
           :github_url, :linkedin_url, :twitter_url, :youtube_url, :reddit_url, :website_url

    field :tier do |user, _options|
      user.tier
    end

    field :streak_status do |user, _options|
      user.streak_status
    end
  end
end
