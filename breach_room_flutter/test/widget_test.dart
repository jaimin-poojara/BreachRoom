import 'package:breach_room/main.dart';
import 'package:breach_room/providers/breach_room_provider.dart';
import 'package:breach_room_client/breach_room_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestBreachRoomController extends BreachRoomController {
  final BreachRoomState initialState;

  _TestBreachRoomController(this.initialState);

  @override
  BreachRoomState build() => initialState;
}

void main() {
  testWidgets(
    'HomeScreen renders 3D network hero, interactive role explorer, and join modal',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            breachRoomProvider.overrideWith(
              () => _TestBreachRoomController(const BreachRoomState()),
            ),
          ],
          child: const BreachRoomApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('BREACHROOM'), findsOneWidget);
      expect(
        find.text('THE NETWORK IS UNDER ATTACK.\nYOUR TEAM IS THE DEFENCE.'),
        findsOneWidget,
      );
      expect(find.text('3D TOPOLOGY PREVIEW'), findsOneWidget);
      expect(find.text('HOST WAR-ROOM'), findsNWidgets(2));

      // Interactive 3D preview wave selector
      await tester.tap(find.text('W2 SQLi'));
      await tester.pump(const Duration(milliseconds: 220));
      expect(find.text('PATH: GW -> API -> DB'), findsOneWidget);

      // Interactive Tactical Role Explorer
      await tester.tap(find.text('FIREWALL OPS'));
      await tester.pump(const Duration(milliseconds: 240));
      expect(find.text('Firewall Ops'), findsOneWidget);
      expect(
        find.textContaining('Deploys BGP blackholes'),
        findsOneWidget,
      );

      // Focused Join War-Room Modal
      await tester.tap(find.text('JOIN WAR-ROOM').first);
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('JOIN COMMAND ROOM'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'ab-c123');
      await tester.pump();
      expect(find.text('ABC123'), findsOneWidget);
    },
  );

  testWidgets(
    'LobbyScreen renders code, QR, coverage matrix, and Host launch',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final room = Room(
        id: 1,
        code: 'HACK42',
        hostToken: 'secret-host',
        status: 'waiting',
        currentWave: 0,
        systemHealth: 100,
        containmentScore: 0,
        createdAt: DateTime.now().toUtc(),
      );
      final p1 = Participant(
        id: 10,
        roomId: 1,
        nickname: 'Nora',
        role: 'forensics',
        sessionToken: '',
        actionsTaken: 0,
        joinedAt: DateTime.now().toUtc(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            breachRoomProvider.overrideWith(
              () => _TestBreachRoomController(
                BreachRoomState(
                  mode: SessionMode.host,
                  roomCode: 'HACK42',
                  hostToken: 'secret-host',
                  snapshot: RoomSnapshot(
                    room: room,
                    participants: [p1],
                    attackEvents: [],
                    recentLogs: [],
                  ),
                  streamState: StreamConnectionState.connected,
                ),
              ),
            ),
          ],
          child: const BreachRoomApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('HACK42'), findsOneWidget);
      expect(find.text('Nora'), findsOneWidget);
      expect(find.text('1/4 COVERED'), findsOneWidget);
      expect(find.text('LAUNCH SIMULATION'), findsOneWidget);
    },
  );

  testWidgets(
    'PlayerConsoleScreen shows capability brief and locked dependency on mobile',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final room = Room(
        id: 1,
        code: 'HACK42',
        hostToken: '',
        status: 'live',
        currentWave: 1,
        systemHealth: 92,
        containmentScore: 0,
        createdAt: DateTime.now().toUtc(),
      );
      final forensicsPlayer = Participant(
        id: 10,
        roomId: 1,
        nickname: 'Alice',
        role: 'forensics',
        sessionToken: 'tok-1',
        actionsTaken: 0,
        joinedAt: DateTime.now().toUtc(),
      );
      final firewallPlayer = Participant(
        id: 11,
        roomId: 1,
        nickname: 'Bob',
        role: 'firewall',
        sessionToken: '',
        actionsTaken: 0,
        joinedAt: DateTime.now().toUtc(),
      );

      final traceEvent = AttackEvent(
        id: 100,
        roomId: 1,
        waveNumber: 1,
        targetNode: 'gateway',
        attackType: 'ddos',
        title: 'SYN Flood Fingerprinting',
        description: 'Trace botnet ASN.',
        requiredRole: 'forensics',
        actionLabel: 'Isolate Botnet IP Signature',
        severity: 3,
        status: 'active',
        createdAt: DateTime.now().toUtc(),
      );
      final blockEvent = AttackEvent(
        id: 101,
        roomId: 1,
        waveNumber: 1,
        targetNode: 'gateway',
        attackType: 'ddos',
        title: 'Ingress Edge Rate-Limit Breach',
        description: 'Drop botnet packets.',
        requiredRole: 'firewall',
        actionLabel: 'Deploy Edge BGP Blackhole',
        dependencyEventId: 100,
        severity: 4,
        status: 'active',
        createdAt: DateTime.now().toUtc(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            breachRoomProvider.overrideWith(
              () => _TestBreachRoomController(
                BreachRoomState(
                  mode: SessionMode.player,
                  roomCode: 'HACK42',
                  participant: firewallPlayer.copyWith(sessionToken: 'tok-2'),
                  snapshot: RoomSnapshot(
                    room: room,
                    participants: [forensicsPlayer, firewallPlayer],
                    attackEvents: [traceEvent, blockEvent],
                    recentLogs: [],
                  ),
                  streamState: StreamConnectionState.connected,
                ),
              ),
            ),
          ],
          child: const BreachRoomApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('PERIMETER & EGRESS DEFENCE'), findsOneWidget);
      expect(find.text('Ingress Edge Rate-Limit Breach'), findsOneWidget);
      expect(find.text('AWAITING PREREQUISITE'), findsOneWidget);
      expect(find.textContaining('LOCKED'), findsOneWidget);
    },
  );

  testWidgets(
    'HostWarRoomScreen supports interactive node selection & 3-rail SOC grid',
    (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final room = Room(
        id: 1,
        code: 'HACK42',
        hostToken: '',
        status: 'live',
        currentWave: 1,
        systemHealth: 95,
        containmentScore: 100,
        createdAt: DateTime.now().toUtc(),
      );
      final attack = AttackEvent(
        id: 10,
        roomId: 1,
        waveNumber: 1,
        targetNode: 'gateway',
        attackType: 'ddos',
        title: 'SYN Flood Fingerprinting',
        description: 'Trace botnet ASN.',
        requiredRole: 'forensics',
        actionLabel: 'Isolate Botnet IP Signature',
        severity: 3,
        status: 'active',
        createdAt: DateTime.now().toUtc(),
      );
      final log = ActionLog(
        id: 1,
        roomId: 1,
        participantId: 0,
        participantName: 'SOC SIEM',
        role: 'system',
        attackEventId: 10,
        actionName: 'WAVE_1_ALERT',
        success: true,
        message: 'WAVE 1 INITIATED: Volumetric DDoS detected.',
        timestamp: DateTime.now().toUtc(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            breachRoomProvider.overrideWith(
              () => _TestBreachRoomController(
                BreachRoomState(
                  mode: SessionMode.host,
                  roomCode: 'HACK42',
                  hostToken: 'secret-host',
                  snapshot: RoomSnapshot(
                    room: room,
                    participants: [],
                    attackEvents: [attack],
                    recentLogs: [log],
                  ),
                  streamState: StreamConnectionState.connected,
                ),
              ),
            ),
          ],
          child: const BreachRoomApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('WAVE & OBJECTIVES'), findsOneWidget);
      expect(find.text('LIVE NETWORK TOPOLOGY'), findsOneWidget);
      expect(find.text('INCIDENT ACTIVITY TIMELINE'), findsOneWidget);
      expect(find.text('NODE INSPECTOR • EDGE-GW-01'), findsOneWidget);

      await tester.tap(find.text('API MESH'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('NODE INSPECTOR • API-CORE-02'), findsOneWidget);
    },
  );

  testWidgets('HomeScreen lays out cleanly on 375px mobile without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          breachRoomProvider.overrideWith(
            () => _TestBreachRoomController(const BreachRoomState()),
          ),
        ],
        child: const BreachRoomApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('BREACHROOM'), findsOneWidget);
    expect(find.byTooltip('Open navigation menu'), findsOneWidget);
  });

  testWidgets(
    'DebriefScreen renders THREAT CONTAINED and MVP badge on tablet',
    (tester) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final room = Room(
        id: 1,
        code: 'HACK42',
        hostToken: '',
        status: 'ended',
        currentWave: 3,
        systemHealth: 88,
        containmentScore: 1000,
        outcome: 'CONTAINED',
        createdAt: DateTime.now().toUtc(),
      );
      final mvp = Participant(
        id: 10,
        roomId: 1,
        nickname: 'Alice',
        role: 'forensics',
        sessionToken: '',
        actionsTaken: 6,
        joinedAt: DateTime.now().toUtc(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            breachRoomProvider.overrideWith(
              () => _TestBreachRoomController(
                BreachRoomState(
                  mode: SessionMode.host,
                  roomCode: 'HACK42',
                  hostToken: 'secret-host',
                  snapshot: RoomSnapshot(
                    room: room,
                    participants: [mvp],
                    attackEvents: [],
                    recentLogs: [],
                  ),
                  debrief: DebriefReport(
                    room: room,
                    participants: [mvp],
                    mvpParticipant: mvp,
                    timeline: [],
                    totalMitigated: 10,
                  ),
                  streamState: StreamConnectionState.ended,
                ),
              ),
            ),
          ],
          child: const BreachRoomApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('THREAT CONTAINED'), findsOneWidget);
      expect(find.text('MVP RESPONDER'), findsOneWidget);
      expect(find.text('1000 PTS'), findsOneWidget);
    },
  );
}
