# BreachRoom — 60–90 Second Live Demo & Recording Script

> **Status:** Planning & recording guide only. No pre-recorded video file is committed to this repository yet.

This guide is designed for hackathon judges, technical recruiters, and live presentations. Every step maps strictly to verified implemented functionality in **BreachRoom**.

---

## 1. Opening Hook (0:00 – 0:10)

**Screen:** Landing Page (`HomeScreen`, desktop `1440×900` or `1920×1080`)

- **Presenter Action:** Open the application homepage showing the hero headline (*"THE NETWORK IS UNDER ATTACK. YOUR TEAM IS THE DEFENCE."*) and move the cursor slightly over the interactive **3D Topology Preview**, toggling `W1 DDoS` → `W2 SQLi` to highlight the simulated attack path.
- **Spoken Script:**
  > "Most cybersecurity demos are single-player quizzes or static dashboards. Real security incidents aren't solved by one person clicking every button alone. **BreachRoom** turns an audience or engineering squad into a live, coordinated Security Operations Center in under ten seconds."

---

## 2. Brief Explanation of BreachRoom (0:10 – 0:20)

**Screen:** Landing Page Hero + **Four Specialist Roles** section

- **Presenter Action:** Gesture to the two CTAs (`HOST WAR-ROOM` / `JOIN WAR-ROOM`) or briefly switch between two role tabs (`Log Forensics`, `Firewall Ops`).
- **Spoken Script:**
  > "Built with Flutter and Serverpod 4 on PostgreSQL, BreachRoom puts a shared War-Room on the main display while 2 to 8 responders join from their phones or browsers. Each player gets a distinct specialist role and must execute prerequisite defenses in the right order across three real-time attack waves."

---

## 3. Demonstration Sequence (0:20 – 1:15)

### Step A — Create Room & Join via Code / QR (`0:20 – 0:32`)
- **Screens:** `LobbyScreen` (Host on laptop/projector) + Mobile/Secondary browser windows (`Player`)
- **Presenter Action:**
  1. Click **HOST WAR-ROOM** on the laptop (`RoomEndpoint.createRoom`).
  2. Display the 6-character **Room Access Code** and scannable **QR Code**.
  3. On 2+ responder devices (or extra browser windows), scan the QR (`/?code=XXXXXX`) or click **JOIN WAR-ROOM**, enter the 6-character code and callsigns (e.g., `Elena`, `Marcus`).
- **What Audience Sees:** Responders pop into the live roster in real time (`LobbyScreen`), balanced role badges assign automatically (`forensics`, `firewall`, `patch`, `commander`), and the coverage bar updates (`4/4 COVERED` when four players join, or demo-safe unassigned role coverage with 1–3 players).

### Step B — Launch Wave 1 & Live Telemetry (`0:32 – 0:44`)
- **Screen:** `HostWarRoomScreen` (Desktop 3-rail SOC dashboard)
- **Presenter Action:** Click **LAUNCH SIMULATION**.
- **What Audience Sees:**
  - All connected screens transition simultaneously (`watchRoom` stream).
  - Wave `01/03 • VOLUMETRIC DDoS` goes active; **System Integrity** begins ticking down every second while attacks remain unmitigated.
  - **Gateway & Perimeter (`EDGE-GW-01`)** and **API Mesh (`API-CORE-02`)** pulse crimson in the **Live Network Topology** while `SOC SIEM` logs `WAVE 1 INITIATED` in the bottom **Incident Activity Timeline**.

### Step C — Specialist Roles & Cross-Role Dependency Unlock (`0:44 – 1:05`)
- **Screens:** Side-by-side **Host War-Room** + **Firewall Ops Console** + **Log Forensics Console** (`PlayerConsoleScreen`)
- **Presenter Action & Role Explanation:**
  1. Briefly point out the four specialist responsibilities:
     - **Log Forensics** *(Cyan)* — Investigates SYN flood ASNs, SQLi AST sinks, and JA4 proxy fingerprints to unlock downstream teammate actions.
     - **Firewall Ops** *(Crimson)* — Enforces edge BGP blackholes, blocks database C2 port `4444` egress, and enables JA4 tarpit rules.
     - **Patch Engineer** *(Emerald)* — Ships parameterized SQL hotfixes and deprecates vulnerable legacy auth routes (`/auth/v1`).
     - **Incident Commander** *(Amber)* — Routes API burst failover traffic, revokes hijacked admin tokens, and locks Auth MFA.
  2. Show **Firewall Ops** displaying `AWAITING PREREQUISITE` (amber lock waiting on Log Forensics to isolate the botnet signature first).
  3. On **Log Forensics**, tap **ISOLATE BOTNET IP SIGNATURE**.
  4. Immediately show **Firewall Ops** unlock in real time (`DEPLOY EDGE BGP BLACKHOLE`) without refreshing -> tap it -> have **Incident Commander** (or unassigned cover) tap **ROUTE TRAFFIC TO FAILOVER POP**.
  5. Click **Core Database (`PG-DATA-04`)** on the Host Topology as Wave 1 clears and escalates automatically to **Wave 2: SQL Injection**, updating the right-hand **Node Inspector**.

### Step D — Escalation & Containment Debrief (`1:05 – 1:15`)
- **Screen:** `DebriefScreen` (`THREAT CONTAINED`)
- **Presenter Action:** Either complete Wave 2 (SQLi) + Wave 3 (Credential Stuffing) or click **END ROOM** if demonstrating cleanup on a tight clock. Show the shared **THREAT CONTAINED** (or **SYSTEM BREACHED**) banner, **MVP Responder** card, per-responder action breakdown, and chronological **Incident Response Timeline**.

---

## 4. Closing Statement (1:15 – 1:25)

**Screen:** `DebriefScreen` (or back on `HomeScreen` landing page)

- **Spoken Script:**
  > "Every state change—room creation, balanced role assignment, 1-second attack ticks, prerequisite locks, and containment scoring—is enforced server-side in PostgreSQL via Serverpod 4 and streamed live to every connected device. That's **BreachRoom**: one war-room, one coordinated defense, happening together in real time."

---

## 5. Practical Recording Checklist

### Before Recording
- [ ] Verify target environment is running (`serverpod start` locally with Docker/embedded Postgres, or live Cloud URL `https://breach-room-jaimin.serverpod.space/` after deploying latest build).
- [ ] Set primary capture display cleanly to **`1920×1080`** or **`1440×900`** with `100%` browser zoom.
- [ ] Close browser DevTools, bookmark bars, personal notifications, and unrelated tabs.
- [ ] Open 1 main window for **Host War-Room** and 2+ private/incognito or mobile windows for **Responders** (e.g., `Log Forensics` and `Firewall Ops`) pre-positioned cleanly for screen capture or picture-in-picture overlay.
- [ ] Verify **zero secrets or personal tokens** appear on screen (`hostToken` and `sessionToken` are already stripped by `BreachRoomEngine`, and use clean callsigns such as `Elena`, `Marcus`, `Priya`, `Devon`).

### During Recording
- [ ] Wait 1–2 seconds on `HomeScreen` so web fonts (`Space Grotesk`, `JetBrains Mono`) and the `#breach-boot-loader` finish transitioning cleanly.
- [ ] Pause briefly (`~1s`) on each key transition (Lobby QR, locked Firewall card, unlock moment, Host Node Inspector, Debrief timeline) so viewers can read the status shift.
- [ ] Keep audio crisp and stay within **60–90 seconds** total runtime.

### After Recording
- [ ] Confirm smooth playback with no console popups, dropped frames, or clipping on text/badges.
- [ ] Verify the temporary command room was cleanly ended (`THREAT CONTAINED` or `END ROOM`).
- [ ] Only update documentation to link a video after the final recording has been reviewed and published.
