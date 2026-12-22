# Auditoria de UI - telas do webverse

Status: **proposta, nada implementado**. Escopo: as telas adicionadas/alteradas no commit `0d7ad1b` (taxonomia de labs, challenges, ranks, recomendações). Referência de "padrão Effront": `checkout.vue`, `design-tokens.css`, `main.css`.

## Veredito

As telas não estão quebradas - têm estrutura real (filtros por dificuldade, empty states, polling de lab, halos). O problema é que elas **fogem do design system de forma sistemática e, em alguns pontos, trazem elementos de uma referência externa que não é Effront**. É isso que dá a sensação de "colocada / downgrade": não é uma tela ruim, é uma tela que não fala a mesma língua do resto.

## Evidência (contagem por arquivo)

| arquivo | `#0d1117`¹ | font inline² | `blue-*`³ | `white/x` cru⁴ | gradient inline⁵ |
|---|---:|---:|---:|---:|---:|
| `pages/index.vue` | 0 | 18 | 0 | 41 | 9 |
| `pages/labs/index.vue` | 0 | 2 | 0 | 18 | 0 |
| `pages/labs/[id].vue` | **4** | 0 | **5** | 57 | 0 |
| `pages/challenges/index.vue` | 0 | 1 | 0 | 22 | 1 |
| `pages/challenges/[slug].vue` | **3** | 0 | 0 | 35 | 0 |
| `pages/dashboard.vue` | 1 | 3 | 1 | 13 | 0 |
| `pages/u/[username].vue` | 1 | 0 | 3 | **68** | 1 |
| `components/LabCard.vue` | 0 | 0 | 0 | 8 | 1 |
| **total** | **~9** | **~24** | **~9** | **~262** | **~12** |

¹ hex escuro do GitHub (`#0d1117`) como fundo de card. ² `style="font-family: 'Bricolage'/'JetBrains Mono'"` repetido. ³ paleta `blue-*`, que **não existe** no sistema Effront. ⁴ opacidades arbitrárias fora da escala de tokens. ⁵ `radial-gradient` inline repetido no template.

> Leitura profunda: `index.vue`, `labs/index.vue`, `labs/[id].vue`, `challenges/index.vue`, `LabCard.vue`. Os demais foram varridos por padrão (mesmos sintomas, confirmados pela contagem).

## Achados sistêmicos (a causa-raiz do "não parece Effront")

### A. Primitiva de cor errada - o tell mais forte
`labs/[id].vue` e `challenges/[slug].vue` usam **`bg-[#0d1117]`** (o cinza-azulado de fundo do GitHub) como fundo dos cards. O sistema Effront é **preto puro `#000` + overlays de branco** (`--ef-container: rgba(255,255,255,.04)`). `#0d1117` tem matiz azul e destoa na hora - é literalmente a cor de uma ref externa colada no projeto.
- **Antes:** `rounded-lg border border-white/[0.06] bg-[#0d1117] p-5`
- **Depois:** `ef-card p-5` (ou `bg-ef-container border-ef-primary`), que já resolve fundo + borda + hover no padrão.

### B. Paleta `blue-*` que não é do sistema
O estado de "provisionando" em `labs/[id].vue` usa `bg-blue-500/10 text-blue-400`. O Effront tem **um acento só: emerald `#10b981`** (`--ef-accent`). Azul não aparece em lugar nenhum do design system - é ruído de referência.
- **Depois:** estado "em progresso" como os outros estados de espera do app (âmbar, já usado pra XP) ou neutro; "ativo/sucesso" continua emerald. Decidir a cor de "pending" é a única escolha de produto aqui.

### C. Escala de opacidade ignorada (262 ocorrências)
O sistema define 4 degraus semânticos: `text-ef-secondary` (.60), `-subdued` (.40), `-hint` (.25), `-ghost` (.12); bordas `.08/.06/.12`. As telas usam valores crus e fora da grade: `/35 /30 /50 /45 /20 /15` etc. Cada um é "quase certo", e o conjunto fica impreciso e inconsistente página a página.
- **Depois (mapa proposto):** corpo → `text-ef-secondary`; metadado → `text-ef-subdued`; dica/placeholder → `text-ef-hint`; divisória/ícone fantasma → `text-ef-ghost`. Bordas → `border-ef-primary/-secondary/-emphasis`.

### D. Tipografia não sistematizada (24 font-family inline)
`font-family: 'Bricolage Grotesque'` e `'JetBrains Mono'` repetidos inline dezenas de vezes (pico em `index.vue`, 18x). As utilities `font-display` e `font-mono` já existem no `main.css`.
- **Depois:** trocar todo inline por `class="font-display"` / `class="font-mono"`. (Nota: o `checkout.vue` também faz isso em 2 pontos - vale padronizar junto.)

### E. Primitivas de card sem fonte única
Coexistem três estilos de card: `ef-card` (labs/index), `<UCard>` (depoimentos no index), e `div` com `radial-gradient` inline (stats, why, roadmap no index) ou `bg-[#0d1117]` (labs/[id]). Mesmo conceito, quatro aparências.
- **Depois:** um primitivo só. `ef-card` como base; variações (`ef-card-line`, acento) por classe. Aposentar os gradients inline e o `bg-[#0d1117]`.

### F. Layout / hierarquia
- `labs/[id].vue`: coluna única estreita (`max-w-3xl`) empilhando caixas bordadas - funcional, mas chapado e "painel genérico". Proposta: hero com identidade do lab + sidebar de sessão (sticky) em 2 colunas no desktop, aproximando do peso editorial do resto do app.
- `index.vue`: as seções são boas, mas o patchwork de tratamentos de card (D/E) tira a unidade. Normalizar os cards já resolve 80%.
- Listas (`labs/index`, `challenges/index`): estruturalmente ok; sofrem só de C/D.

### G. Bônus (integridade de conteúdo, fora de design)
`index.vue` tem **prova social fabricada**: `proofStats` ("12k+ Hackers", "98% Recomendam") e `testimonials` com nomes/depoimentos inventados (Rafael Nunes, Camila Figueiredo, Diego Albuquerque). Números irreais e depoimentos falsos são um risco de credibilidade - recomendo trocar por números reais (ou remover a seção até ter) e depoimentos reais/consentidos. Decisão de produto, sinalizando aqui.

## Plano proposto (em fases, cada uma = 1 PR, sem merge)

**Fase 1 - Normalização segura (mecânico, risco ~zero, não muda layout)**
Mapear as 262 opacidades para tokens `ef-*`, trocar 24 font-family inline por `font-display`/`font-mono`, eliminar `bg-[#0d1117]` → `ef-card`/`bg-ef-container`, resolver `blue-*`. Resultado: as telas passam a falar a língua do sistema sem mexer em estrutura. É o maior ganho de "parecer Effront" pelo menor risco.

**Fase 2 - Unificar primitiva de card**
Consolidar tudo em `ef-card` (+ variações), aposentar gradients inline e `<UCard>` solto. Extrair um `<EfCard>` se valer.

**Fase 3 - Layout por página (onde ainda pesar)**
Rework de `labs/[id]` (2 colunas + hero) e ajustes de hierarquia no `index`. Página a página, com antes/depois.

**Fase 4 (opcional) - Conteúdo**
Trocar stats/depoimentos fabricados por reais, ou remover.

## Como quero tocar

Sugiro começar pela **Fase 1** numa tela só (proponho `labs/[id].vue`, o pior ofensor) como piloto, você vê o antes/depois real rodando, aprova o padrão, e aí eu replico nas demais. Nada entra sem seu ok.
