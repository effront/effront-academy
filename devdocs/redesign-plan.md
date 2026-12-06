# Effront Academy - Plano de Redesign Visual

**Referência**: DesecSecurity (site2027 design system)
**Data**: 2026-12-05

---

## 1. Análise Comparativa

### O que a Desec faz bem (e a Effront pode absorver)

| Padrão Desec | Situação Effront Atual | Acao |
|---|---|---|
| Hero com banner/video full-width de impacto | Hero genérico com SVG illustration flutuante | Substituir por CTObannerEffront.png com overlay de texto |
| Kicker labels (mono, uppercase, tracking largo, barra amarela antes) | Labels uppercase existem mas sem destaque visual forte | Adotar kicker com barra de cor antes do texto |
| Numeros em destaque (50.000+ profissionais treinados) em banda escura | Stats no hero são discretos demais (branco/25 opacity) | Criar banda de numeros destacada pos-hero |
| Cards de curso com imagem + overlay escuro + texto amarelo | Cards com imagem + gradiente ok, mas sem personalidade | Adicionar accent color por trilha e melhorar contraste |
| CTA final com radial-gradient amarelo sutil | CTA final é funcional mas flat | Adicionar radial glow na cor accent atrás do CTA |
| Font Satoshi (900 weight para títulos) | Bricolage Grotesque - bom, manter | Manter Bricolage, é bom |
| Monospace (JetBrains Mono) para kickers e meta | Não tem mono nos labels | Adicionar JetBrains Mono para kickers e badges |
| Bordas com accent top (border-top yellow nos cards de curso) | ef-card-accent existe mas não é usado na home | Usar accent borders nos cards de trilha |
| Testimonials em grid com avatar, nome, cargo | Não tem social proof | Adicionar seção de testimonials/numeros |

### O que NAO copiar da Desec

- Bootstrap/jQuery - Effront usa Nuxt UI 4 + Tailwind, muito mais moderno
- Carrossel de banners multiplos - muito 2010
- Background gradients pesados (bg-gradient-gray-se) - manter o dark minimalista
- Logo corporativo carousel - não se aplica a uma academy indie
- Fonte Source Sans Pro - inferior ao Inter/Bricolage que já temos

---

## 2. Hero Section - Maior Mudança

### Atual
- Grid 2 colunas: texto | SVG illustration
- SVG hero.svg genérico flutuando com animacao
- Background: radial gradients sutis brancos

### Novo Design
- **Full-width hero banner** com `CTObannerEffront.png` como background
- Overlay escuro gradiente (esquerda sólida -> direita transparente) para legibilidade
- Texto posicionado no lado esquerdo sobre o overlay
- Remove o SVG illustration completamente
- Adiciona uma barra de stats mais proeminente abaixo do hero text

```
+-----------------------------------------------------------------------+
| [CTObannerEffront.png como background, full width]                     |
| +--overlay escuro gradiente-----------------------------------------+ |
| |                                                                     |
| |  EFFRONT ACADEMY  (kicker mono, com barra accent)                  |
| |                                                                     |
| |  Aprenda                                                            |
| |  Segurança Ofensiva  (gradient text)                               |
| |                                                                     |
| |  Formacao prática em pentest...                                    |
| |                                                                     |
| |  [Comecar gratis] [Ver trilhas ->]                                 |
| |                                                                     |
| +--------------------------------------------------------------------+|
+-----------------------------------------------------------------------+
| 62 Aulas  |  10 Módulos  |  5 Trilhas  |  100% Prático               |
+-----------------------------------------------------------------------+
```

### Implementação Técnica
```vue
<!-- Hero com banner -->
<section class="relative overflow-hidden min-h-[480px] lg:min-h-[560px]">
  <!-- Background image -->
  <img src="/images/hero-banner.png" class="absolute inset-0 w-full h-full object-cover" />
  
  <!-- Dark overlay - stronger on left for text readability -->
  <div class="absolute inset-0 bg-gradient-to-r from-black/90 via-black/70 to-black/30" />
  
  <!-- Content -->
  <div class="relative max-w-6xl mx-auto px-6 py-24 lg:py-32">
    <!-- kicker -->
    <div class="kicker mb-6">EFFRONT ACADEMY</div>
    <h1>...</h1>
    ...
  </div>
</section>

<!-- Stats band separada -->
<div class="border-y border-white/[0.08] bg-black/40 backdrop-blur">
  <div class="max-w-6xl mx-auto px-6 py-6 grid grid-cols-4 gap-8">
    ...
  </div>
</div>
```

---

## 3. Novo Componente: Kicker Label

Inspirado diretamente no `.kicker` da Desec, adaptado pro dark-first da Effront.

```css
.ef-kicker {
  font-family: 'JetBrains Mono', monospace;
  font-size: 11px;
  letter-spacing: 0.12em;
  text-transform: uppercase;
  color: rgba(255, 255, 255, 0.5);
  display: inline-flex;
  align-items: center;
  gap: 10px;
}
.ef-kicker::before {
  content: "";
  width: 24px;
  height: 2px;
  background: rgba(255, 255, 255, 0.4);
}
```

Usar em: section headers (substitui os `<p class="text-[10px]">` atuais)

---

## 4. Cards de Trilha - Upgrade

### Mudanças
1. **Accent border top** por trilha (cada trilha tem sua cor, já definido em `pathAccents`)
2. **Badge de dificuldade** com fundo mais visivel
3. **Hover com glow** na cor da trilha
4. **Monospace meta info** (horas, certificado) no footer do card

### CSS Novo
```css
.ef-trilha-card {
  border-top: 2px solid transparent;
  transition: border-color 0.3s, box-shadow 0.3s;
}
.ef-trilha-card:hover {
  border-top-color: var(--trilha-accent);
  box-shadow: 0 -1px 20px -8px var(--trilha-accent);
}
```

---

## 5. Seção de Numeros (Numbers Band)

Nova seção inspirada no `.nums` da Desec - banda escura com numeros grandes.

```
+-----------------------------------------------------------------------+
|  bg: #0d0d0f com radial gradient sutil                                |
|                                                                       |
|  62          10          5           3                                |
|  Aulas      Módulos     Trilhas     Lab Templates                     |
|  com lab    práticos    do zero     DVWA, Juice Shop                  |
|             verificados ao avançado  WebGoat                          |
+-----------------------------------------------------------------------+
```

Posicionar **entre hero e trilhas** ou **entre trilhas e features**.

---

## 6. Features Section - Polish

### Mudanças
- Icones: trocar `<img>` por `UIcon` para consistência
- Adicionar `.ef-kicker` no header da seção
- Cards: adicionar borda accent top sutil
- Texto de descrição: aumentar contraste (white/40 -> white/50)

---

## 7. "Como Funciona" - Upgrade

### Mudanças
- Steps ficam em cards horizontais (ao inves de circulos centralizados)
- Adicionar numeros grandes em monospace (01, 02, 03) com destaque
- Linha conectora animada

---

## 8. CTA Final - Upgrade

### Mudanças
- Adicionar `radial-gradient` glow sutil (branco, não amarelo - manter identidade Effront)
- Background mais rico (não flat black)
- Texto maior e mais bold

```css
.ef-cta-final {
  background: #0a0a0a;
  position: relative;
  border-radius: 20px;
  overflow: hidden;
}
.ef-cta-final::before {
  content: "";
  position: absolute;
  inset: 0;
  background: radial-gradient(600px 260px at 50% 0, rgba(255,255,255,0.08), transparent 62%);
}
```

---

## 9. Footer - Profissionalizar

### Atual
- Simples: logo + ano + 3 links

### Novo (inspirado no `.fgrid` da Desec)
- Grid 4 colunas: Brand/Sobre | Plataforma | Recursos | Legal
- Links monospace para categorias
- Social icons (GitHub, Discord se aplicavel)
- Separador com bordas sutis

---

## 10. Tipografia - Ajustes

| Elemento | Atual | Novo |
|---|---|---|
| Kickers/labels de seção | text-[10px] Inter | 11px JetBrains Mono, tracking 0.12em |
| Meta info nos cards | text-xs Inter | 11px JetBrains Mono |
| Badges (dificuldade) | text-[9px] Inter bold | 10px JetBrains Mono |
| Body text | Inter | Inter (manter) |
| Headings | Bricolage Grotesque | Bricolage Grotesque (manter) |

### Adicionar ao Google Fonts link (app.vue):
```
JetBrains+Mono:wght@400;500;700
```

### Adicionar ao main.css:
```css
@theme static {
  --font-mono: 'JetBrains Mono', 'Fira Code', ui-monospace, monospace;
}
```
(ja existe, so confirmar que JetBrains Mono e carregado no head)

---

## 11. Paleta de Cores - Mantida

A Effront já tem uma identidade dark-first forte. NAO copiar o amarelo da Desec.

| Token | Valor | Uso |
|---|---|---|
| Background | #000000 | Body |
| Card | #0a0a0a | Surfaces |
| Border | rgba(255,255,255,0.08) | Bordas sutis |
| Text primary | #ffffff | Headings |
| Text secondary | rgba(255,255,255,0.45) | Body text |
| Text muted | rgba(255,255,255,0.25) | Meta, labels |
| Accent | #ffffff (branco puro) | CTAs, highlights |
| Per-trilha accents | green/cyan/blue/orange/red | Ja definidos |

---

## 12. Assets - O Que Usar

### Do projeto Effront (manter)
- `/logos/effront-mark.png` - logo
- `/logos/effrontLogoNoBkg.png` - logo transparente
- `/images/*.png` - 6 imagens de trilha (manter)
- `/icons/*.svg` - icones custom (manter)
- `/icons/fire-streak.webm` - animacao de streak (manter)

### Novo
- `/images/hero-banner.png` - copiar de `public/CTObannerEffront.png`

### Da Desec (NAO copiar)
- Nenhum asset copiado - logos, banners e imagens são propriedade deles
- Apenas padrões de design (layout, tipografia, espacamento) sao referência

---

## 13. Páginas Afetadas

| Página | Impacto | Prioridade |
|---|---|---|
| `index.vue` (home) | ALTO - hero, features, trilhas, CTA, footer | P0 |
| `app.vue` (layout) | MEDIO - footer, font loading | P0 |
| `main.css` | MEDIO - novos tokens, kicker class | P0 |
| `trilhas/index.vue` | BAIXO - já está bom, polish nos cards | P1 |
| `login.vue` | BAIXO - polish mínimo | P2 |
| `register.vue` | BAIXO - polish mínimo | P2 |
| `dashboard.vue` | BAIXO - já está bom | P2 |

---

## 14. Ordem de Execução

1. **Copiar banner** - `CTObannerEffront.png` -> `web/public/images/hero-banner.png`
2. **Adicionar JetBrains Mono** ao Google Fonts link no `app.vue`
3. **Adicionar `.ef-kicker`** e ajustes no `main.css`
4. **Reescrever hero** no `index.vue` - full-width banner + overlay + stats band
5. **Numbers band** - nova seção pos-hero
6. **Polish nas trilhas cards** - accent borders, monospace meta
7. **Polish features** - kickers, icone consistency
8. **Polish CTA final** - radial glow, background
9. **Footer profissional** - grid 4 colunas no `app.vue`
10. **Polish "como funciona"** - layout horizontal, numeros grandes

---

## 15. Resumo

A Effront já tem uma base visual sólida (dark-first, Bricolage Grotesque, cards com gradientes sutis). O redesign não é uma reescrita - é um upgrade de profissionalismo inspirado nos padrões da Desec:

- **Hero com presenca** (banner real vs SVG genérico)
- **Tipografia com hierarquia** (JetBrains Mono para meta)
- **Padrões de kicker** para section headers
- **Accent per-trilha** mais visivel
- **Social proof/numeros** em destaque
- **Footer profissional** em grid

A identidade da Effront (preto/branco, minimalista, sem cor accent forte) é preservada.
