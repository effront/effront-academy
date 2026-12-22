# frozen_string_literal: true

# Versao leve do LearningPathBlueprint: so os campos de identificacao da trilha,
# sem lessons/groups (que disparam N+1). Usado onde a trilha aparece como item de
# lista (ex: enrollments no dashboard e no progresso).
class LearningPathSummaryBlueprint < Blueprinter::Base
  identifier :hashid

  fields :slug, :title, :description
  field :difficulty, name: :difficulty
  field :status, name: :status
end
