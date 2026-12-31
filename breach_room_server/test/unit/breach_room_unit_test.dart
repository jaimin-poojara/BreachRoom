import 'package:breach_room_server/src/generated/protocol.dart';
import 'package:breach_room_server/src/services/breach_room_engine.dart';
import 'package:test/test.dart';

void main() {
  group('BreachRoomEngine helpers', () {
    test('normalizes room codes and builds deterministic stream channels', () {
      expect(BreachRoomEngine.normalizeCode('  a7k9qp '), 'A7K9QP');
      expect(
        BreachRoomEngine.channelForRoom('a7k9qp'),
        'breach_room_A7K9QP',
      );
    });

    test('generates 6-char unambiguous room codes and 48-char tokens', () {
      final engine = BreachRoomEngine.instance;
      final code = engine.generateRoomCode();
      expect(code.length, 6);
      expect(
        RegExp(r'^[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{6}$').hasMatch(code),
        isTrue,
      );

      final t1 = engine.generateSecretToken();
      final t2 = engine.generateSecretToken();
      expect(t1.length, 48);
      expect(t2.length, 48);
      expect(t1, isNot(equals(t2)));
      expect(engine.secureEquals(t1, t1), isTrue);
      expect(engine.secureEquals(t1, t2), isFalse);
      expect(engine.secureEquals('', ''), isFalse);
    });

    test('sanitizes hostToken and sessionToken from DTO snapshots', () {
      final room = Room(
        id: 1,
        code: 'HACK42',
        hostToken: 'super-secret-host-token',
        status: 'waiting',
        currentWave: 0,
        systemHealth: 100,
        containmentScore: 0,
        createdAt: DateTime.now().toUtc(),
      );
      final participant = Participant(
        id: 7,
        roomId: 1,
        nickname: 'Cipher',
        role: 'forensics',
        sessionToken: 'super-secret-player-token',
        actionsTaken: 2,
        joinedAt: DateTime.now().toUtc(),
      );

      final safeRoom = BreachRoomEngine.sanitizeRoom(room);
      final safeParticipants = BreachRoomEngine.sanitizeParticipants([
        participant,
      ]);

      expect(safeRoom.hostToken, isEmpty);
      expect(safeRoom.code, 'HACK42');
      expect(safeParticipants.single.sessionToken, isEmpty);
      expect(safeParticipants.single.nickname, 'Cipher');
    });
  });
}
