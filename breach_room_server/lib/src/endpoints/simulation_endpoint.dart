import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/breach_room_engine.dart';

/// Endpoint controlling cyberattack simulation waves, mitigations, and debriefs.
class SimulationEndpoint extends Endpoint {
  final BreachRoomEngine _engine = BreachRoomEngine.instance;

  /// Transitions the room to `live`, seeds Wave 1, and starts the 1-second
  /// health degradation tick timer.
  Future<RoomSnapshot> startSimulation(
    Session session,
    String code,
    String hostToken,
  ) {
    return _engine.startSimulation(session, code, hostToken);
  }

  /// Validates [sessionToken], role ownership (with demo-safe unassigned role
  /// coverage), and prerequisite dependencies before applying a mitigation.
  Future<RoomSnapshot> executeMitigation(
    Session session,
    String code,
    String sessionToken,
    int attackEventId,
  ) {
    return _engine.executeMitigation(
      session,
      code,
      sessionToken,
      attackEventId,
    );
  }

  /// Computes and returns the final [DebriefReport] including outcome,
  /// MVP responder, and chronological timeline.
  Future<DebriefReport> getDebrief(Session session, String code) {
    return _engine.getDebrief(session, code);
  }
}
