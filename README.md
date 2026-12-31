<div align="center">

# BreachRoom

**Real-time multiplayer Security Operations Center (SOC) command room & cyberattack defense simulation built with Flutter and Serverpod 4.**

[![Flutter](https://img.shields.io/badge/Flutter-%5E3.44.4-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.12.2-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Serverpod](https://img.shields.io/badge/Serverpod-4.2.0-00D9F5)](https://serverpod.dev)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-State%20%26%20Locks-336791?logo=postgresql&logoColor=white)](https://www.postgresql.org)
[![Riverpod](https://img.shields.io/badge/Riverpod-%5E3.5.0-00A8E8)](https://riverpod.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-00D68F.svg)](LICENSE)

[**GitHub Repository**](https://github.com/jaimin-poojara/BreachRoom) · [**System Architecture**](docs/architecture.md) · [**60–90s Demo Script**](docs/DEMO_SCRIPT.md) · [**Live Trial Demo**](https://breach-room-jaimin.serverpod.space/)

</div>

---

## Project Overview

**BreachRoom** was built for the **LightHouse × Serverpod Hackathon (Track 01: Here, Together)** around a real-time shared-room premise: *many devices, one live operational moment*.

A Host opens the SOC War-Room on a primary display (`HostWarRoomScreen`), generating a 6-character access code and QR join link. Between 2 and 8 responders join from phones or browsers using only a callsign (`RoomEndpoint.joinRoom`), receive balanced SOC specialist positions (`Log Forensics`, `Firewall Ops`, `Patch Engineer`, `Incident Commander`), and coordinate server-enforced prerequisite defenses across three escalating cyberattack waves synchronized over Serverpod streams.

> **Live Trial Hosting Notice:** A live trial backend and earlier frontend deployment are accessible at https://breach-room-jaimin.serverpod.space/. Because that deployment runs on **Serverpod Cloud trial hosting**, it may become unavailable after the trial window expires. The hosted URL currently serves an earlier pre-v3 web bundle pending redeploy approval; the screenshots below capture the current v3 UI running directly against the live Serverpod Cloud API.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Problem Statement](#problem-statement)
- [Screenshots](#screenshots)
- [Key Features](#key-features)
- [Specialist SOC Roles](#specialist-soc-roles)
- [How the Multiplayer Simulation Works](#how-the-multiplayer-simulation-works)
- [Technology Stack](#technology-stack)
- [Architecture Overview](#architecture-overview)
- [Project Structure](#project-structure)
- [Installation & Local Setup](#installation--local-setup)
- [Environment Configuration](#environment-configuration)
- [Database Setup & Migrations](#database-setup--migrations)
- [Testing & Verification](#testing--verification)
- [Demo Preparation](#demo-preparation)
- [Known Limitations](#known-limitations)
- [Future Development Roadmap](#future-development-roadmap)
- [License & Contributing](#license--contributing)

---

## Problem Statement

Most cybersecurity exercises are either solo multiple-choice quizzes or static read-only dashboards. Real incident response depends on sequenced collaboration under time pressure:

1. **Visibility is asymmetric:** Forensic analysts identify intrusion indicators before firewall operators can safely drop offending traffic or patch engineers can remediate vulnerable query sinks.
2. **Every second degrades system integrity:** Unmitigated active threats continuously drain infrastructure health on the server while actions remain locked until prerequisite diagnostics complete.
3. **Zero-friction live room onboarding:** Teams in the same room can launch a session and coordinate across phones and laptops within seconds via code or QR—without account registration overhead.

---

## Screenshots

All screenshots below are genuine `1440×900` captures from the v3 Flutter Web build connected to the Serverpod Cloud backend across active multi-session rooms (`QMMHQL`, `JSFHB3`, `CAJDEA`). See [docs/screenshots/README.md](docs/screenshots/README.md) for capture notes.

### 1. Landing Page & Interactive 3D Network Preview
Interactive perspective topology preview with cursor parallax, click-to-inspect infrastructure nodes, and simulated Wave 1–3 path toggles (`01-homepage.png`).

![BreachRoom Landing Page and 3D Topology Preview](docs/screenshots/01-homepage.png)

### 2. War-Room Creation & Staging Lobby
Host War-Room staging lobby showing the 6-character join code, scannable QR URL (`/?code=XXXXXX`), real-time responder roster, and 4/4 specialist coverage matrix (`02-room-creation.png`).

![BreachRoom War-Room Creation and Staging Lobby](docs/screenshots/02-room-creation.png)

### 3. Specialist SOC Role Explorer
Interactive role exploration panel detailing each discipline's telemetry inspection scope and defensive controls (`03-role-selection.png`).

![BreachRoom Four Specialist SOC Roles](docs/screenshots/03-role-selection.png)

### 4. SOC Command Center — Wave 1 Active
Desktop 3-rail command dashboard with live infrastructure health bar, wave objectives queue, 4-node attack topology, squad coordination feed, node inspector, and SIEM timeline (`04-soc-war-room.png`).

![BreachRoom Desktop SOC War-Room](docs/screenshots/04-soc-war-room.png)

### 5. Interactive Network Topology & Node Telemetry
Live transition during Wave 2 (`SQL Injection`): `Gateway & Perimeter` recovered (`HEALTHY`), `Core Database (PG-DATA-04)` selected under active attack with dependency locks and right-rail inspection (`05-network-topology.png`).

![BreachRoom Network Topology and Node Inspector](docs/screenshots/05-network-topology.png)

### 6. Specialist Player Console & Dependency Locking
Responder action deck for `Firewall Ops`, clearly displaying role capabilities, an amber `AWAITING PREREQUISITE` lock until `Log Forensics` finishes tracing the attack, and teammates' active tasks (`06-player-console.png`).

![BreachRoom Specialist Player Console](docs/screenshots/06-player-console.png)

### 7. Incident Response Containment & Debrief
Post-incident shared summary after clearing all 3 attack waves (`THREAT CONTAINED`, `1000 PTS`, `10/10` mitigated, MVP responder spotlight, team bars, and chronological timeline in `07-incident-response.png`).

![BreachRoom Post-Incident Containment Debrief](docs/screenshots/07-incident-response.png)

---

## Key Features

- **Code & QR Room Onboarding:** Generates unique 6-character codes (`ABCDEFGHJKLMNPQRSTUVWXYZ23456789`) and direct QR join links (`/?code=XXXXXX`) backed by PostgreSQL persistence.
- **Under-1-Second Serverpod Streaming (`watchRoom`):** Subscribes to `session.messages` per-room channels before querying PostgreSQL state so late joiners and reconnecting clients receive an atomic snapshot followed by live updates.
- **3-Wave Scripted Attack Engine:** Escalates automatically across **Volumetric DDoS**, **SQL Injection**, and **Credential Stuffing** as each wave's active `AttackEvent` set clears.
- **Server-Enforced Authorization & Dependency Locks:** `SimulationEndpoint.executeMitigation` verifies responder `sessionToken`, constant-time host token validation (`secureEquals`), role ownership (with demo-safe emergency coverage of unassigned roles when `< 4` players join), and completed `dependencyEventId` prerequisites inside row-locked PostgreSQL transactions (`LockMode.forUpdate`).
- **Token Sanitization:** Broadcast `RoomSnapshot` and `DebriefReport` payloads strip `hostToken` and `sessionToken` server-side before leaving `BreachRoomEngine`.
- **Responsive Cyber-Operations UI:** Desktop-optimized 3-rail Host War-Room alongside a mobile-first responder console and reduced-motion awareness (`MediaQuery.disableAnimationsOf`).

---

## Specialist SOC Roles

When players join a room via `RoomEndpoint.joinRoom`, Serverpod assigns balanced specialist positions following the rotation `forensics` → `firewall` → `patch` → `commander` (up to `maxParticipantsPerRoom = 8`):

| Role | Accent | Inspection Telemetry | Defensive Controls |
| --- | --- | --- | --- |
| **Log Forensics** | Cyan (`#00D9F5`) | SYN flood ASNs, SQLi AST sinks, JA4 proxy token batches | Isolates root indicators to unlock downstream Firewall, Patch, and Commander actions |
| **Firewall Ops** | Crimson (`#FF4565`) | Gateway saturation, DB port `4444` C2 egress, residential proxy swarms | Deploys Edge BGP Blackhole, blocks DB C2 egress port `:4444`, engages JA4 tarpit rule |
| **Patch Engineer** | Emerald (`#00D68F`) | Unparameterized SQL query sinks, vulnerable `/auth/v1` bypasses | Deploys parameterized SQL hotfixes, deprecates legacy auth endpoint routes |
| **Incident Commander** | Amber (`#FFB547`) | API worker burst saturation, privileged admin session hijack | Routes traffic to failover PoP, revokes compromised tokens & locks Auth MFA |

---

## How the Multiplayer Simulation Works

1. **Staging Lobby (`waiting`):** Host calls `RoomEndpoint.createRoom()` (`systemHealth: 100`, `containmentScore: 0`, private `hostToken`). Responders call `RoomEndpoint.joinRoom(code, nickname)` and receive balanced roles plus private `sessionToken`s.
2. **Simulation Launch (`live`, Wave 1):** Host invokes `SimulationEndpoint.startSimulation(code, hostToken)` once at least one responder has joined. `BreachRoomEngine` seeds Wave 1 `AttackEvent` rows and starts a 1-second periodic tick via `Serverpod.withSession(..., enableLogging: false)`.
3. **Real-Time Health Tick & Coordinated Mitigation:** Every second, unmitigated threats drain `1–3` health points (`(totalSeverity / 4).ceil().clamp(1, 3)`). Every valid mitigation heals `+8` health (max `100`), awards `+100` `containmentScore`, logs an `ActionLog`, and broadcasts an updated `RoomSnapshot`. Attempting a locked prerequisite logs a failed `ActionLog` and returns `BreachRoomException`.
4. **Wave Escalation & Outcome (`ended`):**
   - **Wave 1 — Volumetric DDoS (`gateway`, `api`):** `Forensics` trace → unlocks `Firewall` BGP blackhole; `Commander` burst failover.
   - **Wave 2 — SQL Injection (`api`, `database`):** `Forensics` AST sink trace → unlocks `Patch` parameterized hotfix & `Firewall` DB egress `:4444` block.
   - **Wave 3 — Credential Stuffing (`auth`, `api`, `gateway`):** `Forensics` JA4 token correlation → unlocks `Commander` MFA lock & `Firewall` JA4 tarpit; `Patch` deprecates legacy `/auth/v1`.
   - Clearing Wave 3 sets `outcome = 'CONTAINED'`. Reaching `0` health sets `outcome = 'BREACHED'`. `SimulationEndpoint.getDebrief(code)` computes total mitigated threats, MVP responder, and chronological `ActionLog` timeline.

---

## Technology Stack

- **Frontend:** Flutter (`^3.44.4` SDK constraint), Dart (`^3.12.2`), Riverpod (`^3.5.0`), `qr_flutter` (`^4.1.0`), `google_fonts` (`^8.1.0` — Space Grotesk, Inter, JetBrains Mono)
- **Backend & Real-Time Engine:** Serverpod `4.2.0`, `serverpod_cloud_storage` `4.2.0`, `serverpod_auth_idp_server` `4.2.0`
- **Database:** PostgreSQL (Serverpod managed PostgreSQL in Cloud, embedded PostgreSQL or Docker locally)
- **CI & Tooling:** GitHub Actions (`.github/workflows/analyze.yml`, `format.yml`, `tests.yml`, `deploy.yml`)

---

## Architecture Overview

```text
Flutter Web / Mobile Client (Riverpod Notifier)
   │
   ├── HTTPS RPC (createRoom, joinRoom, getRoomState, startSimulation, executeMitigation, getDebrief)
   └── WebSocket Stream (watchRoom)
          │
          ▼
Serverpod 4 Backend (RoomEndpoint, SimulationEndpoint)
          │
          ├── BreachRoomEngine (Per-room async lock + 1s periodic tick + token sanitizer)
          ├── MessageCentral (session.messages channel `breach_room_<CODE>`)
          └── PostgreSQL ORM (rooms, participants, attack_events, action_logs)
```

For full component Mermaid diagrams, concurrency locking rules, and table schemas, see [docs/architecture.md](docs/architecture.md).

---

## Project Structure

```text
breach_room/
├── .github/workflows/                 # CI workflows (analyze, format, tests, deploy)
├── breach_room_server/                # Serverpod 4 backend, ORM models, migrations, web host
│   ├── config/                        # development, staging, production, test YAML configs
│   ├── lib/
│   │   ├── server.dart                # Serverpod bootstrap, AppConfigRoute & FlutterRoute
│   │   └── src/
│   │       ├── endpoints/             # RoomEndpoint & SimulationEndpoint
│   │       ├── generated/             # Auto-generated Serverpod code (do not hand-edit)
│   │       ├── models/                # .spy.yaml models, DTOs & BreachRoomException
│   │       └── services/              # BreachRoomEngine simulation & locking engine
│   ├── migrations/                    # Generated PostgreSQL schema migrations
│   ├── test/
│   │   ├── unit/                      # Pure-Dart engine helper unit tests
│   │   └── integration/               # Serverpod endpoint integration tests
│   ├── .env.example                   # Safe Docker Compose placeholder template
│   ├── docker-compose.yaml            # Parameterized local Postgres & Redis definitions
│   └── scloud.yaml                    # Serverpod Cloud project configuration
├── breach_room_client/                # Auto-generated type-safe Dart RPC client
├── breach_room_flutter/               # Responsive Flutter Web & Mobile frontend
│   ├── lib/
│   │   ├── core/theme.dart            # C+F SOC design system, typography & role metadata
│   │   ├── providers/                 # Riverpod controller & auto-reconnect stream logic
│   │   ├── screens/                   # Home, Lobby, HostWarRoom, PlayerConsole, Debrief
│   │   └── widgets/                   # 3D Hero Preview, Live Topology Board, Cyber Widgets
│   ├── test/widget_test.dart          # Responsive desktop, tablet & mobile widget tests
│   └── web/                           # Web shell, boot splash & PWA manifest
├── docs/
│   ├── DEMO_SCRIPT.md                 # 60–90s live presentation & recording checklist
│   ├── architecture.md                # Technical architecture & Mermaid diagrams
│   └── screenshots/                   # Genuine 1440×900 PNG screenshots & manifest
├── LICENSE                            # MIT License
├── pubspec.yaml                       # Dart workspace definition
└── README.md
```

---

## Installation & Local Setup

### Requirements
- **Flutter SDK** (`^3.44.4`) & **Dart SDK** (`^3.12.2`)
- **Serverpod CLI** (`4.2.0`): `dart install serverpod_cli@4.2.0`
- **Database:** Serverpod embedded PostgreSQL **or** Docker Desktop (`breach_room_server/docker-compose.yaml`)
- **Chrome** (for running Flutter Web locally)

### 1. Install Dependencies & Generate Client
```bash
git clone https://github.com/jaimin-poojara/BreachRoom.git
cd BreachRoom
flutter pub get

cd breach_room_server
serverpod generate
```

### 2. Run the Backend
**Option A — Embedded PostgreSQL (`serverpod start`):**
```bash
cd breach_room_server
serverpod start
```

**Option B — Docker PostgreSQL + Manual Server:**
```bash
cd breach_room_server
docker compose up -d postgres
dart run bin/main.dart --apply-migrations
```

### 3. Run or Build the Flutter Frontend
```bash
cd breach_room_flutter
flutter run -d chrome

# Override API endpoint for LAN/two-device testing:
flutter run -d chrome --dart-define=SERVER_URL=http://<YOUR_LAN_IP>:8080/

# Production web bundle served at / by Serverpod:
flutter build web --base-href /
```

---

## Environment Configuration

Never commit secrets or `breach_room_server/config/passwords.yaml`.

- **Local Docker Compose:** Copy `breach_room_server/.env.example` to `breach_room_server/.env`:
  ```env
  POSTGRES_PASSWORD=replace_with_local_postgres_password
  REDIS_PASSWORD=replace_with_local_redis_password
  ```
- **Serverpod Runtime Passwords:** Local runtime secrets belong in `breach_room_server/config/passwords.yaml` (gitignored and `.scloudignore`d). On Serverpod Cloud, set secrets via CLI:
  ```bash
  serverpod cloud password set <key> <value>
  ```
- **Client Runtime URL:** `breach_room_flutter/lib/client.dart` loads `assets/config.json` (served dynamically in Serverpod Web via `AppConfigRoute` from `pod.config.apiServer`), `--dart-define=SERVER_URL`, or falls back to `http://localhost:8080/`.

---

## Database Setup & Migrations

PostgreSQL schema migrations live under `breach_room_server/migrations/` and create four application tables:
- `rooms` (`code` unique index)
- `participants` (`roomId` indexed)
- `attack_events` (`roomId` indexed)
- `action_logs` (`roomId` indexed)

```bash
cd breach_room_server
serverpod create-migration
dart run bin/main.dart --apply-migrations
```

---

## Testing & Verification

```bash
# Static analysis across all 3 packages
cd breach_room_server && dart analyze --fatal-infos
cd ../breach_room_client && dart analyze --fatal-infos
cd ../breach_room_flutter && flutter analyze --fatal-infos

# Code formatting check on server
cd ../breach_room_server && dart format --output=none --set-exit-if-changed .

# Pure-Dart backend unit tests
dart test test/unit/breach_room_unit_test.dart

# PostgreSQL integration tests (requires Linux CI, Docker Postgres, or unblocked embedded Postgres)
dart test test/integration/breach_room_endpoint_test.dart

# Flutter widget tests & production web build
cd ../breach_room_flutter
flutter test
flutter build web --base-href /
```

### Observed Verification Status (Current Local Workstation)
- **Passing:** `dart analyze --fatal-infos` (`breach_room_server` & `breach_room_client`), `flutter analyze --fatal-infos` (`breach_room_flutter`), `dart format --output=none --set-exit-if-changed .` (`breach_room_server`), `dart test test/unit/breach_room_unit_test.dart` (`3/3 passed`), and `flutter build web --base-href /` (`Built build\web`, Wasm dry run succeeded).
- **Live End-to-End Flow Verified:** Multi-tab Chromium (`1440×900`) run with the current local web bundle connected to `https://breach-room-jaimin.api.serverpod.space` completed room creation, 4-role squad join, Wave 1 → 2 → 3 progression, prerequisite locking/unlocking, node inspection, and `THREAT CONTAINED` debrief (`10/10` mitigated).
- **Blocked by Windows Application Control Locally:** Unsigned embedded PostgreSQL `initdb.exe` (preventing local `breach_room_endpoint_test.dart` and `serverpod start` without external Postgres) and `flutter_tester.exe` (blocking desktop `widget_test.dart`). Running `flutter test --platform chrome` timed out without completing in the headless Windows environment. These suites run natively on `ubuntu-latest` in GitHub Actions (`.github/workflows/tests.yml`).

---

## Demo Preparation

A structured **60–90-second live demonstration script** and pre-recording checklist is available in [docs/DEMO_SCRIPT.md](docs/DEMO_SCRIPT.md). *(No pre-recorded video file is committed to the repository yet.)*

---

## Known Limitations

- **Single-Instance Simulation Timers:** Active 1-second attack ticks (`_activeTimers`) and per-room async locks (`_roomLocks`) execute in process memory inside `BreachRoomEngine`, with `redis.enabled: false` (`MessageScope.auto`) in YAML defaults. Multi-replica horizontal scaling would require enabling Redis pub/sub (`MessageScope.global`) and externalized timer scheduling.
- **In-Memory Session Credentials:** `hostToken` and `sessionToken` live in client Riverpod state; refreshing the browser tab resets the client to `HomeScreen` rather than restoring an active host/player session from persistent browser storage.
- **Temporary Live Demo Deployment:** https://breach-room-jaimin.serverpod.space/ is hosted on a temporary Serverpod Cloud trial and may become unavailable when the trial ends; it currently hosts the earlier pre-v3 web frontend until a redeploy is approved.
- **Unused Template Boilerplate:** Default `serverpod create` greeting/auth scaffolding (`greetings/`, `sign_in_screen.dart`, `email_idp_endpoint.dart`) remains in the codebase outside the BreachRoom runtime flow.

---

## Future Development Roadmap

- Persist `hostToken` and `sessionToken` in browser `sessionStorage` for seamless tab-refresh recovery.
- Enable Redis messaging and Serverpod `FutureCall` persistence for horizontal multi-instance scaling.
- Add selectable incident scenarios (e.g., Ransomware Lateral Movement, Supply-Chain CI Compromise) beyond the initial 3-wave script.
- Expand CI workflows (`.github/workflows/`) to analyze, format-check, and run `flutter test` across `breach_room_client` and `breach_room_flutter`.
- Record and publish a 60–90s video walkthrough following [docs/DEMO_SCRIPT.md](docs/DEMO_SCRIPT.md).

---

## License & Contributing

- **License:** Released under the [MIT License](LICENSE) (`Copyright (c) 2026 Jaimin Poojara`).
- **Contributing:**
  1. Never edit auto-generated code in `breach_room_server/lib/src/generated/` or `breach_room_client/lib/src/protocol/`.
  2. Never commit `config/passwords.yaml`, `.env`, private keys, or credentials.
  3. Run `serverpod generate`, `serverpod create-migration` (if modifying `.spy.yaml` tables), `dart analyze --fatal-infos`, and `flutter analyze --fatal-infos` before submitting changes.
