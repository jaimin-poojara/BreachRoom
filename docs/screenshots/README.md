# BreachRoom Screenshots

This directory contains genuine `1440×900` PNG screenshots captured from the **v3 BreachRoom** Flutter Web application running in headless Chromium connected to the live Serverpod Cloud API (`https://breach-room-jaimin.api.serverpod.space`) with PostgreSQL persistence and real-time `watchRoom` streaming.

| File | Resolution | Screen / Scenario Demonstrated |
| --- | --- | --- |
| [`01-homepage.png`](01-homepage.png) | `1440×900` | Landing page hero, navigation bar, CTAs (`HOST WAR-ROOM`, `JOIN WAR-ROOM`), interactive 3D topology preview, and 3-stage "How It Works" strip |
| [`02-room-creation.png`](02-room-creation.png) | `1440×900` | War-Room Staging Lobby (`QMMHQL`) showing join code, copy action, QR join payload, 4-responder roster, 4/4 specialist coverage, and `LAUNCH SIMULATION` |
| [`03-role-selection.png`](03-role-selection.png) | `1440×900` | Interactive Four Specialist Roles explorer with `Firewall Ops` active, detailing inspection telemetry and defensive controls |
| [`04-soc-war-room.png`](04-soc-war-room.png) | `1440×900` | Desktop SOC Command Center during live Wave 1 (`Volumetric DDoS`), showing health bar, wave queue, network topology, team tasks, `EDGE-GW-01` inspector, and SIEM log |
| [`05-network-topology.png`](05-network-topology.png) | `1440×900` | Live Wave 2 (`SQL Injection`) topology transition showing `Gateway & Perimeter` recovered (`HEALTHY`), `Core Database (PG-DATA-04)` selected under attack, and multi-event SIEM/defense timeline |
| [`06-player-console.png`](06-player-console.png) | `1440×900` | `Firewall Ops` responder console (`Marcus`) showing capability brief, amber `AWAITING PREREQUISITE` lock waiting on `Log Forensics`, and active teammate queue |
| [`07-incident-response.png`](07-incident-response.png) | `1440×900` | Final post-incident containment debrief (`THREAT CONTAINED`, `1000 PTS`, `10/10` mitigated, `100%` final health, `Elena` MVP spotlight, responder progress bars, and chronological timeline) |

> **Verification Notes:** No browser DevTools, personal credentials, or synthetic images are present. Secret `hostToken` and `sessionToken` values are stripped server-side by `BreachRoomEngine`.
