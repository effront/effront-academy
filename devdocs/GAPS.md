# Effront Academy - Gaps de Implementação vs PRD

Auditoria completa em 2026-12-06. Confronta código atual com devdocs/REQUISITOS.md, INFRA-LABS.md e PLANO-ROOMS.md.

---

## CRITICAL

### C1 - Login permite usuários não confirmados
- **PRD**: Devise confirmable ativo
- **Código**: `SessionsController#create` faz `User.find_by(email:)` + `valid_password?` + `sign_in(:user, user)` sem checar `confirmed_at`. Bypassa confirmable
- **Fix**: Checar `user.confirmed_at.present?` antes do `sign_in`
- **Arquivo**: `api/app/controllers/api/v1/sessions_controller.rb:11-21`

### C2 - XP infinito em lesson complete
- **PRD**: XP uma vez por aula
- **Código**: `LessonsController#complete` cria XpGrantJob toda vez, sem checar `already_completed`. Sem constraint única no banco (`xp_events` não tem unique index em user_id + source)
- **Fix**: Guarda `already_completed` no controller (ja editado local, não commitado) + migration com unique index
- **Arquivo**: `api/app/controllers/api/v1/lessons_controller.rb:15-41`

### C3 - Progresso da trilha/certificado completamente quebrado
- **PRD**: Barra de progresso por trilha, certificado ao completar
- **Código**: Frontend `/trilhas/[slug].vue` chama `GET /v1/progress?learning_path_id=...` mas o `ProgressController#show` ignora o parâmetro e retorna formato diferente do esperado. `progress?.percentage` = undefined, resultado: "Faltam 0 aulas" mas certificado sempre "Bloqueado"
- **Fix**: Frontend deve chamar `/v1/learning_paths/:slug/progress` que retorna `{ total, completed, percentage }` via ProgressCalculator
- **Arquivo**: `web/app/pages/trilhas/[slug].vue:57`, `api/app/controllers/api/v1/progress_controller.rb`

### C4 - Sidekiq labs queue ausente
- **PRD**: Labs com provisioning e cleanup automático
- **Código**: `LabProvisionJob` e `LabCleanupJob` usam `queue_as :labs` mas `sidekiq.yml` so tem `critical`, `default`, `low`. Jobs de lab nunca executam
- **Fix**: Adicionar queue `labs` ao sidekiq.yml
- **Arquivo**: `api/config/sidekiq.yml`

### C5 - force_ssl desabilitado em produção
- **PRD**: HTTPS obrigatório
- **Código**: `config.force_ssl` e `config.assume_ssl` comentados em `production.rb`
- **Fix**: Descomentar (Caddy já faz TLS termination, force_ssl garante redirect e HSTS)
- **Arquivo**: `api/config/environments/production.rb:24-30`

### C6 - Sem backup automático do banco
- **PRD**: Dados persistidos
- **Código**: Nenhum pg_dump cron, sem WAL archiving, sem servico de backup
- **Fix**: Cron pg_dump diario + upload para storage externo
- **Impacto**: Perda total de dados em caso de falha

### C7 - v-html sem sanitização na página de aula
- **PRD (S4)**: Sanitizar conteúdo HTML
- **Código**: `aulas/[hashid].vue:374` usa `v-html="renderedContent"` sem DOMPurify. Admin sanitiza, página do aluno nao
- **Fix**: Aplicar `useSanitize()` no renderedContent
- **Arquivo**: `web/app/pages/aulas/[hashid].vue:374`

### C8 - Bearer token do lab server trafega em HTTP
- **PRD (I4)**: Comunicação segura entre Rails e orchestrator
- **Código**: `LAB_SERVER_URL` usa `http://` em produção. Token bearer em texto claro
- **Fix**: Configurar HTTPS no orchestrator ou tunel via WireGuard
- **Arquivo**: `api/app/services/lab_server_client.rb`

---

## MAJOR

### M1 - Dois sistemas de conclusao de aula divergentes
- `PUT /v1/progress` (ProgressController#update) - muda status + streak, SEM XP e SEM certificado
- `POST /v1/lessons/:hashid/complete` (LessonsController#complete) - XP + certificado
- Frontend tem 3 caminhos: `useProgress.ts`, `LessonProgress.vue`, `stores/progress.ts`
- **Fix**: Unificar num único endpoint, remover dead code

### M2 - XpGrantJob sem idempotencia para todos os tipos
- Guarda só para `lesson_complete`. Os tipos `quiz_pass`, `path_complete`, `streak_bonus` podem duplicar por retry do Sidekiq
- **Fix**: Guarda generica por source_type + source_id + event_type

### M3 - QuizGrader concede XP sem guarda
- `QuizGrader` faz `XpEvent.create!` direto sem checar duplicata
- **Fix**: Usar XpGrantJob com guarda ou checar existencia antes

### M4 - Certificate show requer autenticação
- Ninguem externo pode verificar certificado pelo código
- **Fix**: `skip_before_action :authenticate_user!, only: [:show]` no CertificatesController

### M5 - Invite codes fracos
- `SecureRandom.hex(4)` = 8 chars hex. Seeds hardcodam `effront01/02/03`
- **Fix**: `SecureRandom.hex(16)` (32 chars) + remover tokens de seed previsiveis

### M6 - Sem rate limiting em lesson complete
- Permite rapid XP farming mesmo com guarda (antes do fix ser deployado)
- **Fix**: Adicionar rate limit em `POST /v1/lessons/:hashid/complete`

### M7 - Register não trata servidor offline
- `register.vue` catch genérico mostra "Erro ao criar conta" para 5xx/network
- **Fix**: Mesmo padrão do login.vue (distinguir status >= 500)

### M8 - Destroy de lab não remove peer WireGuard
- **PRD (F4)**: Peers órfãos acumulam no WireGuard
- **Fix**: Chamar `remove_peer_by_user` no `LabSession#destroy_on_server`

### M9 - Extend de lab e no-op no orchestrator
- **PRD (F5)**: Retorna "extended" sem acao
- **Fix**: Implementar extend real no orchestrator

### M10 - WireGuard peers/routes não persistem reboot
- **PRD (I1/I2)**: `wg set` runtime, sem salvar em wg0.conf. iptables idem
- **Fix**: Salvar peers em wg0.conf e iptables rules persistidas

### M11 - Senha minima 6 chars, sem complexidade
- Muito fraco pra plataforma de segurança
- **Fix**: Mínimo 8 chars + validação de complexidade (upper + number + special)

### M12 - Sem lockout após falhas de login
- Devise lockable não habilitado
- **Fix**: Habilitar `config.lock_strategy = :failed_attempts` com 10 tentativas

### M13 - Webhook signature ignorada se secret vazio
- `validate_signature!` retorna true se secret não configurado
- **Fix**: Rejeitar webhooks se secret não éstiver configurado em produção

### M14 - Sem product_tiers mapeamento
- `WebhookHandler#resolve_tier` sempre retorna fallback "essential"
- **Fix**: Configurar `Rails.application.config.x.product_tiers` com mapeamento real

### M15 - Admin nav repetida em 10+ páginas
- **PRD (Q2)**: Deveria ser layout compartilhado
- **Fix**: Criar `layouts/admin.vue` com nav única

### M16 - Notepad desabilitado apesar de implementado
- `ResourcePanel.vue:35` hardcoda `show: false`. Composable e componente existem
- **Fix**: Mudar para `show: isLoggedIn.value`

### M17 - 4 Pinia stores mortos (dead code)
- `stores/auth.ts`, `stores/enrollment.ts`, `stores/progress.ts`, `stores/xp.ts` nunca importados
- **Fix**: Deletar os 4 arquivos

### M18 - Nenhuma página (exceto login) distingue server down
- Dashboard, trilhas, ranking, certificados - todos silenciam erros com `.catch(() => [])`
- **Fix**: Componente global de erro para estado offline

### M19 - Sem monitoring/alerting
- **PRD (Q8)**: Nenhum Sentry, uptime check, log aggregation
- **Fix**: Configurar Sentry + healthcheck externo

### M20 - Admin sem página de invite codes
- Backend existe, frontend nao
- **Fix**: Criar `/admin/invite-codes.vue`

### M21 - Admin sem página de audit events
- Backend existe, frontend nao
- **Fix**: Criar `/admin/audit-events.vue`

### M22 - Container hardening ausente
- **PRD (I6)**: Sem pids_limit, sem seccomp no orchestrator
- **Fix**: Adicionar parâmetros de segurança no docker_manager.py

### M23 - DNS labs.effront.gg não configurado
- **PRD (F6)**: DNS pra labs não funciona corretamente
- **Fix**: Configurar A record + wildcard

### M24 - Content seeds apenas para módulo crypto
- Outros módulos dependem de `content_all.rb` que le do RoadMapPentest local. Produção pode estar sem conteúdo
- **Fix**: Exportar conteúdo de todos os módulos como JSON no seed

### M25 - Formularios sem labels/aria acessíveis
- Inputs custom sem `aria-*`, botoes sem `aria-label`
- **Fix**: Adicionar atributos de acessibilidade

### M26 - Tentativas de quiz ilimitadas sem cooldown
- **PRD (F3)**: AttemptPolicy existe mas sem limite real de tentativas
- **Fix**: Implementar cooldown entre tentativas

### M27 - Backup de .env e chaves WireGuard do lab server
- Sem backup dos arquivos de configuração do servidor
- **Fix**: Incluir no cron de backup

---

## MINOR

### N1 - update_email mensagem enganosa
- Diz "Email alterado" mas na verdade esta pendente de confirmação
- **Fix**: Mensagem "Email de confirmação enviado para o novo endereco"

### N2 - user_json duplicado em SessionsController e MeController
- Campos inline identicos, manutencao duplicada
- **Fix**: Extrair para UserBlueprint ou método compartilhado

### N3 - DOMPurify permite iframe no admin
- `useSanitize.ts` tem `ADD_TAGS: ['iframe']`
- **Fix**: Remover iframe ou limitar domínio

### N4 - Sem .env.example no frontend
- `web/.env.example` não éxiste
- **Fix**: Criar com variaveis documentadas

### N5 - Modals admin são divs manuais
- **PRD (Q3)**: Deveria usar UModal
- **Fix**: Migrar para UModal

### N6 - Sem páginação no admin
- **PRD (Q4)**: Carrega tudo de uma vez
- **Fix**: Adicionar páginação com limit/offset

### N7 - Conta page não responsiva em mobile
- Side nav fixo de w-56 sem versão mobile
- **Fix**: Responsividade com drawer ou tabs

### N8 - Admin pages sem mobile
- Nav horizontal transborda em telas pequenas
- **Fix**: Layout responsivo

### N9 - Cores de baixo contraste (acessibilidade)
- `text-white/20`, `text-white/15` contra fundo escuro
- **Fix**: Mínimo `text-white/40` para textos informativos

### N10 - Focus trap ausente em modals/drawers
- Modals admin e drawer mobile sem trap de foco
- **Fix**: Usar UModal que tem focus trap nativo

### N11 - Sem staging environment
- Tudo vai direto pra produção
- **Fix**: Adicionar ambiente de staging

### N12 - Deploy causa downtime
- `docker compose down` antes de `up`
- **Fix**: Blue-green ou rolling update

### N13 - LabCleanupJob pode parar se worker for killed
- Self-requeue no ensure não roda com kill -9/OOM
- **Fix**: Usar cron do Sidekiq-cron em vez de self-requeue

### N14 - Redis maxmemory 128mb pode ser apertado
- Rack::Attack + Sidekiq + cache
- **Fix**: Monitorar e ajustar

### N15 - Sem resource limits nos containers
- Sem `deploy.resources.limits` no compose
- **Fix**: Adicionar limites de CPU/RAM

### N16 - Seed data para rooms de showcase ausente
- **PRD PLANO-ROOMS 6.3**: DVWA SQL Injection, Juice Shop, WebGoat
- **Fix**: Adicionar seeds com front_matter de tasks

---

## Features planejadas não implementadas (não são bugs)

| Feature | PRD | Estado |
|---------|-----|--------|
| Assinatura Premium/Max (FT1) | P3 | Botoes "Em breve" |
| Checkout Hotmart/Kiwify (FT2) | P3 | WebhookHandler existe, sem UI |
| Voucher/Cupom (FT3) | P3 | TODO no frontend |
| CTF Teams (FT4) | P4 | Não implementado |
| Develop Rooms sociais (FT5) | P4 | Room mode de tasks existe |
| Terminal in-browser (P4) | Futuro | Não implementado |

---

## PRD desatualizado (ja corrigido no código)

| PRD # | Issue | Status |
|-------|-------|--------|
| S1 | Ranking expoe email | CORRIGIDO |
| S2 | WireGuard keypair fake | CORRIGIDO |
| S3 | Private key plaintext | CORRIGIDO |
| S4 | v-html admin | CORRIGIDO (admin, não aluno) |
| S5 | VPN setup não registra peer | CORRIGIDO |
| F1 | LessonPolicy hardcoded | CORRIGIDO |
| F2 | Sem rotas webhook | CORRIGIDO |
| F3 | Quiz ignora AttemptPolicy | CORRIGIDO |
| FT7 | Streak bonus XP | CORRIGIDO |
| FT8 | Admin lab_templates | CORRIGIDO |
| FT9 | Admin entitlements | CORRIGIDO |
| FT10 | Admin lab_sessions | CORRIGIDO |
| I3 | LabCleanupJob auto-start | CORRIGIDO (mas queue errada) |
| Q5 | .env.example | CORRIGIDO |

---

## Totais

| Severidade | Quantidade |
|-----------|-----------|
| CRITICAL | 8 |
| MAJOR | 27 |
| MINOR | 16 |
| **Total** | **51** |
