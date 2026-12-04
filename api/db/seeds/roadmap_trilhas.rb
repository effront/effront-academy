# frozen_string_literal: true

# Seeds additional modules, lessons and learning paths from RoadMapPentest content.
# Run with: bundle exec rails runner db/seeds/roadmap_trilhas.rb

# --- Course Modules ---

mod_redes = CourseModule.find_or_create_by!(slug: "fundamentos-redes") do |m|
  m.title = "Fundamentos de Redes e Sistemas"
  m.position = 0
end

mod_fund = CourseModule.find_or_create_by!(slug: "fundamentos-seguranca") do |m|
  m.title = "Fundamentos de Seguranca"
  m.position = 1
end

mod_ambiente = CourseModule.find_or_create_by!(slug: "configurando-ambiente") do |m|
  m.title = "Configurando o Ambiente"
  m.position = 2
end

mod_recon = CourseModule.find_or_create_by!(slug: "reconhecimento-enumeracao") do |m|
  m.title = "Reconhecimento e Enumeracao"
  m.position = 3
end

mod_web = CourseModule.find_or_create_by!(slug: "vulnerabilidades-web") do |m|
  m.title = "Vulnerabilidades Web"
  m.position = 4
end

mod_auth = CourseModule.find_or_create_by!(slug: "autenticacao-sessao") do |m|
  m.title = "Autenticacao, Sessao e Controle de Acesso"
  m.position = 5
end

mod_infra = CourseModule.find_or_create_by!(slug: "exploracao-infraestrutura") do |m|
  m.title = "Exploracao de Infraestrutura"
  m.position = 6
end

mod_pos = CourseModule.find_or_create_by!(slug: "pos-exploracao") do |m|
  m.title = "Pos-Exploracao e Relatorios"
  m.position = 7
end

mod_avancados = CourseModule.find_or_create_by!(slug: "topicos-avancados") do |m|
  m.title = "Topicos Avancados"
  m.position = 8
end

mod_proximos = CourseModule.find_or_create_by!(slug: "proximos-passos") do |m|
  m.title = "Proximos Passos"
  m.position = 9
end

# Fix existing module positions to match RoadMap order
CourseModule.find_by(slug: "fundamentos-seguranca")&.update!(position: 1)
CourseModule.find_by(slug: "reconhecimento-enumeracao")&.update!(position: 3)
CourseModule.find_by(slug: "vulnerabilidades-web")&.update!(position: 4)
CourseModule.find_by(slug: "exploracao-infraestrutura")&.update!(position: 6)

Rails.logger.debug { "Modulos: #{CourseModule.count}" }

# --- Helper to create lessons ---

def create_lessons(mod, lessons_data)
  lessons_data.each do |attrs|
    Lesson.find_or_create_by!(course_module: mod, slug: attrs[:slug]) do |l|
      l.title = attrs[:title]
      l.access_level = attrs[:access_level]
      l.duration_minutes = attrs[:duration_minutes]
      l.xp = attrs[:xp]
      l.status = :published
    end
  end
end

# --- Module 00: Fundamentos de Redes e Sistemas ---

create_lessons(mod_redes, [
                 { slug: "modelo-tcpip", title: "Modelo TCP/IP e Camadas", access_level: :free, duration_minutes: 45, xp: 70 },
                 { slug: "dns-http-https", title: "DNS, HTTP e HTTPS", access_level: :free, duration_minutes: 40, xp: 60 },
                 { slug: "linux-essencial", title: "Linux Essencial", access_level: :free, duration_minutes: 50, xp: 80 },
                 { slug: "windows-active-directory", title: "Windows e Active Directory", access_level: :essential, duration_minutes: 45, xp: 70 },
                 { slug: "fundamentos-da-web", title: "Fundamentos da Web", access_level: :free, duration_minutes: 35, xp: 50 }
               ])

# --- Module 02: Configurando o Ambiente ---

create_lessons(mod_ambiente, [
                 { slug: "kali-parrot-vms", title: "Kali, Parrot e Maquinas Virtuais", access_level: :free, duration_minutes: 40, xp: 60 },
                 { slug: "docker-labs-vulneraveis", title: "Docker e Labs Vulneraveis", access_level: :free, duration_minutes: 35, xp: 50 },
                 { slug: "burp-suite-proxy", title: "Burp Suite e Proxy", access_level: :essential, duration_minutes: 50, xp: 80 },
                 { slug: "ferramentas-recon", title: "Ferramentas de Recon", access_level: :essential, duration_minutes: 40, xp: 60 },
                 { slug: "notas-evidencias-organizacao", title: "Notas, Evidencias e Organizacao", access_level: :free, duration_minutes: 25, xp: 40 }
               ])

# --- Module 03: Reconhecimento (add missing lessons from submodules) ---

create_lessons(mod_recon, [
                 { slug: "subdominios-superficie", title: "Subdominios e Superficie de Ataque", access_level: :essential, duration_minutes: 40, xp: 70 },
                 { slug: "smb-ldap-snmp", title: "SMB, LDAP, SNMP e Outros Servicos", access_level: :essential, duration_minutes: 45, xp: 80 },
                 { slug: "recon-continuo-automacao", title: "Recon Continuo e Automacao", access_level: :complete, duration_minutes: 50, xp: 90 },
                 { slug: "information-disclosure", title: "Information Disclosure e Exposicao de Dados", access_level: :essential, duration_minutes: 35, xp: 60 }
               ])

# --- Module 05: Autenticacao, Sessao e Controle de Acesso ---

create_lessons(mod_auth, [
                 { slug: "autenticacao-gestao-sessao", title: "Autenticacao e Gestao de Sessao", access_level: :essential, duration_minutes: 45, xp: 80 },
                 { slug: "jwt-oauth-oidc", title: "JWT e OAuth/OIDC", access_level: :essential, duration_minutes: 50, xp: 90 },
                 { slug: "idor-bola", title: "IDOR e BOLA", access_level: :essential, duration_minutes: 45, xp: 80 },
                 { slug: "csrf-cors-same-origin", title: "CSRF, CORS e Same-Origin", access_level: :essential, duration_minutes: 40, xp: 70 },
                 { slug: "mass-assignment-escalada", title: "Mass Assignment e Escalada Web", access_level: :complete, duration_minutes: 40, xp: 70 },
                 { slug: "account-takeover-reset", title: "Account Takeover e Reset de Senha", access_level: :complete, duration_minutes: 35, xp: 60 },
                 { slug: "seguranca-api-key-leaks", title: "Seguranca de API e API Key Leaks", access_level: :essential, duration_minutes: 40, xp: 70 }
               ])

# --- Module 06: Exploracao de Infraestrutura (exists but no lessons) ---

create_lessons(mod_infra, [
                 { slug: "active-directory-kerberos", title: "Active Directory e Kerberos", access_level: :essential, duration_minutes: 60, xp: 100 },
                 { slug: "linux-privilege-escalation", title: "Linux Privilege Escalation", access_level: :essential, duration_minutes: 55, xp: 90 },
                 { slug: "windows-privilege-escalation", title: "Windows Privilege Escalation", access_level: :essential, duration_minutes: 55, xp: 90 },
                 { slug: "pivoting-movimento-lateral", title: "Pivoting e Movimento Lateral", access_level: :complete, duration_minutes: 50, xp: 80 },
                 { slug: "buffer-overflow-binaria", title: "Buffer Overflow e Exploracao Binaria", access_level: :complete, duration_minutes: 60, xp: 100 },
                 { slug: "redes-wifi", title: "Redes e Wi-Fi", access_level: :complete, duration_minutes: 45, xp: 70 },
                 { slug: "cve-exploits-development", title: "CVE Exploits e Exploit Development", access_level: :complete, duration_minutes: 55, xp: 90 }
               ])

# --- Module 07: Pos-Exploracao e Relatorios ---

create_lessons(mod_pos, [
                 { slug: "pos-exploracao-persistencia", title: "Pos-Exploracao e Persistencia", access_level: :essential, duration_minutes: 45, xp: 80 },
                 { slug: "evidencias-cadeia-custodia", title: "Evidencias e Cadeia de Custodia", access_level: :essential, duration_minutes: 35, xp: 60 },
                 { slug: "escrita-de-writeups", title: "Escrita de Writeups", access_level: :free, duration_minutes: 40, xp: 70 },
                 { slug: "relatorio-pentest", title: "Relatorio de Pentest", access_level: :essential, duration_minutes: 50, xp: 90 },
                 { slug: "cvss-priorizacao-remediacao", title: "CVSS, Priorizacao e Remediacao", access_level: :essential, duration_minutes: 40, xp: 70 },
                 { slug: "bug-bounty-divulgacao", title: "Bug Bounty e Divulgacao Responsavel", access_level: :free, duration_minutes: 35, xp: 60 }
               ])

# --- Module 08: Topicos Avancados ---

create_lessons(mod_avancados, [
                 { slug: "cloud-aws-azure-gcp", title: "Cloud: AWS, Azure e GCP", access_level: :complete, duration_minutes: 60, xp: 100 },
                 { slug: "containers-kubernetes", title: "Containers e Kubernetes", access_level: :complete, duration_minutes: 55, xp: 90 },
                 { slug: "api-graphql-avancado", title: "API e GraphQL Avancado", access_level: :complete, duration_minutes: 50, xp: 80 },
                 { slug: "request-smuggling-cache-poisoning", title: "Request Smuggling e Cache Poisoning", access_level: :complete, duration_minutes: 55, xp: 90 },
                 { slug: "supply-chain-dependency-confusion", title: "Supply Chain e Dependency Confusion", access_level: :complete, duration_minutes: 45, xp: 70 },
                 { slug: "mobile-iot", title: "Mobile e IoT", access_level: :complete, duration_minutes: 50, xp: 80 },
                 { slug: "criptografia-tls-pqc", title: "Criptografia, TLS e PQC", access_level: :complete, duration_minutes: 45, xp: 70 },
                 { slug: "automacao-ferramentas-proprias", title: "Automacao e Ferramentas Proprias", access_level: :essential, duration_minutes: 50, xp: 80 },
                 { slug: "code-review-analise-codigo", title: "Code Review e Analise de Codigo", access_level: :complete, duration_minutes: 50, xp: 80 },
                 { slug: "llm-security-prompt-injection", title: "LLM Security e Prompt Injection", access_level: :complete, duration_minutes: 45, xp: 70 },
                 { slug: "engenharia-social-phishing", title: "Engenharia Social e Phishing", access_level: :complete, duration_minutes: 40, xp: 60 }
               ])

# --- Module 09: Proximos Passos ---

create_lessons(mod_proximos, [
                 { slug: "trilhas-de-carreira", title: "Trilhas de Carreira", access_level: :free, duration_minutes: 30, xp: 40 },
                 { slug: "certificacoes", title: "Certificacoes", access_level: :free, duration_minutes: 25, xp: 30 },
                 { slug: "laboratorios-permanentes", title: "Laboratorios Permanentes", access_level: :free, duration_minutes: 20, xp: 30 },
                 { slug: "rotina-e-comunidades", title: "Rotina e Comunidades", access_level: :free, duration_minutes: 20, xp: 30 }
               ])

Rails.logger.debug { "Aulas: #{Lesson.count}" }

# --- Learning Paths ---

# 1. Do Zero ao Pentest (complete path, modules 00-07)
path_zero = LearningPath.find_or_create_by!(slug: "do-zero-ao-pentest") do |p|
  p.title = "Do Zero ao Pentest"
  p.description = "O caminho completo: de fundamentos de redes ate relatorio de pentest. Todos os modulos do roadmap em ordem, com laboratorio e criterio de conclusao em cada etapa. Para quem quer construir a base inteira antes de se especializar."
  p.difficulty = :beginner
  p.estimated_hours = 120
  p.status = :published
end

# 2. Red Team Fundamentals (infra + post-exploitation)
path_red = LearningPath.find_or_create_by!(slug: "red-team-fundamentals") do |p|
  p.title = "Red Team Fundamentals"
  p.description = "Active Directory, escalada de privilegio, pivoting, pos-exploracao e relatorio. O caminho de quem quer red team ou pentest interno. Exige base solida nos modulos anteriores."
  p.difficulty = :advanced
  p.estimated_hours = 50
  p.status = :published
end

# 3. Fundamentos de TI para Seguranca (modules 00 + 02)
path_ti = LearningPath.find_or_create_by!(slug: "fundamentos-ti-seguranca") do |p|
  p.title = "Fundamentos de TI para Seguranca"
  p.description = "Redes, protocolos, Linux, Windows, Docker, proxy e laboratorio. A base de TI que todo profissional de seguranca precisa antes de testar qualquer coisa."
  p.difficulty = :beginner
  p.estimated_hours = 20
  p.status = :published
end

# --- Path Items ---

# Do Zero ao Pentest: modules 00 through 07 in order
modules_zero = [mod_redes, mod_fund, mod_ambiente, mod_recon, mod_web, mod_auth, mod_infra, mod_pos]
position = 0
modules_zero.each do |mod|
  Lesson.where(course_module: mod).order(:slug).each do |lesson|
    position += 1
    PathItem.find_or_create_by!(learning_path: path_zero, lesson: lesson) do |pi|
      pi.position = position
      pi.required = true
    end
  end
end

# Red Team Fundamentals: infra + pos-exploitation + relevant advanced
position = 0
[mod_infra, mod_pos].each do |mod|
  Lesson.where(course_module: mod).order(:slug).each do |lesson|
    position += 1
    PathItem.find_or_create_by!(learning_path: path_red, lesson: lesson) do |pi|
      pi.position = position
      pi.required = (mod == mod_infra)
    end
  end
end

# Fundamentos de TI: modules 00 + 02
position = 0
[mod_redes, mod_ambiente].each do |mod|
  Lesson.where(course_module: mod).order(:slug).each do |lesson|
    position += 1
    PathItem.find_or_create_by!(learning_path: path_ti, lesson: lesson) do |pi|
      pi.position = position
      pi.required = true
    end
  end
end

# Update existing paths to include new lessons
# Seguranca Ofensiva Essencial: add recon extras + auth lessons
path_essencial = LearningPath.find_by(slug: "seguranca-ofensiva-essencial")
if path_essencial
  existing_max = PathItem.where(learning_path: path_essencial).maximum(:position) || 0
  position = existing_max

  # Add auth module lessons
  Lesson.where(course_module: mod_auth).order(:slug).each do |lesson|
    next if PathItem.exists?(learning_path: path_essencial, lesson: lesson)

    position += 1
    PathItem.create!(learning_path: path_essencial, lesson: lesson, position: position, required: true)
  end

  # Add new recon lessons
  Lesson.where(course_module: mod_recon).where.not(slug: %w[osint-fundamentos nmap-basico enumeracao-dns enumeracao-web]).order(:slug).each do |lesson|
    next if PathItem.exists?(learning_path: path_essencial, lesson: lesson)

    position += 1
    PathItem.create!(learning_path: path_essencial, lesson: lesson, position: position, required: false)
  end
end

Rails.logger.debug { "Trilhas: #{LearningPath.count}" }

LearningPath.order(:slug).each do |lp|
  Rails.logger.debug { "  #{lp.title}: #{lp.lessons.count} aulas (#{lp.difficulty})" }
end

Rails.logger.debug { "\nDone! Total: #{CourseModule.count} modulos, #{Lesson.count} aulas, #{LearningPath.count} trilhas" }
