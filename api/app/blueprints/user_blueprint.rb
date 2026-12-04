# frozen_string_literal: true

class UserBlueprint < Blueprinter::Base
  identifier :hashid

  fields :email, :name, :created_at
  field :role, name: :role
  field :confirmed, name: :confirmed do |user, _options|
    user.confirmed?
  end
end
