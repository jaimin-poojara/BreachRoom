# BreachRoom

**A real-time multiplayer cybersecurity incident response and Security Operations Center (SOC) simulation platform built with Flutter and Serverpod 4.**

BreachRoom brings 2–8 responders into a single shared cyber war-room. A Host launches the simulation on a main display (showing an interactive network topology, attack-wave telemetry, and live incident timeline), while responders join from phones or browsers with a 6-character code or QR link, receive balanced SOC specialist roles, and coordinate prerequisite defenses across three escalating cyberattack waves.

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Problem Statement](#problem-statement)
3. [Key Features](#key-features)
4. [Specialist SOC Roles](#specialist-soc-roles)
5. [How the Multiplayer Simulation Works](#how-the-multiplayer-simulation-works)
6. [Technology Stack](#technology-stack)
7. [System Architecture](#system-architecture)
8. [Project Structure](#project-structure)
9. [Installation Requirements](#installation-requirements)
10. [Local Setup Instructions](#local-setup-instructions)
11. [Environment Variable Configuration](#environment-variable-configuration)
12. [Database Setup & Migrations](#database-setup--migrations)
13. [Running the Backend](#running-the-backend)
14. [Running the Flutter Frontend](#running-the-flutter-frontend)
15. [Testing Instructions](#testing-instructions)
16. [Screenshots & Live Demo](#screenshots--live-demo)
17. [Known Limitations](#known-limitations)
18. [Future Improvements](#future-improvements)
19. [License & Contributing](#license--contributing)

---

## Project Overview

BreachRoom was built for the **LightHouse × Serverpod Hackathon (Track 01: Here, Together)** around a core multiplayer premise: **many devices, one shared real-time operational moment**. Rather than treating incident response as a solo quiz or static dashboard, BreachRoom splits visibility and defensive controls across four asymmetric SOC roles and enforces server-verified collaboration in PostgreSQL.

---

## Problem Statement

Most cybersecurity learning tools and hackathon dashboards are single-player, static, or lack real-time cross-role coordination. In real Security Operations Centers, an outage or breach cannot be resolved by one person clicking every button alone:

- **Forensics** must trace and isolate indicators before **Firewall Ops** or **Patch Engineers** can safely act.
- **Incident Commanders** must coordinate failover and credential lockouts while infrastructure health degrades in real time.

BreachRoom models this operational interdependence inside an approachable, fast-paced multiplayer session that runs in browsers and mobile apps.

---

## Key Features

- **Frictionless Room Creation & QR/Code Join:** Host creates a room with a unique 6-character alphanumeric code (`ABCDEFGHJKLMNPQRSTUVWXYZ23456789`, omitting ambiguous characters) and a scannable QR join URL (`?code=XXXXXX`).
- **Real-Time Serverpod Streaming (`watchRoom`):** Subscribes to `session.messages` before loading initial PostgreSQL state so late joiners and reconnecting clients reconstruct exact room state without missed updates.
- **3-Wave Scripted Attack Engine:**
  - **Wave 1 — Volumetric DDoS (`ddos`):** SYN flood fingerprinting, ingress edge BGP blackhole, and API burst failover.
  - **Wave 2 — SQL Injection (`sqli`):** Union-based SQLi AST sink trace, parameterized query hotfix, and database outbound C2 port `4444` egress block.
  - **Wave 3 — Credential Stuffing (`credential_stuffing`):** Session token replay correlation, admin session revocation & MFA lock, legacy `/auth/v1` deprecation, and residential proxy JA4 tarpit.
- **Server-Side Authorization & Dependency Locking:** `SimulationEndpoint.executeMitigation` verifies participant `sessionToken`, specialist role ownership (with demo-safe coverage of unassigned roles when `< 4` players join), and upstream `dependencyEventId` completion inside locked PostgreSQL transactions.
- **Enterprise SOC War-Room & Mobile Responder UI:**
  - Desktop/Stage **Host War-Room** (`HostWarRoomScreen`) with top telemetry bar, wave & objectives rail, interactive 4-node **Network Topology** inspector, team coordination panel, and categorized bottom **Incident Activity Timeline**.
  - Mobile-first **Responder Console** (`PlayerConsoleScreen`) with role capability brief, severity badges, dependency lock banners, expandable squad activity feed, and thumb-friendly mitigation controls.
  - **Landing Page (`HomeScreen`)** featuring an interactive 3D depth-projected network simulation preview (`HeroSimulationPreview`), 3-stage workflow story, interactive role explorer, and focused join modal.
  - **Post-Incident Debrief (`DebriefScreen`)** displaying `THREAT CONTAINED` or `SYSTEM BREACHED`, final score, MVP responder, per-player contribution bars, and chronological timeline.

---

## Specialist SOC Roles

When responders join via `RoomEndpoint.joinRoom`, Serverpod assigns the least-represented role following the rotation `forensics` → `firewall` → `patch` → `commander`:

| Role | Accent | Primary Scope | Real Simulation Responsibilities |
| --- | --- | --- | --- |
| **Log Forensics** | Cyan (`#00D9F5`) | Evidence & signature triage | Isolates botnet IP/ASN signatures, pinpoints SQLi AST sinks, and correlates JA4 proxy token batches to unlock teammate actions. |
| **Firewall Ops** | Crimson (`#FF4565`) | Perimeter & egress defense | Deploys edge BGP blackholes, severs database C2 egress tunnels on port `4444`, and engages JA4 tarpit rules. |
| **Patch Engineer** | Emerald (`#00D68F`) | Code & endpoint hardening | Applies parameterized database query hotfixes and deprecates vulnerable legacy authentication routes. |
| **Incident Commander** | Amber (`#FFB547`) | Failover & incident command | Routes burst API traffic to failover PoPs, revokes compromised admin refresh tokens, and enforces MFA locks. |

---

## How the Multiplayer Simulation Works

1. **Staging Lobby (`waiting`):** Host calls `RoomEndpoint.createRoom` and receives a `Room` with a private `hostToken`. Responders join with `RoomEndpoint.joinRoom(code, nickname)` and receive a private `sessionToken` and balanced role. Broadcast `RoomSnapshot` payloads strip both tokens (`''`) before leaving the server.
2. **Wave Launch (`live`):** Host invokes `SimulationEndpoint.startSimulation(code, hostToken)`. The server seeds Wave 1 `AttackEvent` rows, sets `systemHealth = 100`, and starts a 1-second server-side periodic timer (`Serverpod.withSession`).
3. **Health Tick & Mitigation Loop:** Every second, active unmitigated attacks drain `systemHealth` by `1–3` points based on total active severity. Each valid mitigation restores `+8` health (capped at `100`), adds `+100` `containmentScore`, logs an `ActionLog`, and broadcasts a fresh `RoomSnapshot` to all subscribers.
4. **Resolution (`ended`):** Clearing all Wave 3 events sets `outcome = 'CONTAINED'`. If `systemHealth` reaches `0`, remaining active events are marked `failed` and `outcome = 'BREACHED'`. `SimulationEndpoint.getDebrief(code)` computes the MVP responder and chronological `ActionLog` timeline.

---

## Technology Stack

- **Frontend:** Flutter (`^3.44.4` constraint; built locally with Flutter `3.50.4`), Dart (`^3.12.2` constraint; Dart `3.14.4`), Riverpod `3.5.0` (`flutter_riverpod`), `qr_flutter` `4.1.0`, `google_fonts` (`Space Grotesk`, `Inter`, `JetBrains Mono`)
- **Backend & Real-Time Engine:** Serverpod `4.2.0`, `serverpod_cloud_storage`, `serverpod_auth_idp_server` (template scaffolding)
- **Database:** PostgreSQL (Serverpod managed PostgreSQL in Cloud / embedded PostgreSQL or Docker locally)
- **Testing & Tooling:** `test`, `serverpod_test`, `flutter_test`, GitHub Actions workflows (`.github/workflows/`)

---

## System Architecture

```text
Flutter Web / Mobile Client (Riverpod Notifier)
   │
   ├── HTTPS RPC (createRoom, joinRoom, startSimulation, executeMitigation, getDebrief)
   └── WebSocket Stream (watchRoom)
          │
          ▼
Serverpod 4 Backend (RoomEndpoint, SimulationEndpoint)
          │
          ├── BreachRoomEngine (per-room async lock + 1s periodic tick)
          ├── MessageCentral (session.messages pub/sub channel per room code)
          └── PostgreSQL ORM (rooms, participants, attack_events, action_logs)
```

For full component diagrams, sequence flows, and database schema documentation, see [docs/architecture.md](docs/architecture.md).

---

## Project Structure

```text
breach_room/
├── .github/workflows/                 # CI workflows (analyze, format, tests, deploy)
├── breach_room_server/                # Serverpod 4 backend, ORM models, migrations, web host
│   ├── config/                        # development, staging, production, test YAML configs
│   ├── lib/
│   │   ├── server.dart                # Serverpod bootstrap & Flutter Web route config
│   │   └── src/
│   │       ├── endpoints/             # RoomEndpoint & SimulationEndpoint
│   │       ├── generated/             # Auto-generated Serverpod server code (do not edit)
│   │       ├── models/                # .spy.yaml models, DTOs & BreachRoomException
│   │       └── services/              # BreachRoomEngine simulation & locking engine
│   ├── migrations/                    # Generated PostgreSQL migrations
│   ├── test/
│   │   ├── unit/                      # Pure-Dart unit tests
│   │   └── integration/               # Serverpod endpoint integration tests
│   ├── .env.example                   # Safe Docker Compose placeholder template
│   ├── docker-compose.yaml            # Local Postgres & Redis service definitions
│   └── scloud.yaml                    # Serverpod Cloud project configuration
├── breach_room_client/                # Auto-generated type-safe Dart client package
├── breach_room_flutter/               # Responsive Flutter Web & Mobile client
│   ├── lib/
│   │   ├── core/theme.dart            # C+F SOC design tokens, typography & role metadata
│   │   ├── providers/                 # Riverpod controller & stream reconnection logic
│   │   ├── screens/                   # Home, Lobby, HostWarRoom, PlayerConsole, Debrief
│   │   └── widgets/                   # 3D Hero Preview, Network Topology, Tactical Widgets
│   ├── test/widget_test.dart          # Widget & responsive viewport tests
│   └── web/                           # Web shell, dark boot splash & PWA manifest
├── docs/
│   ├── architecture.md                # Detailed architecture & Mermaid diagrams
│   └── screenshots/                   # Genuine application screenshot directory
├── AGENTS.md                          # Agent development checklist
├── pubspec.yaml                       # Dart workspace definition
└── README.md
```

---

## Installation Requirements

- **Flutter SDK** (`^3.44.4`, tested with `3.50.4`) & **Dart SDK** (`^3.12.2`, tested with `3.14.4`)
- **Serverpod CLI** (`4.2.0`): `dart pub global activate serverpod_cli` (or `dart install serverpod_cli`)
- **Database:** Embedded PostgreSQL (bundled by Serverpod 4) **or** Docker Desktop (`docker-compose.yaml`)
- **Chrome** (optional, for running the Flutter Web client locally)

---

## Local Setup Instructions

```bash
# 1. Fetch Dart/Flutter workspace dependencies
cd breach_room
flutter pub get

# 2. Generate Serverpod client & server serialization code (if models changed)
cd breach_room_server
serverpod generate
```

---

## Environment Variable Configuration

Never commit secrets or `breach_room_server/config/passwords.yaml`.

- **Local Docker Compose (optional):** Copy `breach_room_server/.env.example` to `breach_room_server/.env` and customize values:
  ```env
  POSTGRES_PASSWORD=replace_with_local_postgres_password
  REDIS_PASSWORD=replace_with_local_redis_password
  ```
- **Serverpod Runtime Passwords:** Local development passwords live in `breach_room_server/config/passwords.yaml` (gitignored and `.scloudignore`d). For Serverpod Cloud, set secrets with:
  ```bash
  serverpod cloud password set <key> <value>
  ```
- **Flutter Server URL Override:** By default, `breach_room_flutter/lib/client.dart` reads `assets/config.json` (or Serverpod's dynamic `/assets/assets/config.json` route in production). Override locally for LAN/device testing with:
  ```bash
  flutter run -d chrome --dart-define=SERVER_URL=http://<YOUR_LAN_IP>:8080/
  ```

---

## Database Setup & Migrations

PostgreSQL migrations live in `breach_room_server/migrations/`.

```bash
# Create a new migration after changing any .spy.yaml table model
cd breach_room_server
serverpod create-migration

# Apply pending migrations on startup
dart run bin/main.dart --apply-migrations
```

Tables created in PostgreSQL:
- `rooms` (`code` unique index)
- `participants` (`roomId` indexed)
- `attack_events` (`roomId` indexed)
- `action_logs` (`roomId` indexed)

---

## Running the Backend

**Option A — Serverpod CLI (embedded PostgreSQL + migrations):**
```bash
cd breach_room_server
serverpod start
```

**Option B — Manual Dart Server + Docker Postgres:**
```bash
cd breach_room_server
docker compose up -d postgres
dart run bin/main.dart --apply-migrations
```

> **Windows Note:** If Windows Smart App Control blocks Serverpod's unsigned embedded PostgreSQL binary (`initdb.exe`), use Docker Desktop (`Option B` after removing `database.dataPath` locally) or run tests in Linux/CI.

---

## Running the Flutter Frontend

```bash
cd breach_room_flutter
flutter run -d chrome
```

To build the production web bundle (served at `/` by `breach_room_server/lib/server.dart`):

```bash
cd breach_room_flutter
flutter build web --base-href /
```

---

## Testing Instructions

```bash
# Static analysis across all 3 packages (verified locally: 0 issues)
cd breach_room_server && dart analyze --fatal-infos
cd ../breach_room_client && dart analyze --fatal-infos
cd ../breach_room_flutter && flutter analyze --fatal-infos

# Backend pure-Dart unit tests (verified locally: 3/3 passed)
cd ../breach_room_server
dart test test/unit/breach_room_unit_test.dart

# Backend PostgreSQL integration tests (runs on Linux / CI; requires embedded Postgres or Docker)
dart test test/integration/breach_room_endpoint_test.dart

# Flutter widget tests & production web build
cd ../breach_room_flutter
flutter test
flutter build web --base-href /
```

### Verification Status Summary (Current Local Environment)
- **Verified Passing:** `dart analyze --fatal-infos` (server & client), `flutter analyze --fatal-infos`, `dart test test/unit/breach_room_unit_test.dart` (`3/3`), and `flutter build web --base-href /` (`Built build\web`, `Wasm dry run succeeded`).
- **Environment-Blocked Locally on Windows 11:** Embedded PostgreSQL `initdb.exe` (server integration tests / local `serverpod start`) and `flutter_tester.exe` (desktop Flutter widget runner) are blocked on this workstation by Windows Application Control policy.

---

## Screenshots & Live Demo

- **Live Trial Demo:** https://breach-room-jaimin.serverpod.space/
  > **Note:** The Serverpod Cloud deployment above is currently **trial-hosted** and may become unavailable after the Serverpod Cloud trial ends. The deployed site may also reflect the earlier live build until a redeploy of the latest local frontend is approved.
- **Screenshots Directory:** See [docs/screenshots/README.md](docs/screenshots/README.md) for the screenshot checklist (`docs/screenshots/`). Fresh captures of the redesigned v3 interface will be added after full browser QA completion.

---

## Known Limitations

- **Single-Instance Simulation State:** Active 1-second attack-wave timers (`_activeTimers`) and per-room async locks (`_roomLocks`) run in server memory (`BreachRoomEngine`), and `config/production.yaml` / `development.yaml` keep `redis.enabled: false` (`MessageScope.auto`). Multi-instance horizontal scaling would require enabling Redis and externalizing timer orchestration.
- **Ephemeral Client Tokens:** `hostToken` and `sessionToken` live in Riverpod client memory; refreshing the browser tab exits the active room session instead of restoring host/player credentials from browser storage.
- **Windows Host Policy Restrictions:** On Windows machines with strict Smart App Control, unsigned embedded PostgreSQL binaries (`initdb.exe`) and `flutter_tester.exe` are blocked unless Docker/external Postgres or Linux CI is used.
- **Pending v3 End-to-End Runtime QA:** The latest v3 frontend redesign passes static analysis and `flutter build web`, while interactive v3 browser QA and two-device live multiplayer verification on v3 are pending final browser/deployment verification.

---

## Future Improvements

- Persist `hostToken` / `sessionToken` in browser `sessionStorage` to support seamless page-refresh recovery.
- Enable Redis (`MessageScope.global`) and Serverpod `FutureCall` scheduling for multi-replica simulation resilience.
- Add scenario packs (e.g., Ransomware Lateral Movement, Supply-Chain CI Compromise) beyond the initial 3-wave script.
- Expand CI workflows (`.github/workflows/analyze.yml` and `format.yml`) to check `breach_room_client` and `breach_room_flutter` alongside `breach_room_server`.
- Capture and embed final v3 desktop and mobile screenshots in `docs/screenshots/`.

---

## License & Contributing

- **License:** Released under the [MIT License](LICENSE).
- **Contributing:**
  1. Never edit auto-generated directories (`breach_room_server/lib/src/generated/`, `breach_room_client/lib/src/protocol/`).
  2. Never commit `config/passwords.yaml`, `.env`, or API keys.
  3. Run `serverpod generate`, `serverpod create-migration` (when changing `.spy.yaml` tables), `dart analyze --fatal-infos`, and `flutter analyze --fatal-infos` before opening a pull request.
