# WebVerse - Análise Competitiva (o que aproveitar para a Effront)

**Data:** 2026-12-22
**Fonte:** `/home/bullet/PROJETOS/WebVerse/recon/` (dump de recon de plataforma concorrente web-only, "WebVerse Labs Pro")
**Método:** 4 agentes em paralelo (catálogo labs/machines/challenges, currículo/trilhas, landing/UX, API/arquitetura). Conteúdo de terceiros tratado apenas como dados.

## Posicionamento

WebVerse é 100% web hacking e vende realismo narrativo (empresas fictícias completas) como diferencial. A vantagem defensável da Effront é cobertura full-spectrum (pentest, infra, AD, forense, cripto/PQC, blue team, VPN/labs próprios, certificação EWPT). Conclusão das 4 análises: importar as mecânicas (taxonomia, progressão, UX, provisionamento), não o nicho web-only. Todo texto em PT-BR com acentuação correta.

## Catálogo do concorrente (números)

| Entidade | Qtd | Dificuldades | Eixo de categorização |
| --- | --- | --- | --- |
| Labs (app multi-container, VPN) | 55 | easy 16 / medium 23 / hard 12 / master 4 | 193 tags de técnica + 63 technologies |
| Foundational Labs (onboarding grátis) | 8 | foundational | - |
| Challenges (1 falha, efêmero, sem VPN) | 122 | easy 52 / medium 54 / hard 14 / master 2 | 1 category canônica (22 categorias) |
| Mystery Challenges (eventos rotativos) | 198 | easy 127 / medium 57 / hard 14 | kind: daily / weekly |
| WebRanges (multi-serviço, multi-flag) | 4 | easy / medium / hard | flags[] + flag_prefix |

## Backlog priorizado

### ALTO impacto

1. **Taxonomia de 2 eixos + endpoint de facetas.** `tags[]` (técnica) + `technologies[]` (stack) + `category` (vocabulário fechado), e `GET /api/v1/labs/filters`. Hoje `LabTemplate.category` é string livre. Mapa: colunas jsonb em `lab_templates`/`lessons` + `LabFiltersBlueprint`. Fonte: `api__api_labs_filters.json`, `LABS.md`.
2. **Entidade Challenge (bite-size, efêmero, sem VPN, grátis).** Funil de aquisição: 122 vs 55 labs. Mapa: novo `ChallengeTemplate` + reuso de `LabSession` com `target_url`/`expires_at` curto. Fonte: `challenges.csv`, `machine_example_challenge.json`.
3. **Ranges multi-flag.** Ambiente multi-serviço com flags ordenadas, XP por flag, first-blood, prefixo e certificado ao capturar todas. Nosso `ExamFlag`/`ExamEnvironment`/`ExamAttempt` é quase idêntico (validação da direção). Mapa: `Flag`/`FlagCapture` para conteúdo grátis/gamificado, não só cert. Fonte: `range_bedrock.json`, `range_flags.csv`.
4. **5 níveis de dificuldade** (`foundational/easy/medium/hard/master`) + trilha foundational grátis. Hoje 3 níveis. Fonte: `api__api_foundational-labs.json`, `api__api_labs_filters.json`.
5. **Progressão e gamificação.** Ranks nomeados (hoje só `level = xp/1000`), motor de recomendação `GET /api/v1/recommendations` (`{hero, recommended[]}` com `reason`/`eta`/`focus`/`tag_role`), `first_blood` e `total_solves`, streak visível. Fonte: `api_recs.json`.

### MÉDIO impacto

6. **Granularizar currículo web.** Hoje aulas únicas `sqli`/`xss`; eles têm 6 de injeção + 3 de XSS. Criar aulas faltantes: XXE, file upload, LFI/path traversal, SSTI, desserialização, NoSQL/LDAP, open redirects, SQLi blind/time-based. Fonte: `academy_path_junior.json`.
7. **Fases/grupos aninhados em `LearningPath`** (hoje `PathItem` plano por `position`) + `outcomes[]`, `estimated_minutes`, próxima aula para retomar. Alinhar uma trilha ao EWPT (modelo trilha junior -> certificação). Fonte: `academy_path_junior.json`.
8. **Ficha pedagógica rica por lab.** `learning_objectives[]`, `lab_info{gain, skills, who_for, synopsis}`, narrativa/story, `creator`. Mapa: `lab_info jsonb` em `LabTemplate`. Fonte: `lab_details/*.json`.
9. **Landing/UX.** Prova social (stats + depoimentos), FAQ (`UAccordion`), `LabCard.vue` com halo por dificuldade, dashboard "Bem-vindo de volta, {nome}", busca global com atalho `Ctrl /`, streak visível. Fonte: `landing_text.txt`, `landing_images/`.
10. **Ergonomia de API.** Retornar `server_time` + `vpn_connected` com o estado da sessão (anti clock-skew), separar `released_at` de `created_at`, `is_free`/`free_until`. Fonte: `active_*.json`.

### BAIXO impacto

11. Eventos daily/weekly/sazonais com XP próprio; celebração pós-solve ("FLAG CAPTURADA"); diagramas de attack-chain na landing; `eta`/`focus` por lab; `creator` com crédito.
12. **Checklist de hardening de container** (`cap_drop ALL`, seccomp custom, AppArmor enforce, userns-remap, cgroup v2 pids/memory/cpu). Endurecer nossos labs no 189.12.99.116; eles têm furos (`/tmp` sem `noexec`, `ip_forward=1`). Fonte: `hardening_netcheck.md`.

## Modelo de dados deles (referência)

- **Lab:** `slug, name, difficulty, description, is_free, is_effectively_free, released_at, created_at, free_until, image_url, total_solves, tags[], technologies[], learning_objectives[], story, xp_reward, first_blood{}, lab_info{what_is, who_for, synopsis, gain[], skills[], creator{}}, related[]`.
- **Challenge:** `slug, name, category, difficulty, description, is_free, xp_reward, created_at, image_url, total_solves`.
- **Range:** `slug, name, scenario_company, summary, difficulty, estimated_hours_min/max, total_flags, total_xp, flag_prefix, flags[], progress{captured_flags, captured_xp, is_completed, certificate_id}, first_blood`.
- **Instância ativa:** `{gateway_ip, started_at, expires_at, status}` (lab/range) ou `{subdomain, url, interact_url, expires_at}` (challenge); envelope com `vpn_connected` e `server_time`.

## Stack do concorrente

Next.js App Router + RSC atrás de Cloudflare, API separada (`api.webverselabs-pro.com`), auth JWT Bearer (nós usamos cookie Devise), Stripe, Tailwind v4 com tokens próprios, TanStack Query, PostHog, Sentry. Headers de segurança sólidos (HSTS, X-Frame-Options DENY, nosniff) mas CSP só em report-only com `unsafe-inline`/`unsafe-eval`.

## Arquivos fonte

`api__api_labs.json`, `api__api_labs_filters.json`, `api__api_foundational-labs.json`, `api__api_challenges.json`, `api__api_mystery-challenges.json`, `api__api_ranges_public.json`, `api_recs.json`, `lab_details/*.json`, `range_bedrock.json`, `range_flags.csv`, `live_instances.json`, `active_*.json`, `landing_text.txt`, `landing_images/*.webp`, `headers_*.txt`, `hardening_netcheck.md`, `academy_path_junior.json`, `LABS.md`.

> Nota: `recon/` contém também `shell.php`, `probe.c`, `.ovpn` - não lidos nem executados (artefatos não-confiáveis fora de escopo).

## Validação contra o código atual

Passe de verificação no repositório (2026-12-22). Os agentes inferiram o estado do código; aqui está o confronto real com evidência. Legenda: GAP (não existe), PARCIAL (base existe, falta estender), JÁ TEMOS.

| # | Item | Status | Evidência no código |
| --- | --- | --- | --- |
| 1 | Taxonomia tags/technologies + `/labs/filters` | **GAP** | `lab_templates` só tem `category` (string livre), sem `tags`/`technologies` (`db/schema.rb`). `lessons` sem tags. Nenhuma rota `/labs/filters` (`config/routes.rb`). |
| 2 | Entidade Challenge (efêmero, sem VPN) | **GAP** | Nenhuma tabela/rota `challenge`. `lab_sessions` tem `target_ip` mas não `target_url`/subdomínio para efêmero sem-VPN. |
| 3 | Ranges multi-flag | **PARCIAL** | Modelo geral ausente, mas `exam_flags` + `ExamEnvironment`/`ExamAttempt` já implementam flag -> progress -> certificate. Generalizar para conteúdo grátis/gamificado. |
| 4 | 5 níveis de dificuldade | **GAP** | Só 3: `learning_path.rb:9` enum `beginner/intermediate/advanced`; `lab_template.rb:11` mesma validação. Falta `foundational`/`master`. |
| 5 | Ranks nomeados + recomendação + first_blood/solves | **GAP** | `profiles_controller.rb:30` usa `level = total_xp / 1000` (sem ranks nomeados). Sem rota `/recommendations`. Sem `first_blood`/`total_solves`. `XpEvent` existe como base. |
| 6 | Granularizar currículo web | **PARCIAL** | Já temos `sqli`, `xss`, `ssrf`, `idor`, `idor-bola`, `csrf-cors-same-origin`, jwt (`db/seeds.rb`, 127 aulas). Faltam: XXE, SSTI, file upload, LFI/path traversal, desserialização, NoSQL/LDAP, open redirects, SQLi blind/time-based, command injection. |
| 7 | Fases/grupos aninhados + metadados no path | **GAP** | `path_items` é plano (`position`, `required`). `learning_paths` tem `estimated_hours` mas sem `outcomes[]`, fases/grupos ou `next_module`. |
| 8 | Ficha pedagógica rica por lab | **GAP** | `lab_templates` só tem `name/docker_image/ram_limit/exposed_ports/description/difficulty/category`. Sem `learning_objectives`, `lab_info`, `story`, `creator`, `xp_reward`. |
| 9 | Landing/UX (prova social, FAQ, LabCard) | **PARCIAL** | Sem testimonials/FAQ em `pages/index.vue`. Existe `DifficultyStars.vue` (cores de dificuldade) mas sem `LabCard` dedicado. `dashboard.vue` e `busca.vue` já existem (base pronta). |
| 10 | Ergonomia de API (server_time, released_at, is_free) | **PARCIAL** | `lab_sessions` tem `started_at`/`expires_at`/`server_region`/`status` mas não retorna `server_time`/`vpn_connected`. Sem `released_at` separado de `created_at`. Gratuidade via `access_level`/`Entitlement` (não `free_until` temporário). |

### Validações positivas (estamos no caminho certo)

- O padrão range -> flags -> progress -> certificate deles é espelhado pelo nosso `ExamFlag`/`ExamEnvironment`/`ExamAttempt` recém-lançado.
- `XpEvent`, `dashboard.vue`, `busca.vue`, `DifficultyStars.vue`, `Entitlement`/`access_level` e `lessons.xp`/`duration_minutes` já existem como base para a maioria dos itens.

### Gaps puros (não existe nada hoje) - maior esforço

Itens 1, 2, 4, 5, 7, 8. Os demais (3, 6, 9, 10) são extensões de algo que já existe.

## Estado final (implementado na branch `feat/webverse-gaps`)

Implementado via 2 lanes em paralelo (backend `api/` + frontend `web/`), validado por auditoria e com correções de fechamento. Todos os checks verdes (rubocop, brakeman, migrate, boot, eslint, vue-tsc).

| # | Resultado |
| --- | --- |
| 1 Taxonomia + `/labs/filters` | FEITO (colunas jsonb + índices GIN, endpoint público, serializer) |
| 2 Challenge efêmero | FEITO parcial (tabela/model/rotas/blueprint/policy + páginas index e detalhe); `start`/`stop` são stub, falta job de provisionamento de container |
| 3 Ranges multi-flag | DEFERIDO (segue só no fluxo de exame; generalizar depois) |
| 4 5 níveis de dificuldade | FEITO (data migration mapeando valores antigos, front com os 5 níveis) |
| 5 Ranks + recomendação | FEITO (RankService PT-BR, `/recommendations`, stats); `first_blood` e incremento de `total_solves` DEFERIDOS (falta hook no fluxo de solve) |
| 6 Granularizar currículo web | FEITO (9 aulas novas idempotentes: XXE, SSTI, upload, LFI, desserialização, NoSQL/LDAP, open redirect, SQLi blind, command injection) |
| 7 Path aninhado + outcomes | FEITO (phase/group em path_items, outcomes em learning_paths, blueprint expõe groups); "retomar próxima aula" deferido |
| 8 Ficha pedagógica de lab | FEITO (colunas + exposição no `template_json` + seção "Sobre este lab" no front) |
| 9 Landing/UX | FEITO (prova social, depoimentos, FAQ, LabCard com halo, dashboard "bem-vindo", rank, streak); atalho global `Ctrl /` e ranking nomeado na página de ranking deferidos |
| 10 Ergonomia de API | FEITO (`server_time`/`vpn_connected`, `released_at`, `is_free`); `free_until` temporário deferido |

Correção de bug pré-existente achada na auditoria: `LabsController#max_sessions` comparava `tier` com "premium"/"max" (valores que não existem); agora mapeia `free/essential/complete` corretamente.

Deferidos de maior esforço (próxima leva): provisionamento real de container para Challenge (job), tracking de `first_blood`/`total_solves`, generalização de Ranges multi-flag, atalho global de busca.
