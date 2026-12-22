# frozen_string_literal: true

class LearningPathBlueprint < Blueprinter::Base
  identifier :hashid

  fields :slug, :title, :description, :estimated_hours, :outcomes
  field :difficulty, name: :difficulty
  field :status, name: :status

  association :lessons, blueprint: LessonBlueprint do |path, _options|
    path.path_items.includes(:lesson).order(:position).map(&:lesson)
  end

  # Agrupa os itens da trilha em fases/grupos aninhados preservando a ordem,
  # itens sem fase caem em um grupo unico sem titulo.
  field :groups do |path, _options|
    ordered = path.path_items.includes(:lesson).order(:position)
    ordered.chunk_while { |a, b| a.phase == b.phase && a.group_title == b.group_title }.map do |items|
      head = items.first
      {
        phase: head.phase,
        group_title: head.group_title,
        group_description: head.group_description,
        lessons: items.map { |pi| { hashid: pi.lesson.hashid, slug: pi.lesson.slug, title: pi.lesson.title } }
      }
    end
  end
end
