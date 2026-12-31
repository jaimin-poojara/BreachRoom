import 'package:breach_room_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given BreachRoom endpoints', (sessionBuilder, endpoints) {
    test(
      'creates a room, assigns balanced SOC roles, sanitizes snapshots, and completes 3 waves',
      () async {
        final room = await endpoints.room.createRoom(sessionBuilder);
        expect(room.code.length, 6);
        expect(room.hostToken, isNotEmpty);
        expect(room.status, 'waiting');
        expect(room.systemHealth, 100);

        final p1 = await endpoints.room.joinRoom(
          sessionBuilder,
          room.code,
          'Alice',
        );
        final p2 = await endpoints.room.joinRoom(
          sessionBuilder,
          room.code,
          'Bob',
        );
        expect(p1.role, 'forensics');
        expect(p2.role, 'firewall');
        expect(p1.sessionToken, isNotEmpty);
        expect(p2.sessionToken, isNotEmpty);

        // Duplicate nickname is rejected.
        await expectLater(
          () => endpoints.room.joinRoom(sessionBuilder, room.code, 'alice'),
          throwsA(isA<BreachRoomException>()),
        );

        // Snapshot never leaks hostToken or sessionToken.
        final lobbySnapshot = await endpoints.room.getRoomState(
          sessionBuilder,
          room.code,
        );
        expect(lobbySnapshot.room.hostToken, isEmpty);
        expect(lobbySnapshot.participants.length, 2);
        expect(
          lobbySnapshot.participants.every((p) => p.sessionToken.isEmpty),
          isTrue,
        );

        // Unauthorized startSimulation is rejected.
        await expectLater(
          () => endpoints.simulation.startSimulation(
            sessionBuilder,
            room.code,
            'wrong-token',
          ),
          throwsA(isA<BreachRoomException>()),
        );

        // Launch simulation into Wave 1.
        var snap = await endpoints.simulation.startSimulation(
          sessionBuilder,
          room.code,
          room.hostToken,
        );
        expect(snap.room.status, 'live');
        expect(snap.room.currentWave, 1);
        expect(snap.attackEvents.length, 3);

        final wave1Trace = snap.attackEvents.firstWhere(
          (e) => e.requiredRole == 'forensics',
        );
        final wave1Block = snap.attackEvents.firstWhere(
          (e) => e.requiredRole == 'firewall',
        );
        final wave1Failover = snap.attackEvents.firstWhere(
          (e) => e.requiredRole == 'commander',
        );

        // Cross-role dependency blocks Firewall until Forensics isolates IP.
        await expectLater(
          () => endpoints.simulation.executeMitigation(
            sessionBuilder,
            room.code,
            p2.sessionToken,
            wave1Block.id!,
          ),
          throwsA(isA<BreachRoomException>()),
        );

        // Role mismatch: Bob (firewall) cannot run Forensics task while Alice exists.
        await expectLater(
          () => endpoints.simulation.executeMitigation(
            sessionBuilder,
            room.code,
            p2.sessionToken,
            wave1Trace.id!,
          ),
          throwsA(isA<BreachRoomException>()),
        );

        // Invalid participant token rejected.
        await expectLater(
          () => endpoints.simulation.executeMitigation(
            sessionBuilder,
            room.code,
            'bad-session',
            wave1Trace.id!,
          ),
          throwsA(isA<BreachRoomException>()),
        );

        // Alice clears Forensics trace -> unlocks Firewall block.
        snap = await endpoints.simulation.executeMitigation(
          sessionBuilder,
          room.code,
          p1.sessionToken,
          wave1Trace.id!,
        );
        expect(snap.room.containmentScore, 100);

        // Bob clears Firewall block.
        snap = await endpoints.simulation.executeMitigation(
          sessionBuilder,
          room.code,
          p2.sessionToken,
          wave1Block.id!,
        );
        expect(snap.room.containmentScore, 200);

        // Demo-safe unassigned role coverage: Commander is unassigned in a
        // 2-player room, so Alice can clear wave1Failover to advance to Wave 2!
        snap = await endpoints.simulation.executeMitigation(
          sessionBuilder,
          room.code,
          p1.sessionToken,
          wave1Failover.id!,
        );
        expect(snap.room.currentWave, 2);
        expect(snap.attackEvents.where((e) => e.waveNumber == 2).length, 3);

        // Clear Wave 2 events in dependency order.
        final wave2Sink = snap.attackEvents.firstWhere(
          (e) => e.waveNumber == 2 && e.requiredRole == 'forensics',
        );
        final wave2Hotfix = snap.attackEvents.firstWhere(
          (e) => e.waveNumber == 2 && e.requiredRole == 'patch',
        );
        final wave2Egress = snap.attackEvents.firstWhere(
          (e) => e.waveNumber == 2 && e.requiredRole == 'firewall',
        );

        snap = await endpoints.simulation.executeMitigation(
          sessionBuilder,
          room.code,
          p1.sessionToken,
          wave2Sink.id!,
        );
        snap = await endpoints.simulation.executeMitigation(
          sessionBuilder,
          room.code,
          p1.sessionToken,
          wave2Hotfix.id!,
        );
        snap = await endpoints.simulation.executeMitigation(
          sessionBuilder,
          room.code,
          p2.sessionToken,
          wave2Egress.id!,
        );
        expect(snap.room.currentWave, 3);
        expect(snap.attackEvents.where((e) => e.waveNumber == 3).length, 4);

        // Clear Wave 3 events in dependency order.
        final wave3Correlate = snap.attackEvents.firstWhere(
          (e) => e.waveNumber == 3 && e.requiredRole == 'forensics',
        );
        final wave3Revoke = snap.attackEvents.firstWhere(
          (e) => e.waveNumber == 3 && e.requiredRole == 'commander',
        );
        final wave3Legacy = snap.attackEvents.firstWhere(
          (e) => e.waveNumber == 3 && e.requiredRole == 'patch',
        );
        final wave3Tarpit = snap.attackEvents.firstWhere(
          (e) => e.waveNumber == 3 && e.requiredRole == 'firewall',
        );

        snap = await endpoints.simulation.executeMitigation(
          sessionBuilder,
          room.code,
          p1.sessionToken,
          wave3Correlate.id!,
        );
        snap = await endpoints.simulation.executeMitigation(
          sessionBuilder,
          room.code,
          p1.sessionToken,
          wave3Revoke.id!,
        );
        snap = await endpoints.simulation.executeMitigation(
          sessionBuilder,
          room.code,
          p2.sessionToken,
          wave3Legacy.id!,
        );
        snap = await endpoints.simulation.executeMitigation(
          sessionBuilder,
          room.code,
          p2.sessionToken,
          wave3Tarpit.id!,
        );

        expect(snap.room.status, 'ended');
        expect(snap.room.outcome, 'CONTAINED');
        expect(snap.room.containmentScore, 1000);

        final debrief = await endpoints.simulation.getDebrief(
          sessionBuilder,
          room.code,
        );
        expect(debrief.room.outcome, 'CONTAINED');
        expect(debrief.room.hostToken, isEmpty);
        expect(debrief.totalMitigated, 10);
        expect(debrief.mvpParticipant?.nickname, 'Alice');
        expect(debrief.timeline, isNotEmpty);

        // Idempotent close succeeds for authorized host and rejects bad token.
        await expectLater(
          () => endpoints.room.resetOrCloseRoom(
            sessionBuilder,
            room.code,
            'bad-host-token',
          ),
          throwsA(isA<BreachRoomException>()),
        );
        final closed = await endpoints.room.resetOrCloseRoom(
          sessionBuilder,
          room.code,
          room.hostToken,
        );
        expect(closed.room.status, 'ended');
      },
    );

    test(
      'watchRoom streams initial state and live updates until room ends',
      () async {
        final room = await endpoints.room.createRoom(sessionBuilder);
        final stream = endpoints.room.watchRoom(sessionBuilder, room.code);

        final events = <RoomSnapshot>[];
        final sub = stream.listen(events.add);

        await Future<void>.delayed(const Duration(milliseconds: 100));
        expect(events, hasLength(1));
        expect(events.first.participants, isEmpty);

        await endpoints.room.joinRoom(sessionBuilder, room.code, 'Nora');
        await Future<void>.delayed(const Duration(milliseconds: 100));
        expect(events.length, greaterThanOrEqualTo(2));
        expect(events.last.participants.map((p) => p.nickname), ['Nora']);

        await endpoints.room.endRoom(
          sessionBuilder,
          room.code,
          room.hostToken,
        );
        await Future<void>.delayed(const Duration(milliseconds: 100));
        expect(events.last.room.status, 'ended');
        await sub.cancel();
      },
    );
  });
}
