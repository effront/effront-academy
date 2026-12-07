```
>   ███████╗███████╗███████╗██████╗  ██████╗ ███╗   ██╗████████╗
>   ██╔════╝██╔════╝██╔════╝██╔══██╗██╔═══██╗████╗  ██║╚══██╔══╝
>   █████╗  █████╗  █████╗  ██████╔╝██║   ██║██╔██╗ ██║   ██║
>   ██╔══╝  ██╔══╝  ██╔══╝  ██╔══██╗██║   ██║██║╚██╗██║   ██║
>   ███████╗██║     ██║     ██║  ██║╚██████╔╝██║ ╚████║   ██║
>   ╚══════╝╚═╝     ╚═╝     ╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═══╝   ╚═╝
>                     █████╗  ██████╗ █████╗ ██████╗ ███████╗███╗   ███╗██╗   ██╗
>                    ██╔══██╗██╔════╝██╔══██╗██╔══██╗██╔════╝████╗ ████║╚██╗ ██╔╝
>                    ███████║██║     ███████║██║  ██║█████╗  ██╔████╔██║ ╚████╔╝
>                    ██╔══██║██║     ██╔══██║██║  ██║██╔══╝  ██║╚██╔╝██║  ╚██╔╝
>                    ██║  ██║╚██████╗██║  ██║██████╔╝███████╗██║ ╚═╝ ██║   ██║
>                    ╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝╚═════╝ ╚══════╝╚═╝     ╚═╝   ╚═╝
                     Cybersecurity Learning Platform - effront.gg
```

**powered by [@effront](https://github.com/effront)**

<div align="center">

[![Ruby Version](https://img.shields.io/badge/ruby-3.4.13-CC342D?logo=ruby)](https://www.ruby-lang.org/)
[![Rails Version](https://img.shields.io/badge/rails-8.1.4-CC342D?logo=rubyonrails)](https://rubyonrails.org/)
[![Nuxt](https://img.shields.io/badge/nuxt-4.7-00DC82?logo=nuxt.js)](https://nuxt.com/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-17-blue.svg?logo=postgresql)](https://www.postgresql.org/)
[![Redis](https://img.shields.io/badge/Redis-7-red.svg?logo=redis)](https://redis.io/)
[![License: AGPL-3.0](https://img.shields.io/badge/License-AGPL--3.0-blue.svg)](https://www.gnu.org/licenses/agpl-3.0)

</div>

---

```
+===========================================================================+
|  EFFRONT ACADEMY -- Cybersecurity Training Platform                       |
+===========================================================================+
|  Hands-on cybersecurity education with isolated lab environments,         |
|  TryHackMe-style rooms, gamified XP progression, and invite-only          |
|  registration. Rails 8.1 API + Nuxt 4 frontend + WireGuard VPN            |
|  lab isolation. Dark-first UI built with Nuxt UI 4 + Tailwind CSS.        |
+===========================================================================+
```

---

<details>
<summary><kbd>Features (click to expand)</kbd></summary>

```
+---------------------------------------------------------------------------+
|  AUTH & SECURITY                                                          |
|  [x] Devise Session Auth      - HttpOnly cookies, Argon2id hashing        |
|  [x] Invite Code Registration - Atomic consumption, race-safe             |
|  [x] HashID URLs              - Obfuscated resource identifiers           |
|  [x] Rate Limiting            - Rack::Attack per-IP and per-user          |
|  [x] ActiveRecord Encryption  - WireGuard keys encrypted at rest          |
|  [x] Audit Log                - Admin action tracking via events          |
|                                                                           |
|  LEARNING                                                                 |
|  [x] Learning Paths           - Structured course progression             |
|  [x] Room Tasks               - TryHackMe-style Q&A, SHA-256 answers      |
|  [x] Quiz Engine              - Multiple choice with XP rewards           |
|  [x] Content Import           - Markdown lessons from Git repositories    |
|  [x] Certificate Generation   - PDF certificates via Prawn                |
|  [x] Full-text Search         - Lessons, paths, modules                   |
|                                                                           |
|  LABS                                                                     |
|  [x] WireGuard VPN            - Per-user subnet isolation                 |
|  [x] Lab Orchestration        - Docker containers per session             |
|  [x] Session Management       - Start, extend, auto-cleanup               |
|                                                                           |
|  GAMIFICATION                                                             |
|  [x] XP & Streaks             - Daily streaks, milestones                 |
|  [x] Leaderboard              - Global ranking by XP                      |
|  [x] Skill Matrix             - Per-path skill radar visualization        |
|                                                                           |
|  UI                                                                       |
|  [x] Nuxt UI 4                - Dark-first responsive interface           |
|  [x] Notepad Component        - In-lesson scratchpad with line numbers    |
|  [x] Resource Panel           - Lab controls, checklist, hints, links     |
|  [x] Admin Panel              - Users, entitlements, labs, invite codes   |
+---------------------------------------------------------------------------+
```

</details>

---

## Architecture

```
+---------------------------------------------------------------------------+
|  effront-academy/                                                         |
|  |-- api/                  Rails 8.1 API-only (Ruby 3.4)                  |
|  |   |-- controllers/      Versioned REST endpoints (v1)                  |
|  |   |-- models/            ActiveRecord + Pundit authorization           |
|  |   |-- services/          Business logic (labs, certificates)           |
|  |   |-- blueprints/        Blueprinter JSON serializers                  |
|  |   |-- jobs/              Sidekiq background jobs                       |
|  |   +-- policies/          Pundit access control                         |
|  |-- web/                  Nuxt 4 + Vue 3 + TypeScript                    |
|  |   |-- components/        Vue components                                |
|  |   |-- composables/       Shared state (useAuth, useRoomTasks)          |
|  |   |-- pages/             File-based routing                            |
|  |   +-- server/            Nitro server routes (API proxy)               |
|  |-- docker/               Compose for dev and production                 |
|  +-- .github/workflows/   CI: lint, test, security scan                   |
+---------------------------------------------------------------------------+
```

```
+---------------------------------------------------------------------------+
|  Request Flow                                                             |
+---------------------------------------------------------------------------+
|                                                                           |
|  Browser --HTTPS--> Nuxt (SSR) --proxy--> Rails API ---> PostgreSQL       |
|                                              |                            |
|                                              +---> Redis (cache/jobs)     |
|                                              +---> Sidekiq (background)   |
|                                                                           |
|  Browser --WireGuard (UDP)--> Lab Server (VPS)                            |
|                                  |                                        |
|                                  +---> Lab Orchestrator (FastAPI)         |
|                                  |       +-- Docker containers (targets)  |
|                                  |       +-- seccomp + no-new-privileges  |
|                                  +---> WireGuard Server                   |
|                                          (per-user /24 subnet)            |
+---------------------------------------------------------------------------+
```

Each user gets an isolated `/24` subnet. Lab containers run in Docker with
dropped capabilities, `no-new-privileges`, and `pids_limit=256`.

---

## Security

```
+---------------------------------------------------------------------------+
|  Application Layer                                                        |
+---------------------------------------------------------------------------+
|  [x] Argon2id password hashing     (Devise)                               |
|  [x] HttpOnly session cookies      (no JWT, no localStorage)              |
|  [x] Server-side session tokens    (revocable, invalidated on logout)     |
|  [x] Invite-only registration      (atomic code consumption)              |
|  [x] HashID URL obfuscation        (no sequential IDs exposed)            |
|  [x] Rack::Attack rate limiting    (per-IP and per-user throttles)        |
|  [x] Pundit authorization          (policy-based access control)          |
|  [x] ActiveRecord Encryption       (WireGuard private keys at rest)       |
|  [x] DOMPurify                     (HTML sanitization on v-html)          |
|  [x] CORS origin whitelist         (single-origin policy)                 |
+---------------------------------------------------------------------------+
|  Lab Isolation                                                            |
+---------------------------------------------------------------------------+
|  [x] Per-user /24 subnet           (WireGuard network segmentation)       |
|  [x] cap_drop ALL + minimal caps   (SETUID, SETGID, CHOWN, NET_BIND)      |
|  [x] no-new-privileges             (blocks SUID/SGID escalation)          |
|  [x] Custom seccomp profile        (blocks unshare, ptrace, kexec)        |
|  [x] pids_limit 256                (fork bomb protection)                 |
|  [x] Memory + CPU limits           (resource exhaustion prevention)       |
|  [x] tmpfs /tmp noexec,nosuid      (blocks exploit staging in /tmp)       |
|  [x] Network sysctls locked        (ip_forward=0, send_redirects=0)       |
|  [x] iptables per-bridge rules     (no lateral movement between users)    |
+---------------------------------------------------------------------------+
|  CI/CD Security                                                           |
+---------------------------------------------------------------------------+
|  [x] Brakeman SAST                 (Rails-specific vulnerability scan)    |
|  [x] Semgrep                       (cross-language static analysis)       |
|  [x] Bundle Audit                  (Ruby dependency CVE check)            |
|  [x] TruffleHog                    (secret detection in commits)          |
|  [x] CodeQL                        (GitHub semantic analysis)             |
|  [x] GitHub Actions SHA-pinned     (supply chain protection)              |
|  [x] Dependabot with cooldown      (automated dependency updates)         |
+---------------------------------------------------------------------------+
|  Infrastructure                                                           |
+---------------------------------------------------------------------------+
|  [x] nftables firewall             (default-drop input policy)            |
|  [x] Caddy auto-TLS                (HTTPS with auto-renewal)              |
|  [x] Docker socket read-only       (orchestrator access)                  |
|  [x] Lab API port blocked          (8000 unreachable from internet)       |
+---------------------------------------------------------------------------+
```

---

## Prerequisites

| Tool       | Version | Purpose                     |
|------------|---------|-----------------------------|
| Ruby       | 3.4.13  | Rails API runtime           |
| Node.js    | 22.x    | Nuxt frontend               |
| PostgreSQL | 17      | Primary database            |
| Redis      | 7       | Cache, sessions, Sidekiq    |
| Docker     | 24+     | Local services, lab infra   |

## Local Setup

```bash
# 1. Clone
git clone git@github.com:effront/effront-academy.git
cd effront-academy

# 2. Start Postgres and Redis
cd docker && cp .env.example .env
docker compose up -d && cd ..

# 3. Backend
cd api && cp .env.example .env
bundle install
bin/rails db:create db:migrate db:seed
bin/rails s -p 3001
cd ..

# 4. Frontend
cd web && npm install
npm run dev
```

```
+---------------------------------------------------------------------------+
|  Local Ports                                                              |
+---------------------------------------------------------------------------+
|  PostgreSQL  5435                                                         |
|  Redis       6382                                                         |
|  Rails API   3001                                                         |
|  Nuxt        3002                                                         |
+---------------------------------------------------------------------------+
```

## Environment

Both `api/.env` and `docker/.env` require configuration before running. Copy from `.env.example` and fill in your values.

Required categories:

```
+---------------------------------------------------------------------------+
|  SMTP           - Email delivery (address, port, credentials, domain)     |
|  S3 Storage     - Avatar uploads (endpoint, region, keys, bucket)         |
|  Redis          - Cache and job queue connection                          |
|  Lab Server     - Orchestrator URL and bearer token                       |
|  WireGuard      - Server public key and endpoint                          |
|  Encryption     - ActiveRecord encryption keys and salt                   |
|  Rails          - Master key, secret base, HashID salt                    |
|  Database       - PostgreSQL connection (production only)                 |
+---------------------------------------------------------------------------+
```

See `api/.env.example` and `docker/.env.example` for the full variable list.

---

## CI/CD

```
+---------------------------------------------------------------------------+
|  GitHub Actions                                                           |
+---------------------------------------------------------------------------+
|  ci.yml          RuboCop, RSpec, ESLint, TypeScript, Nuxt build           |
|  security-scan   Brakeman, Bundle Audit, Semgrep, TruffleHog              |
|  codeql          CodeQL static analysis (Ruby)                            |
+---------------------------------------------------------------------------+
```

Security scans also run on a weekly schedule (Monday 09:00 UTC).

---

## Production

```bash
cd docker
cp .env.example .env
docker compose -f docker-compose.production.yml up -d --build
```

Deployment is automatic: merge to `main` triggers CI, then the deploy
workflow SSHs into the production server, pulls the latest code, rebuilds
containers, and runs `db:migrate db:seed`.

```
+---------------------------------------------------------------------------+
|  Production Services                                                      |
+---------------------------------------------------------------------------+
|  academy-api         Rails 8.1 (Puma, 2 workers)                          |
|  academy-web         Nuxt 4 (Nitro SSR)                                   |
|  academy-sidekiq     Background jobs (default, mailers, labs queues)      |
|  academy-postgres    PostgreSQL 17 (UUID PKs, SHA-256 git format)         |
|  academy-redis       Redis 7 (cache + Sidekiq broker)                     |
|  lab-orchestrator    FastAPI (host networking, Docker socket, WireGuard)  |
|  caddy               Reverse proxy + auto-TLS                             |
+---------------------------------------------------------------------------+
```

| Domain               | Service             |
|----------------------|---------------------|
| `academy.effront.gg` | Nuxt frontend (SSR) |
| `labs.effront.gg`    | Lab orchestrator    |

---

## License

AGPL-3.0 License - see [LICENSE](LICENSE) for details.

---

<div align="center">

Built by [@effront](https://github.com/effront)

</div>
