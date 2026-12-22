# frozen_string_literal: true

class AddOrchestrationToChallenges < ActiveRecord::Migration[8.1]
  def change
    add_column :challenges, :docker_image, :string
    add_column :challenges, :exposed_port, :integer
    add_column :challenges, :flag_digest, :string
  end
end
