# BreachRoom Architecture

This document describes the verified technical architecture of **BreachRoom**, directly reflecting the implemented packages in `breach_room_server`, `breach_room_client`, and `breach_room_flutter`.

---

## 1. High-Level System Diagram

```mermaid
flowchart LR
    Host["Host Browser / Desktop UI (Flutter Web / Riverpod)"]
    Player["Responder Mobile / Browser UI (Flutter / Riverpod)"]
    ClientPkg["breach_room_client (Generated RPC & WebSocket Stubs)"]
    WebRoute["Serverpod Web Server (FlutterRoute + AppConfigRoute)"]
    RoomEP["RoomEndpoint (create, join, getRoomState, end, watchRoom)"]
    SimEP["SimulationEndpoint (startSimulation, executeMitigation, getDebrief)"]
    Engine["BreachRoomEngine (Per-Room Lock, 1s Tick Timer, Token Sanitizer)"]
    Msg["MessageCentral (session.messages per-room channel)"]
    DB[("PostgreSQL (rooms, participants, attack_events, action_logs)")]

    Host -->|Loads static bundle & /assets/assets/config.json| WebRoute
    Host --> ClientPkg
    Player --> ClientPkg
    ClientPkg <-->|HTTPS RPC & WebSocket Stream| RoomEP
    ClientPkg <-->|HTTPS RPC| SimEP
    RoomEP --> Engine
    SimEP --> Engine
    Engine <-->|LockMode.forUpdate transactions| DB
    Engine -->|postMessage RoomSnapshot| Msg
    Msg -->|watchRoom Stream| RoomEP
```

---

## 2. Flutter Client Architecture (`breach_room_flutter`)

- **Entry & Runtime Config (`lib/client.dart`, `lib/main.dart`):**
  - `initializeClient()` resolves `getServerUrl()` (reading `/assets/assets/config.json` served dynamically by Serverpod's `AppConfigRoute`, `--dart-define=SERVER_URL`, or `http://localhost:8080` fallback) and configures `FlutterConnectivityMonitor`.
  - `BreachRoomApp` wraps the tree in a Riverpod `ProviderScope` and routes declaratively inside `AnimatedSwitcher` (respecting `MediaQuery.disableAnimationsOf(context)`) based on `BreachRoomState`:
    1. `SessionMode.home` or `snapshot == null` → `HomeScreen`
    2. `room.status == 'waiting'` → `LobbyScreen`
    3. `room.status == 'live'` & `SessionMode.host` → `HostWarRoomScreen`
    4. `room.status == 'live'` & `SessionMode.player` → `PlayerConsoleScreen`
    5. `room.status == 'ended'` (`currentWave > 0`) → `DebriefScreen`
- **State Management (`lib/providers/breach_room_provider.dart`):**
  - `BreachRoomController` extends Riverpod `Notifier<BreachRoomState>`.
  - Extracts `?code=XXXXXX` query parameters on Web (`Uri.base.queryParameters['code']`) so QR camera scans pre-fill the room join dialog.
  - Subscribes to `_client.room.watchRoom(code)` and automatically schedules a 1-second reconnect (`getRoomState` + re-subscribe) if a stream drops while the room is not `'ended'`.
- **UI & Interactive Visualizations (`lib/core/theme.dart`, `lib/widgets/`, `lib/screens/`):**
  - `HeroSimulationPreview`: Depth-sorted 3D perspective `CustomPainter` preview with damped pointer parallax, node hit-testing tooltips, click inspection, and simulated Wave 1–3 attack-path toggles.
  - `NetworkTopologyBoard`: Interactive War-Room infrastructure view mapping real `AttackEvent.targetNode` rows (`gateway`, `api`, `auth`, `database`) to live node states (`HEALTHY`, `UNDER ATTACK`, `DEFENDED`, `COMPROMISED`) and driving `NodeTelemetryInspector`.

---

## 3. Serverpod Backend Architecture (`breach_room_server`)

- **Server Bootstrap (`lib/server.dart`):**
  - Initializes `Serverpod(args)`, registers `AppConfigRoute` at `/assets/assets/config.json` (injecting `pod.config.apiServer` so Flutter Web automatically discovers the API domain in Cloud deployments), and serves `web/app/` via `FlutterRoute` when built.
- **Endpoints:**
  - **`RoomEndpoint` (`lib/src/endpoints/room_endpoint.dart`):**
    - `createRoom(session)` → allocates a unique 6-character code, generates a 48-char hex `hostToken` via `Random.secure()`, inserts a `waiting` `Room`, and returns `Room` (including `hostToken` solely to the creator).
    - `joinRoom(session, code, nickname)` → validates room state, capacity (`maxParticipantsPerRoom = 8`), and case-insensitive nickname uniqueness; assigns balanced role (`forensics` → `firewall` → `patch` → `commander`); inserts `Participant` with a secure `sessionToken`; broadcasts updated `RoomSnapshot`; returns `Participant`.
    - `getRoomState(session, code)` → returns sanitized `RoomSnapshot` for initial state or late joiners.
    - `endRoom(session, code, hostToken)` & `resetOrCloseRoom(session, code, hostToken)` → verifies `hostToken` with constant-time comparison (`secureEquals`), marks active attacks `failed`, transitions room to `ended`, stops the room timer, and broadcasts the final snapshot.
    - `watchRoom(session, code)` → opens `session.messages.createStream<RoomSnapshot>('breach_room_<CODE>')` **before** reading initial state from PostgreSQL, yields the initial snapshot, and forwards live updates until `snapshot.room.status == 'ended'`.
  - **`SimulationEndpoint` (`lib/src/endpoints/simulation_endpoint.dart`):**
    - `startSimulation(session, code, hostToken)` → verifies `hostToken`, requires at least 1 participant, updates room to `live` / `currentWave = 1`, seeds Wave 1 `AttackEvent`s, logs `WAVE_1_ALERT`, starts the 1-second tick loop, and broadcasts `RoomSnapshot`.
    - `executeMitigation(session, code, sessionToken, attackEventId)` → validates `sessionToken`, verifies role match (or unassigned-role emergency coverage when `< 4` distinct roles joined), verifies `dependencyEventId` is already `mitigated`, logs blocked attempts (`success: false`) or valid mitigations (`success: true`, `+8` health capped at 100, `+100` score), advances waves (`1 → 2 → 3 → CONTAINED`), and broadcasts `RoomSnapshot`.
    - `getDebrief(session, code)` → computes `DebriefReport` containing sanitized room/participants, `mvpParticipant`, chronological `ActionLog` timeline, and `totalMitigated`.

---

## 4. Real-Time Concurrency & Security Model

```mermaid
sequenceDiagram
    participant F as Forensics Phone
    participant W as Firewall Phone
    participant H as Host War-Room
    participant S as Serverpod Engine & Postgres

    H->>S: watchRoom(code)
    F->>S: watchRoom(code)
    W->>S: watchRoom(code)
    Note over S: Subscribes to MessageCentral BEFORE querying DB
    H->>S: startSimulation(code, hostToken)
    S->>S: Lock roomId, seed Wave 1, start 1s Timer
    S-->>H: RoomSnapshot (Wave 1 active, tokens stripped)
    S-->>F: RoomSnapshot (Wave 1 active)
    S-->>W: RoomSnapshot (Wave 1 active)
    W->>S: executeMitigation(code, wToken, blockEventId)
    S-->>W: BreachRoomException (DEPENDENCY_LOCKED) + ActionLog(success=false)
    F->>S: executeMitigation(code, fToken, traceEventId)
    S->>S: Update traceEvent=mitigated, +8 HP, +100 Score
    S-->>H: RoomSnapshot (traceEvent mitigated, blockEvent unlocked)
    S-->>W: RoomSnapshot (blockEvent now unlocked)
```

### Key Safeguards in `BreachRoomEngine`
1. **Per-Room Mutation Lock (`_withRoomLock`):** Serializes simultaneous player mitigation requests and 1-second background ticks per `roomId` so `systemHealth` and wave transitions cannot suffer lost updates.
2. **Database Row Locking:** DB mutations run inside `session.db.transaction` using `LockMode.forUpdate`.
3. **Background Session Safety:** The 1-second `Timer.periodic` opens and closes an isolated session per tick via `pod.withSession(..., enableLogging: false)` rather than capturing an expired endpoint `Session`.
4. **Token Stripping:** `sanitizeRoom` and `sanitizeParticipants` zero out `hostToken` and `sessionToken` (`''`) in every `RoomSnapshot` and `DebriefReport` sent over `getRoomState`, `watchRoom`, or `getDebrief`.

---

## 5. Database Schema Responsibilities

| Table / Model | File | Key Columns & Purpose |
| --- | --- | --- |
| `rooms` (`Room`) | [room.spy.yaml](../breach_room_server/lib/src/models/room.spy.yaml) | Unique 6-char `code`, `hostToken`, `status` (`waiting`/`live`/`ended`), `currentWave` (`0..3`), `systemHealth` (`0..100`), `containmentScore`, `outcome` (`CONTAINED`/`BREACHED`). |
| `participants` (`Participant`) | [participant.spy.yaml](../breach_room_server/lib/src/models/participant.spy.yaml) | Indexed `roomId`, `nickname`, assigned `role`, `sessionToken`, `actionsTaken`, `joinedAt`. |
| `attack_events` (`AttackEvent`) | [attack_event.spy.yaml](../breach_room_server/lib/src/models/attack_event.spy.yaml) | Indexed `roomId`, `waveNumber`, `targetNode` (`gateway`/`api`/`auth`/`database`), `attackType`, `requiredRole`, `actionLabel`, nullable `dependencyEventId`, `severity`, `status` (`active`/`mitigated`/`failed`). |
| `action_logs` (`ActionLog`) | [action_log.spy.yaml](../breach_room_server/lib/src/models/action_log.spy.yaml) | Indexed `roomId`, `participantId` (`0` for SIEM/Host system events), `participantName`, `role`, `attackEventId`, `actionName`, `success`, `message`, `timestamp`. |
| `RoomSnapshot` (DTO) | [room_snapshot.spy.yaml](../breach_room_server/lib/src/models/room_snapshot.spy.yaml) | Non-table payload combining sanitized `room`, `participants`, `attackEvents`, and newest 50 `recentLogs`. |
| `DebriefReport` (DTO) | [debrief_report.spy.yaml](../breach_room_server/lib/src/models/debrief_report.spy.yaml) | Non-table summary with sanitized `room`, sorted `participants`, `mvpParticipant`, chronological `timeline`, and `totalMitigated`. |
| `BreachRoomException` | [breach_room_exception.spy.yaml](../breach_room_server/lib/src/models/breach_room_exception.spy.yaml) | Serializable exception delivering structured validation/authorization messages to Flutter clients. |
