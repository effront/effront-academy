# Auditoria UX - Muquirana (Maybe Finance)

**Data**: 2026-12-11
**Projeto analisado**: /home/bullet/PROJETOS/muquirana
**Stack do muquirana**: Rails 8 + Hotwire (Turbo/Stimulus) + Tailwind CSS v4 + D3.js
**Objetivo**: identificar padroes de UI/UX para adaptar ao Effront Academy (Nuxt 4 + Vue 3.5 + Nuxt UI 4)

---

## 1. Design Tokens Semanticos (ALTO IMPACTO)

**Onde**: `app/assets/tailwind/muquirana-design-system.css`

O muquirana tem um design system completo dividido em 5 modulos CSS:

| Modulo | Exemplos de tokens | Uso |
|---|---|---|
| background-utils | `bg-surface`, `bg-container`, `bg-overlay` | Fundos de pagina, cards, modais |
| foreground-utils | `fg-primary`, `fg-secondary`, `fg-muted` | Icones, elementos visuais |
| text-utils | `text-primary`, `text-secondary`, `text-subdued` | Tipografia em todos os contextos |
| border-utils | `border-primary`, `border-secondary` | Bordas de cards, inputs, divisores |
| component-utils | `shadow-border-xs`, `shadow-border-sm` | Sombras e elevacao de componentes |

Cada token tem variante light e dark via CSS custom properties. Isso permite trocar tema inteiro mudando variaveis.

**Situacao atual da Effront**: usa cores brutas do Tailwind em tudo:
- `bg-white/[0.04]` em vez de `bg-surface`
- `text-white/30` em vez de `text-subdued`
- `border-white/[0.08]` em vez de `border-primary`

**Beneficio**: unificar cores da UI inteira, facilitar dark/light theme, reduzir inconsistencias visuais entre paginas.

**Implementacao sugerida**:
1. Criar `assets/css/design-tokens.css` com custom properties
2. Mapear tokens para as cores atuais (tema dark)
3. Substituir gradualmente `bg-white/[0.04]` por `bg-surface` etc.
4. Integrar via Tailwind plugin ou `@theme` no v4

---

## 2. Layout de Settings com Sidebar (ALTO IMPACTO)

**Onde**: `app/views/layouts/settings.html.erb`

### Estrutura
```
+------------------+---------------------------+
| Sidebar          | Conteudo                  |
| (240px fixed)    |                           |
|                  | [Card Section]            |
| > Geral          | Titulo                    |
|   - Perfil       | Subtitulo                 |
|   - Seguranca    | +-----------------------+ |
|   - Notificacoes | | Form/Content          | |
|                  | +-----------------------+ |
| > Dados          |                           |
|   - Importacoes  | [Card Section]            |
|   - Categorias   | ...                       |
+------------------+---------------------------+
```

### Desktop
- Sidebar fixa a esquerda com grupos de links
- Cada grupo tem titulo (uppercase, subdued) + itens com icone + label
- Item ativo tem background highlight + texto primary
- Hotkey ESC volta ao dashboard

### Mobile
- Sidebar vira strip horizontal com scroll (pills)
- Cards empilham em coluna unica

### Card Section (`_section.html.erb`)
- Container com `bg-container shadow-border-xs rounded-xl`
- Header com titulo (font-medium) + subtitulo opcional (text-secondary)
- Separador entre header e conteudo
- Padding interno consistente

**Situacao atual da Effront (`/conta`)**: tab bar flat com 4 tabs (Detalhes, Assinatura, Seguranca, Preferencias). Funciona mas nao escala - adicionar mais secoes (social links, labs, VPN, notificacoes) vai ficar apertado.

**Implementacao sugerida**:
1. Trocar tabs por sidebar vertical (desktop) / pills horizontais (mobile)
2. Agrupar secoes: "Perfil" (dados, avatar, social), "Conta" (assinatura, seguranca), "Configuracoes" (preferencias, VPN)
3. Cada secao como card independente com titulo

---

## 3. Avatar Upload com Preview (MEDIO IMPACTO)

**Onde**: `app/javascript/controllers/profile_image_preview_controller.js`

### Estados do campo de avatar
1. **Vazio**: borda tracejada + icone de camera + texto "Upload"
2. **Preview**: imagem carregada via `FileReader` no client (sem roundtrip ao servidor)
3. **Salvo**: imagem atual do usuario com overlay de hover
4. **Limpar**: botao X no canto para remover

### Fluxo
```
[Click] -> File picker -> FileReader.readAsDataURL -> <img src=dataURL>
                                                   -> Hidden input com file
[Submit] -> Upload real ao servidor
```

**Situacao atual da Effront**: campo de file input basico, sem preview. Usuario seleciona arquivo e so ve resultado apos salvar.

**Implementacao sugerida**:
1. Componente `AvatarUpload.vue` com estados visuais
2. Preview via `URL.createObjectURL()` (mais performatico que FileReader)
3. Overlay de hover com icone de editar
4. Botao de remover com confirmacao

---

## 4. Privacy Mode (MEDIO IMPACTO)

**Onde**: `app/javascript/controllers/privacy_mode_controller.js`, `app/views/layouts/_privacy_mode_check.html.erb`

### Conceito
Toggle que aplica blur gaussiano em elementos marcados como sensiveis. Util para compartilhamento de tela.

### Implementacao no muquirana
- Classe CSS `privacy-sensitive` em elementos com dados financeiros
- Toggle no header com icone de olho/olho fechado
- Estado persistido em `localStorage`
- Script inline no `<head>` previne flash de conteudo sensivel antes do JS carregar

### Aplicacao na Effront
Elementos candidatos a blur:
- XP total e nivel do usuario
- Notas de quizzes e tentativas
- Certificados (hash de validacao)
- Progresso detalhado (% por trilha)
- Configuracoes de VPN (chaves)

**Implementacao sugerida**:
1. Composable `usePrivacy()` com estado reativo + localStorage
2. Classe utilitaria `blur-sensitive` no Tailwind (`filter: blur(8px)`)
3. Toggle no header ou settings
4. Script no `app.vue` para aplicar antes do hydrate

---

## 5. Onboarding Wizard (MEDIO IMPACTO)

**Onde**: `app/views/onboardings/`, `app/javascript/controllers/onboarding_controller.js`

### Estrutura
- Layout dedicado (`layouts/onboardings.html.erb`) - sem sidebar, sem nav completa
- Card centralizado com max-width
- Barra de progresso no topo (steps numerados)
- Navegacao: "Voltar" e "Proximo" em cada step
- Steps: avatar, nome/bio, preferencias

### Aplicacao na Effront
Apos registro (invite code), o usuario cai no dashboard vazio. Um wizard melhoraria ativacao:

**Steps sugeridos**:
1. **Perfil**: avatar + nome + bio
2. **Interesse**: selecionar areas (web, rede, crypto, forense)
3. **Trilha**: sugerir trilha baseada nos interesses
4. **Pronto**: redirect ao dashboard com trilha ja inscrita

**Implementacao sugerida**:
1. Pagina `/onboarding` com steps via query param (`?step=1`)
2. Layout minimalista (sem sidebar)
3. Redirect automatico apos registro se perfil incompleto
4. Flag `onboarding_completed` no usuario

---

## 6. Hotkeys e Navegacao por Teclado (BAIXO IMPACTO)

**Onde**: `app/javascript/controllers/hotkey_controller.js` (usa `@github/hotkey`)

### Padroes encontrados
- `ESC` para voltar (settings -> dashboard)
- `Ctrl+K` para busca global
- Navegacao por setas em listas
- Focus trap em modais

**Aplicacao na Effront**: polish para power users. Nao prioritario mas bom ter eventualmente.
- `ESC` para fechar modais/voltar
- `Ctrl+K` para busca de aulas/trilhas
- Setas para navegar entre aulas na trilha

---

## 7. Componentes ViewComponent (REFERENCIA)

O muquirana usa ViewComponent (Ruby) para UI reutilizavel. Equivalente no nosso stack sao componentes Vue. Padroes interessantes:

| Componente muquirana | Equivalente sugerido Effront |
|---|---|
| `DropdownComponent` | Ja temos via Nuxt UI `UDropdownMenu` |
| `TabsComponent` | Ja temos via Nuxt UI `UTabs` |
| `AlertComponent` | Ja temos via Nuxt UI `UAlert` |
| `MenuComponent` (sidebar) | Criar `SidebarNav.vue` |
| `ModalComponent` (dialog nativo) | Usar `UModal` do Nuxt UI |
| `ChartComponent` (D3 wrapper) | Ja temos radar chart, expandir se necessario |

---

## Prioridade de Implementacao

| # | Pattern | Impacto | Esforco | Prioridade |
|---|---|---|---|---|
| 1 | Design tokens semanticos | Alto | Medio | P0 |
| 2 | Settings sidebar layout | Alto | Baixo | P0 |
| 3 | Avatar preview | Medio | Baixo | P1 |
| 4 | Onboarding wizard | Medio | Medio | P1 |
| 5 | Privacy mode | Medio | Baixo | P2 |
| 6 | Hotkeys | Baixo | Baixo | P3 |

---

## Notas

- O muquirana e um app financeiro (Maybe Finance fork). A stack e diferente (Hotwire vs Vue) mas os padroes de UX sao universais.
- Priorizar tokens e settings layout porque afetam TODAS as paginas.
- Avatar preview e onboarding sao features isoladas, podem entrar em qualquer momento.
- Privacy mode e interessante pra contexto de ciberseguranca onde alunos podem querer esconder progresso em demos/streams.
