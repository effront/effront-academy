# frozen_string_literal: true

require "digest"

ROADMAP = "/home/bullet/PROJETOS/RoadMapPentest"

SLUG_TO_README = {
  # 00 - Fundamentos de Redes
  "modelo-tcpip" => "00 - Apêndice - Fundamentos de Redes e Sistemas/0.1 - Modelo TCP-IP e Camadas/readme.md",
  "dns-http-https" => "00 - Apêndice - Fundamentos de Redes e Sistemas/0.2 - DNS, HTTP e HTTPS/readme.md",
  "linux-essencial" => "00 - Apêndice - Fundamentos de Redes e Sistemas/0.3 - Linux Essencial/readme.md",
  "windows-active-directory" => "00 - Apêndice - Fundamentos de Redes e Sistemas/0.4 - Windows e Active Directory/readme.md",
  "fundamentos-da-web" => "00 - Apêndice - Fundamentos de Redes e Sistemas/0.5 - Fundamentos da Web/readme.md",

  # 01 - Fundamentos de Seguranca (ja tem conteudo, mas atualiza se precisar)
  "legalidade" => "01 - Fundamentos de Segurança/1.1 - Mentalidade, Ética e Legalidade/readme.md",
  "cia-triad" => "01 - Fundamentos de Segurança/1.2 - Modelo CIA, Risco e Ameaças/readme.md",
  "tipos-de-atacantes" => "01 - Fundamentos de Segurança/1.3 - OWASP Top 10, CWE e CVSS/readme.md",
  "metodologias" => "01 - Fundamentos de Segurança/1.4 - Metodologias de Pentest/readme.md",

  # 02 - Configurando o Ambiente
  "kali-parrot-vms" => "02 - Configurando o Ambiente/2.1 - Kali, Parrot e Máquinas Virtuais/readme.md",
  "docker-labs-vulneraveis" => "02 - Configurando o Ambiente/2.2 - Docker e Labs Vulneráveis/readme.md",
  "burp-suite-proxy" => "02 - Configurando o Ambiente/2.3 - Burp Suite e Proxy/readme.md",
  "ferramentas-recon" => "02 - Configurando o Ambiente/2.4 - Ferramentas de Recon/readme.md",
  "notas-evidencias-organizacao" => "02 - Configurando o Ambiente/2.5 - Notas, Evidências e Organização/readme.md",

  # 03 - Reconhecimento (ja tem conteudo para alguns, mas atualiza)
  "osint-fundamentos" => "03 - Reconhecimento e Enumeração/3.1 - OSINT e Google Dorking/readme.md",
  "subdominios-superficie" => "03 - Reconhecimento e Enumeração/3.2 - Subdomínios e Superfície de Ataque/readme.md",
  "nmap-basico" => "03 - Reconhecimento e Enumeração/3.3 - Nmap e Enumeração de Serviços/readme.md",
  "enumeracao-web" => "03 - Reconhecimento e Enumeração/3.4 - Enumeração Web/readme.md",
  "enumeracao-dns" => "03 - Reconhecimento e Enumeração/3.4 - Enumeração Web/readme.md",
  "smb-ldap-snmp" => "03 - Reconhecimento e Enumeração/3.5 - SMB, LDAP, SNMP e Outros Serviços/readme.md",
  "recon-continuo-automacao" => "03 - Reconhecimento e Enumeração/3.6 - Recon Contínuo e Automação/readme.md",
  "information-disclosure" => "03 - Reconhecimento e Enumeração/3.7 - Information Disclosure e Exposição de Dados/readme.md",

  # 04 - Vulnerabilidades Web (ja tem conteudo para alguns)
  "owasp-top-10" => "04 - Vulnerabilidades Web/readme.md",
  "sqli" => "04 - Vulnerabilidades Web/4.1 - SQL Injection e NoSQL/readme.md",
  "xss" => "04 - Vulnerabilidades Web/4.2 - XSS/readme.md",
  "ssrf" => "04 - Vulnerabilidades Web/4.5 - SSRF e DNS Rebinding/readme.md",
  "idor" => "04 - Vulnerabilidades Web/4.8 - Open Redirect, CRLF e HPP/readme.md",

  # 05 - Autenticacao, Sessao e Controle de Acesso
  "autenticacao-gestao-sessao" => "05 - Autenticação, Sessão e Controle de Acesso/5.1 - Autenticação e Gestão de Sessão/readme.md",
  "jwt-oauth-oidc" => "05 - Autenticação, Sessão e Controle de Acesso/5.2 - JWT e OAuth-OIDC/readme.md",
  "idor-bola" => "05 - Autenticação, Sessão e Controle de Acesso/5.3 - IDOR e BOLA/readme.md",
  "csrf-cors-same-origin" => "05 - Autenticação, Sessão e Controle de Acesso/5.4 - CSRF, CORS e Same-Origin/readme.md",
  "mass-assignment-escalada" => "05 - Autenticação, Sessão e Controle de Acesso/5.5 - Mass Assignment e Escalada Web/readme.md",
  "account-takeover-reset" => "05 - Autenticação, Sessão e Controle de Acesso/5.6 - Account Takeover e Reset de Senha/readme.md",
  "seguranca-api-key-leaks" => "05 - Autenticação, Sessão e Controle de Acesso/5.7 - Segurança de API e API Key Leaks/readme.md",

  # 06 - Exploracao de Infraestrutura
  "active-directory-kerberos" => "06 - Exploração de Infraestrutura/6.1 - Active Directory e Kerberos/readme.md",
  "linux-privilege-escalation" => "06 - Exploração de Infraestrutura/6.2 - Linux Privilege Escalation/readme.md",
  "windows-privilege-escalation" => "06 - Exploração de Infraestrutura/6.3 - Windows Privilege Escalation/readme.md",
  "pivoting-movimento-lateral" => "06 - Exploração de Infraestrutura/6.4 - Pivoting e Movimento Lateral/readme.md",
  "buffer-overflow-binaria" => "06 - Exploração de Infraestrutura/6.5 - Buffer Overflow e Exploração Binária/readme.md",
  "redes-wifi" => "06 - Exploração de Infraestrutura/6.6 - Redes e Wi-Fi/readme.md",
  "cve-exploits-development" => "06 - Exploração de Infraestrutura/6.7 - CVE Exploits e Exploit Development/readme.md",

  # 07 - Pos-Exploracao e Relatorios
  "pos-exploracao-persistencia" => "07 - Pós-Exploração e Relatórios/7.1 - Pós-Exploração e Persistência/readme.md",
  "evidencias-cadeia-custodia" => "07 - Pós-Exploração e Relatórios/7.2 - Evidências e Cadeia de Custódia/readme.md",
  "escrita-de-writeups" => "07 - Pós-Exploração e Relatórios/7.3 - Escrita de Writeups/readme.md",
  "relatorio-pentest" => "07 - Pós-Exploração e Relatórios/7.4 - Relatório de Pentest/readme.md",
  "cvss-priorizacao-remediacao" => "07 - Pós-Exploração e Relatórios/7.5 - CVSS, Priorização e Remediação/readme.md",
  "bug-bounty-divulgacao" => "07 - Pós-Exploração e Relatórios/7.6 - Bug Bounty e Divulgação Responsável/readme.md",

  # 08 - Topicos Avancados
  "cloud-aws-azure-gcp" => "08 - Tópicos Avançados/8.1 - Cloud: AWS, Azure e GCP/readme.md",
  "containers-kubernetes" => "08 - Tópicos Avançados/8.2 - Containers e Kubernetes/readme.md",
  "api-graphql-avancado" => "08 - Tópicos Avançados/8.3 - API e GraphQL Avançado/readme.md",
  "request-smuggling-cache-poisoning" => "08 - Tópicos Avançados/8.4 - Request Smuggling e Cache Poisoning/readme.md",
  "supply-chain-dependency-confusion" => "08 - Tópicos Avançados/8.5 - Supply Chain e Dependency Confusion/readme.md",
  "mobile-iot" => "08 - Tópicos Avançados/8.6 - Mobile e IoT/readme.md",
  "criptografia-tls-pqc" => "08 - Tópicos Avançados/8.7 - Criptografia, TLS e PQC/readme.md",
  "automacao-ferramentas-proprias" => "08 - Tópicos Avançados/8.8 - Automação e Ferramentas Próprias/readme.md",
  "code-review-analise-codigo" => "08 - Tópicos Avançados/8.9 - Code Review e Análise de Código/readme.md",
  "llm-security-prompt-injection" => "08 - Tópicos Avançados/8.10 - LLM Security e Prompt Injection/readme.md",
  "engenharia-social-phishing" => "08 - Tópicos Avançados/8.11 - Engenharia Social e Phishing/readme.md",

  # 09 - Proximos Passos (readme unico, compartilha entre as 4 aulas)
  "certificacoes" => "09 - Próximos Passos/readme.md",
  "laboratorios-permanentes" => "09 - Próximos Passos/readme.md",
  "rotina-e-comunidades" => "09 - Próximos Passos/readme.md",
  "trilhas-de-carreira" => "09 - Próximos Passos/readme.md"
}.freeze

renderer = Redcarpet::Markdown.new(
  Redcarpet::Render::HTML.new(hard_wrap: true, fenced_code_blocks: true),
  fenced_code_blocks: true,
  tables: true,
  autolink: true,
  strikethrough: true,
  no_intra_emphasis: true
)

created = 0
skipped = 0
errors = 0

Lesson.find_each do |lesson|
  readme_path = SLUG_TO_README[lesson.slug]

  unless readme_path
    Rails.logger.debug { "SKIP (no mapping): #{lesson.slug}" }
    skipped += 1
    next
  end

  full_path = File.join(ROADMAP, readme_path)

  unless File.exist?(full_path)
    Rails.logger.debug { "SKIP (file missing): #{lesson.slug} -> #{readme_path}" }
    skipped += 1
    next
  end

  raw = File.read(full_path, encoding: "utf-8")
  checksum = Digest::SHA256.hexdigest(raw)

  existing = lesson.lesson_versions.find_by(checksum: checksum)
  if existing
    if existing.published?
      Rails.logger.debug { "CURRENT: #{lesson.slug}" }
    else
      existing.update!(status: :published)
      Rails.logger.debug { "PUBLISHED: #{lesson.slug} (existing version)" }
    end
    skipped += 1
    next
  end

  lesson.lesson_versions.where(status: :published).update_all(status: :superseded)

  html = renderer.render(raw)
  git_sha = Digest::SHA256.hexdigest("#{lesson.slug}:#{checksum}")

  LessonVersion.create!(
    lesson: lesson,
    content_raw: raw,
    content_html: html,
    checksum: checksum,
    git_sha: git_sha,
    status: :published
  )

  created += 1
  Rails.logger.debug { "CREATED: #{lesson.slug} (#{raw.length} bytes)" }
rescue StandardError => e
  errors += 1
  Rails.logger.debug { "ERROR: #{lesson.slug} -> #{e.message}" }
end

Rails.logger.debug { "\nDone: #{created} created, #{skipped} skipped, #{errors} errors" }
Rails.logger.debug { "Total versions: #{LessonVersion.count} (#{LessonVersion.where(status: :published).count} published)" }
