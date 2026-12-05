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

path_fund = LearningPath.find_or_create_by!(slug: "fundamentos-ti-seguranca") do |p|
  p.title = "Fundamentos de TI e Seguranca"
  p.description = "Base solida em TI e seguranca da informacao. Triade CIA, tipos de atacantes, aspectos legais e metodologias. Essencial pra quem ta comecando do zero."
  p.difficulty = :beginner
  p.estimated_hours = 15
  p.position = 1
  p.status = :published
end

path_essencial = LearningPath.find_or_create_by!(slug: "seguranca-ofensiva-essencial") do |p|
  p.title = "Seguranca Ofensiva Essencial"
  p.description = "Reconhecimento, enumeracao e primeiras tecnicas ofensivas. OSINT, Nmap, enumeracao DNS e web. O primeiro passo no mundo ofensivo."
  p.difficulty = :beginner
  p.estimated_hours = 25
  p.position = 2
  p.status = :published
end

path_zero = LearningPath.find_or_create_by!(slug: "do-zero-ao-pentest") do |p|
  p.title = "Do Zero ao Pentest"
  p.description = "Trilha completa que leva do basico ao primeiro pentest real. Fundamentos, recon, vulnerabilidades web e exploracao de infraestrutura com labs praticos."
  p.difficulty = :intermediate
  p.estimated_hours = 40
  p.position = 3
  p.status = :published
end

path_web = LearningPath.find_or_create_by!(slug: "pentest-web") do |p|
  p.title = "Pentest Web"
  p.description = "Foco em aplicacoes web. OWASP Top 10, XSS, SQLi, SSRF, IDOR, auth bypass e mais. Cada aula com lab pratico em ambiente controlado."
  p.difficulty = :intermediate
  p.estimated_hours = 25
  p.position = 4
  p.status = :published
end

path_red = LearningPath.find_or_create_by!(slug: "red-team-fundamentals") do |p|
  p.title = "Red Team Fundamentals"
  p.description = "Tecnicas avancadas de red team. Pos-exploracao, movimentacao lateral, persistencia, evasao de defesas e operacoes ofensivas completas."
  p.difficulty = :advanced
  p.estimated_hours = 60
  p.position = 5
  p.status = :published
end

all_fund = Lesson.where(course_module: mod_fund).order(:slug)
all_recon = Lesson.where(course_module: mod_recon).order(:slug)
all_web = Lesson.where(course_module: mod_web).order(:slug)

# Fundamentos de TI: so modulo fundamentos
position = 0
all_fund.each do |lesson|
  position += 1
  PathItem.find_or_create_by!(learning_path: path_fund, lesson: lesson) do |pi|
    pi.position = position
    pi.required = true
  end
end

# Ofensiva Essencial: recon
position = 0
all_recon.each do |lesson|
  position += 1
  PathItem.find_or_create_by!(learning_path: path_essencial, lesson: lesson) do |pi|
    pi.position = position
    pi.required = true
  end
end

# Do Zero ao Pentest: fund + recon + web (trilha completa)
position = 0
(all_fund + all_recon + all_web).each do |lesson|
  position += 1
  PathItem.find_or_create_by!(learning_path: path_zero, lesson: lesson) do |pi|
    pi.position = position
    pi.required = true
  end
end

# Pentest Web: so web
position = 0
all_web.each do |lesson|
  position += 1
  PathItem.find_or_create_by!(learning_path: path_web, lesson: lesson) do |pi|
    pi.position = position
    pi.required = true
  end
end

mod_infra = CourseModule.find_or_create_by!(slug: "exploracao-infraestrutura") do |m|
  m.title = "Exploracao de Infraestrutura"
  m.position = 4
end

mod_post = CourseModule.find_or_create_by!(slug: "pos-exploracao") do |m|
  m.title = "Pos-Exploracao e Persistencia"
  m.position = 5
end

mod_net = CourseModule.find_or_create_by!(slug: "redes-protocolos") do |m|
  m.title = "Redes e Protocolos"
  m.position = 6
end

mod_dfir = CourseModule.find_or_create_by!(slug: "forense-resposta") do |m|
  m.title = "Forense e Resposta a Incidentes"
  m.position = 7
end

[
  { slug: "shells-reversos", title: "Shells Reversos e Bind Shells", access_level: :essential, duration_minutes: 45, xp: 90 },
  { slug: "escalacao-privilegios-linux", title: "Escalacao de Privilegios - Linux", access_level: :essential, duration_minutes: 60, xp: 120 },
  { slug: "escalacao-privilegios-windows", title: "Escalacao de Privilegios - Windows", access_level: :complete, duration_minutes: 60, xp: 120 },
  { slug: "pivoting-tunneling", title: "Pivoting e Tunneling", access_level: :complete, duration_minutes: 50, xp: 100 }
].each do |attrs|
  Lesson.find_or_create_by!(course_module: mod_infra, slug: attrs[:slug]) do |l|
    l.title = attrs[:title]
    l.access_level = attrs[:access_level]
    l.duration_minutes = attrs[:duration_minutes]
    l.xp = attrs[:xp]
    l.status = :published
  end
end

[
  { slug: "persistencia-linux", title: "Persistencia em Linux", access_level: :complete, duration_minutes: 40, xp: 80 },
  { slug: "persistencia-windows", title: "Persistencia em Windows", access_level: :complete, duration_minutes: 45, xp: 90 },
  { slug: "movimentacao-lateral", title: "Movimentacao Lateral", access_level: :complete, duration_minutes: 55, xp: 110 },
  { slug: "evasao-defesas", title: "Evasao de Defesas e AV Bypass", access_level: :complete, duration_minutes: 50, xp: 100 },
  { slug: "exfiltracao-dados", title: "Exfiltracao de Dados", access_level: :complete, duration_minutes: 35, xp: 70 }
].each do |attrs|
  Lesson.find_or_create_by!(course_module: mod_post, slug: attrs[:slug]) do |l|
    l.title = attrs[:title]
    l.access_level = attrs[:access_level]
    l.duration_minutes = attrs[:duration_minutes]
    l.xp = attrs[:xp]
    l.status = :published
  end
end

[
  { slug: "modelo-osi-tcpip", title: "Modelo OSI e TCP/IP na Pratica", access_level: :free, duration_minutes: 35, xp: 50 },
  { slug: "wireshark-analise", title: "Wireshark - Analise de Trafego", access_level: :essential, duration_minutes: 50, xp: 90 },
  { slug: "arp-spoofing-mitm", title: "ARP Spoofing e Man-in-the-Middle", access_level: :essential, duration_minutes: 45, xp: 80 },
  { slug: "dns-attacks", title: "Ataques DNS (Poisoning, Hijacking)", access_level: :essential, duration_minutes: 40, xp: 70 },
  { slug: "wifi-hacking", title: "Wi-Fi Hacking (WPA/WPA2)", access_level: :complete, duration_minutes: 55, xp: 100 }
].each do |attrs|
  Lesson.find_or_create_by!(course_module: mod_net, slug: attrs[:slug]) do |l|
    l.title = attrs[:title]
    l.access_level = attrs[:access_level]
    l.duration_minutes = attrs[:duration_minutes]
    l.xp = attrs[:xp]
    l.status = :published
  end
end

[
  { slug: "analise-logs", title: "Analise de Logs (Linux, Windows, Web)", access_level: :free, duration_minutes: 40, xp: 60 },
  { slug: "forense-memoria", title: "Forense de Memoria com Volatility", access_level: :essential, duration_minutes: 50, xp: 90 },
  { slug: "forense-disco", title: "Forense de Disco e Filesystem", access_level: :essential, duration_minutes: 45, xp: 80 },
  { slug: "threat-hunting", title: "Threat Hunting e IOC Analysis", access_level: :complete, duration_minutes: 55, xp: 100 },
  { slug: "siem-deteccao", title: "SIEM e Regras de Deteccao", access_level: :complete, duration_minutes: 50, xp: 90 }
].each do |attrs|
  Lesson.find_or_create_by!(course_module: mod_dfir, slug: attrs[:slug]) do |l|
    l.title = attrs[:title]
    l.access_level = attrs[:access_level]
    l.duration_minutes = attrs[:duration_minutes]
    l.xp = attrs[:xp]
    l.status = :published
  end
end

# -- Link trilhas com aulas --

all_infra = Lesson.where(course_module: mod_infra).order(:slug)
all_post = Lesson.where(course_module: mod_post).order(:slug)

# Red Team Fundamentals: infra + pos-exploracao
position = 0
(all_infra + all_post).each do |lesson|
  position += 1
  PathItem.find_or_create_by!(learning_path: path_red, lesson: lesson) do |pi|
    pi.position = position
    pi.required = true
  end
end

mod_crypto = CourseModule.find_or_create_by!(slug: "criptografia-tls-pqc") do |m|
  m.title = "Criptografia, TLS e PQC"
  m.position = 7
end

[
  { slug: "entropia-e-aleatoriedade", title: "Entropia e aleatoriedade", xp: 30, duration_minutes: 25 },
  { slug: "aes-modos-operacao", title: "AES e modos de operacao", xp: 35, duration_minutes: 30 },
  { slug: "hashing-hmac-prng", title: "Hashing, HMAC e PRNG", xp: 30, duration_minutes: 25 },
  { slug: "lab-ecb-vs-cbc", title: "Lab: ECB vs CBC na pratica", xp: 40, duration_minutes: 20, lab: true },
  { slug: "rsa-em-detalhe", title: "RSA em detalhe", xp: 35, duration_minutes: 30 },
  { slug: "diffie-hellman", title: "Diffie-Hellman", xp: 30, duration_minutes: 25 },
  { slug: "curvas-elipticas", title: "Curvas elipticas (ECC)", xp: 35, duration_minutes: 30 },
  { slug: "assinaturas-digitais", title: "Assinaturas digitais", xp: 30, duration_minutes: 25 },
  { slug: "lab-rsa-ecc", title: "Lab: RSA e ECC com OpenSSL", xp: 40, duration_minutes: 20, lab: true },
  { slug: "pki-cadeia-confianca", title: "PKI e cadeia de confianca", xp: 35, duration_minutes: 30 },
  { slug: "handshake-tls", title: "Handshake TLS 1.2 e 1.3", xp: 35, duration_minutes: 30 },
  { slug: "cipher-suites-auditoria", title: "Cipher suites e auditoria", xp: 30, duration_minutes: 25 },
  { slug: "ferramentas-auditoria-tls", title: "Ferramentas de auditoria TLS", xp: 30, duration_minutes: 25 },
  { slug: "tls-fora-do-http", title: "TLS fora do HTTP", xp: 30, duration_minutes: 25 },
  { slug: "lab-auditoria-tls", title: "Lab: Auditoria TLS completa", xp: 40, duration_minutes: 20, lab: true },
  { slug: "padding-oracle-bleichenbacher", title: "Padding oracle e Bleichenbacher", xp: 40, duration_minutes: 30 },
  { slug: "downgrade-freak-logjam", title: "Downgrade, FREAK e Logjam", xp: 35, duration_minutes: 25 },
  { slug: "side-channel-timing", title: "Side-channel e timing attacks", xp: 35, duration_minutes: 25 },
  { slug: "beast-crime-breach", title: "BEAST, CRIME e BREACH", xp: 35, duration_minutes: 25 },
  { slug: "colisao-hash-jwt", title: "Colisao de hash e JWT attacks", xp: 40, duration_minutes: 30 },
  { slug: "lab-padding-oracle", title: "Lab: Padding Oracle Attack", xp: 40, duration_minutes: 20, lab: true },
  { slug: "shor-grover-ameaca-quantica", title: "Shor, Grover e a ameaca quantica", xp: 35, duration_minutes: 25 },
  { slug: "harvest-now-decrypt-later", title: "Harvest Now, Decrypt Later", xp: 30, duration_minutes: 20 },
  { slug: "padroes-nist-pqc", title: "Padroes NIST PQC", xp: 35, duration_minutes: 25 },
  { slug: "migracao-hibrida-pqc", title: "Migracao hibrida PQC", xp: 35, duration_minutes: 25 },
  { slug: "pentester-pqc", title: "O pentester e o PQC", xp: 30, duration_minutes: 20 },
  { slug: "lab-handshake-hibrido", title: "Lab: Handshake Hibrido com OpenSSL", xp: 40, duration_minutes: 20, lab: true }
].each do |attrs|
  Lesson.find_or_create_by!(course_module: mod_crypto, slug: attrs[:slug]) do |l|
    l.title = attrs[:title]
    l.access_level = :free
    l.duration_minutes = attrs[:duration_minutes]
    l.xp = attrs[:xp]
    l.lab_type = "guided" if attrs[:lab]
    l.status = :published
  end
end

crypto_json = File.join(__dir__, "seeds", "crypto_content.json")
if File.exist?(crypto_json)
  require "json"
  JSON.parse(File.read(crypto_json)).each do |entry|
    lesson = Lesson.find_by(course_module: mod_crypto, slug: entry["slug"])
    next unless lesson

    LessonVersion.find_or_create_by!(lesson: lesson, git_sha: entry["git_sha"]) do |v|
      v.checksum = entry["checksum"]
      v.content_raw = entry["content_raw"]
      v.content_html = entry["content_html"]
      v.front_matter = entry["front_matter"] || {}
      v.status = :published
    end
  end
end

path_crypto = LearningPath.find_or_create_by!(slug: "criptografia-tls-pqc") do |p|
  p.title = "Criptografia, TLS e PQC"
  p.description = "Da entropia ate criptografia pos-quantica. Modos de operacao, RSA, curvas elipticas, TLS, ataques criptograficos reais e migracao PQC com labs praticos usando openssl e Python."
  p.difficulty = :advanced
  p.estimated_hours = 20
  p.position = 6
  p.status = :published
end

all_crypto = Lesson.where(course_module: mod_crypto).order(:slug)
position = 0
all_crypto.each do |lesson|
  position += 1
  PathItem.find_or_create_by!(learning_path: path_crypto, lesson: lesson) do |pi|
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

%w[effront01 effront02 effront03].each do |token|
  InviteCode.find_or_create_by!(token: token) do |c|
    c.max_uses = 10
  end
end

Rails.logger.debug { "Seeds: #{LearningPath.count} trilhas, #{Lesson.count} aulas, #{CourseModule.count} modulos, #{LabTemplate.count} lab templates, #{InviteCode.count} invite codes" }
