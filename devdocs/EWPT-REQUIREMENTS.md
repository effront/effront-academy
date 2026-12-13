# EWPT - Effront Web Penetration Tester

## Requisitos Funcionais Completos

**Data**: 2026-12-12
**Status**: Levantamento de requisitos
**Referências analisadas**: HTB CWES, Desec DCPT/Pentest Experience V2, TryHackMe WEB1

---

## 1. Visão Geral

A certificação EWPT (Effront Web Penetration Tester) é a certificação oficial da Effront Academy focada em pentest de aplicações web. O candidato precisa completar a trilha preparatória, adquirir um voucher de exame, realizar atividades práticas de pentest em ambiente controlado e submeter um relatório profissional.

### Fluxo Completo do Candidato

```
1. Completar trilha "Web Penetration Tester" 100%
2. Adquirir voucher de exame (compra avulsa ou incluso no plano)
3. Resgatar voucher e iniciar o exame
4. Receber carta de engajamento + template de relatório
5. Realizar pentest em ambiente de lab dedicado (7 dias)
6. Submeter flags no painel do exame
7. Upload do relatório dentro do prazo
8. Avaliação por instrutor (até 20 dias úteis)
9. Resultado: aprovado (certificado) ou reprovado (feedback + retake)
```

---

## 2. Novos Models

### 2.1 ExamVoucher

Voucher de acesso ao exame, comprado avulsamente ou concedido via plano.

```ruby
# db/migrate/XXXXXX_create_exam_vouchers.rb
create_table :exam_vouchers, id: :uuid do |t|
  t.references :user, type: :uuid, null: false, foreign_key: true
  t.references :certification, type: :uuid, null: false, foreign_key: true
  t.string :code, null: false, index: { unique: true }
  t.integer :status, null: false, default: 0  # unused/redeemed/expired/revoked
  t.integer :max_attempts, null: false, default: 2
  t.integer :attempts_used, null: false, default: 0
  t.string :source, null: false  # purchase/subscription/promotional/admin
  t.string :payment_reference  # ID da transação (Hotmart/Kiwify)
  t.datetime :purchased_at, null: false
  t.datetime :expires_at, null: false  # 1 ano após compra
  t.datetime :redeemed_at
  t.timestamps
end
```

**Regras de negócio:**
- Cada voucher permite até 2 tentativas (1 original + 1 retake)
- Expira em 1 ano a partir da compra
- Não é transferível entre usuários
- Plano "complete" inclui 1 voucher EWPT por ano
- Status: `unused` -> `redeemed` (ao iniciar exame) -> `expired` (se prazo vencer)

### 2.2 Certification

Representa o tipo de certificação disponível na plataforma (diferente do model Certificate existente que é o certificado emitido).

```ruby
# db/migrate/XXXXXX_create_certifications.rb
create_table :certifications, id: :uuid do |t|
  t.string :slug, null: false, index: { unique: true }
  t.string :title, null: false
  t.string :abbreviation, null: false  # "EWPT"
  t.text :description
  t.references :required_path, type: :uuid, foreign_key: { to_table: :learning_paths }
  t.integer :exam_duration_days, null: false, default: 7
  t.integer :report_deadline_days, null: false, default: 7
  t.integer :passing_score, null: false, default: 70  # percentual
  t.integer :retake_start_deadline_days, null: false, default: 14
  t.decimal :voucher_price, precision: 8, scale: 2
  t.string :badge_image_url
  t.integer :status, null: false, default: 0  # draft/published/archived
  t.timestamps
end
```

### 2.3 ExamAttempt

Cada tentativa de exame do candidato.

```ruby
# db/migrate/XXXXXX_create_exam_attempts.rb
create_table :exam_attempts, id: :uuid do |t|
  t.references :user, type: :uuid, null: false, foreign_key: true
  t.references :certification, type: :uuid, null: false, foreign_key: true
  t.references :exam_voucher, type: :uuid, null: false, foreign_key: true
  t.integer :attempt_number, null: false, default: 1  # 1 ou 2
  t.integer :status, null: false, default: 0
  # Status: pending/active/lab_completed/report_submitted/grading/passed/failed/expired
  t.integer :score  # pontuação final (0-100)
  t.datetime :started_at
  t.datetime :lab_expires_at  # started_at + exam_duration_days
  t.datetime :report_deadline  # started_at + report_deadline_days
  t.datetime :report_submitted_at
  t.string :report_url  # URL do relatório (S3)
  t.text :engagement_letter  # carta de engajamento (markdown)
  t.text :instructor_feedback  # feedback do avaliador
  t.references :graded_by, type: :uuid, foreign_key: { to_table: :users }
  t.datetime :graded_at
  t.timestamps
end

add_index :exam_attempts, [:user_id, :exam_voucher_id, :attempt_number], unique: true
```

**Regras de negócio:**
- Máximo 2 tentativas por voucher
- Tentativa 2 (retake) só liberada se tentativa 1 falhou
- Lab acessível por 7 dias a partir do início
- Relatório deve ser enviado dentro do prazo
- Se não enviar relatório, perde a tentativa (e o retake, se aplicável)
- Retake deve ser iniciado em até 14 dias após feedback da tentativa 1

### 2.4 ExamFlag

Flags que o candidato precisa encontrar e submeter durante o exame.

```ruby
# db/migrate/XXXXXX_create_exam_flags.rb
create_table :exam_flags, id: :uuid do |t|
  t.references :exam_attempt, type: :uuid, null: false, foreign_key: true
  t.string :flag_hash, null: false  # SHA-256 do valor correto
  t.string :label, null: false  # "Web App 1 - Admin Access"
  t.integer :points, null: false, default: 10
  t.integer :order_position, null: false
  t.boolean :submitted, null: false, default: false
  t.datetime :submitted_at
  t.timestamps
end
```

### 2.5 ExamEnvironment

Ambiente de lab dedicado para o exame (configuração por certificação).

```ruby
# db/migrate/XXXXXX_create_exam_environments.rb
create_table :exam_environments, id: :uuid do |t|
  t.references :certification, type: :uuid, null: false, foreign_key: true
  t.string :name, null: false
  t.string :docker_compose_file, null: false  # path no servidor de labs
  t.jsonb :target_apps, null: false, default: []  # [{name, internal_ip, ports, description}]
  t.jsonb :flags, null: false, default: []  # [{label, value_hash, points, order}]
  t.integer :ram_limit_mb, null: false, default: 4096
  t.integer :status, null: false, default: 0  # active/maintenance/retired
  t.timestamps
end
```

### 2.6 ExamLabSession

Sessão de lab dedicada ao exame (diferente do LabSession de aulas).

```ruby
# db/migrate/XXXXXX_create_exam_lab_sessions.rb
create_table :exam_lab_sessions, id: :uuid do |t|
  t.references :exam_attempt, type: :uuid, null: false, foreign_key: true
  t.references :exam_environment, type: :uuid, null: false, foreign_key: true
  t.string :container_group_id  # Docker Compose group ID
  t.string :target_subnet, null: false  # ex: "10.14.{user_subnet}.0/24"
  t.jsonb :target_ips, null: false, default: {}  # {app_name: ip}
  t.integer :status, null: false, default: 0
  # Status: provisioning/running/stopped/expired/failed
  t.datetime :started_at
  t.datetime :expires_at
  t.integer :resets_count, null: false, default: 0
  t.integer :max_resets, null: false, default: 10
  t.timestamps
end
```

**Regras de negócio:**
- Uma sessão por tentativa de exame
- Candidato pode resetar o ambiente (máximo 10 vezes)
- Ambiente é destruído ao expirar
- Isolamento total por candidato (subnet dedicada)

---

## 3. Alterações em Models Existentes

### 3.1 Certificate (existente)

Adicionar referência à certificação (além do learning_path).

```ruby
# migration
add_reference :certificates, :certification, type: :uuid, foreign_key: true, null: true
add_reference :certificates, :exam_attempt, type: :uuid, foreign_key: true, null: true
```

### 3.2 Entitlement (existente)

O plano "complete" precisa incluir voucher EWPT. Sem mudança no model, mas adicionar lógica no webhook handler para gerar voucher automaticamente ao ativar plano complete.

---

## 4. API Endpoints

### 4.1 Certificações (público)

```
GET    /api/v1/certifications              # Lista certificações publicadas
GET    /api/v1/certifications/:slug         # Detalhe da certificação
GET    /api/v1/certifications/:slug/eligibility  # Verifica se user pode fazer
```

### 4.2 Vouchers (autenticado)

```
GET    /api/v1/exam_vouchers               # Lista vouchers do user
POST   /api/v1/exam_vouchers               # Compra/resgata voucher
GET    /api/v1/exam_vouchers/:code          # Detalhe do voucher
```

### 4.3 Exame (autenticado)

```
POST   /api/v1/exams/start                 # Inicia tentativa (resgata voucher)
GET    /api/v1/exams/current               # Tentativa ativa atual
POST   /api/v1/exams/flags/submit          # Submete uma flag
GET    /api/v1/exams/flags                  # Lista flags (submetidas ou não)
POST   /api/v1/exams/report                # Upload do relatório
GET    /api/v1/exams/history                # Histórico de tentativas
POST   /api/v1/exams/lab/reset             # Reset do ambiente de lab
GET    /api/v1/exams/lab/status             # Status do lab de exame
POST   /api/v1/exams/retake                # Inicia retake (tentativa 2)
```

### 4.4 Admin - Avaliação (admin/editor)

```
GET    /api/v1/admin/exam_attempts                    # Lista tentativas pendentes
GET    /api/v1/admin/exam_attempts/:id                # Detalhe da tentativa
PATCH  /api/v1/admin/exam_attempts/:id/grade          # Avalia tentativa
GET    /api/v1/admin/exam_attempts/:id/report         # Download do relatório
POST   /api/v1/admin/certifications                   # Cria certificação
PATCH  /api/v1/admin/certifications/:slug             # Edita certificação
POST   /api/v1/admin/exam_environments                # Cria ambiente de exame
PATCH  /api/v1/admin/exam_environments/:id            # Edita ambiente
POST   /api/v1/admin/exam_vouchers/grant              # Concede voucher manual
```

### 4.5 Validação pública

```
GET    /api/v1/certificates/verify/:code    # Já existe, expandir para incluir certificações
```

---

## 5. Services

### 5.1 Exam::StartService

Responsabilidades:
- Validar elegibilidade (trilha 100% completa)
- Validar voucher (não expirado, tentativas disponíveis)
- Criar ExamAttempt
- Provisionar ExamLabSession (via Sidekiq job)
- Gerar carta de engajamento personalizada
- Criar ExamFlags baseado no ExamEnvironment
- Marcar voucher como "redeemed"

### 5.2 Exam::FlagSubmissionService

Responsabilidades:
- Receber valor da flag do candidato
- Comparar SHA-256 com flag_hash armazenado
- Marcar como submitted se correto
- Calcular pontuação parcial
- Retornar resultado (correto/incorreto, sem revelar a flag)

### 5.3 Exam::ReportUploadService

Responsabilidades:
- Validar formato (PDF, máximo 50MB)
- Upload para S3 (bucket dedicado: exam-reports)
- Atualizar ExamAttempt com report_url e report_submitted_at
- Verificar se dentro do prazo
- Notificar admins que há tentativa para avaliar

### 5.4 Exam::GradingService

Responsabilidades:
- Receber avaliação do instrutor (score + feedback)
- Determinar aprovação (score >= passing_score E relatório adequado)
- Se aprovado: emitir Certificate via CertificatePdfGenerator
- Se reprovado: liberar retake (se for tentativa 1)
- Enviar email com resultado

### 5.5 Exam::LabProvisionService

Responsabilidades:
- Comunicar com lab server para provisionar ambiente Docker Compose
- Configurar networking (subnet dedicada)
- Registrar target IPs no ExamLabSession
- Configurar VPN do candidato para acessar subnet do exame
- Monitorar health do ambiente

### 5.6 Exam::ExpirationService (Sidekiq scheduled)

Responsabilidades:
- Verificar tentativas com lab expirado (lab_expires_at < now)
- Verificar tentativas com prazo de relatório vencido
- Verificar vouchers expirados
- Marcar status appropriate
- Destruir ambientes de lab expirados
- Enviar lembretes por email (24h antes de cada deadline)

---

## 6. Sidekiq Jobs

```ruby
ExamLabProvisionJob      # Provisiona ambiente de exame (queue: exams)
ExamLabDestroyJob        # Destrói ambiente após expiração (queue: exams)
ExamLabResetJob          # Reseta ambiente do candidato (queue: exams)
ExamExpirationCheckJob   # Scheduled: verifica expirados a cada hora (queue: exams)
ExamReminderJob          # Envia lembretes de deadline (queue: mailers)
ExamGradingNotifyJob     # Notifica admins de nova tentativa para avaliar (queue: mailers)
ExamResultNotifyJob      # Envia resultado ao candidato (queue: mailers)
VoucherGrantJob          # Concede voucher ao ativar plano (queue: default)
```

**Adicionar ao sidekiq.yml:**
```yaml
:queues:
  - [exams, 3]
```

---

## 7. Frontend Pages

### 7.1 Página de certificação (já existe: /certificacoes/ewpt)

Adicionar funcionalidades dinâmicas:
- Status de elegibilidade do usuário logado
- Botão "Adquirir voucher" ou "Iniciar exame" conforme estado
- Progresso na trilha pré-requisito (percentual)
- Link para trilha se não completou

### 7.2 Painel do exame (/certificacoes/ewpt/exam)

Nova página protegida (requer autenticação + tentativa ativa):
- Timer com prazo restante (lab e relatório)
- Lista de flags (submetidas/pendentes) com input para submissão
- Status do ambiente (running/provisioning)
- Botão de reset do lab
- Informações de conexão VPN
- Target IPs e portas
- Carta de engajamento (expandível)
- Upload de relatório
- Pontuação parcial (flags encontradas)

### 7.3 Histórico de exames (/certificacoes/ewpt/historico)

- Lista de tentativas anteriores
- Para cada tentativa: status, score, data, feedback do instrutor
- Link para download do certificado (se aprovado)

### 7.4 Compra de voucher (/certificacoes/ewpt/voucher)

- Preço do voucher
- Formulário de compra (integração com Hotmart/Kiwify)
- Voucher ativo (se houver): código, validade, tentativas restantes

### 7.5 Admin - Avaliação (/admin/exames)

- Lista de tentativas pendentes de avaliação
- Detalhe: flags submetidas, download do relatório, formulário de avaliação
- Score + feedback textarea + botão aprovar/reprovar

### 7.6 Validação pública (/certificados/:code)

Já existe, precisa exibir também certificações de exame (não só trilhas).

---

## 8. Composables (Frontend)

### 8.1 useExam

```typescript
// Estado e ações do exame ativo
const useExam = () => {
  const currentAttempt = ref(null)
  const labStatus = ref(null)
  const flags = ref([])
  const timeRemaining = computed(...)

  const startExam = async (voucherCode) => { ... }
  const submitFlag = async (flagId, value) => { ... }
  const uploadReport = async (file) => { ... }
  const resetLab = async () => { ... }
  const fetchStatus = async () => { ... }
  const startRetake = async () => { ... }

  return { currentAttempt, labStatus, flags, timeRemaining, ... }
}
```

### 8.2 useVoucher

```typescript
// Gerenciamento de vouchers
const useVoucher = () => {
  const vouchers = ref([])
  const activeVoucher = computed(...)

  const fetchVouchers = async () => { ... }
  const purchaseVoucher = async (certSlug) => { ... }

  return { vouchers, activeVoucher, ... }
}
```

### 8.3 useCertification

```typescript
// Dados da certificação e elegibilidade
const useCertification = () => {
  const certification = ref(null)
  const eligibility = ref(null)

  const fetchCertification = async (slug) => { ... }
  const checkEligibility = async (slug) => { ... }

  return { certification, eligibility, ... }
}
```

---

## 9. Ambiente de Exame (Infraestrutura)

### 9.1 Estrutura do Lab de Exame

O exame EWPT simula um engagement real com múltiplas aplicações web vulneráveis:

```
Exam Environment EWPT v1:
├── App 1: E-commerce (PHP/Laravel) - SQLi, Auth bypass, IDOR
├── App 2: Blog/CMS (Node.js) - XSS, CSRF, File upload
├── App 3: API REST (Python/Flask) - API abuse, broken auth, mass assignment
├── App 4: Painel admin (Ruby on Rails) - Logic flaws, privilege escalation
└── App 5: Portal corporativo (Java/Spring) - SSRF, XXE, deserialization
```

### 9.2 Docker Compose do Exame

Cada candidato recebe um grupo de containers isolados:
- 5 aplicações web vulneráveis
- 1 banco de dados compartilhado (interno)
- 1 proxy reverso (Caddy) expondo as apps
- Rede isolada por subnet do candidato

### 9.3 Flags

Cada app contém flags (strings únicas) em locais que provam exploração:
- Flag em arquivo acessível apenas após explorar vuln
- Flag em banco de dados acessível após bypass de autenticação
- Flag em painel admin acessível após privilege escalation
- Total: 10-15 flags por exame
- Flags geradas dinamicamente por candidato (hash único baseado no user_id)

### 9.4 Networking

```
Candidato VPN (10.13.{subnet}.1) 
  -> Lab Server WireGuard
    -> Exam Subnet (10.14.{subnet}.0/24)
      -> App 1 (10.14.{subnet}.10:80)
      -> App 2 (10.14.{subnet}.20:80)
      -> App 3 (10.14.{subnet}.30:8080)
      -> App 4 (10.14.{subnet}.40:3000)
      -> App 5 (10.14.{subnet}.50:8443)
```

---

## 10. Carta de Engajamento

Template gerado automaticamente ao iniciar o exame:

```markdown
# Carta de Engajamento - EWPT Exam

**Candidato**: {user.name}
**Código do exame**: {exam_attempt.id}
**Data de início**: {started_at}
**Prazo do lab**: {lab_expires_at}
**Prazo do relatório**: {report_deadline}

## Escopo

Você foi contratado para realizar um teste de penetração em aplicações
web de uma organização fictícia. O escopo inclui as seguintes aplicações:

{lista de apps com IPs e portas}

## Objetivos

1. Identificar vulnerabilidades de segurança nas aplicações do escopo
2. Explorar as vulnerabilidades para demonstrar impacto
3. Submeter as flags encontradas no painel do exame
4. Produzir relatório profissional documentando todos os achados

## Regras

- Apenas ataques contra as aplicações do escopo
- Não realizar ataques de negação de serviço (DoS)
- Não acessar ou atacar infraestrutura fora do escopo
- Flags devem ser submetidas no painel do exame
- O relatório deve seguir o template fornecido

## Critérios de aprovação

- Mínimo de {passing_score}% das flags submetidas
- Relatório profissional com descrição, evidências e remediação
- Relatório entregue dentro do prazo
```

---

## 11. Template de Relatório

PDF/DOCX fornecido ao candidato com estrutura:

1. **Resumo executivo** - visão geral dos achados
2. **Escopo e metodologia** - o que foi testado e como
3. **Achados** - para cada vulnerabilidade:
   - Título e severidade (CVSS)
   - Descrição técnica
   - Evidências (screenshots, requests/responses)
   - Impacto
   - Recomendação de correção
4. **Conclusão** - avaliação geral de postura de segurança

---

## 12. Seeds

```ruby
# db/seeds.rb - adicionar:

ewpt_path = LearningPath.find_or_create_by!(slug: "web-penetration-tester") do |lp|
  lp.title = "Web Penetration Tester"
  lp.description = "Trilha preparatória para a certificação EWPT"
  lp.difficulty = :advanced
  lp.status = :published
  lp.estimated_hours = 120
end

ewpt_cert = Certification.find_or_create_by!(slug: "ewpt") do |c|
  c.title = "Effront Web Penetration Tester"
  c.abbreviation = "EWPT"
  c.description = "Certificação prática de pentest web da Effront Academy"
  c.required_path = ewpt_path
  c.exam_duration_days = 7
  c.report_deadline_days = 7
  c.passing_score = 70
  c.retake_start_deadline_days = 14
  c.voucher_price = 299.00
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
```

---

## 13. Emails Transacionais

| Evento | Destinatário | Assunto |
|--------|-------------|---------|
| Voucher adquirido | Candidato | "Seu voucher EWPT está disponível" |
| Exame iniciado | Candidato | "Exame EWPT iniciado - boa sorte!" |
| 24h para lab expirar | Candidato | "Seu lab de exame expira em 24 horas" |
| 24h para relatório | Candidato | "Prazo do relatório: 24 horas restantes" |
| Relatório submetido | Candidato + Admins | "Relatório EWPT recebido" |
| Resultado: aprovado | Candidato | "Parabéns! Você é EWPT certificado" |
| Resultado: reprovado | Candidato | "Resultado do exame EWPT - feedback" |
| Retake disponível | Candidato | "Retake EWPT liberado" |
| Voucher expirando (30d) | Candidato | "Seu voucher EWPT expira em 30 dias" |

---

## 14. Fases de Implementação

### Fase 1 - Fundação (MVP)

**Prioridade: Alta | Estimativa: 2-3 semanas**

- [ ] Migrations: Certification, ExamVoucher, ExamAttempt, ExamFlag
- [ ] Models com validações e enum
- [ ] API: certificações (CRUD admin + listagem pública)
- [ ] API: vouchers (listagem, compra manual)
- [ ] API: elegibilidade (verifica trilha completa)
- [ ] Seeds: EWPT certification + trilha pré-requisito
- [ ] Frontend: página de certificação dinâmica (elegibilidade, status)
- [ ] Frontend: compra de voucher (manual/admin)
- [ ] Blueprints: CertificationBlueprint, ExamVoucherBlueprint, ExamAttemptBlueprint

### Fase 2 - Fluxo de Exame

**Prioridade: Alta | Estimativa: 2-3 semanas**

- [ ] Exam::StartService (validação + criação de tentativa)
- [ ] Exam::FlagSubmissionService (validação de flags)
- [ ] Exam::ReportUploadService (upload S3)
- [ ] ExamExpirationCheckJob (Sidekiq scheduled)
- [ ] ExamReminderJob (emails de lembrete)
- [ ] API: start exam, submit flags, upload report
- [ ] API: exam status, history
- [ ] Frontend: painel do exame (timer, flags, upload)
- [ ] Frontend: histórico de tentativas

### Fase 3 - Ambiente de Lab

**Prioridade: Alta | Estimativa: 3-4 semanas**

- [ ] Migrations: ExamEnvironment, ExamLabSession
- [ ] ExamLabProvisionService (integração com lab server)
- [ ] ExamLabResetJob
- [ ] ExamLabDestroyJob
- [ ] Docker Compose templates para apps vulneráveis
- [ ] Configuração de networking (subnet de exame separada)
- [ ] Geração dinâmica de flags por candidato
- [ ] API: lab status, reset
- [ ] Frontend: status do lab, conexão VPN, reset

### Fase 4 - Avaliação e Certificado

**Prioridade: Média | Estimativa: 1-2 semanas**

- [ ] Exam::GradingService
- [ ] API admin: lista tentativas, avalia, feedback
- [ ] Carta de engajamento (geração automática)
- [ ] Template de relatório (PDF)
- [ ] Emissão de certificado EWPT via CertificatePdfGenerator
- [ ] ExamResultNotifyJob (email de resultado)
- [ ] Frontend admin: painel de avaliação
- [ ] Frontend: download do certificado

### Fase 5 - Integração de Pagamento

**Prioridade: Média | Estimativa: 1 semana**

- [ ] Webhook handler para compra de voucher (Hotmart/Kiwify)
- [ ] VoucherGrantJob (auto-grant com plano complete)
- [ ] Lógica de voucher incluso no plano
- [ ] Frontend: fluxo de compra integrado

### Fase 6 - Polimento

**Prioridade: Baixa | Estimativa: 1-2 semanas**

- [ ] Validação pública de certificado EWPT
- [ ] Badge no perfil do usuário certificado
- [ ] Estatísticas de exame (admin dashboard)
- [ ] Rate limiting em submissão de flags
- [ ] Audit events para ações de exame
- [ ] Testes (RSpec: models, services, controllers)
- [ ] Pundit policies para todos os endpoints de exame

---

## 15. Considerações de Segurança

- Flags nunca são armazenadas em texto puro (apenas SHA-256)
- Flags são únicas por candidato (derivadas de seed + user_id)
- Rate limit na submissão de flags (máximo 10/minuto)
- Relatórios armazenados em bucket S3 privado (assinatura temporária para download)
- Isolamento completo de rede entre candidatos (subnets dedicadas)
- Containers de exame sem acesso à internet (somente rede interna)
- Logs de todas as ações do candidato (audit trail)
- Verificação de integridade do ambiente antes e depois de resets
- Timeout de sessão VPN alinhado com expiração do lab
- Admin actions (grading) requerem Pundit policy + audit event

---

## 16. Métricas e Observabilidade

- Taxa de aprovação por certificação
- Tempo médio de conclusão do exame
- Flags mais/menos encontradas
- Score médio dos candidatos
- Tempo médio entre início e submissão de relatório
- Número de resets de lab por tentativa
- Tempo de provisionamento de lab
- Falhas de provisionamento
