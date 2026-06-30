# Landing Page Pública — WakupCall

Handoff completo: **Product Design** → **Implementação Rails** no `wakupcall-api`.

> **Escopo:** página pública em `GET /` (root) servida pelo backend Rails, alinhada visualmente ao app Android (dark theme, wordmark Wakup**Call**), com estética moderna 2026 e foco em conversão para download do APK.

---

# Parte A — Android Product Design Proposal (Web)

## 1. Design Goal

Permitir que qualquer pessoa descubra o WakupCall pela web, entenda a proposta em menos de 10 segundos e baixe o app Android com um clique — sem login, sem fricção.

**Objetivos mensuráveis (MVP):**

| Métrica | Meta |
|---------|------|
| Bounce rate na hero | < 60% |
| Scroll até "Como funciona" | > 40% |
| Tap/clique no CTA primário | > 8% das sessões |
| Tempo até primeiro CTA visível | < 2s (LCP hero) |

## 2. Contexto (Web pública, não Android)

| Consideração | Decisão |
|--------------|---------|
| Dispositivo primário | Mobile-first (70%+ tráfego esperado de links sociais) |
| Desktop | Layout expandido com bento grid 2–3 colunas |
| Tema | **Dark only** — espelha o app (`#0F1117` background) |
| Idioma MVP | **pt-BR** (copy do app); `lang="pt-BR"` no `<html>` |
| SEO | `<title>`, meta description, Open Graph, Twitter Card |
| Performance | CSS crítico inline ou arquivo único < 15KB gzip; zero JS obrigatório |
| Acessibilidade | WCAG 2.1 AA; `prefers-reduced-motion` respeitado |
| Analytics | Eventos via `POST /api/v1/app_events` **somente se** houver consentimento futuro; MVP: sem tracking invasivo |

**Referência visual do app:**

| Token Android | Hex | Uso na landing |
|---------------|-----|----------------|
| `WakupBackground` | `#0F1117` | Body, hero |
| `WakupSurface` | `#1A1D26` | Cards, bento tiles |
| `WakupPrimary` | `#6B7FD7` | CTAs, "Call" no wordmark, acentos |
| `WakupOnBackground` | `#E8EAED` | Títulos, texto principal |
| `WakupOnSurfaceVariant` | `#B4BAC2` | Subtítulos, corpo |
| `WakupOutline` | `#5C6370` | Bordas sutis |
| `WakupError` | `#E57373` | Não usar na landing |

**Logo:** mark (lua + ondas) + wordmark `Wakup` (branco) + `Call` (primary). SVG em `public/landing/wakup-logo-mark.svg` — geometria igual a `ic_wakup_logo_mark.xml` do Android.

## 3. User Journey

1. Usuário chega via link direto, busca ou compartilhamento (`https://web-production-bdc13.up.railway.app/`).
2. Hero carrega com headline emocional + CTA "Baixar para Android" visível sem scroll.
3. Usuário rola e vê mockup do app + waveform animada (conceito de voz).
4. Seção "Como funciona" em 4 passos reforça o fluxo social.
5. Bento grid destaca diferenciais (áudio selado, decline silencioso, autorização).
6. FAQ curto remove objeções.
7. CTA final sticky ou seção de fechamento → GitHub Releases APK.
8. Footer com links: Termos, Privacidade, GitHub Android, API health.

## 4. Navigation Model

**Single-page scroll** com âncoras internas:

| Âncora | Seção |
|--------|-------|
| `#como-funciona` | Timeline 4 passos |
| `#recursos` | Bento grid |
| `#faq` | Accordion |
| `#baixar` | CTA final |

**Header fixo (glassmorphism):**

- Esquerda: logo compacto (mark + wordmark)
- Direita: link "Como funciona" + botão pill "Baixar app"
- Mobile: hamburger **não** necessário no MVP — apenas logo + CTA compacto

**Comportamento:**

- Header transparente no topo → `backdrop-filter: blur(12px)` + `background: rgba(15,17,23,0.72)` após 48px scroll (CSS `position: sticky`).
- Smooth scroll nativo (`scroll-behavior: smooth` no `html`).

## 5. Main Screens (seções da single page)

### 5.1 Hero

| Campo | Valor |
|-------|-------|
| **Propósito** | Capturar atenção e converter em download |
| **Componentes** | Aurora gradient mesh (CSS), logo hero, H1, subtítulo, CTA primário, CTA secundário, badge "Android · Beta" |
| **Ação primária** | "Baixar para Android" → `LANDING_ANDROID_DOWNLOAD_URL` |
| **Ação secundária** | "Ver como funciona" → `#como-funciona` |
| **Estados** | Loading: skeleton mínimo no H1; Error: N/A (estático) |

**Copy:**

- H1: `Acorde com a voz de quem importa`
- Subtítulo: `Surpresas de voz agendadas — seladas até o despertar. Quem recebe autoriza antes. Quem recusa, em silêncio.`
- CTA primário: `Baixar para Android`
- CTA secundário: `Ver como funciona`
- Badge: `Grátis · Android`

**Elemento hypado:** orbs animados (3 círculos com `filter: blur(80px)` + `@keyframes float`) atrás do hero; waveform SVG com animação CSS `stroke-dashoffset` simulando áudio.

### 5.2 Social proof strip (marquee)

Faixa horizontal com scroll infinito CSS (`animation: marquee 30s linear infinite`):

```
🌙 Surpresas seladas  ·  🔒 Privacidade primeiro  ·  🤫 Recusa silenciosa  ·  ⏰ Alarmes exatos  ·  💜 Feito para quem você ama
```

Sem números inventados. Se no futuro houver métricas reais, substituir.

### 5.3 Product showcase (mockup + features)

Layout 2 colunas (desktop) / stack (mobile):

- **Esquerda:** frame de telefone (CSS border-radius 40px, borda `1px solid #5C6370`, sombra `0 24px 80px rgba(107,127,215,0.15)`) com screenshot estático `public/landing/screenshot-home.png` (exportar do Paparazzi `onboarding_default` ou home).
- **Direita:** 3 bullet cards empilhados com ícone emoji/SVG + título + 1 linha.

| Card | Título | Texto |
|------|--------|-------|
| 1 | Grave com carinho | Uma mensagem de voz para alguém especial — no seu tempo. |
| 2 | Agende a surpresa | Eles veem quem enviou e quando. O áudio fica selado. |
| 3 | Desperte junto | No horário certo, a voz de quem importa toca no alarme. |

**Scroll reveal:** `opacity` + `translateY(24px)` → `0` com `IntersectionObserver` leve (único JS permitido, < 2KB).

### 5.4 Como funciona (`#como-funciona`)

Timeline vertical com 4 passos numerados (círculo primary + linha conectora):

| # | Título | Descrição |
|---|--------|-----------|
| 1 | Grave | Envie uma mensagem de voz de bom dia |
| 2 | Agende | Escolha destinatário e horário da surpresa |
| 3 | Autorize | Quem recebe aceita ou recusa em silêncio |
| 4 | Desperte | O áudio selado toca no alarme |

Diagrama Mermaid opcional como imagem estática (evitar JS Mermaid no MVP).

### 5.5 Bento grid (`#recursos`)

Grid assimétrico estilo 2026 (CSS Grid `grid-template-areas`):

```
┌─────────────────┬──────────┐
│  Áudio selado   │ Decline  │
│  (tile grande)  │ silencioso│
├────────┬────────┴──────────┤
│ Alarme │  Widget próximo   │
│ social │  alarme           │
└────────┴───────────────────┘
```

Cada tile: `background: #1A1D26`, `border: 1px solid rgba(92,99,112,0.4)`, `border-radius: 20px`, hover `border-color: #6B7FD7` + `transform: translateY(-2px)`.

| Tile | Título | Corpo |
|------|--------|-------|
| Grande | Áudio selado | O destinatário não ouve a gravação antes do horário do despertar. |
| Pequeno | Recusa silenciosa | Recusar uma surpresa não notifica quem enviou. |
| Pequeno | Alarme social | Despertadores com a voz de pessoas reais, não tons genéricos. |
| Médio | Widget na home | Veja o próximo alarme sem abrir o app. |

### 5.6 FAQ (`#faq`)

Accordion nativo HTML `<details>` / `<summary>` (sem JS):

| Pergunta | Resposta |
|----------|----------|
| O app é grátis? | Sim. O WakupCall está em beta aberto para Android. |
| Preciso de conta? | Sim — login com Google para enviar e receber surpresas. |
| A pessoa ouve minha gravação antes? | Não. O áudio fica selado até o horário do alarme. |
| E se a pessoa recusar? | A recusa é silenciosa — você não recebe notificação. |
| Tem iPhone? | Ainda não. Por enquanto só Android. |
| Como baixo o app? | Toque em "Baixar para Android" — instalamos via APK do GitHub Releases. |

### 5.7 CTA final (`#baixar`)

Seção full-width com gradiente primary sutil:

- H2: `Pronto para surpreender alguém amanhã?`
- Sub: `Leva menos de 3 minutos para agendar sua primeira surpresa.`
- Botão grande: `Baixar WakupCall`
- Texto auxiliar: `Requer Android 8+ · APK assinado`

### 5.8 Footer

- Logo pequeno
- Links: `Termos` (`/terms` placeholder `#`), `Privacidade` (`/privacy` placeholder `#`), [App Android](https://github.com/rafael-pissardo/wakupcall-android), [API](https://github.com/rafael-pissardo/wakupcall-api)
- Copyright: `© 2026 WakupCall`

## 6. Component Recommendations (Web)

| Componente | Implementação |
|------------|---------------|
| Header sticky | `<header class="landing-header">` |
| Botão primário | `.btn-primary` — pill, `background: #6B7FD7`, hover lighten 8% |
| Botão secundário | `.btn-secondary` — outline `#5C6370` |
| Cards | `.card` — surface + border radius 20px |
| Bento | `.bento-grid` + `.bento-tile` |
| FAQ | `<details class="faq-item">` |
| Marquee | `.marquee-track` com duplicação de conteúdo para loop seamless |

**Não adicionar:** Tailwind, React, Hotwire — manter stack alinhada ao `invites/show.html.erb` (ERB + CSS dedicado).

## 7. Form and Input Design

N/A — landing sem formulários no MVP.

## 8. Permission UX

N/A na web. Mencionar no FAQ que o app pede notificações, microfone e alarmes exatos **após** instalação.

## 9. Accessibility

| Requisito | Implementação |
|-----------|---------------|
| Touch target | Mínimo 48×48px nos botões |
| Contraste | Texto `#E8EAED` em `#0F1117` → ratio > 12:1 |
| Focus visible | `:focus-visible { outline: 2px solid #6B7FD7; outline-offset: 2px }` |
| Headings | Um único H1; hierarquia H2 por seção |
| Imagens | `alt` descritivo no mockup e logo |
| Motion | `@media (prefers-reduced-motion: reduce) { *, *::before, *::after { animation: none !important } }` |
| Skip link | `<a href="#main" class="skip-link">Ir para o conteúdo</a>` |

## 10. Responsive and Adaptive Layout

| Breakpoint | Layout |
|------------|--------|
| `< 640px` | Single column, padding 20px, CTA full-width |
| `640–1024px` | Hero centralizado, bento 2 colunas |
| `> 1024px` | Max-width 1120px centered, showcase 2 colunas, bento full grid |

```css
/* Container */
.landing-container { max-width: 1120px; margin: 0 auto; padding: 0 20px; }

/* Bento areas — desktop */
.bento-grid {
  display: grid;
  gap: 16px;
  grid-template-columns: repeat(3, 1fr);
  grid-template-areas:
    "sealed sealed decline"
    "alarm widget widget";
}
```

## 11. UX Writing (pt-BR)

Todos os textos estão nas seções acima. Tom: caloroso, direto, emocional sem ser clichê. Evitar "revolucionário", "disruptivo".

## 12. Motion and Feedback

| Elemento | Animação | Duração |
|----------|----------|---------|
| Hero orbs | `translate` + `scale` loop | 8–12s ease-in-out |
| Waveform | `stroke-dashoffset` | 2s loop |
| Scroll reveal | opacity + translateY | 0.5s ease-out |
| Card hover | translateY(-2px) + border | 0.2s |
| Marquee | translateX | 30s linear infinite |
| CTA tap | `scale(0.98)` active | 0.1s |

## 13. Edge Cases

| Caso | Comportamento |
|------|---------------|
| JS desabilitado | Página 100% funcional (accordion nativo, âncoras) |
| Imagem mockup ausente | Placeholder SVG com gradiente |
| `LANDING_ANDROID_DOWNLOAD_URL` unset | Fallback `https://github.com/rafael-pissardo/wakupcall-android/releases/latest/download/wakupcall.apk` |
| Bot crawler (WhatsApp, Twitter) | OG tags preenchidos para preview rico |
| iOS user | CTA ainda aponta para APK; FAQ diz "só Android" |
| Slow 3G | Sem webfonts externas — `system-ui` stack |
| `prefers-reduced-motion` | Desliga todas animações |

## 14. Engineering Handoff (Design → Dev)

Ver **Parte B** abaixo.

## 15. Final Recommendation (MVP)

Entregar **uma única página estática** servida por `LandingController#show` em `GET /`, com CSS em arquivo único, zero dependências JS além de scroll-reveal opcional, reutilizando o padrão de `InvitesController` (API-only + `ActionController::Base`).

**Fora de escopo v1:** i18n en/es, Play Store link, waitlist email, termos/privacy pages reais, A/B testing, cookie banner.

---

# Parte B — Plano Técnico de Implementação (Rails)

> Formato adaptado do skill **android-dev** para o stack **Rails 8 API** do `wakupcall-api`. O implementador deve seguir TDD com RSpec request specs.

## 1. Product Summary

| Campo | Valor |
|-------|-------|
| **User goal** | Descobrir WakupCall e baixar o APK |
| **Business goal** | Canal de aquisição orgânica + destino padrão do domínio Railway |
| **Main feature** | Landing page pública em `/` |
| **MVP boundary** | Single page pt-BR, dark theme, CTA para GitHub Releases |

## 2. Functional Requirements

- `GET /` retorna HTML 200 com a landing completa.
- Header com logo e CTA que linka para URL configurável de download.
- Todas as seções da Parte A renderizadas.
- Meta tags Open Graph e Twitter Card presentes.
- `GET /invite/:id` continua funcionando (não quebrar rota existente).
- `GET /api/v1/health` inalterado.
- Página funciona sem JavaScript.
- Respeita `prefers-reduced-motion`.

## 3. Non-Functional Requirements

| Área | Requisito |
|------|-----------|
| Performance | LCP < 2.5s em 4G; CSS < 15KB gzip |
| Security | Sem inline user input; CSP básico opcional |
| SEO | `<title>`, `meta description`, canonical |
| A11y | WCAG 2.1 AA (ver Parte A §9) |
| Maintainability | Partials ERB por seção; CSS em arquivo único |
| Observability | Log padrão Rails; sem PII |

## 4. Recommended Architecture

```
ActionController::Base (não ApplicationController — api_only)
  └── LandingController#show
        └── layout: landing
              └── partials por seção
```

Sem service objects — página estática. Config via ENV.

## 5. Proposed Package Structure

```text
wakupcall-api/
├── app/
│   ├── controllers/
│   │   └── landing_controller.rb          # NEW
│   └── views/
│       ├── layouts/
│       │   └── landing.html.erb           # NEW — shell HTML, meta, CSS link
│       └── landing/
│           ├── show.html.erb              # NEW — render partials
│           └── _hero.html.erb             # NEW
│           └── _marquee.html.erb          # NEW
│           └── _showcase.html.erb         # NEW
│           └── _how_it_works.html.erb     # NEW
│           └── _bento.html.erb            # NEW
│           └── _faq.html.erb              # NEW
│           └── _cta.html.erb              # NEW
│           └── _footer.html.erb           # NEW
├── public/
│   └── landing/
│       ├── styles.css                     # NEW — todos os estilos
│       ├── wakup-logo-mark.svg            # NEW — export do Android vector
│       ├── og-image.png                   # NEW — 1200×630 para social preview
│       └── screenshot-home.png            # NEW — mockup do app
├── config/
│   └── routes.rb                          # MODIFY — root route
├── spec/
│   └── requests/
│       └── landing_spec.rb                # NEW
└── .env.example                           # MODIFY — LANDING_ANDROID_DOWNLOAD_URL
```

## 6. Data Model

Nenhum. Variáveis de instância no controller:

```ruby
# app/controllers/landing_controller.rb
class LandingController < ActionController::Base
  layout "landing"

  def show
    @android_download_url = ENV.fetch(
      "LANDING_ANDROID_DOWNLOAD_URL",
      "https://github.com/rafael-pissardo/wakupcall-android/releases/latest/download/wakupcall.apk"
    )
    @canonical_url = landing_canonical_url
  end

  private

  def landing_canonical_url
    base = ENV.fetch("INVITE_LINK_BASE_URL") do
      host = ENV.fetch("MAILER_DEFAULT_HOST", "localhost:3000")
      protocol = Rails.env.production? ? "https" : "http"
      "#{protocol}://#{host}"
    end
    base.chomp("/")
  end
end
```

## 7. State Management

N/A — server-rendered static HTML. Sem session/cookies.

## 8. UI Implementation Plan

### 8.1 Layout (`app/views/layouts/landing.html.erb`)

```erb
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>WakupCall — Acorde com a voz de quem importa</title>
  <meta name="description" content="Surpresas de voz agendadas para o despertar. Áudio selado até o alarme. Grátis para Android.">
  <link rel="canonical" href="<%= @canonical_url %>">

  <!-- Open Graph -->
  <meta property="og:type" content="website">
  <meta property="og:url" content="<%= @canonical_url %>">
  <meta property="og:title" content="WakupCall — Acorde com a voz de quem importa">
  <meta property="og:description" content="Surpresas de voz seladas até o despertar. Quem recebe autoriza. Quem recusa, em silêncio.">
  <meta property="og:image" content="<%= @canonical_url %>/landing/og-image.png">
  <meta property="og:locale" content="pt_BR">

  <!-- Twitter -->
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="WakupCall">
  <meta name="twitter:description" content="Surpresas de voz seladas até o despertar.">
  <meta name="twitter:image" content="<%= @canonical_url %>/landing/og-image.png">

  <link rel="stylesheet" href="/landing/styles.css">
  <link rel="icon" href="/landing/wakup-logo-mark.svg" type="image/svg+xml">
</head>
<body>
  <a href="#main" class="skip-link">Ir para o conteúdo</a>
  <%= render "landing/header" %>
  <main id="main">
    <%= yield %>
  </main>
  <script src="/landing/reveal.js" defer></script>
</body>
</html>
```

### 8.2 Rotas (`config/routes.rb`)

```ruby
# Adicionar ANTES das rotas existentes:
root "landing#show"
```

### 8.3 CSS — tokens (início de `public/landing/styles.css`)

```css
:root {
  --wakup-bg: #0f1117;
  --wakup-surface: #1a1d26;
  --wakup-primary: #6b7fd7;
  --wakup-on-bg: #e8eaed;
  --wakup-on-variant: #b4bac2;
  --wakup-outline: #5c6370;
  --wakup-radius: 20px;
  --wakup-radius-pill: 999px;
  --font-sans: system-ui, -apple-system, "Segoe UI", Roboto, sans-serif;
}

*, *::before, *::after { box-sizing: border-box; }

html { scroll-behavior: smooth; }

body {
  margin: 0;
  font-family: var(--font-sans);
  background: var(--wakup-bg);
  color: var(--wakup-on-bg);
  line-height: 1.6;
}
```

Implementar o restante conforme seções da Parte A (header glass, hero aurora, bento grid, marquee, FAQ, footer).

### 8.4 Aurora hero (referência CSS)

```css
.hero__aurora {
  position: absolute;
  inset: 0;
  overflow: hidden;
  pointer-events: none;
  z-index: 0;
}

.hero__orb {
  position: absolute;
  border-radius: 50%;
  filter: blur(80px);
  opacity: 0.45;
  animation: float 10s ease-in-out infinite;
}

.hero__orb--1 {
  width: 320px; height: 320px;
  background: #6b7fd7;
  top: -80px; left: -60px;
}

.hero__orb--2 {
  width: 280px; height: 280px;
  background: #4a5a9e;
  top: 20%; right: -40px;
  animation-delay: -3s;
}

.hero__orb--3 {
  width: 200px; height: 200px;
  background: #8b9ee8;
  bottom: 10%; left: 30%;
  animation-delay: -6s;
}

@keyframes float {
  0%, 100% { transform: translate(0, 0) scale(1); }
  50% { transform: translate(12px, -16px) scale(1.05); }
}

@media (prefers-reduced-motion: reduce) {
  .hero__orb { animation: none; }
}
```

### 8.5 Scroll reveal (`public/landing/reveal.js`)

```javascript
// Único JS — progressive enhancement
if (!window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
  const observer = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting) {
          entry.target.classList.add("is-visible");
          observer.unobserve(entry.target);
        }
      });
    },
    { threshold: 0.15 }
  );
  document.querySelectorAll("[data-reveal]").forEach((el) => observer.observe(el));
}
```

CSS companion:

```css
[data-reveal] {
  opacity: 0;
  transform: translateY(24px);
  transition: opacity 0.5s ease, transform 0.5s ease;
}
[data-reveal].is-visible {
  opacity: 1;
  transform: translateY(0);
}
@media (prefers-reduced-motion: reduce) {
  [data-reveal] { opacity: 1; transform: none; }
}
```

## 9. Business Logic

Nenhuma — controller apenas injeta URLs de ENV.

## 10. API and Persistence

| ENV | Default | Uso |
|-----|---------|-----|
| `LANDING_ANDROID_DOWNLOAD_URL` | `https://github.com/rafael-pissardo/wakupcall-android/releases/latest/download/wakupcall.apk` | Href do CTA |
| `INVITE_LINK_BASE_URL` | — | Canonical + OG image URL |
| `MAILER_DEFAULT_HOST` | `localhost:3000` | Fallback canonical em dev |

Adicionar em `.env.example`:

```bash
# Public landing page
LANDING_ANDROID_DOWNLOAD_URL=https://github.com/rafael-pissardo/wakupcall-android/releases/latest/download/wakupcall.apk
```

## 11. Permissions and Platform Behavior

- Servir assets estáticos de `public/landing/` via ActionDispatch::Static (default Rails).
- Em produção Railway, o domínio `web-production-bdc13.up.railway.app` passa a mostrar a landing em `/` em vez de 404.

## 12. TDD Plan

### First failing tests (`spec/requests/landing_spec.rb`)

```ruby
# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Landing page", type: :request do
  describe "GET /" do
    it "returns success" do
      get root_path
      expect(response).to have_http_status(:ok)
    end

    it "renders the hero headline" do
      get root_path
      expect(response.body).to include("Acorde com a voz de quem importa")
    end

    it "includes the android download CTA" do
      get root_path
      expect(response.body).to include("Baixar para Android")
    end

    it "uses the configured download URL" do
      ClimateControl.modify(LANDING_ANDROID_DOWNLOAD_URL: "https://example.com/app.apk") do
        get root_path
        expect(response.body).to include("https://example.com/app.apk")
      end
    end

    it "includes open graph meta tags" do
      get root_path
      expect(response.body).to include('property="og:title"')
      expect(response.body).to include('property="og:image"')
    end

    it "does not break invite landing" do
      get "/invite/nonexistent"
      expect(response).to have_http_status(:not_found)
    end
  end
end
```

### TDD order

1. Request spec `GET /` → 200
2. `LandingController` + rota `root`
3. Layout + partial hero com headline
4. CSS tokens + header
5. Demais partials
6. Assets estáticos (SVG, OG image)
7. Refinar estilos + a11y

## 13. Testing Strategy

| Tipo | O quê |
|------|-------|
| Request spec | Status, copy crítico, CTA URL, OG tags |
| Request spec regressão | `/invite/:id` intacto, `/api/v1/health` intacto |
| Manual | Mobile 375px, desktop 1280px, Lighthouse a11y > 90 |
| Visual | Screenshot comparar com tokens Android |

**Não necessário:** system/Capybara no MVP (página estática).

## 14. Test Examples

Usar `climate_control` gem se disponível; senão stub `ENV` com `allow(ENV).to receive(:fetch)...` no spec do download URL.

## 15. Edge Cases

(Cobertos na Parte A §13 — implementar fallbacks no controller e CSS.)

## 16. Analytics and Observability

MVP: sem eventos. Futuro opcional:

| Evento | Trigger |
|--------|---------|
| `landing_viewed` | Page load (se app_events web proxy existir) |
| `landing_cta_tapped` | Click CTA (data attribute + beacon) |

## 17. Implementation Tasks

### Task 1 — Rota e controller

- **Descrição:** `root "landing#show"`, `LandingController` com URLs de ENV.
- **Arquivos:** `config/routes.rb`, `app/controllers/landing_controller.rb`
- **Testes:** `landing_spec.rb` — status 200
- **Aceite:** `GET /` retorna HTML

### Task 2 — Layout e meta tags

- **Descrição:** `layouts/landing.html.erb` com OG, canonical, CSS link.
- **Arquivos:** `app/views/layouts/landing.html.erb`
- **Testes:** spec verifica `og:title`, `og:image`
- **Aceite:** View source mostra meta tags corretas

### Task 3 — Hero + header

- **Descrição:** Partials `_header`, `_hero` com aurora, CTAs, waveform SVG.
- **Arquivos:** `app/views/landing/_header.html.erb`, `_hero.html.erb`, `show.html.erb`
- **Testes:** spec verifica headline e CTA text
- **Aceite:** Hero visível mobile sem scroll; CTA linka ENV URL

### Task 4 — CSS foundation

- **Descrição:** `public/landing/styles.css` com tokens, typography, buttons, header glass.
- **Arquivos:** `public/landing/styles.css`
- **Testes:** manual Lighthouse
- **Aceite:** Dark theme match `#0F1117` / `#6B7FD7`

### Task 5 — Seções restantes

- **Descrição:** marquee, showcase, how-it-works, bento, faq, cta, footer partials.
- **Arquivos:** `app/views/landing/_*.html.erb`
- **Testes:** spec inclui texto de cada seção principal
- **Aceite:** Scroll completo mostra todas seções da Parte A

### Task 6 — Assets estáticos

- **Descrição:** Export SVG logo, screenshot mockup, OG image 1200×630.
- **Arquivos:** `public/landing/*`
- **Testes:** manual — imagens carregam em `/landing/...`
- **Aceite:** OG preview funciona no WhatsApp/Twitter debugger

### Task 7 — Scroll reveal JS

- **Descrição:** `reveal.js` + `[data-reveal]` nas seções.
- **Arquivos:** `public/landing/reveal.js`, CSS additions
- **Testes:** manual com/sem JS; `prefers-reduced-motion`
- **Aceite:** Funciona sem JS; anima com JS

### Task 8 — ENV e docs

- **Descrição:** `.env.example` + mencionar no README da API.
- **Arquivos:** `.env.example`, `README.md` (1 parágrafo)
- **Testes:** spec com `LANDING_ANDROID_DOWNLOAD_URL`
- **Aceite:** Deploy Railway mostra landing na raiz

## 18. Code Review Checklist

- [ ] `InvitesController` e `/api/v1/*` inalterados
- [ ] `LandingController < ActionController::Base` (não `ApplicationController`)
- [ ] Sem gems novas (CSS/JS vanilla)
- [ ] CTAs usam `<%= @android_download_url %>` — não URL hardcoded
- [ ] `lang="pt-BR"` no HTML
- [ ] `prefers-reduced-motion` respeitado
- [ ] Focus visible em links e botões
- [ ] Request specs verdes
- [ ] OG image absoluta URL funciona em produção
- [ ] LCP aceitável (sem Google Fonts externas)

## 19. Risks and Trade-offs

| Risco | Mitigação |
|-------|-----------|
| API-only Rails sem asset pipeline | Assets em `public/landing/` — padrão já usado implicitamente |
| Root `/` pode conflitar com health checks externos | Railway usa `/up`; API em `/api/v1/health` |
| APK link "latest" muda a cada release | OK para beta; futuro: URL versionada via ENV |
| Screenshot desatualiza | Documentar re-export do Paparazzi no android repo |
| Sem termos/privacy reais | Links `#` ou remover até páginas existirem |

## 20. Final Recommendation

**Menor caminho seguro:** 1 controller, 1 layout, 8 partials, 1 CSS, 1 JS opcional, 1 request spec. Reutilizar padrão de `InvitesController`. Deploy imediato no Railway sem mudanças de infra.

**Ordem de execução:** Tasks 1 → 2 → 4 → 3 → 5 → 6 → 7 → 8.

---

## Assets a exportar do repo Android

| Asset | Origem | Destino |
|-------|--------|---------|
| Logo mark SVG | `app/src/main/res/drawable/ic_wakup_logo_mark.xml` | Converter para SVG standalone com stroke `#6B7FD7` |
| Screenshot | Paparazzi `onboarding_default.png` ou `create_alarm.png` | `public/landing/screenshot-home.png` |
| OG image | Compor 1200×630 com logo + headline + gradiente | `public/landing/og-image.png` |

## Wireframe ASCII (mobile)

```
┌─────────────────────────┐
│ [logo]      [Baixar app]│ ← sticky header
├─────────────────────────┤
│     ✦ aurora orbs ✦     │
│        [logo hero]      │
│   Acorde com a voz...   │
│      subtítulo          │
│  [Baixar para Android]  │
│  [Ver como funciona]    │
│      Grátis · Android   │
├─────────────────────────┤
│ ‹ marquee infinito ›    │
├─────────────────────────┤
│   ┌─────────────┐       │
│   │  phone mock │       │
│   └─────────────┘       │
│   card · card · card    │
├─────────────────────────┤
│   Como funciona         │
│   ① ─ ② ─ ③ ─ ④        │
├─────────────────────────┤
│   ┌───────┬─────┐       │
│   │ bento │     │       │
│   └───────┴─────┘       │
├─────────────────────────┤
│   FAQ ▼                 │
├─────────────────────────┤
│   Pronto para surpre... │
│   [Baixar WakupCall]    │
├─────────────────────────┤
│   footer links          │
└─────────────────────────┘
```
