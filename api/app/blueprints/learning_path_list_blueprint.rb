# frozen_string_literal: true

# Blueprint da LISTAGEM publica de trilhas (GET /api/v1/learning_paths).
# Leve de proposito: nao serializa o campo `groups` nem usa o LessonBlueprint
# completo (que dispara has_content/course_module por aula = N+1). Reaproveita a
# associacao `path_items` pre-carregada pelo controller (includes(path_items:
# :lesson)) e ordena em memoria, sem re-consultar o banco por trilha.
class LearningPathListBlueprint < Blueprinter::Base
  identifier :hashid

  fields :slug, :title, :description, :estimated_hours
  field :difficulty, name: :difficulty
  field :status, name: :status

  field :lessons do |path, _options|
    path.path_items.sort_by(&:position).filter_map do |item|
      lesson = item.lesson
      next unless lesson

      {
        hashid: lesson.hashid,
        slug: lesson.slug,
        title: lesson.title,
        access_level: lesson.access_level,
        duration_minutes: lesson.duration_minutes,
        xp: lesson.xp
      }
    end
  end
end
