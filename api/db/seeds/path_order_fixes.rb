# frozen_string_literal: true

# Reordena "Metodologias de Pentest" para vir antes de "Tipos de Atacantes" em toda
# trilha onde as duas aparecem. A ordenacao padrao por slug ja deixa metodologias
# antes (m < t), mas bases ja semeadas (dev e prod antigos) tem a posicao travada
# pelo find_or_create_by! dos PathItems, entao este reparo corrige in-place.
#
# Idempotente: so troca quando metodologias esta DEPOIS de tipos de atacantes; apos
# a troca a condicao e falsa e a reexecucao e no-op. As duas aulas sao adjacentes nas
# trilhas, entao a troca de posicao nao desordena as demais. Nao ha indice unico em
# (learning_path, position), a troca direta e segura.
met = Lesson.find_by(slug: "metodologias")
tip = Lesson.find_by(slug: "tipos-de-atacantes")

if met && tip
  PathItem.where(lesson: met).find_each do |pm|
    pt = PathItem.find_by(learning_path_id: pm.learning_path_id, lesson: tip)
    next unless pt
    next unless pm.position > pt.position

    met_pos = pm.position
    tip_pos = pt.position
    pm.update!(position: tip_pos)
    pt.update!(position: met_pos)
  end
end
