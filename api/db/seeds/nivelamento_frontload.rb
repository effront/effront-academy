# frozen_string_literal: true

# Front-load do nivelamento nas trilhas de entrada: garante que o aluno veja o
# basico de redes, HTTP e web ANTES de qualquer aula de vulnerabilidade. As aulas
# de nivelamento ja existem (modelo-tcpip, dns-http-https, fundamentos-da-web,
# linux-essencial), mas as trilhas de entrada nem sempre as colocam no inicio: a
# base semeada diverge entre dev e prod. Este passo roda no fim do db:seed e
# reordena in-place, de forma idempotente e convergente: as aulas de nivelamento
# vao para o topo, na ordem dada, e as demais descem mantendo a ordem relativa.
# Reexecucao converge para o mesmo estado (no-op na segunda vez).
#
# Publico-alvo da porta de entrada: sabe usar computador mas nao e de TI, por isso
# front-load de redes, HTTP e web, com Linux como opcional (required: false). Aula
# que nao existe no DB e simplesmente ignorada (guarda para base fresca).

NIVELAMENTO_FRONTLOAD = {
  # Trilha geral de fundamentos: redes + HTTP + web, Linux opcional.
  "fundamentos-ti-seguranca" => [
    { slug: "modelo-tcpip", required: true },
    { slug: "dns-http-https", required: true },
    { slug: "fundamentos-da-web", required: true },
    { slug: "linux-essencial", required: false }
  ],
  # Trilha web: basta a base de HTTP e web antes do OWASP Top 10.
  "pentest-web" => [
    { slug: "dns-http-https", required: true },
    { slug: "fundamentos-da-web", required: true }
  ]
}.freeze

def resolve_nivelamento_head(head_specs)
  head_specs.filter_map do |spec|
    lesson = Lesson.find_by(slug: spec[:slug])
    [lesson, spec[:required]] if lesson
  end
end

def place_nivelamento_head(path, head)
  position = 0
  head.each do |lesson, required|
    position += 1
    item = PathItem.find_or_initialize_by(learning_path: path, lesson: lesson)
    item.position = position
    item.required = required
    item.save!
  end
  position
end

def reposition_nivelamento_tail(path, head_ids, start_position)
  position = start_position
  path.path_items.order(:position).each do |item|
    next if head_ids.include?(item.lesson_id)

    position += 1
    item.update!(position: position) unless item.position == position
  end
end

def frontload_nivelamento(path, head_specs)
  head = resolve_nivelamento_head(head_specs)
  return if head.empty?

  last_position = place_nivelamento_head(path, head)
  reposition_nivelamento_tail(path, head.map { |lesson, _| lesson.id }, last_position)
end

NIVELAMENTO_FRONTLOAD.each do |path_slug, head_specs|
  path = LearningPath.find_by(slug: path_slug)
  next unless path

  frontload_nivelamento(path, head_specs)
end

Rails.logger.debug { "nivelamento_frontload: #{NIVELAMENTO_FRONTLOAD.keys.size} trilha(s) processada(s)" }
