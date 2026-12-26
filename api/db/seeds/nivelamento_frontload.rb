# frozen_string_literal: true

# Bloco de nivelamento ("aula 0") no inicio das trilhas de entrada: a base para
# quem nunca viu o que e um GET, HTTP, API ou rede. As aulas ja existem
# (modelo-tcpip, dns-http-https, fundamentos-da-web, linux-essencial); aqui
# garantimos que aparecem no topo, como um grupo rotulado "Nivelamento" e OPCIONAL
# (required: false), para que o veterano pule e o novato tenha por onde comecar.
#
# A ORDEM segue os pre-requisitos declarados pelas proprias aulas, para nenhum
# pre-requisito apontar para frente: modelo-tcpip (comeca do zero, sem pre-req) ->
# dns-http-https (requer tcpip) -> fundamentos-da-web (requer http) ->
# linux-essencial (requer tcpip). O lab do modelo-tcpip foi reescrito para nao
# assumir GET, entao abrir a trilha por ele e seguro para o iniciante.
#
# Roda no fim do db:seed, reordena in-place de forma idempotente e convergente:
# o bloco vai para as posicoes 1..k e as demais aulas descem mantendo a ordem
# relativa. Reexecucao e no-op. Aula que nao existe no DB e ignorada (base fresca).
# Publico-alvo da porta de entrada: sabe usar computador mas nao e de TI.

NIVELAMENTO_GROUP_TITLE = "Nivelamento"
NIVELAMENTO_GROUP_DESC = "Base para quem está começando: o que é um site, uma " \
                         "requisição HTTP (o famoso GET), uma API e como a rede " \
                         "funciona por baixo. Se você já domina isso, pode pular " \
                         "direto para a próxima seção."

NIVELAMENTO_FRONTLOAD = {
  # Trilha geral de fundamentos: rede -> HTTP -> web -> SQL -> Linux.
  "fundamentos-ti-seguranca" => %w[modelo-tcpip dns-http-https fundamentos-da-web fundamentos-sql linux-essencial],
  # Trilha web: rede -> HTTP -> web -> SQL (base minima antes do OWASP Top 10).
  "pentest-web" => %w[modelo-tcpip dns-http-https fundamentos-da-web fundamentos-sql]
}.freeze

def resolve_nivelamento_head(slugs)
  slugs.filter_map { |slug| Lesson.find_by(slug: slug) }
end

def place_nivelamento_head(path, lessons)
  position = 0
  lessons.each do |lesson|
    position += 1
    item = PathItem.find_or_initialize_by(learning_path: path, lesson: lesson)
    item.position = position
    item.required = false
    item.group_title = NIVELAMENTO_GROUP_TITLE
    item.group_description = NIVELAMENTO_GROUP_DESC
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

def frontload_nivelamento(path, slugs)
  lessons = resolve_nivelamento_head(slugs)
  return if lessons.empty?

  last_position = place_nivelamento_head(path, lessons)
  reposition_nivelamento_tail(path, lessons.map(&:id), last_position)
end

NIVELAMENTO_FRONTLOAD.each do |path_slug, slugs|
  path = LearningPath.find_by(slug: path_slug)
  next unless path

  frontload_nivelamento(path, slugs)
end

Rails.logger.debug { "nivelamento_frontload: #{NIVELAMENTO_FRONTLOAD.keys.size} trilha(s) processada(s)" }
