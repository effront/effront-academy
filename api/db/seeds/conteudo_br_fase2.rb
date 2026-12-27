# frozen_string_literal: true

require "digest"

# Fase 2 do aproveitamento de conteudo externo: duas aulas novas (reescritas a
# partir de fatos de material externo, nunca copiadas) e o enriquecimento de duas
# aulas existentes com o recorte brasileiro (art. 154-A, LGPD, leitura de relatorio).
#
# Padrao: conteudo vive em db/seeds/aulas_fase2/*.md (commitado, a fonte base
# RoadMapPentest nao vai para prod). Idempotente: aula nova so publica versao se o
# checksum for inedito; enriquecimento usa marcador em comentario HTML; insercao em
# trilha usa find_or_initialize e nao duplica. Roda a cada db:seed.

FASE2_DIR = File.join(__dir__, "aulas_fase2")
FASE2_ENRICH_MARKER = "<!-- ef:fase2-br -->"

def fase2_read(name)
  path = File.join(FASE2_DIR, name)
  return nil unless File.exist?(path)

  body = File.read(path, encoding: "utf-8").strip
  body.empty? ? nil : body
end

# Publica uma versao nova so quando o conteudo muda (checksum inedito).
def fase2_publish(lesson, body, git_tag, resources)
  checksum = Digest::SHA256.hexdigest(body)
  return false if lesson.lesson_versions.exists?(checksum: checksum, status: :published)

  lesson.lesson_versions.where(status: :published).update_all(status: :superseded)
  fm = resources.present? ? { "resources" => resources } : {}
  LessonVersion.create!(
    lesson: lesson,
    content_raw: body,
    content_html: Content::MarkdownSanitizer.call(Content::MarkdownParser.call(body)),
    checksum: checksum,
    git_sha: git_tag,
    front_matter: fm,
    status: :published
  )
  true
end

# Abre espaco: empurra em +1 todas as posicoes a partir de `from` (descendente,
# para nao colidir durante o deslocamento).
def fase2_shift_positions(path, from)
  path.path_items.where(position: from..).order(position: :desc).each do |item|
    item.update!(position: item.position + 1)
  end
end

# Insere a aula numa trilha logo apos a aula irma, como item complementar
# (required: false, nao conta como obrigatoria), herdando fase/grupo da irma.
# Idempotente: se a aula ja esta na trilha, nao faz nada.
def fase2_insert_after(path, lesson, sibling_slug)
  sibling = Lesson.find_by(slug: sibling_slug)
  sib_item = sibling && path.path_items.find_by(lesson_id: sibling.id)
  return false if sib_item.nil?
  return false if path.path_items.exists?(lesson_id: lesson.id)

  insert_pos = sib_item.position + 1
  fase2_shift_positions(path, insert_pos)
  PathItem.create!(
    learning_path: path, lesson: lesson, position: insert_pos, required: false,
    phase: sib_item.phase, group_title: sib_item.group_title, group_description: sib_item.group_description
  )
  true
end

NEW_LESSONS_FASE2 = [
  {
    module_slug: "redes-protocolos",
    slug: "deteccao-trafego-anomalo",
    title: "Detecção de Tráfego Anômalo (DNS Tunneling e Beacon de C2)",
    access_level: :essential, duration: 45, xp: 120,
    file: "deteccao-trafego-anomalo.md", git: "seed-deteccao-trafego-v1",
    resources: [
      { "title" => "RFC 1035 - Domain Names: Implementation and Specification", "url" => "https://www.rfc-editor.org/rfc/rfc1035" },
      { "title" => "MITRE ATT&CK T1071.004 - Application Layer Protocol: DNS", "url" => "https://attack.mitre.org/techniques/T1071/004/" },
      { "title" => "MITRE ATT&CK T1572 - Protocol Tunneling", "url" => "https://attack.mitre.org/techniques/T1572/" },
      { "title" => "Wireshark - Display Filter Reference", "url" => "https://www.wireshark.org/docs/dfref/" }
    ],
    placements: [{ path: "red-team-fundamentals", after: "wireshark-analise" }]
  },
  {
    module_slug: "reconhecimento-enumeracao",
    slug: "osint-passivo-legal",
    title: "OSINT Passivo e Legal (WHOIS, DNS Passivo, Certificate Transparency)",
    access_level: :free, duration: 40, xp: 70,
    file: "osint-passivo-legal.md", git: "seed-osint-passivo-v1",
    resources: [
      { "title" => "crt.sh - Certificate Search (Certificate Transparency)", "url" => "https://crt.sh/" },
      { "title" => "Registro.br - Consulta WHOIS/RDAP de domínios .br", "url" => "https://registro.br/tecnologia/ferramentas/whois/" },
      { "title" => "LGPD - Lei 13.709/2018", "url" => "https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm" },
      { "title" => "RFC 6962 - Certificate Transparency", "url" => "https://www.rfc-editor.org/rfc/rfc6962" }
    ],
    placements: [
      { path: "do-zero-ao-pentest", after: "osint-fundamentos" },
      { path: "seguranca-ofensiva-essencial", after: "osint-fundamentos" }
    ]
  }
].freeze

NEW_LESSONS_FASE2.each do |cfg|
  body = fase2_read(cfg[:file])
  next unless body

  mod = CourseModule.find_by(slug: cfg[:module_slug])
  next unless mod

  lesson = Lesson.find_or_create_by!(course_module: mod, slug: cfg[:slug]) do |l|
    l.title = cfg[:title]
    l.access_level = cfg[:access_level]
    l.duration_minutes = cfg[:duration]
    l.xp = cfg[:xp]
    l.status = :published
  end

  fase2_publish(lesson, body, cfg[:git], cfg[:resources])
  cfg[:placements].each do |pl|
    path = LearningPath.find_by(slug: pl[:path])
    fase2_insert_after(path, lesson, pl[:after]) if path
  end
end

# Enriquecimento de aulas existentes: anexa um recorte brasileiro ao final, sem
# apagar o conteudo atual (marcador evita duplicar).
def fase2_enrich(slug, file)
  body = fase2_read(file)
  lesson = Lesson.find_by(slug: slug)
  return false if body.nil? || lesson.nil?

  version = lesson.lesson_versions.where(status: :published).order(created_at: :desc).first
  return false if version.nil?

  raw = version.content_raw.to_s
  return false if raw.include?(FASE2_ENRICH_MARKER)

  new_raw = "#{raw.rstrip}\n\n#{FASE2_ENRICH_MARKER}\n\n#{body}\n"
  version.update!(
    content_raw: new_raw,
    content_html: Content::MarkdownSanitizer.call(Content::MarkdownParser.call(new_raw))
  )
  true
end

fase2_enrich("legalidade", "enrich-legalidade.md")
fase2_enrich("relatorio-pentest", "enrich-relatorio.md")

Rails.logger.debug { "conteudo_br_fase2: aulas novas e enriquecimento aplicados" }
