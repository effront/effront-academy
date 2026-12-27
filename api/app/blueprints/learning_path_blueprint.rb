# frozen_string_literal: true

class LearningPathBlueprint < Blueprinter::Base
  identifier :hashid

  fields :slug, :title, :description, :estimated_hours, :outcomes
  field :difficulty, name: :difficulty
  field :status, name: :status

  association :lessons, blueprint: LessonBlueprint do |path, _options|
    # includes(lesson: :course_module) evita N+1 no campo :course_module do
    # LessonBlueprint (uma query de course_module por aula).
    path.path_items.includes(lesson: :course_module).order(:position).map(&:lesson)
  end

  # Serializa uma aula de um grupo com o que o card da trilha precisa, incluindo
  # `required` (do PathItem) para a UI marcar grupos opcionais, como o nivelamento.
  def self.group_lesson(path_item)
    lesson = path_item.lesson
    {
      hashid: lesson.hashid,
      slug: lesson.slug,
      title: lesson.title,
      duration_minutes: lesson.duration_minutes,
      xp: lesson.xp,
      access_level: lesson.access_level,
      required: path_item.required
    }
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
        lessons: items.map { |pi| LearningPathBlueprint.group_lesson(pi) }
      }
    end
  end
end
