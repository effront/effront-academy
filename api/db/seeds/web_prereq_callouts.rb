# frozen_string_literal: true

# Callout de pre-requisito no topo das aulas de vulnerabilidade web. O feedback de
# alunos foi que a primeira aula web ja assume que o aluno sabe o que e um GET.
# Aqui inserimos, logo apos o H1, um aviso que aponta para as aulas de nivelamento
# (DNS, HTTP e HTTPS e Fundamentos da Web) para quem ainda nao tem a base. Nao
# reordena nada (isso e papel do nivelamento_frontload), so adiciona o aviso.
#
# Idempotente: um marcador em comentario HTML evita insercao dupla, reexecucao e
# no-op. A fonte de conteudo (RoadMapPentest) nao vai para prod, por isso o patch
# vive aqui e roda a cada db:seed, operando sobre a LessonVersion publicada atual.

WEB_PREREQ_SLUGS = %w[
  owasp-top-10 xss sqli ssrf idor
  xxe-xml-external-entity ssti-server-side-template-injection
  file-upload-inseguro lfi-path-traversal desserializacao-insegura
  nosql-ldap-injection open-redirect sqli-blind-time-based command-injection
].freeze

WEB_PREREQ_MARKER = "<!-- ef:prereq-web -->"

def web_prereq_callout(dns_hashid, web_hashid)
  <<~CALLOUT
    #{WEB_PREREQ_MARKER}

    > **Antes de começar:** esta aula assume que você já entende o básico de uma requisição HTTP (métodos como GET e POST, cabeçalhos, códigos de status) e de como a web funciona por baixo. Se algum desses termos for novo, faça antes as aulas [DNS, HTTP e HTTPS](/aulas/#{dns_hashid}) e [Fundamentos da Web](/aulas/#{web_hashid}), elas dão exatamente essa base.
  CALLOUT
end

def insert_web_prereq(version, callout_md)
  raw = version.content_raw.to_s
  return false if raw.include?(WEB_PREREQ_MARKER)

  new_raw = if raw =~ /\A(#[^\n]*\n)/
              raw.sub(/\A(#[^\n]*\n)/, "\\1\n#{callout_md}\n")
            else
              "#{callout_md}\n#{raw}"
            end
  html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(new_raw))
  version.update!(content_raw: new_raw, content_html: html)
  true
end

dns_lesson = Lesson.find_by(slug: "dns-http-https")
web_lesson = Lesson.find_by(slug: "fundamentos-da-web")

if dns_lesson && web_lesson
  callout = web_prereq_callout(dns_lesson.hashid, web_lesson.hashid)
  added = 0

  WEB_PREREQ_SLUGS.each do |slug|
    lesson = Lesson.find_by(slug: slug)
    next unless lesson

    version = lesson.lesson_versions.where(status: :published).order(created_at: :desc).first
    next unless version

    added += 1 if insert_web_prereq(version, callout)
  end

  Rails.logger.debug { "web_prereq_callouts: #{added} aula(s) com callout" }
end
