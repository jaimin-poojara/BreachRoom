import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/breach_room_engine.dart';

/// Endpoint for creating, joining, closing, and streaming live command rooms.
class RoomEndpoint extends Endpoint {
  final BreachRoomEngine _engine = BreachRoomEngine.instance;

  /// Creates a new BreachRoom session in `waiting` state and returns the
  /// created [Room] including the secret `hostToken`.
  Future<Room> createRoom(Session session) {
    return _engine.createRoom(session);
  }

  /// Joins an existing room with [code] and [nickname], assigns a balanced SOC
  /// role, broadcasts the updated lobby snapshot, and returns the [Participant]
  /// including their private `sessionToken`.
  Future<Participant> joinRoom(
    Session session,
    String code,
    String nickname,
  ) {
    return _engine.joinRoom(session, code, nickname);
  }

  /// Returns the latest persisted [RoomSnapshot] for [code] so late joiners
  /// immediately reconstruct full room state.
  Future<RoomSnapshot> getRoomState(Session session, String code) {
    return _engine.getRoomState(session, code);
  }

  /// Ends the room session, stops any running attack timer, marks the room as
  /// `ended`, and notifies all connected subscribers.
  Future<RoomSnapshot> endRoom(
    Session session,
    String code,
    String hostToken,
  ) {
    return _engine.endRoom(session, code, hostToken);
  }

  /// Idempotently closes and cleans up an ended or active room session.
  Future<RoomSnapshot> resetOrCloseRoom(
    Session session,
    String code,
    String hostToken,
  ) {
    return _engine.endRoom(
      session,
      code,
      hostToken,
      idempotentIfEnded: true,
    );
  }

  /// Streams the current room snapshot immediately followed by every live
  /// participant, health, attack-wave, and mitigation update.
  Stream<RoomSnapshot> watchRoom(Session session, String code) {
    return _engine.watchRoom(session, code);
  }
}
