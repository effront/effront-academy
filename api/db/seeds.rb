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
  m.title = "Fundamentos de Segurança"
  m.position = 1
end
mod_fund.update!(description: "Princípios de segurança da informação, CIA triad, modelagem de ameaças e metodologias de pentest")

mod_recon = CourseModule.find_or_create_by!(slug: "reconhecimento-enumeracao") do |m|
  m.title = "Reconhecimento e Enumeração"
  m.position = 2
end
mod_recon.update!(description: "Técnicas de OSINT, footprinting, varredura de portas, enumeração de serviços e mapeamento de superfície de ataque")

mod_web = CourseModule.find_or_create_by!(slug: "vulnerabilidades-web") do |m|
  m.title = "Vulnerabilidades Web"
  m.position = 3
end
mod_web.update!(description: "OWASP Top 10, injeção SQL, XSS, CSRF, SSRF, path traversal e exploração de aplicações web")

[
  { slug: "cia-triad", title: "Tríade CIA e Princípios", access_level: :free, duration_minutes: 30, xp: 50 },
  { slug: "tipos-de-atacantes", title: "Tipos de Atacantes e Motivações", access_level: :free, duration_minutes: 25, xp: 40 },
  { slug: "metodologias", title: "Metodologias de Pentest (PTES, OWASP, NIST)", access_level: :essential, duration_minutes: 45, xp: 80 },
  { slug: "legalidade", title: "Aspectos Legais e Éticos", access_level: :free, duration_minutes: 20, xp: 30 }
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
  { slug: "nmap-basico", title: "Nmap - Varredura Básica", access_level: :essential, duration_minutes: 50, xp: 100 },
  { slug: "enumeracao-dns", title: "Enumeração DNS", access_level: :essential, duration_minutes: 35, xp: 70 },
  { slug: "enumeracao-web", title: "Enumeração Web (Gobuster, ffuf)", access_level: :essential, duration_minutes: 45, xp: 80 }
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
  p.title = "Fundamentos de TI e Segurança"
  p.description = "Redes, protocolos, Linux, Windows, Docker, proxy e laboratório.\nA base de TI que todo profissional de segurança precisa antes de testar qualquer coisa."
  p.difficulty = :easy
  p.estimated_hours = 15
  p.position = 1
  p.status = :published
end

path_essencial = LearningPath.find_or_create_by!(slug: "seguranca-ofensiva-essencial") do |p|
  p.title = "Segurança Ofensiva Essencial"
  p.description = "Do zero ao primeiro pentest. Fundamentos, reconhecimento, vulnerabilidades web e exploração de infraestrutura.\nTrilha completa com laboratório em cada etapa."
  p.difficulty = :easy
  p.estimated_hours = 25
  p.position = 2
  p.status = :published
end

path_zero = LearningPath.find_or_create_by!(slug: "do-zero-ao-pentest") do |p|
  p.title = "Do Zero ao Pentest"
  p.description = "O caminho completo: de fundamentos de redes até relatório de pentest. Todos os módulos do roadmap em ordem, com laboratório e critério de conclusão em cada etapa.\nPara quem quer construir a base inteira antes de se especializar."
  p.difficulty = :medium
  p.estimated_hours = 40
  p.position = 3
  p.status = :published
end

path_web = LearningPath.find_or_create_by!(slug: "pentest-web") do |p|
  p.title = "Pentest Web"
  p.description = "Foco em aplicações web. OWASP Top 10, XSS, SQLi, SSRF, IDOR, auth bypass e mais.\nCada aula com lab prático em ambiente controlado."
  p.difficulty = :medium
  p.estimated_hours = 25
  p.position = 4
  p.status = :published
end

path_red = LearningPath.find_or_create_by!(slug: "red-team-fundamentals") do |p|
  p.title = "Red Team Fundamentals"
  p.description = "Active Directory, escalada de privilégio, pivoting, pós-exploração e relatório.\nO caminho de quem quer red team ou pentest interno. Exige base sólida nos módulos anteriores."
  p.difficulty = :hard
  p.estimated_hours = 60
  p.position = 5
  p.status = :published
end

path_dfir = LearningPath.find_or_create_by!(slug: "blue-team-dfir") do |p|
  p.title = "Blue Team e DFIR"
  p.description = "Resposta a incidentes, forense digital, threat hunting e detecção.\nO lado defensivo da segurança."
  p.difficulty = :medium
  p.estimated_hours = 20
  p.position = 6
  p.status = :published
end

all_fund = Lesson.where(course_module: mod_fund).order(:slug)
all_recon = Lesson.where(course_module: mod_recon).order(:slug)
all_web = Lesson.where(course_module: mod_web).order(:slug)

# Fundamentos de TI: só módulo fundamentos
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
  m.title = "Exploração de Infraestrutura"
  m.position = 4
end
mod_infra.update!(description: "Exploração de serviços de rede, Active Directory, pivoting, escalação de privilégios e ataques a infraestrutura")

mod_post = CourseModule.find_or_create_by!(slug: "pos-exploracao") do |m|
  m.title = "Pós-Exploração e Persistência"
  m.position = 5
end
mod_post.update!(description: "Persistência, exfiltração de dados, limpeza de rastros, documentação de findings e redação de relatórios")

mod_net = CourseModule.find_or_create_by!(slug: "redes-protocolos") do |m|
  m.title = "Redes e Protocolos"
  m.position = 6
end
mod_net.update!(description: "Análise de tráfego, sniffing, spoofing, ataques a protocolos de rede e segurança em camada de transporte")

mod_dfir = CourseModule.find_or_create_by!(slug: "forense-resposta") do |m|
  m.title = "Forense e Resposta a Incidentes"
  m.position = 7
end
mod_dfir.update!(description: "Análise forense digital, coleta de evidências, resposta a incidentes, timeline analysis e chain of custody")

# Nota: escalacao-privilegios-linux/windows, pivoting-tunneling removidos (stubs vazios
# redundantes com linux/windows-privilege-escalation e pivoting-movimento-lateral).
[
  { slug: "shells-reversos", title: "Shells Reversos e Bind Shells", access_level: :essential, duration_minutes: 45, xp: 90 }
].each do |attrs|
  Lesson.find_or_create_by!(course_module: mod_infra, slug: attrs[:slug]) do |l|
    l.title = attrs[:title]
    l.access_level = attrs[:access_level]
    l.duration_minutes = attrs[:duration_minutes]
    l.xp = attrs[:xp]
    l.status = :published
  end
end

# Nota: persistencia-linux/windows e movimentacao-lateral removidos (stubs vazios
# redundantes com pos-exploracao-persistencia e pivoting-movimento-lateral).
[
  { slug: "evasao-defesas", title: "Evasão de Defesas e AV Bypass", access_level: :complete, duration_minutes: 50, xp: 100 },
  { slug: "exfiltracao-dados", title: "Exfiltração de Dados", access_level: :complete, duration_minutes: 35, xp: 70 }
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
  { slug: "modelo-osi-tcpip", title: "Modelo OSI e TCP/IP na Prática", access_level: :free, duration_minutes: 35, xp: 50 },
  { slug: "wireshark-analise", title: "Wireshark - Análise de Tráfego", access_level: :essential, duration_minutes: 50, xp: 90 },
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
  { slug: "analise-logs", title: "Análise de Logs (Linux, Windows, Web)", access_level: :free, duration_minutes: 40, xp: 60 },
  { slug: "forense-memoria", title: "Forense de Memória com Volatility", access_level: :essential, duration_minutes: 50, xp: 90 },
  { slug: "forense-disco", title: "Forense de Disco e Filesystem", access_level: :essential, duration_minutes: 45, xp: 80 },
  { slug: "threat-hunting", title: "Threat Hunting e IOC Analysis", access_level: :complete, duration_minutes: 55, xp: 100 },
  { slug: "siem-deteccao", title: "SIEM e Regras de Detecção", access_level: :complete, duration_minutes: 50, xp: 90 }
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

# Additional path items for previously orphaned lessons
Lesson.where(course_module: mod_net).order(:slug)
Lesson.where(course_module: mod_dfir).order(:slug)

{
  path_web => %w[supply-chain-dependency-confusion request-smuggling-cache-poisoning api-graphql-avancado code-review-analise-codigo],
  path_essencial => %w[engenharia-social-phishing automacao-ferramentas-proprias],
  path_fund => %w[modelo-osi-tcpip certificacoes laboratorios-permanentes rotina-e-comunidades trilhas-de-carreira],
  path_red => %w[wifi-hacking arp-spoofing-mitm dns-attacks wireshark-analise],
  path_zero => %w[mobile-iot cloud-aws-azure-gcp containers-kubernetes llm-security-prompt-injection],
  path_dfir => %w[analise-logs threat-hunting siem-deteccao forense-memoria forense-disco evidencias-cadeia-custodia]
}.each do |lp, slugs|
  max_pos = lp.path_items.maximum(:position) || 0
  slugs.each_with_index do |slug, i|
    lesson = Lesson.find_by(slug: slug)
    next unless lesson

    PathItem.find_or_create_by!(learning_path: lp, lesson: lesson) do |pi|
      pi.position = max_pos + i + 1
      pi.required = true
    end
  end
end

mod_crypto = CourseModule.find_or_create_by!(slug: "criptografia-tls-pqc") do |m|
  m.title = "Criptografia, TLS e PQC"
  m.position = 7
end
mod_crypto.update!(description: "Fundamentos de criptografia, TLS/mTLS, PKI, criptografia pós-quântica e ataques criptográficos")

[
  { slug: "entropia-e-aleatoriedade", title: "Entropia e aleatoriedade", xp: 30, duration_minutes: 25 },
  { slug: "aes-modos-operacao", title: "AES e modos de operação", xp: 35, duration_minutes: 30 },
  { slug: "hashing-hmac-prng", title: "Hashing, HMAC e PRNG", xp: 30, duration_minutes: 25 },
  { slug: "lab-ecb-vs-cbc", title: "Lab: ECB vs CBC na prática", xp: 40, duration_minutes: 20, lab: true },
  { slug: "rsa-em-detalhe", title: "RSA em detalhe", xp: 35, duration_minutes: 30 },
  { slug: "diffie-hellman", title: "Diffie-Hellman", xp: 30, duration_minutes: 25 },
  { slug: "curvas-elipticas", title: "Curvas elípticas (ECC)", xp: 35, duration_minutes: 30 },
  { slug: "assinaturas-digitais", title: "Assinaturas digitais", xp: 30, duration_minutes: 25 },
  { slug: "lab-rsa-ecc", title: "Lab: RSA e ECC com OpenSSL", xp: 40, duration_minutes: 20, lab: true },
  { slug: "pki-cadeia-confianca", title: "PKI e cadeia de confiança", xp: 35, duration_minutes: 30 },
  { slug: "handshake-tls", title: "Handshake TLS 1.2 e 1.3", xp: 35, duration_minutes: 30 },
  { slug: "cipher-suites-auditoria", title: "Cipher suites e auditoria", xp: 30, duration_minutes: 25 },
  { slug: "ferramentas-auditoria-tls", title: "Ferramentas de auditoria TLS", xp: 30, duration_minutes: 25 },
  { slug: "tls-fora-do-http", title: "TLS fora do HTTP", xp: 30, duration_minutes: 25 },
  { slug: "lab-auditoria-tls", title: "Lab: Auditoria TLS completa", xp: 40, duration_minutes: 20, lab: true },
  { slug: "padding-oracle-bleichenbacher", title: "Padding oracle e Bleichenbacher", xp: 40, duration_minutes: 30 },
  { slug: "downgrade-freak-logjam", title: "Downgrade, FREAK e Logjam", xp: 35, duration_minutes: 25 },
  { slug: "side-channel-timing", title: "Side-channel e timing attacks", xp: 35, duration_minutes: 25 },
  { slug: "beast-crime-breach", title: "BEAST, CRIME e BREACH", xp: 35, duration_minutes: 25 },
  { slug: "colisao-hash-jwt", title: "Colisão de hash e JWT attacks", xp: 40, duration_minutes: 30 },
  { slug: "lab-padding-oracle", title: "Lab: Padding Oracle Attack", xp: 40, duration_minutes: 20, lab: true },
  { slug: "shor-grover-ameaca-quantica", title: "Shor, Grover e a ameaça quântica", xp: 35, duration_minutes: 25 },
  { slug: "harvest-now-decrypt-later", title: "Harvest Now, Decrypt Later", xp: 30, duration_minutes: 20 },
  { slug: "padroes-nist-pqc", title: "Padrões NIST PQC", xp: 35, duration_minutes: 25 },
  { slug: "migracao-hibrida-pqc", title: "Migração híbrida PQC", xp: 35, duration_minutes: 25 },
  { slug: "pentester-pqc", title: "O pentester e o PQC", xp: 30, duration_minutes: 20 },
  { slug: "lab-handshake-hibrido", title: "Lab: Handshake Híbrido com OpenSSL", xp: 40, duration_minutes: 20, lab: true }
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
  p.description = "Da entropia até criptografia pós-quântica. Modos de operação, RSA, curvas elípticas, TLS, ataques criptográficos reais e migração PQC.\nLabs práticos usando openssl e Python."
  p.difficulty = :hard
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

# The overview lesson "criptografia-tls-pqc" belongs to mod_avancado but also goes in this path
criptografia_overview = Lesson.find_by(slug: "criptografia-tls-pqc")
if criptografia_overview && !PathItem.exists?(learning_path: path_crypto, lesson: criptografia_overview)
  PathItem.create!(learning_path: path_crypto, lesson: criptografia_overview, position: position + 1, required: true)
end

[
  {
    docker_image: "vulnerables/web-dvwa",
    name: "DVWA",
    ram_limit: 200,
    exposed_ports: [80],
    description: "Damn Vulnerable Web Application com SQL injection, XSS, CSRF, file upload, command injection e mais",
    difficulty: "easy",
    category: "web",
    tags: %w[sql-injection xss csrf file-upload command-injection],
    technologies: %w[php mysql apache],
    xp_reward: 150,
    learning_objectives: [
      "Explorar SQL injection manual e automatizada",
      "Identificar e explorar XSS refletido e armazenado",
      "Executar comandos via command injection"
    ],
    lab_info: {
      "synopsis" => "Aplicação proposital para treino de OWASP Top 10 clássico.",
      "who_for" => "Iniciantes em pentest web.",
      "skills" => ["Burp Suite", "sqlmap", "análise de parâmetros"]
    }
  },
  {
    docker_image: "bkimminich/juice-shop",
    name: "Juice Shop",
    ram_limit: 300,
    exposed_ports: [3000],
    description: "OWASP Juice Shop, aplicação vulnerável moderna com desafios progressivos cobrindo o OWASP Top 10",
    difficulty: "medium",
    category: "web",
    tags: %w[xss sql-injection jwt broken-access-control ssti],
    technologies: %w[nodejs express angular sqlite],
    xp_reward: 250,
    learning_objectives: [
      "Resolver desafios progressivos do OWASP Top 10",
      "Explorar falhas de controle de acesso e JWT",
      "Encadear vulnerabilidades em uma SPA moderna"
    ],
    lab_info: {
      "synopsis" => "Loja fictícia de sucos repleta de desafios gamificados.",
      "who_for" => "Quem já domina o básico e quer stack moderna.",
      "skills" => ["Burp Suite", "análise de API", "manipulação de JWT"]
    }
  },
  {
    docker_image: "webgoat/webgoat",
    name: "WebGoat",
    ram_limit: 400,
    exposed_ports: [8080, 9090],
    description: "OWASP WebGoat, plataforma de aprendizado guiado com lições interativas sobre vulnerabilidades web",
    difficulty: "easy",
    category: "web",
    tags: %w[xxe deserialization sql-injection path-traversal ssrf],
    technologies: %w[java spring],
    xp_reward: 180,
    learning_objectives: [
      "Seguir lições guiadas sobre vulnerabilidades web",
      "Explorar XXE e desserialização insegura",
      "Compreender a mitigação de cada falha na prática"
    ],
    lab_info: {
      "synopsis" => "Plataforma de aprendizado guiado mantida pela OWASP.",
      "who_for" => "Quem prefere aprender com lições estruturadas.",
      "skills" => ["Burp Suite", "leitura de requisições", "análise de respostas"]
    }
  }
].each do |attrs|
  template = LabTemplate.find_or_create_by!(docker_image: attrs[:docker_image]) do |t|
    t.name = attrs[:name]
    t.ram_limit = attrs[:ram_limit]
    t.exposed_ports = attrs[:exposed_ports]
    t.difficulty = attrs[:difficulty]
  end
  template.update!(
    description: attrs[:description],
    difficulty: attrs[:difficulty],
    category: attrs[:category],
    tags: attrs[:tags],
    technologies: attrs[:technologies],
    xp_reward: attrs[:xp_reward],
    learning_objectives: attrs[:learning_objectives],
    lab_info: attrs[:lab_info],
    released_at: template.released_at || Time.current
  )
end

%w[effront01 effront02 effront03].each do |token|
  InviteCode.find_or_create_by!(token: token) do |c|
    c.max_uses = 1
  end
end

# --- EWPT Certification ---

ewpt_cert = Certification.find_or_create_by!(slug: "ewpt") do |c|
  c.title = "Effront Web Penetration Tester"
  c.abbreviation = "EWPT"
  c.description = "Certificação prática de pentest web. O candidato realiza um engagement completo " \
                  "em ambiente controlado com múltiplas aplicações vulneráveis, submete flags e " \
                  "entrega um relatório profissional.\n" \
                  "Aprovação exige mínimo de 70% das flags e relatório adequado."
  c.required_path = LearningPath.find_by(slug: "pentest-web")
  c.exam_duration_days = 7
  c.report_deadline_days = 7
  c.passing_score = 70
  c.retake_start_deadline_days = 14
  c.voucher_price = 299.00
  c.voucher_max_attempts = 2
  c.voucher_validity_days = 365
  c.status = :published
end

ExamEnvironment.find_or_create_by!(certification: ewpt_cert, name: "EWPT Exam v1") do |env|
  env.docker_compose_file = "exam-ewpt-v1/docker-compose.yml"
  env.target_apps = [
    { name: "E-commerce App", internal_port: 80, description: "PHP/Laravel e-commerce" },
    { name: "Blog CMS", internal_port: 80, description: "Node.js blog platform" },
    { name: "REST API", internal_port: 8080, description: "Python/Flask REST API" },
    { name: "Admin Panel", internal_port: 3000, description: "Rails admin dashboard" },
    { name: "Corporate Portal", internal_port: 8443, description: "Java/Spring portal" }
  ]
  env.flags = [
    { label: "E-commerce - SQL Injection", points: 10, order: 1 },
    { label: "E-commerce - Auth Bypass", points: 10, order: 2 },
    { label: "E-commerce - IDOR", points: 10, order: 3 },
    { label: "Blog - Stored XSS", points: 10, order: 4 },
    { label: "Blog - File Upload RCE", points: 15, order: 5 },
    { label: "API - Broken Authentication", points: 10, order: 6 },
    { label: "API - Mass Assignment", points: 10, order: 7 },
    { label: "Admin - Logic Flaw", points: 10, order: 8 },
    { label: "Admin - Privilege Escalation", points: 15, order: 9 },
    { label: "Portal - SSRF", points: 10, order: 10 },
    { label: "Portal - XXE", points: 10, order: 11 },
    { label: "Portal - Deserialization", points: 15, order: 12 }
  ]
  env.ram_limit_mb = 4096
  env.status = :active
end

# --- Challenges efêmeros (bite-size, sem VPN) ---

[
  {
    slug: "cookie-monster",
    name: "Cookie Monster",
    category: "web",
    difficulty: "easy",
    description: "Um cookie de sessão mal assinado guarda o caminho para a área administrativa.",
    xp_reward: 50,
    tags: ["broken-access-control", "session"],
    technologies: %w[php],
    docker_image: "effront/chal-cookie-monster:latest", # TODO: imagem real do challenge
    exposed_port: 80,
    flag: "EFFRONT{c00kie_m0nster_wants_the_4dmin}" # flag crua (placeholder) para referencia
  },
  {
    slug: "template-whisperer",
    name: "Template Whisperer",
    category: "web",
    difficulty: "medium",
    description: "O campo de nome é renderizado em um template server-side, encontre o caminho até a flag.",
    xp_reward: 120,
    tags: %w[ssti rce],
    technologies: %w[python flask],
    docker_image: "effront/chal-template-whisperer:latest", # TODO: imagem real do challenge
    exposed_port: 5000,
    flag: "EFFRONT{ssti_wh1spers_turned_into_rce}" # flag crua (placeholder) para referencia
  },
  {
    slug: "upload-and-away",
    name: "Upload and Away",
    category: "web",
    difficulty: "medium",
    description: "O formulário de avatar valida pouco, suba algo que o servidor não deveria executar.",
    xp_reward: 110,
    tags: ["file-upload", "rce"],
    technologies: %w[nodejs],
    docker_image: "effront/chal-upload-and-away:latest", # TODO: imagem real do challenge
    exposed_port: 3000,
    flag: "EFFRONT{upl04d_the_shell_and_away_we_go}" # flag crua (placeholder) para referencia
  }
].each do |attrs|
  challenge = Challenge.find_or_create_by!(slug: attrs[:slug]) do |c|
    c.name = attrs[:name]
    c.category = attrs[:category]
    c.difficulty = attrs[:difficulty]
    c.description = attrs[:description]
    c.xp_reward = attrs[:xp_reward]
    c.is_free = true
    c.tags = attrs[:tags]
    c.technologies = attrs[:technologies]
    c.status = :published
    c.released_at = Time.current
  end

  challenge.update!(
    docker_image: attrs[:docker_image],
    exposed_port: attrs[:exposed_port],
    flag_digest: Digest::SHA256.hexdigest(attrs[:flag])
  )
end

# --- Outcomes da trilha Pentest Web ---

LearningPath.find_by(slug: "pentest-web")&.update!(
  outcomes: [
    "Explorar as principais classes de vulnerabilidades web do OWASP Top 10",
    "Encadear falhas para alcançar execução remota de código",
    "Escrever relatórios técnicos com evidência e mitigação"
  ]
)

# --- Aulas web faltantes (XXE, SSTI, upload, LFI, desserialização, NoSQL/LDAP, open redirect, SQLi blind, command injection) ---

load File.join(__dir__, "seeds", "web_vulns.rb")
load File.join(__dir__, "seeds", "content_gaps.rb")

# --- Content packs assinados (F1) ---
# Chave publica da plataforma: registrada so quando o PEM e fornecido via ENV
# (material publico, nunca a chave privada). Fingerprint derivada pelo modelo.
platform_pem = ENV["CONTENT_PACK_PUBLIC_KEY"].presence
if platform_pem
  fingerprint = ContentPackKey.fingerprint_for(platform_pem)
  ContentPackKey.find_or_create_by!(fingerprint: fingerprint) do |k|
    k.name = "Plataforma Effront"
    k.public_key = platform_pem
    k.owner_email = "conteudo@effront.gg"
  end
  Rails.logger.debug { "ContentPackKey da plataforma registrada (#{fingerprint[0..15]})" }
else
  Rails.logger.debug { "CONTENT_PACK_PUBLIC_KEY ausente, chave da plataforma nao registrada" }
end

# Pack seed de referencia (draft) para o catalogo e para desenvolvimento.
ContentPack.find_or_create_by!(slug: "fundamentos-pack") do |p|
  p.name = "Fundamentos de Seguranca"
  p.description = "Pack de referencia com aulas de fundamentos de seguranca ofensiva"
  p.author = "Effront Academy"
  p.access_level = :free
  p.status = :draft
end

# --- WebLab: liga specs declarativos (web/app/lib/weblab/fixtures/<slug>.json) a aulas ---
# Merge idempotente da chave "weblab" no front_matter da versao publicada. Nao
# mexe em room_mode/tasks nem recria versao, e roda a cada deploy via db:seed.
weblab_wiring = {
  "sqli" => "banco-sqli",
  "xss" => "blog-xss",
  "lfi-path-traversal" => "arquivos-lfi",
  "command-injection" => "painel-cmdi",
  "ssti-server-side-template-injection" => "render-ssti",
  "xxe-xml-external-entity" => "importador-xxe",
  "open-redirect" => "portal-redirect",
  "idor" => "loja-idor",
  "idor-bola" => "loja-idor",
  "ssrf" => "ssrf-nuvem",
  "nosql-ldap-injection" => "portal-corp",
  "autenticacao-gestao-sessao" => "portal-rh",
  "jwt-oauth-oidc" => "api-tokens",
  "csrf-cors-same-origin" => "intranet-csrf",
  "mass-assignment-escalada" => "saas-perfil",
  "account-takeover-reset" => "webmail-reset",
  "seguranca-api-key-leaks" => "corp-api",
  "fundamentos-da-web" => "intro-web",
  "enumeracao-web" => "descoberta-rotas",
  "information-disclosure" => "vazamento-dados",
  "api-graphql-avancado" => "api-graphql",
  "request-smuggling-cache-poisoning" => "cache-poison",
  "llm-security-prompt-injection" => "chat-ia",
  "file-upload-inseguro" => "upload-inseguro",
  "desserializacao-insegura" => "deserial-insegura",
  "dns-http-https" => "intro-http",
  "colisao-hash-jwt" => "api-tokens"
}
weblab_wiring.each do |lesson_slug, weblab_slug|
  lesson = Lesson.find_by(slug: lesson_slug)
  next unless lesson

  version = lesson.lesson_versions.where(status: :published).order(created_at: :desc).first
  next unless version

  fm = version.front_matter || {}
  next if fm["weblab"] == weblab_slug

  version.update!(front_matter: fm.merge("weblab" => weblab_slug))
end

Rails.logger.debug { "Seeds: #{LearningPath.count} trilhas, #{Lesson.count} aulas, #{CourseModule.count} modulos, #{LabTemplate.count} lab templates, #{InviteCode.count} invite codes, #{Certification.count} certificacoes, #{Challenge.count} challenges" }
