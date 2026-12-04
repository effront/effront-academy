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

<div align="center">

[![Ruby Version](https://img.shields.io/badge/ruby-3.4.13-CC342D?logo=ruby)](https://www.ruby-lang.org/)
[![Rails Version](https://img.shields.io/badge/rails-8.1.4-CC342D?logo=rubyonrails)](https://rubyonrails.org/)
[![Nuxt](https://img.shields.io/badge/nuxt-4.7-00DC82?logo=nuxt.js)](https://nuxt.com/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-17-blue.svg?logo=postgresql)](https://www.postgresql.org/)
[![Redis](https://img.shields.io/badge/Redis-7-red.svg?logo=redis)](https://redis.io/)

</div>

---

```
+------------------------------------------------------------------------------+
|  EFFRONT ACADEMY - Cybersecurity Training Platform                           |
+------------------------------------------------------------------------------+
|  Hands-on cybersecurity education with isolated lab environments,            |
|  TryHackMe-style rooms, and gamified progression.                            |
|  Rails 8.1 API + Nuxt 4 frontend + WireGuard VPN lab isolation.              |
+------------------------------------------------------------------------------+
```

---

<details>
<summary><kbd>Key Features (click to expand)</kbd></summary>

```
+-----------------------------------------------------------------------------+
|  [x] Devise Session Auth      - HttpOnly cookies, Argon2id hashing          |
|  [x] HashID URLs              - Obfuscated resource identifiers             |
|  [x] WireGuard VPN            - Per-user subnet isolation (10.13.N.0/24)    |
|  [x] Lab Orchestration        - Docker containers (DVWA, Juice Shop, etc.)  |
|  [x] Room Tasks               - TryHackMe-style Q&A with SHA-256 answers    |
|  [x] XP & Gamification        - Streaks, milestones, leaderboard            |
|  [x] Certificate Generation   - PDF certificates via Prawn                  |
|  [x] Content Import           - Markdown lessons from Git repositories      |
|  [x] Quiz Engine              - Multiple choice with XP rewards             |
|  [x] Admin Panel              - Users, entitlements, lab templates, sessions|
|  [x] Nuxt UI 4                - Dark-first responsive interface             |
|  [x] Notepad Component        - In-lesson scratchpad with line numbers      |
|  [x] Resource Panel           - Lab controls, checklist, hints, links       |
|  [x] Security Pipeline        - RuboCop + Semgrep + Brakeman in CI          |
|  [x] Rate Limiting            - Rack::Attack per-IP and per-user rules      |
|  [x] Audit Log                - Admin action tracking via events            |
|  [x] ActiveRecord Encryption  - WireGuard keys encrypted at rest            |
+-----------------------------------------------------------------------------+
```

</details>

---

## Architecture

```
effront-academy/
|-- api/                # Rails 8.1 API-only (Ruby 3.4)
|   |-- app/
|   |   |-- controllers/api/v1/     # Versioned API endpoints
|   |   |-- models/                 # ActiveRecord models
|   |   |-- services/               # Business logic (lab client, certificates)
|   |   |-- blueprints/             # Blueprinter serializers
|   |   |-- jobs/                   # Sidekiq background jobs
|   |   +-- policies/               # Pundit authorization
|   |-- config/
|   |-- db/
|   +-- lib/tasks/                  # Rake tasks (rooms, import)
|-- web/                # Nuxt 4 + Vue 3 + TypeScript
|   |-- app/
|   |   |-- components/             # Vue components
|   |   |-- composables/            # Shared state (useAuth, useRoomTasks)
|   |   |-- pages/                  # File-based routing
|   |   +-- layouts/                # App layouts
|   +-- server/                     # Nitro server routes (API proxy)
|-- docker/             # Compose files for local dev and production
+-- .github/workflows/  # CI: lint, test, security scan
```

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
git clone git@github.com:Bulletdev/effront-academy.git
cd effront-academy

# 2. Start Postgres and Redis
cd docker
cp .env.example .env
docker compose up -d
cd ..

# 3. Backend
cd api
cp .env.example .env
# Edit .env with your values (see Environment Variables below)
bundle install
bin/rails db:create db:migrate db:seed
bin/rails s -p 3001
cd ..

# 4. Frontend
cd web
npm install
npm run dev
# Opens at http://localhost:3002
```

### Local Ports

| Service    | Port |
|------------|------|
| PostgreSQL | 5435 |
| Redis      | 6382 |
| Rails API  | 3001 |
| Nuxt       | 3002 |

## Environment Variables

### API (`api/.env`)

| Variable                        | Description                               |
|---------------------------------|-------------------------------------------|
| `SMTP_ADDRESS`                  | SMTP server host                          |
| `SMTP_PORT`                     | SMTP server port                          |
| `SMTP_USERNAME`                 | SMTP auth username                        |
| `SMTP_PASSWORD`                 | SMTP auth password (app password)         |
| `SMTP_DOMAIN`                   | Sender domain                             |
| `MAILER_FROM_EMAIL`             | Default from address                      |
| `SUPABASE_S3_ENDPOINT`          | Supabase S3 storage endpoint              |
| `SUPABASE_S3_REGION`            | S3 region                                 |
| `SUPABASE_S3_ACCESS_KEY`        | S3 access key                             |
| `SUPABASE_S3_SECRET_KEY`        | S3 secret key                             |
| `SUPABASE_S3_BUCKET`            | S3 bucket name                            |
| `REDIS_URL`                     | Redis connection URL                      |
| `LAB_SERVER_URL`                | Lab orchestrator base URL (HTTPS)         |
| `LAB_SERVER_TOKEN`              | Bearer token for orchestrator API         |
| `WIREGUARD_SERVER_PUBLIC_KEY`    | WireGuard server public key              |
| `WIREGUARD_ENDPOINT`            | WireGuard server endpoint (host:port)     |
| `AR_ENCRYPTION_PRIMARY_KEY`     | ActiveRecord encryption primary key       |
| `AR_ENCRYPTION_DETERMINISTIC_KEY`| ActiveRecord encryption deterministic key|
| `AR_ENCRYPTION_KEY_DERIVATION_SALT`| ActiveRecord encryption salt           |

### Production (`docker/.env`)

| Variable           | Description                        |
|--------------------|------------------------------------|
| `DATABASE_URL`     | PostgreSQL connection string       |
| `REDIS_URL`        | Redis connection URL               |
| `RAILS_MASTER_KEY` | Rails credentials master key       |
| `RAILS_ENV`        | Environment (production)           |
| `CORS_ORIGINS`     | Allowed CORS origins               |
| `POSTGRES_DB`      | Database name                      |
| `POSTGRES_USER`    | Database user                      |
| `POSTGRES_PASSWORD`| Database password                  |

## Lab Infrastructure

```
+-------------------------------------------------------------------+
|  User Browser                                                     |
|    |                                                              |
|    +-- HTTPS --> Nuxt (Vercel/Coolify)                            |
|    |               |                                              |
|    |               +-- /api/* proxy --> Rails API                 |
|    |                                      |                       |
|    +-- WireGuard (UDP 51820) ----------> Lab Server (VPS)         |
|                                           |                       |
|                                           +-- FastAPI Orchestrator|
|                                           |     |                 |
|                                           |     +-- Docker        |
|                                           |     |   DVWA          |
|                                           |     |   Juice Shop    |
|                                           |     |   WebGoat       |
|                                           |     |                 |
|                                           +-- WireGuard Server    |
|                                               10.13.N.0/24        |
|                                               (per-user subnet)   |
+-------------------------------------------------------------------+
```

Each user gets an isolated `/24` subnet. Lab containers run in Docker with
dropped capabilities, `no-new-privileges`, and `pids_limit=256`. The gateway
at `.254` routes traffic between the user's WireGuard peer and their containers.

## CI/CD

GitHub Actions runs on every push to `main` and on pull requests:

| Workflow         | Jobs                                             |
|------------------|--------------------------------------------------|
| `ci.yml`         | RuboCop, RSpec, ESLint, TypeScript, Nuxt build   |
| `security-scan`  | Brakeman, Bundle Audit, Semgrep, TruffleHog      |
| `codeql`         | CodeQL static analysis (Ruby)                    |

Security scans also run on a weekly schedule (Monday 09:00 UTC).

## API Endpoints

### Authentication

| Method | Path                           | Description             |
|--------|--------------------------------|-------------------------|
| POST   | `/api/v1/users`                | Register                |
| POST   | `/api/v1/users/sign_in`        | Login                   |
| DELETE | `/api/v1/users/sign_out`       | Logout                  |
| POST   | `/api/v1/users/password`       | Request password reset  |
| PUT    | `/api/v1/users/password`       | Reset password          |
| POST   | `/api/v1/users/confirmation`   | Resend confirmation     |

### User

| Method | Path                           | Description             |
|--------|--------------------------------|-------------------------|
| GET    | `/api/v1/me`                   | Current user profile    |
| PATCH  | `/api/v1/me`                   | Update profile          |
| POST   | `/api/v1/avatar`               | Upload avatar           |
| GET    | `/api/v1/xp_events`            | XP history              |
| GET    | `/api/v1/ranking`              | Leaderboard             |

### Content

| Method | Path                           | Description             |
|--------|--------------------------------|-------------------------|
| GET    | `/api/v1/learning_paths`       | List learning paths     |
| GET    | `/api/v1/learning_paths/:slug` | Path detail + progress  |
| GET    | `/api/v1/lessons/:hashid`      | Lesson content          |
| PATCH  | `/api/v1/progress`             | Update lesson progress  |
| GET    | `/api/v1/search`               | Full-text search        |
| GET    | `/api/v1/certificates`         | List certificates       |

### Labs

| Method | Path                                   | Description              |
|--------|----------------------------------------|--------------------------|
| POST   | `/api/v1/labs/vpn/setup`               | Generate WireGuard keys  |
| GET    | `/api/v1/labs/vpn/config`              | Download VPN config      |
| GET    | `/api/v1/labs/vpn/status`              | VPN connection status    |
| GET    | `/api/v1/labs/templates`               | Available lab templates  |
| POST   | `/api/v1/labs/sessions`                | Start lab session        |
| GET    | `/api/v1/labs/sessions/active`         | Active session           |
| GET    | `/api/v1/labs/sessions/:id`            | Session detail           |
| POST   | `/api/v1/labs/sessions/:id/extend`     | Extend session time      |
| DELETE | `/api/v1/labs/sessions/:id`            | Terminate session        |

### Rooms (Task-based)

| Method | Path                                       | Description            |
|--------|--------------------------------------------|------------------------|
| GET    | `/api/v1/lessons/:hashid/tasks/progress`   | Room task progress     |
| POST   | `/api/v1/lessons/:hashid/tasks/submit`     | Submit task answer     |

### Quizzes

| Method | Path                                           | Description          |
|--------|------------------------------------------------|----------------------|
| GET    | `/api/v1/quizzes/:hashid`                      | Quiz questions       |
| POST   | `/api/v1/quizzes/:hashid/attempts`             | Submit quiz attempt  |

### Admin

| Method | Path                                   | Description              |
|--------|----------------------------------------|--------------------------|
| GET    | `/api/v1/admin/users`                  | List users               |
| PATCH  | `/api/v1/admin/users/:id`              | Update user role         |
| CRUD   | `/api/v1/admin/lessons`                | Manage lessons           |
| CRUD   | `/api/v1/admin/course_modules`         | Manage modules           |
| CRUD   | `/api/v1/admin/learning_paths`         | Manage learning paths    |
| CRUD   | `/api/v1/admin/lab_templates`          | Manage lab templates     |
| GET    | `/api/v1/admin/lab_sessions`           | List lab sessions        |
| DELETE | `/api/v1/admin/lab_sessions/:id`       | Terminate session        |
| CRUD   | `/api/v1/admin/entitlements`           | Manage entitlements      |
| POST   | `/api/v1/admin/import_runs`            | Trigger content import   |
| GET    | `/api/v1/admin/audit_events`           | Audit log                |

---

## Production Deploy

```bash
cd docker
cp .env.example .env
# Fill in production values
docker compose -f docker-compose.production.yml up -d --build
```

| Domain               | Service                |
|----------------------|------------------------|
| `effront.gg`         | Nuxt frontend (Vercel) |
| `labs.effront.gg`    | Lab server (VPS)       |
