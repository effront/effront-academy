# frozen_string_literal: true

class LabTemplateBlueprint < Blueprinter::Base
  identifier :hashid

  fields :name, :docker_image, :description, :difficulty, :category,
         :ram_limit, :exposed_ports, :tags, :technologies,
         :xp_reward, :total_solves, :released_at

  view :detail do
    fields :learning_objectives, :lab_info, :story
  end
end
