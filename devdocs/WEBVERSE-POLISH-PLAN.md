# Webverse Polish Plan

Plano de elevacao visual das telas adaptadas da referencia webverse (labs, challenges/rooms, certificacoes, ranking) ao nivel de polish e completude de HackTheBox e TryHackMe, **na linguagem visual da Effront** (preto puro #000 + accent emerald #10b981, tipografia Bricolage Grotesque / JetBrains Mono).

Construido a partir de `devdocs/WEBVERSE-UI-AUDIT.md` e da analise de 4 frentes (labs, challenges/rooms, certificacoes+ranking, design system). Data: 2026-12-22.

> Status: PLANO. Nada implementado. Precisa de revisao e de decisoes de produto (secao 6) antes de qualquer PR.

---

## 1. Principios

1. **Linguagem Effront, nao HTB/THM.** Referencia e para densidade, hierarquia e completude de features, nunca para cor. Proibido `#0d1117` (azulado do GitHub), qualquer `blue-*`, dourado/prata/bronze no ranking, e opacidades cruas fora da escala `ef-*`. Estados sempre no trio emerald (ok/ativo) / ambar (pending/aviso) / vermelho (erro); dificuldade so via `useDifficulty` (inclui roxo no master).
2. **Zero prova social fabricada, mas features reais de verdade.** Rating de labs, reviews, scoreboard por room, chart, participantes, write-ups, attacker machine e nomes de patente **nao existem no backend hoje**. Decisao do usuario: as que forem no roadmap sao **implementadas de verdade** (backend incluso), com **empty state natural + CTA** (ex: o "Adicionar write-up" do HTB) - aparecem quando alguem envia/passa. Nao e "em breve" vazio nem mock de prova social. Ex: write-up tem botao "Adicionar write-up" e lista o que foi enviado; scoreboard preenche conforme usuarios completam. Esse foi o achado G da auditoria.
3. **Primitivo unico por padrao.** Os 4 componentes `Ef*` ja existem mas tem adocao baixissima (so `labs/[id].vue` usa). A maior alavanca e extrair/consolidar primitivos compartilhados e adota-los em todas as telas, em vez de reimplementar inline.
4. **Comportamento do Nuxt UI, pele da Effront.** Nuxt UI 4 esta instalado mas quase nao usado (zero `UTabs`/`UTable`/`UProgress`). Para tabs/accordion/progress/stepper, envelopar o componente Nuxt UI (foco, teclado, ARIA) com skin Effront via `:ui` + `app.config.ts` (primary=emerald), em vez de recriar acessibilidade do zero. Puramente visual e fino (chip, stat, spec row) = do zero.
5. **Regras do projeto.** PT-BR com acentos corretos, sem travessao (so hifen). Codacy: `Map` em vez de `Record`+bracket access, sem non-null assertion (`!`, usar `??`), async com `.then/.catch` ou try/catch explicito, complexidade < 10 (logica de sessao/polling vai para composable, nao incha o componente visual).

---

## 2. Primitivos compartilhados (base, feitos antes das paginas)

Nomes reconciliados entre as 4 frentes. `wrap` = envelopa Nuxt UI; `novo` = do zero.

### P0 - finos, destravam quase todas as telas
| Primitivo | Tipo | O que faz | Aposenta |
|---|---|---|---|
| `app.config.ts` (skin) | config | primary=emerald, neutral custom | base para todo wrapper Nuxt UI |
| `EfStatBox` + `EfStatGrid` | novo | caixa metrica (label mono + valor `.ef-stat-number`) + grid | `radial-gradient` inline repetido 4-9x em cert/[slug], ewpt, ranking, labs/[id] |
| `EfSpecRow` + `EfSpecList` | novo | linha chave-valor (icone+label a esq, valor `tabular-nums` a dir) | cards "Detalhes"/metadados de lab/challenge/cert |
| `EfChip` | novo | tag/skill/tech/categoria token-based | dezenas de chips inline |
| `EfEmptyState` | novo | icone + titulo + descricao + slot de acao | estados vazios de challenges/ranking/listas |
| `EfBreadcrumb` | novo | breadcrumb token-based | repetido em labs/challenges/cert |
| adotar os 4 `Ef*` | - | trocar reimplementacoes inline de `DifficultyBadge`/`EfStatusPill`/`EfCard`/`EfFieldLabel` | challenges/[slug], cert/index, ranking |

### P1 - estruturais, aparecem em 2+ telas
| Primitivo | Tipo | O que faz |
|---|---|---|
| `EfTabs` | wrap `UTabs` | abas on-system (pill/underline emerald). Labs (Jogar/Info), challenges (Descricao/Scoreboard/Writeups), ranking (periodo) |
| `EfProgressBar` | wrap `UProgress`/novo | barra fina full-width, fill emerald, `tone`. Variante `EfProgressSegments` (segmentada por task, logica do `RoomProgress`) |
| `EfProgressRing` | novo (SVG) | anel de progresso. Aposenta os 2 aneis SVG inline (cert/[slug], ewpt) com cores cruas |
| `EfEntryPoint` | novo | box de destaque: IP/URL grande em `font-mono`, botao copiar, countdown de reveal, expiracao |
| `EfMachineStatus` | novo (compoe EfCard+EfStatusPill) | card de status On/Off + Start, aceita "papel" (lab/attacker). Refatora `MachineInfoCard` (remove `#0d1117`/`blue-*`) |
| `EfProvisionSteps` | wrap `UStepper`/novo | passos "Alocando recursos" com check/spinner/idle. Reuso labs/challenges/exame |
| `EfAccordion`/`EfFaq` | wrap `UAccordion` | FAQ padronizado (ewpt ja tem um funcional para extrair o padrao) |

### P2 - ranking/certificacao
| Primitivo | Tipo | O que faz |
|---|---|---|
| `EfRankBadge` | novo | selo de nivel (`Nivel N` mono, intensidade emerald por faixa). Corrige o `Record`+bracket de `medalStyles` |
| `EfLeaderboard` + `EfLeaderboardRow` | novo | tabela on-system (avatar+nome+@user+RankBadge+XP), destaque "voce" em emerald (nao amarelo) |
| `EfPodiumCard` | novo | top 3 restrained (emerald decrescente, sem ouro/prata/bronze) |
| `CertificatePreviewCard` | novo (compoe EfCard) | card estilo HTB: arte (`badge_image_url`) + `EfProgressBar` de elegibilidade + `EfStatusPill` |
| `CertificateArt` | novo | extrai o visual renderizado de `certificados/[code].vue` (template + watermark) como primitivo reusavel |
| `EfBadgeCard` | novo | card de certificado/badge emitido para o mural do aluno |

### Componentes/empty-states aguardando backend (secao 6)
`EfScoreboardTable`, `EfWriteupTable`, `EfScoreChart`, `TaskQuestion` (extrair de `RoomTaskPanel`) - entram com empty state honesto ate o backend existir.

---

## 3. Labs

### Estado atual
- **`labs/index.vue`**: header minusculo e chapado, filtro so por dificuldade, opacidades cruas e `font-family` inline (ainda NAO normalizado como o `[id].vue`). O `LabCard.vue` ja e o ponto forte (quase o card HTB), falta o par maquinas+flags e evoluir o rodape.
- **`labs/[id].vue`**: conteudo informativo ja rico (synopsis/who-for/skills/gain), maquinaria de sessao solida. Gaps: sem tabs, sem layout 2 colunas, Entry Point subdimensionado (quadradinho no grid), residuo `emerald-400/70` cru e acentos faltando ("Sessao", "Visivel", "servicos").

### Dados (via `template_json` em `labs_controller.rb:172-191`)
- **Reais e usaveis**: name, description, difficulty, category, ram_limit, exposed_ports, tags, technologies, xp_reward, total_solves, released_at, learning_objectives, `lab_info{synopsis, what_is, who_for, gain[], skills[], creator}`, story; sessao: target_ip, status, started_at, expires_at, server_region, vpn_connected; `filters` (tags/techs/difficulties/categories, hoje nao consumido).
- **NAO existe (backend)**: flags por lab + submit (so `total_solves` agregado), rating/reviews (atencao: `useDifficulty.stars` e selo ESTATICO de dificuldade, nunca rotular como rating), changelog, badges, FAQ (`lab_info.faq` futuro), `image_url` (campo morto: front le mas o JSON nao emite - decidir emitir ou remover).

### Plano
- **index**: normalizar tokens/fonts/acentos; hero (eyebrow mono + headline `.font-display` + `StatRow` de 3 features reaproveitando o conteudo do empty state); `LabFilters.vue` (categoria+busca via endpoint `filters`); `LabPlanCard` (tier/limite via `useAuth`); evoluir rodape do `LabCard` (solves+XP com icones, sem rating falso).
- **[id]**: layout 2 colunas `lg:grid-cols-[1fr_380px]` com sidebar de sessao sticky (`max-w-3xl` -> `max-w-6xl`); `EfTabs` "Jogar | Info" (Reviews/Changelog so com backend); `EfEntryPoint` promovido; "Especificacoes" no lugar de machines (e 1 container); limpar residuos de token e acentos.

### Ordem/esforco
1. Normalizar `index.vue` (P). 2. Primitivos base `StatRow`/`EfEntryPoint`/`EfTabs` (M). 3. Rework layout `[id].vue` (G, piloto no pior ofensor). 4. Hero+filtros+plano na listagem (M). 5. Rodape do card (P). 6. `LabPlanCard` (P/M). Itens 1-6 nao exigem backend.

---

## 4. Challenges / Rooms

### Nota de escopo (critico)
"Challenges" e "rooms" sao **duas superficies distintas**:
- **Challenges** (`challenges/*`, `Challenge` model): CTF de alvo unico, sem tarefas/perguntas, start/stop e **stub** (`challenges_controller.rb:23-42`, retorna URL falsa com `stub:true`).
- **Room mode** (modo sala estilo THM de verdade): vive nas **aulas**, no `front_matter` da `LessonVersion` (`room_mode:true` + `tasks[].questions[]`), renderizado em `aulas/[hashid].vue` via `MachineInfoCard`/`RoomProgress`/`RoomTaskPanel`, com backend real em `task_submissions_controller.rb`. O bloco perguntas+maquina+hints da referencia THM **ja existe aqui**.

### Estado atual (atualizado 2026-12-22)
- **`challenges/index.vue`**: **FEITO (visual)** - extraido `ChallengeCard` (glyph de tech via `useTechIcon` + `DifficultyBadge` + `EfChip`, ef-tokens), filtros/header migrados, empty states honestos via `EfEmptyState`. Falta so busca/ordenacao e header com totais reais.
- **`challenges/[slug].vue`**: **FEITO (visual)** - removido `bg-[#0d1117]` (navy HTB proibido) e todas as opacidades cruas, header com `DifficultyBadge`, descricao/tags em `EfCard`/`EfChip`. O stub de URL falsa foi **removido**; painel de ambiente em estado honesto "em breve" ate a orquestracao real (decisao 5). Falta: fluxo real de ambiente, submissao de flag, 2 colunas, tabs.
- **Room mode (aulas)**: `RoomProgress` (barra segmentada, ja e o "room progress"), `RoomTaskPanel` (perguntas+input+hint, solido), `MachineInfoCard` (ciclo de vida de 1 maquina, mas com `#0d1117`/`blue-*`). Falta attacker machine e diagrama.

### Dados
- **Reais**: `ChallengeBlueprint` (slug, name, category, difficulty, is_free, xp_reward, total_solves, tags, technologies, target_url); room: duration_minutes, tasks[].questions[] (answer_hash removido no server); progresso real via `task_submissions#progress`; lab session real via `/v1/labs/sessions`; leaderboard global de XP (nao por room).
- **NAO existe (backend)**: tempo/participantes no challenge, scoreboard por room, chart temporal, write-ups (sem model), attacker machine, diagrama de rede, Join/Save/Recommend/Help, provisionamento real do challenge (stub).

### Plano
- **index**: header com `EfMeta` (totais reais), busca/ordenacao; cards sobre `EfCard interactive line`+`DifficultyBadge`; slot de "resolvido" pronto (sem inventar).
- **[slug]**: trocar `#0d1117`->`EfCard`, opacidades->tokens; `RoomHeader` com meta real (dificuldade/categoria/solves/XP, sem botoes mortos); 2 colunas com `EfMachineStatus` sticky; `EfTabs` "Descricao | Scoreboard | Write-ups" com Scoreboard/Writeups em empty state honesto; aviso do stub via `EfStatusPill tone="pending"`.
- **Room mode (aulas)**: `EfProgressBar` fina full-width no topo + manter segmentada; `RoomTaskPanel`->`TaskQuestion`; `MachineInfoCard`->`EfMachineStatus` (remove `#0d1117`/`blue-*`); preparar layout attacker+lab mas renderizar attacker so com backend (sem card fantasma).

### Ordem/esforco
1. Normalizacao+primitivos base (P). 2. `challenges/index` sobre EfCard (P). 3. `RoomHeader`+2 colunas+`EfMachineStatus` (M). 4. `EfTabs`+`TaskQuestion`, scoreboard/writeups empty (M). 5. Backend (G): scoreboard por room, chart, write-ups, attacker machine, provisionamento real.

---

## 5. Certificacoes e Ranking

### Estado atual
- **`certificacoes/index.vue`**: cards de texto com gradiente/fonte inline, Map de status proprio. Gap: sem preview da arte nem barra de progresso.
- **`certificacoes/[slug].vue`**: `radial-gradient` inline 4x, anel SVG manual com cores cruas (`#22c55e`/`#eab308`), voucher com `blue-*`. Ja tem 2 colunas (bom). Gap: sem preview de arte, sem "what you gain"/FAQ (so na ewpt).
- **`certificacoes/ewpt/index.vue`**: pagina mais rica (synopsis, pre-req, syllabus, FAQ accordion funcional), mas tudo hardcoded, anel inline duplicado, `difficultyColor` reimplementado, fonte inline em massa. Boa base de referencia interna.
- **`ranking.vue`**: paleta dourado/prata/bronze e destaque "voce" amarelo (off-system). So 3 colunas, "Nivel" e numero cru. Fonte/opacidades inline.
- **`certificados/index.vue`**: so formulario de verificacao - **nao lista os certificados do proprio usuario**, embora `certificates#index` exista pronto (gap grande).
- **`certificados/[code].vue`**: branch de trilha e forte (visual renderizado, reusavel). Branch de exame usa `amber-*` off-system e **le campos que a API nao devolve** (bug de contrato).

### Dados
- **Reais**: `CertificationBlueprint` (title, abbreviation, exam_duration_days, passing_score, voucher_price, status, badge_image_url, required_path); elegibilidade (eligible, percentage, completed_count, total_count, missing_lessons); ranking (name, username, avatar_url, total_xp, level derivado, rank) + ranking/me (percentile, top_percent); `CertificateBlueprint` (code, issued_at, pdf_url, path_title); historico de exame (`ExamAttemptBlueprint`).
- **NAO existe (backend)**: syllabus/modulos/"what you gain"/pre-req/FAQ (hardcoded na ewpt), nomes de rank/patente (level e so xp/1000), colunas de progresso no ranking. Bug: `certifications#verify` nao devolve `certification_title/abbreviation/code/score` que a branch de exame de `[code].vue` espera.

### Plano
- **index**: grade de `CertificatePreviewCard` (arte+status+progresso quando logado); info em `EfCard`/`EfStat`.
- **[slug]**: sidebar vira `CertificatePreviewCard` (arte + `EfProgressBar`/`EfProgressRing`); stats/steps em `EfStat`; voucher em `EfStatusPill` (remove `blue-*`); missing lessons em `EfCard`.
- **ewpt**: alinhar ao sistema sem perder riqueza (syllabus via `DifficultyBadge`/`useDifficulty`, FAQ via `EfAccordion`, anel via `EfProgressRing`). Conteudo segue hardcoded ate backend.
- **ranking**: retematizar para emerald (`EfPodiumCard` + `EfLeaderboard` + `EfRankBadge`), destaque "voce" emerald. Colunas de progresso condicionadas a backend.
- **certificados/index**: adicionar mural de certificados (`BadgeCard` consumindo `certificates#index`).
- **certificados/[code]**: extrair `CertificateArt`, retematizar amber->emerald; branch de exame depende do fix de contrato de `verify`.

### Ordem/esforco
1. Primitivos (G). 2. `certificacoes/index` (M, piloto do preview card). 3. `[slug]` (M). 4. `ranking` (G). 5. `ewpt` (G). 6. `certificados/index` mural (M). 7. `certificados/[code]` (P, condicionado ao backend).

---

## 6. Bugs reais encontrados no caminho (corrigir junto)

1. **`ranking.vue` - Codacy**: `medalStyles[entry.rank]` usa `Record`+bracket access (object injection sink). Trocar por `Map`/`EfRankBadge`.
2. **`certificados/[code].vue` - contrato de exame quebrado**: a branch de exame le `certification_title`, `abbreviation`, `code`, `score`, mas `certifications#verify` so devolve `{valid, holder_name, certification, issued_at, verification_code}`. Hoje renderiza em branco. Fix de backend antes do redesign dessa branch valer.
3. **Labs `image_url` morto**: **RESOLVIDO** - `image_url` nao existe no model `LabTemplate`; removido do tipo/template em `labs/index.vue` e `LabCard.vue`. A capa agora usa glyph da tech dominante (`useTechIcon`), nao imagem.
4. **Resíduos de token**: `#0d1117`/opacidades cruas **removidos de `challenges/index.vue` e `challenges/[slug].vue`**. Ainda pendente: `RoomProgress.vue`, `MachineInfoCard.vue` (`#0d1117`/`blue-*`).

---

## 7. Decisoes de produto (tomadas 2026-12-22)

1. **Challenge vs room**: **SEPARADOS**. Challenge = CTF de alvo unico; room mode (estilo THM) fica nas aulas. Cada um polido no seu layout, sem unificar.
2. **Features sem dados**: **implementar de verdade** (backend incluso), com empty state natural + CTA, aparecendo quando ha dado. Write-ups: model + endpoint + submit + botao "Adicionar write-up" + lista do que foi enviado. Scoreboard: agregacao que preenche conforme usuarios completam. Nada de "em breve" vazio nem mock.
3. **Conteudo de certificacao**: **campos no backend**. Criar campos no model/blueprint (syllabus/modulos, "o que voce ganha", pre-requisitos, FAQ) para o detalhe generico renderizar dinamicamente; migrar o conteudo hoje hardcoded na ewpt para esses campos (seeds).
4. **Arranque**: **ambos** - construir a fundacao de primitivos compartilhados E terminar o piloto `labs/[id].vue` em paralelo.
5. **Ambiente do challenge**: **orquestracao real por sessao**. Cada tentativa sobe um container efemero exposto por subdominio HTTP dedicado (`<slug>-<rand>.challenges.effront.gg`), **sem VPN** (difere dos labs, que sao via WireGuard). Reusar a infra de Docker do lab server + wildcard no Caddy. Nada de URL simulada. Ate a orquestracao entrar, o painel de ambiente fica em estado honesto "em breve" (ja aplicado, sem link falso).
6. **Submissao de flag**: **incluida no escopo**. Backend valida a flag enviada, registra o solve, concede XP e incrementa `total_solves`; front ganha campo de submissao + feedback. Feito junto com a orquestracao.

### Desenho: orquestracao real do challenge (decisao 5) + flag (decisao 6)
Reaproveita o padrao dos labs (`LabSession` + `LabProvisionJob` + `LabServerClient`), trocando acesso-VPN por exposicao-subdominio.

- **Model `ChallengeSession`** (espelha `LabSession`): `user`, `challenge`, `status` (enum provisioning/running/expired/terminated/failed), `subdomain`, `url`, `container_id`, `started_at`, `expires_at`; TTL ~2h; scope `active`; `terminate!`/`extend_time!`/`fail!`.
- **`ChallengeProvisionJob`** (espelha `LabProvisionJob`, queue `:labs`): chama um metodo novo do `LabServerClient`.
- **`LabServerClient#create_challenge_container`** (novo): sobe container do `challenge.docker_image` (adicionar coluna, hoje challenge nao tem `docker_image`), expoe porta efemera e **registra rota dinamica no Caddy** `<subdomain>.challenges.effront.gg -> host:porta` (via Caddy admin API no agente :8000). `destroy_challenge_container` remove rota + container.
- **Controller** (`challenges_controller.rb`): `start` cria `ChallengeSession(provisioning)` + enfileira job (remove o stub de URL falsa); `show`/`active` para polling como labs; `stop` termina. `submit` (novo): valida flag.
- **Flag**: adicionar `flag_digest` ao `Challenge` (nunca expor a flag crua no blueprint); `POST /v1/challenges/:slug/submit` compara digest, cria `ChallengeSolve(user, challenge, solved_at)` idempotente, concede XP via `XpEvent` (dedup como lesson_complete) e `increment! :total_solves`.
- **Infra (fora deste repo, agente :8000 + Caddy)**: endpoint no agente do lab server para criar/expor/derrubar container de challenge; wildcard TLS `*.challenges.effront.gg` no Caddy (ja existe o de `*.labs.effront.gg` como referencia); roteamento on-demand. **Dependencia externa**: o codigo do agente :8000 nao esta neste repo - precisa do repo/spec desse agente para fechar a ponta.
- **Front** (`challenges/[slug].vue`): trocar o estado "em breve" por fluxo real de start -> polling (provisioning/running) -> `EfEntryPoint` com a URL real + TTL -> `EfTabs`; campo de submissao de flag (`EfEntryPoint`-like input) com feedback de acerto/erro e XP.

### Itens de backend derivados dessas decisoes (roadmap)
- **Write-ups**: novo model (write-up por challenge e/ou por room/lesson, autor, titulo, url/conteudo, status), endpoints index/create, CTA + lista no front.
- **Scoreboard por room**: agregacao de `TaskSubmission` entre usuarios (rank/colunas por tarefa/score), endpoint + `EfLeaderboard` real que preenche conforme completam.
- **Chart de pontuacao**: so se/quando houver serie temporal (deriva de `XpEvent` por room/top-N). Entra depois do scoreboard.
- **Certificacao dinamica**: campos de conteudo no `Certification` + `CertificationBlueprint` + seeds (migrar ewpt).
- **Contrato de `certifications#verify`**: devolver `certification_title`, `abbreviation`, `code`, `score` (bug 2 da secao 6).
- **Flags por lab / attacker machine / rating-reviews**: ainda nao decididos explicitamente - tratar quando priorizados; ate la, nao renderizar UI fantasma.

---

## 8. Ordem global sugerida

1. **Fundacao** (secao 2): `app.config.ts` skin + primitivos P0 finos + `EfTabs`/`EfProgressBar`/`EfEntryPoint`/`EfMachineStatus`. Maior cobertura por menor esforco; destrava todas as telas e corrige a maior parte dos `#0d1117`/`blue-*`/opacidades.
2. **Piloto por dominio** (um de cada, visivel no browser, aprovacao antes de espalhar): `labs/[id].vue` (ja comecado), depois `certificacoes/index.vue` e `challenges/[slug].vue`.
3. **Varredura**: aplicar os primitivos nas telas restantes (listas, ewpt, ranking, mural de certificados).
4. **Bugs** (secao 6) corrigidos no dominio correspondente.
5. **Backend** (secao 7, so apos decisoes): habilita tabs reais, flags, attacker machine, colunas de ranking, contrato de verify.

> Nada entra em PR sem piloto revisado e aprovado. Features inexistentes no backend viram empty state honesto, nunca mock de prova social.
