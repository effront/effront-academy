# frozen_string_literal: true

class UserBlueprint < Blueprinter::Base
  identifier :hashid

  fields :email, :name, :created_at
  field :role, name: :role
  field :confirmed, name: :confirmed do |user, _options|
    user.confirmed?
  end

  view :full do
    fields :username, :avatar_url, :theme, :locale,
           :notify_progress, :notify_new_content,
           :vm_region, :vm_persistence,
           :current_streak, :longest_streak,
           :last_activity_date, :streak_freezes_available,
           :github_url, :linkedin_url, :twitter_url, :website_url

    field :streak_status do |user, _options|
      user.streak_status
    end
  end
end
