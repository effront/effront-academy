# frozen_string_literal: true

admin = User.find_or_create_by!(email: "admin@effront.gg") do |u|
  u.name = "Admin"
  u.password = "Str0ng!Pass"
  u.password_confirmation = "Str0ng!Pass"
  u.role = :admin
  u.confirmed_at = Time.current
end
Rails.logger.debug { "Admin: #{admin.email}" }

mod_fund = CourseModule.find_or_create_by!(slug: "fundamentos-seguranca") do |m|
  m.title = "Fundamentos de Seguranca"
  m.position = 1
end

mod_recon = CourseModule.find_or_create_by!(slug: "reconhecimento-enumeracao") do |m|
  m.title = "Reconhecimento e Enumeracao"
  m.position = 2
end

mod_web = CourseModule.find_or_create_by!(slug: "vulnerabilidades-web") do |m|
  m.title = "Vulnerabilidades Web"
  m.position = 3
end

CourseModule.find_or_create_by!(slug: "exploracao-infraestrutura") do |m|
  m.title = "Exploracao de Infraestrutura"
  m.position = 4
end

[
  { slug: "cia-triad", title: "Triade CIA e Principios", access_level: :free, duration_minutes: 30, xp: 50 },
  { slug: "tipos-de-atacantes", title: "Tipos de Atacantes e Motivacoes", access_level: :free, duration_minutes: 25, xp: 40 },
  { slug: "metodologias", title: "Metodologias de Pentest (PTES, OWASP, NIST)", access_level: :essential, duration_minutes: 45, xp: 80 },
  { slug: "legalidade", title: "Aspectos Legais e Eticos", access_level: :free, duration_minutes: 20, xp: 30 }
].each do |attrs|
  Lesson.find_or_create_by!(course_module: mod_fund, slug: attrs[:slug]) do |l|
    l.title = attrs[:title]
    l.access_level = attrs[:access_level]
    l.duration_minutes = attrs[:duration_minutes]
    l.xp = attrs[:xp]
    l.status = :published
  end
end

[
  { slug: "osint-fundamentos", title: "OSINT - Fundamentos", access_level: :free, duration_minutes: 40, xp: 60 },
  { slug: "nmap-basico", title: "Nmap - Varredura Basica", access_level: :essential, duration_minutes: 50, xp: 100 },
  { slug: "enumeracao-dns", title: "Enumeracao DNS", access_level: :essential, duration_minutes: 35, xp: 70 },
  { slug: "enumeracao-web", title: "Enumeracao Web (Gobuster, ffuf)", access_level: :essential, duration_minutes: 45, xp: 80 }
].each do |attrs|
  Lesson.find_or_create_by!(course_module: mod_recon, slug: attrs[:slug]) do |l|
    l.title = attrs[:title]
    l.access_level = attrs[:access_level]
    l.duration_minutes = attrs[:duration_minutes]
    l.xp = attrs[:xp]
    l.status = :published
  end
end

[
  { slug: "owasp-top-10", title: "OWASP Top 10 (2021)", access_level: :free, duration_minutes: 60, xp: 100 },
  { slug: "xss", title: "Cross-Site Scripting (XSS)", access_level: :essential, duration_minutes: 50, xp: 90 },
  { slug: "sqli", title: "SQL Injection", access_level: :essential, duration_minutes: 55, xp: 100 },
  { slug: "ssrf", title: "Server-Side Request Forgery (SSRF)", access_level: :complete, duration_minutes: 45, xp: 80 },
  { slug: "idor", title: "Insecure Direct Object Reference (IDOR)", access_level: :essential, duration_minutes: 40, xp: 70 }
].each do |attrs|
  Lesson.find_or_create_by!(course_module: mod_web, slug: attrs[:slug]) do |l|
    l.title = attrs[:title]
    l.access_level = attrs[:access_level]
    l.duration_minutes = attrs[:duration_minutes]
    l.xp = attrs[:xp]
    l.status = :published
  end
end

path_essencial = LearningPath.find_or_create_by!(slug: "seguranca-ofensiva-essencial") do |p|
  p.title = "Seguranca Ofensiva Essencial"
  p.description = "Do zero ao primeiro pentest. Fundamentos, reconhecimento, vulnerabilidades web e exploracao de infraestrutura. Trilha completa com laboratorio em cada etapa."
  p.difficulty = :beginner
  p.estimated_hours = 40
  p.status = :published
end

path_web = LearningPath.find_or_create_by!(slug: "pentest-web") do |p|
  p.title = "Pentest Web"
  p.description = "Foco em aplicacoes web. OWASP Top 10, XSS, SQLi, SSRF, IDOR, auth bypass e mais. Cada aula com lab pratico em ambiente controlado."
  p.difficulty = :intermediate
  p.estimated_hours = 25
  p.status = :published
end

all_fund = Lesson.where(course_module: mod_fund).order(:slug)
all_recon = Lesson.where(course_module: mod_recon).order(:slug)
all_web = Lesson.where(course_module: mod_web).order(:slug)

position = 0
(all_fund + all_recon + all_web).each do |lesson|
  position += 1
  PathItem.find_or_create_by!(learning_path: path_essencial, lesson: lesson) do |pi|
    pi.position = position
    pi.required = true
  end
end

position = 0
all_web.each do |lesson|
  position += 1
  PathItem.find_or_create_by!(learning_path: path_web, lesson: lesson) do |pi|
    pi.position = position
    pi.required = true
  end
end

LabTemplate.find_or_create_by!(docker_image: "vulnerables/web-dvwa") do |t|
  t.name = "DVWA"
  t.ram_limit = 200
  t.exposed_ports = [80]
  t.description = "Damn Vulnerable Web Application. SQL injection, XSS, CSRF, file upload, command injection e mais."
  t.difficulty = "beginner"
  t.category = "web"
end

LabTemplate.find_or_create_by!(docker_image: "bkimminich/juice-shop") do |t|
  t.name = "Juice Shop"
  t.ram_limit = 300
  t.exposed_ports = [3000]
  t.description = "OWASP Juice Shop. Aplicacao vulneravel moderna com desafios progressivos cobrindo o OWASP Top 10."
  t.difficulty = "intermediate"
  t.category = "web"
end

LabTemplate.find_or_create_by!(docker_image: "webgoat/webgoat") do |t|
  t.name = "WebGoat"
  t.ram_limit = 400
  t.exposed_ports = [8080, 9090]
  t.description = "OWASP WebGoat. Plataforma de aprendizado guiado com licoes interativas sobre vulnerabilidades web."
  t.difficulty = "beginner"
  t.category = "web"
end

Rails.logger.debug { "Seeds: #{LearningPath.count} trilhas, #{Lesson.count} aulas, #{CourseModule.count} modulos, #{LabTemplate.count} lab templates" }
