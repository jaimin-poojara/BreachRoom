import 'dart:async';
import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Coordinates room lifecycle, attack waves, periodic health ticks,
/// authorization checks, and real-time snapshot broadcasts.
class BreachRoomEngine {
  BreachRoomEngine._();

  static final BreachRoomEngine instance = BreachRoomEngine._();

  static const String _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const List<String> roleRotation = [
    'forensics',
    'firewall',
    'patch',
    'commander',
  ];
  static const int maxParticipantsPerRoom = 8;

  final Random _random = Random.secure();
  final Map<int, Timer> _activeTimers = {};
  final Set<int> _tickInFlight = {};
  final Map<int, Future<void>> _roomLocks = {};

  /// Normalizes a user-supplied room code.
  static String normalizeCode(String code) => code.trim().toUpperCase();

  /// Returns the Serverpod MessageCentral channel name for a room.
  static String channelForRoom(String code) =>
      'breach_room_${normalizeCode(code)}';

  /// Strips secret tokens from [Room] before broadcasting to room members.
  static Room sanitizeRoom(Room room) => room.copyWith(hostToken: '');

  /// Strips secret session tokens from [Participant] list before broadcasting.
  static List<Participant> sanitizeParticipants(
    List<Participant> participants,
  ) => participants.map((p) => p.copyWith(sessionToken: '')).toList();

  /// Generates a 6-character uppercase room code avoiding ambiguous characters.
  String generateRoomCode() {
    return List.generate(
      6,
      (_) => _codeAlphabet[_random.nextInt(_codeAlphabet.length)],
    ).join();
  }

  /// Generates a cryptographically secure random bearer token.
  String generateSecretToken() {
    final bytes = List<int>.generate(24, (_) => _random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  /// Constant-time comparison to verify secret tokens safely.
  bool secureEquals(String a, String b) {
    if (a.isEmpty || a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  /// Serializes mutations per [roomId] to avoid race conditions between
  /// simultaneous player mitigations and the 1-second simulation tick.
  Future<T> _withRoomLock<T>(
    int roomId,
    Future<T> Function() action,
  ) async {
    final previous = _roomLocks[roomId] ?? Future<void>.value();
    final completer = Completer<void>();
    _roomLocks[roomId] = completer.future;

    try {
      try {
        await previous;
      } catch (_) {}
      return await action();
    } finally {
      if (identical(_roomLocks[roomId], completer.future)) {
        unawaited(_roomLocks.remove(roomId));
      }
      completer.complete();
    }
  }

  /// Creates a new waiting room with a unique 6-character code and host token.
  Future<Room> createRoom(Session session) async {
    for (var attempt = 0; attempt < 15; attempt++) {
      final code = generateRoomCode();
      final existing = await Room.db.findFirstRow(
        session,
        where: (t) => t.code.equals(code),
      );
      if (existing != null) continue;

      final room = Room(
        code: code,
        hostToken: generateSecretToken(),
        status: 'waiting',
        currentWave: 0,
        systemHealth: 100,
        containmentScore: 0,
        createdAt: DateTime.now().toUtc(),
      );
      return await Room.db.insertRow(session, room);
    }
    throw BreachRoomException(
      message: 'Unable to allocate a unique room code. Please retry.',
      code: 'CODE_ALLOCATION_FAILED',
    );
  }

  /// Joins a room anonymously with [nickname], assigning a balanced SOC role.
  Future<Participant> joinRoom(
    Session session,
    String rawCode,
    String rawNickname,
  ) async {
    final code = normalizeCode(rawCode);
    final nickname = rawNickname.trim();

    if (code.length != 6) {
      throw BreachRoomException(
        message: 'Room code must be 6 characters.',
        code: 'INVALID_CODE',
      );
    }
    if (nickname.isEmpty || nickname.length > 24) {
      throw BreachRoomException(
        message: 'Callsign must be between 1 and 24 characters.',
        code: 'INVALID_NICKNAME',
      );
    }

    final initialRoom = await _requireRoomByCode(session, code);
    final roomId = initialRoom.id!;

    late Participant createdParticipant;
    late Room latestRoom;

    await _withRoomLock(roomId, () async {
      createdParticipant = await session.db.transaction((tx) async {
        final room = await Room.db.findById(
          session,
          roomId,
          transaction: tx,
          lockMode: LockMode.forUpdate,
        );
        if (room == null) {
          throw BreachRoomException(
            message: 'Room $code was not found.',
            code: 'ROOM_NOT_FOUND',
          );
        }
        if (room.status == 'ended') {
          throw BreachRoomException(
            message: 'Room $code has already ended.',
            code: 'ROOM_ENDED',
          );
        }
        latestRoom = room;

        final existingParticipants = await Participant.db.find(
          session,
          where: (t) => t.roomId.equals(roomId),
          orderBy: (t) => t.joinedAt,
          transaction: tx,
        );

        if (existingParticipants.length >= maxParticipantsPerRoom) {
          throw BreachRoomException(
            message:
                'Room $code is at maximum capacity ($maxParticipantsPerRoom responders).',
            code: 'ROOM_FULL',
          );
        }

        final lowerNick = nickname.toLowerCase();
        if (existingParticipants.any(
          (p) => p.nickname.trim().toLowerCase() == lowerNick,
        )) {
          throw BreachRoomException(
            message: 'Callsign "$nickname" is already active in room $code.',
            code: 'DUPLICATE_NICKNAME',
          );
        }

        final assignedRole = _pickBalancedRole(existingParticipants);
        final participant = Participant(
          roomId: roomId,
          nickname: nickname,
          role: assignedRole,
          sessionToken: generateSecretToken(),
          actionsTaken: 0,
          joinedAt: DateTime.now().toUtc(),
        );
        return await Participant.db.insertRow(
          session,
          participant,
          transaction: tx,
        );
      });
    });

    await _broadcastSnapshot(session, latestRoom);
    return createdParticipant;
  }

  /// Picks the least-used role following the spec's priority order:
  /// forensics -> firewall -> patch -> commander.
  String _pickBalancedRole(List<Participant> participants) {
    final counts = <String, int>{
      for (final role in roleRotation) role: 0,
    };
    for (final participant in participants) {
      counts[participant.role] = (counts[participant.role] ?? 0) + 1;
    }

    var selected = roleRotation.first;
    var minCount = counts[selected] ?? 0;
    for (final role in roleRotation.skip(1)) {
      final count = counts[role] ?? 0;
      if (count < minCount) {
        minCount = count;
        selected = role;
      }
    }
    return selected;
  }

  /// Returns a sanitized [RoomSnapshot] for late joiners or initial stream sync.
  Future<RoomSnapshot> getRoomState(Session session, String rawCode) async {
    final code = normalizeCode(rawCode);
    final room = await _requireRoomByCode(session, code);
    return _buildSnapshot(session, room);
  }

  /// Watches a room in real time. Creates the message stream before loading
  /// the initial persisted state so no updates are lost in between.
  Stream<RoomSnapshot> watchRoom(Session session, String rawCode) async* {
    final code = normalizeCode(rawCode);
    final updateStream = session.messages.createStream<RoomSnapshot>(
      channelForRoom(code),
    );

    final initialSnapshot = await getRoomState(session, code);
    yield initialSnapshot;

    if (initialSnapshot.room.status == 'ended') {
      return;
    }

    await for (final snapshot in updateStream) {
      yield snapshot;
      if (snapshot.room.status == 'ended') {
        break;
      }
    }
  }

  /// Starts the 3-wave cyberattack simulation and 1-second server tick timer.
  Future<RoomSnapshot> startSimulation(
    Session session,
    String rawCode,
    String hostToken,
  ) async {
    final code = normalizeCode(rawCode);
    final initialRoom = await _requireRoomByCode(session, code);
    final roomId = initialRoom.id!;

    late Room updatedRoom;
    await _withRoomLock(roomId, () async {
      updatedRoom = await session.db.transaction((tx) async {
        final room = await Room.db.findById(
          session,
          roomId,
          transaction: tx,
          lockMode: LockMode.forUpdate,
        );
        if (room == null) {
          throw BreachRoomException(
            message: 'Room $code was not found.',
            code: 'ROOM_NOT_FOUND',
          );
        }
        if (!secureEquals(hostToken, room.hostToken)) {
          throw BreachRoomException(
            message: 'Unauthorized: invalid host token.',
            code: 'UNAUTHORIZED_HOST',
          );
        }
        if (room.status != 'waiting') {
          throw BreachRoomException(
            message: 'Simulation cannot start while room is ${room.status}.',
            code: 'INVALID_STATE',
          );
        }

        final participantCount = await Participant.db.count(
          session,
          where: (t) => t.roomId.equals(roomId),
          transaction: tx,
        );
        if (participantCount == 0) {
          throw BreachRoomException(
            message:
                'Wait for at least one responder to join before launching.',
            code: 'NO_PARTICIPANTS',
          );
        }

        final liveRoom = room.copyWith(
          status: 'live',
          currentWave: 1,
          systemHealth: 100,
          containmentScore: 0,
          outcome: null,
        );
        final savedRoom = await Room.db.updateRow(
          session,
          liveRoom,
          transaction: tx,
        );

        final seeded = await _seedWaveEvents(
          session,
          roomId,
          1,
          transaction: tx,
        );
        await ActionLog.db.insertRow(
          session,
          ActionLog(
            roomId: roomId,
            participantId: 0,
            participantName: 'SOC SIEM',
            role: 'system',
            attackEventId: seeded.first.id!,
            actionName: 'WAVE_1_ALERT',
            success: true,
            message:
                'WAVE 1 INITIATED: Volumetric DDoS detected targeting Gateway & API.',
            timestamp: DateTime.now().toUtc(),
          ),
          transaction: tx,
        );
        return savedRoom;
      });
    });

    _startSimulationTimer(session.serverpod, roomId, updatedRoom.code);
    return _broadcastSnapshot(session, updatedRoom);
  }

  /// Executes a player's mitigation action with server-side role,
  /// unassigned-role demo scaling, and cross-role dependency verification.
  Future<RoomSnapshot> executeMitigation(
    Session session,
    String rawCode,
    String sessionToken,
    int attackEventId,
  ) async {
    final code = normalizeCode(rawCode);
    final initialRoom = await _requireRoomByCode(session, code);
    final roomId = initialRoom.id!;

    late Room finalRoom;
    BreachRoomException? rejection;
    var simulationEnded = false;

    await _withRoomLock(roomId, () async {
      finalRoom = await session.db.transaction((tx) async {
        final room = await Room.db.findById(
          session,
          roomId,
          transaction: tx,
          lockMode: LockMode.forUpdate,
        );
        if (room == null) {
          throw BreachRoomException(
            message: 'Room $code was not found.',
            code: 'ROOM_NOT_FOUND',
          );
        }
        if (room.status != 'live') {
          throw BreachRoomException(
            message: 'Simulation is not currently active.',
            code: 'ROOM_NOT_LIVE',
          );
        }

        final participants = await Participant.db.find(
          session,
          where: (t) => t.roomId.equals(roomId),
          transaction: tx,
        );
        final actor = participants.cast<Participant?>().firstWhere(
          (p) => p != null && secureEquals(sessionToken, p.sessionToken),
          orElse: () => null,
        );
        if (actor == null) {
          throw BreachRoomException(
            message: 'Unauthorized: invalid participant session.',
            code: 'UNAUTHORIZED_PARTICIPANT',
          );
        }

        final event = await AttackEvent.db.findById(
          session,
          attackEventId,
          transaction: tx,
          lockMode: LockMode.forUpdate,
        );
        if (event == null || event.roomId != roomId) {
          throw BreachRoomException(
            message: 'Attack event not found in room $code.',
            code: 'EVENT_NOT_FOUND',
          );
        }
        if (event.status != 'active') {
          throw BreachRoomException(
            message: 'Threat "${event.title}" is already ${event.status}.',
            code: 'EVENT_NOT_ACTIVE',
          );
        }

        // Demo-safe role scaling: match exact role, or allow any player to
        // cover an unassigned role when fewer than 4 distinct roles joined.
        final assignedRoles = participants.map((p) => p.role).toSet();
        final isAuthorizedForRole =
            actor.role == event.requiredRole ||
            !assignedRoles.contains(event.requiredRole);
        if (!isAuthorizedForRole) {
          final msg =
              'Requires ${roleLabel(event.requiredRole)} specialist. Coordinate with your teammate!';
          await ActionLog.db.insertRow(
            session,
            ActionLog(
              roomId: roomId,
              participantId: actor.id!,
              participantName: actor.nickname,
              role: actor.role,
              attackEventId: event.id!,
              actionName: event.actionLabel,
              success: false,
              message:
                  '${actor.nickname} blocked from "${event.actionLabel}": $msg',
              timestamp: DateTime.now().toUtc(),
            ),
            transaction: tx,
          );
          rejection = BreachRoomException(
            message: msg,
            code: 'ROLE_MISMATCH',
          );
          return room;
        }

        // Enforce cross-role dependencies (e.g. Forensics before Firewall).
        if (event.dependencyEventId != null) {
          final prerequisite = await AttackEvent.db.findById(
            session,
            event.dependencyEventId!,
            transaction: tx,
          );
          if (prerequisite == null || prerequisite.status != 'mitigated') {
            final reqRoleLabel = roleLabel(
              prerequisite?.requiredRole ?? 'teammate',
            );
            final msg =
                'Dependency locked: $reqRoleLabel must complete "${prerequisite?.title ?? 'prerequisite'}" first.';
            await ActionLog.db.insertRow(
              session,
              ActionLog(
                roomId: roomId,
                participantId: actor.id!,
                participantName: actor.nickname,
                role: actor.role,
                attackEventId: event.id!,
                actionName: event.actionLabel,
                success: false,
                message:
                    '${actor.nickname} attempted "${event.actionLabel}" early: waiting on $reqRoleLabel.',
                timestamp: DateTime.now().toUtc(),
              ),
              transaction: tx,
            );
            rejection = BreachRoomException(
              message: msg,
              code: 'DEPENDENCY_LOCKED',
            );
            return room;
          }
        }

        final now = DateTime.now().toUtc();
        await AttackEvent.db.updateRow(
          session,
          event.copyWith(status: 'mitigated', resolvedAt: now),
          transaction: tx,
        );

        await Participant.db.updateRow(
          session,
          actor.copyWith(actionsTaken: actor.actionsTaken + 1),
          transaction: tx,
        );

        final nextHealth = (room.systemHealth + 8).clamp(0, 100);
        final nextScore = room.containmentScore + 100;
        var nextRoom = room.copyWith(
          systemHealth: nextHealth,
          containmentScore: nextScore,
        );

        await ActionLog.db.insertRow(
          session,
          ActionLog(
            roomId: roomId,
            participantId: actor.id!,
            participantName: actor.nickname,
            role: actor.role,
            attackEventId: event.id!,
            actionName: event.actionLabel,
            success: true,
            message:
                '${actor.nickname} (${actor.role.toUpperCase()}) mitigated "${event.title}" on ${event.targetNode.toUpperCase()}.',
            timestamp: now,
          ),
          transaction: tx,
        );

        // Check whether all events in the current wave are now resolved.
        final remainingInWave = await AttackEvent.db.count(
          session,
          where: (t) =>
              t.roomId.equals(roomId) &
              t.waveNumber.equals(room.currentWave) &
              t.status.equals('active'),
          transaction: tx,
        );

        if (remainingInWave == 0) {
          if (room.currentWave < 3) {
            final nextWave = room.currentWave + 1;
            nextRoom = nextRoom.copyWith(currentWave: nextWave);
            final newEvents = await _seedWaveEvents(
              session,
              roomId,
              nextWave,
              transaction: tx,
            );
            await ActionLog.db.insertRow(
              session,
              ActionLog(
                roomId: roomId,
                participantId: 0,
                participantName: 'SOC SIEM',
                role: 'system',
                attackEventId: newEvents.first.id!,
                actionName: 'WAVE_${nextWave}_ALERT',
                success: true,
                message: _waveAlertMessage(nextWave),
                timestamp: DateTime.now().toUtc(),
              ),
              transaction: tx,
            );
          } else {
            nextRoom = nextRoom.copyWith(
              status: 'ended',
              outcome: 'CONTAINED',
            );
            simulationEnded = true;
            await ActionLog.db.insertRow(
              session,
              ActionLog(
                roomId: roomId,
                participantId: 0,
                participantName: 'SOC SIEM',
                role: 'system',
                attackEventId: event.id!,
                actionName: 'THREAT_CONTAINED',
                success: true,
                message:
                    'ALL WAVES CLEARED: Infrastructure defended and threats neutralized.',
                timestamp: DateTime.now().toUtc(),
              ),
              transaction: tx,
            );
          }
        }

        return await Room.db.updateRow(
          session,
          nextRoom,
          transaction: tx,
        );
      });
    });

    if (simulationEnded) {
      stopTimer(roomId);
    }
    final snapshot = await _broadcastSnapshot(session, finalRoom);
    if (rejection != null) {
      throw rejection!;
    }
    return snapshot;
  }

  /// Ends or cleanly closes a room on behalf of the authorized host.
  Future<RoomSnapshot> endRoom(
    Session session,
    String rawCode,
    String hostToken, {
    bool idempotentIfEnded = false,
  }) async {
    final code = normalizeCode(rawCode);
    final initialRoom = await _requireRoomByCode(session, code);
    final roomId = initialRoom.id!;

    late Room updatedRoom;
    await _withRoomLock(roomId, () async {
      updatedRoom = await session.db.transaction((tx) async {
        final room = await Room.db.findById(
          session,
          roomId,
          transaction: tx,
          lockMode: LockMode.forUpdate,
        );
        if (room == null) {
          throw BreachRoomException(
            message: 'Room $code was not found.',
            code: 'ROOM_NOT_FOUND',
          );
        }
        if (!secureEquals(hostToken, room.hostToken)) {
          throw BreachRoomException(
            message: 'Unauthorized: invalid host token.',
            code: 'UNAUTHORIZED_HOST',
          );
        }

        if (room.status == 'ended') {
          if (idempotentIfEnded) {
            return room;
          }
          return room;
        }

        final now = DateTime.now().toUtc();
        final activeEvents = await AttackEvent.db.find(
          session,
          where: (t) => t.roomId.equals(roomId) & t.status.equals('active'),
          transaction: tx,
        );
        for (final event in activeEvents) {
          await AttackEvent.db.updateRow(
            session,
            event.copyWith(status: 'failed', resolvedAt: now),
            transaction: tx,
          );
        }

        final resolvedOutcome = room.currentWave == 0
            ? room.outcome
            : (room.outcome ?? 'BREACHED');

        final saved = await Room.db.updateRow(
          session,
          room.copyWith(
            status: 'ended',
            outcome: resolvedOutcome,
          ),
          transaction: tx,
        );

        if (room.currentWave > 0) {
          await ActionLog.db.insertRow(
            session,
            ActionLog(
              roomId: roomId,
              participantId: 0,
              participantName: 'HOST COMMAND',
              role: 'system',
              attackEventId: activeEvents.isNotEmpty
                  ? activeEvents.first.id!
                  : 0,
              actionName: 'ROOM_TERMINATED',
              success: false,
              message: 'Host terminated the command room session.',
              timestamp: now,
            ),
            transaction: tx,
          );
        }

        return saved;
      });
    });

    stopTimer(roomId);
    return _broadcastSnapshot(session, updatedRoom);
  }

  /// Returns the post-incident debrief summary, MVP responder, and timeline.
  Future<DebriefReport> getDebrief(Session session, String rawCode) async {
    final code = normalizeCode(rawCode);
    final room = await _requireRoomByCode(session, code);
    final roomId = room.id!;

    final participants = await Participant.db.find(
      session,
      where: (t) => t.roomId.equals(roomId),
      orderByList: (t) => [t.actionsTaken.desc(), t.joinedAt.asc()],
    );

    final sanitizedParticipants = sanitizeParticipants(participants);
    Participant? mvp;
    if (sanitizedParticipants.isNotEmpty) {
      final top = sanitizedParticipants.first;
      if (top.actionsTaken > 0) {
        mvp = top;
      }
    }

    final timeline = await ActionLog.db.find(
      session,
      where: (t) => t.roomId.equals(roomId),
      orderBy: (t) => t.id.asc(),
    );

    final totalMitigated = await AttackEvent.db.count(
      session,
      where: (t) => t.roomId.equals(roomId) & t.status.equals('mitigated'),
    );

    return DebriefReport(
      room: sanitizeRoom(room),
      participants: sanitizedParticipants,
      mvpParticipant: mvp,
      timeline: timeline,
      totalMitigated: totalMitigated,
    );
  }

  /// Cancels any active simulation tick timer for [roomId].
  void stopTimer(int roomId) {
    _activeTimers.remove(roomId)?.cancel();
    _tickInFlight.remove(roomId);
  }

  void _startSimulationTimer(Serverpod pod, int roomId, String roomCode) {
    stopTimer(roomId);
    _activeTimers[roomId] = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        unawaited(_onTick(pod, roomId, roomCode));
      },
    );
  }

  Future<void> _onTick(Serverpod pod, int roomId, String roomCode) async {
    if (!_activeTimers.containsKey(roomId)) return;
    if (_tickInFlight.contains(roomId)) return;
    _tickInFlight.add(roomId);

    try {
      await _withRoomLock(roomId, () async {
        if (!_activeTimers.containsKey(roomId)) return;

        Room? broadcastRoom;
        var shouldStop = false;

        await pod.withSession((tickSession) async {
          await tickSession.db.transaction((tx) async {
            final room = await Room.db.findById(
              tickSession,
              roomId,
              transaction: tx,
              lockMode: LockMode.forUpdate,
            );
            if (room == null || room.status != 'live') {
              shouldStop = true;
              return;
            }

            final activeEvents = await AttackEvent.db.find(
              tickSession,
              where: (t) =>
                  t.roomId.equals(roomId) &
                  t.waveNumber.equals(room.currentWave) &
                  t.status.equals('active'),
              transaction: tx,
            );

            if (activeEvents.isEmpty) {
              return;
            }

            final totalSeverity = activeEvents.fold<int>(
              0,
              (sum, event) => sum + event.severity,
            );
            final drain = (totalSeverity / 4).ceil().clamp(1, 3);
            final nextHealth = (room.systemHealth - drain).clamp(0, 100);

            var nextRoom = room.copyWith(systemHealth: nextHealth);
            if (nextHealth <= 0) {
              final now = DateTime.now().toUtc();
              nextRoom = nextRoom.copyWith(
                status: 'ended',
                outcome: 'BREACHED',
              );
              shouldStop = true;

              for (final active in activeEvents) {
                await AttackEvent.db.updateRow(
                  tickSession,
                  active.copyWith(status: 'failed', resolvedAt: now),
                  transaction: tx,
                );
              }

              await ActionLog.db.insertRow(
                tickSession,
                ActionLog(
                  roomId: roomId,
                  participantId: 0,
                  participantName: 'SOC SIEM',
                  role: 'system',
                  attackEventId: activeEvents.first.id!,
                  actionName: 'SYSTEM_BREACHED',
                  success: false,
                  message:
                      'CRITICAL FAILURE: System health reached 0%. Network breached!',
                  timestamp: now,
                ),
                transaction: tx,
              );
            }

            broadcastRoom = await Room.db.updateRow(
              tickSession,
              nextRoom,
              transaction: tx,
            );
          });

          if (shouldStop) {
            stopTimer(roomId);
          }
          if (broadcastRoom != null) {
            await _broadcastSnapshot(tickSession, broadcastRoom!);
          }
        }, enableLogging: false);
      });
    } catch (e) {
      // Stop background timer cleanly if server/database is shutting down.
      stopTimer(roomId);
    } finally {
      _tickInFlight.remove(roomId);
    }
  }

  Future<Room> _requireRoomByCode(Session session, String code) async {
    final normalized = normalizeCode(code);
    final room = await Room.db.findFirstRow(
      session,
      where: (t) => t.code.equals(normalized),
    );
    if (room == null) {
      throw BreachRoomException(
        message: 'Room $normalized was not found.',
        code: 'ROOM_NOT_FOUND',
      );
    }
    return room;
  }

  Future<RoomSnapshot> _buildSnapshot(Session session, Room room) async {
    final roomId = room.id!;
    final participants = await Participant.db.find(
      session,
      where: (t) => t.roomId.equals(roomId),
      orderBy: (t) => t.joinedAt.asc(),
    );
    final events = await AttackEvent.db.find(
      session,
      where: (t) => t.roomId.equals(roomId),
      orderByList: (t) => [t.waveNumber.asc(), t.id.asc()],
    );
    final logs = await ActionLog.db.find(
      session,
      where: (t) => t.roomId.equals(roomId),
      orderBy: (t) => t.id.desc(),
      limit: 50,
    );

    return RoomSnapshot(
      room: sanitizeRoom(room),
      participants: sanitizeParticipants(participants),
      attackEvents: events,
      recentLogs: logs,
    );
  }

  Future<RoomSnapshot> _broadcastSnapshot(Session session, Room room) async {
    final snapshot = await _buildSnapshot(session, room);
    await session.messages.postMessage(channelForRoom(room.code), snapshot);
    return snapshot;
  }

  Future<List<AttackEvent>> _seedWaveEvents(
    Session session,
    int roomId,
    int waveNumber, {
    required Transaction transaction,
  }) async {
    final now = DateTime.now().toUtc();
    if (waveNumber == 1) {
      final trace = await AttackEvent.db.insertRow(
        session,
        AttackEvent(
          roomId: roomId,
          waveNumber: 1,
          targetNode: 'gateway',
          attackType: 'ddos',
          title: 'SYN Flood Fingerprinting',
          description:
              'Gateway ingress flooded at 48 Gbps. Isolate botnet ASN and spoofed signature.',
          requiredRole: 'forensics',
          actionLabel: 'Isolate Botnet IP Signature',
          severity: 3,
          status: 'active',
          createdAt: now,
        ),
        transaction: transaction,
      );
      final block = await AttackEvent.db.insertRow(
        session,
        AttackEvent(
          roomId: roomId,
          waveNumber: 1,
          targetNode: 'gateway',
          attackType: 'ddos',
          title: 'Ingress Edge Rate-Limit Breach',
          description:
              'Deploy BGP blackhole drop rule at Gateway using the isolated botnet signature.',
          requiredRole: 'firewall',
          actionLabel: 'Deploy Edge BGP Blackhole',
          dependencyEventId: trace.id,
          severity: 4,
          status: 'active',
          createdAt: now,
        ),
        transaction: transaction,
      );
      final failover = await AttackEvent.db.insertRow(
        session,
        AttackEvent(
          roomId: roomId,
          waveNumber: 1,
          targetNode: 'api',
          attackType: 'ddos',
          title: 'API Burst Saturation',
          description:
              'API edge workers queueing 12k req/s. Reroute burst load to secondary PoP.',
          requiredRole: 'commander',
          actionLabel: 'Route Traffic to Failover PoP',
          severity: 2,
          status: 'active',
          createdAt: now,
        ),
        transaction: transaction,
      );
      return [trace, block, failover];
    }

    if (waveNumber == 2) {
      final sink = await AttackEvent.db.insertRow(
        session,
        AttackEvent(
          roomId: roomId,
          waveNumber: 2,
          targetNode: 'api',
          attackType: 'sqli',
          title: 'Union-Based SQLi Probe Trace',
          description:
              'Malicious payload hitting /v2/orders. Pinpoint unparameterized AST query sink.',
          requiredRole: 'forensics',
          actionLabel: 'Pinpoint Vulnerable API Sink',
          severity: 4,
          status: 'active',
          createdAt: now,
        ),
        transaction: transaction,
      );
      final hotfix = await AttackEvent.db.insertRow(
        session,
        AttackEvent(
          roomId: roomId,
          waveNumber: 2,
          targetNode: 'database',
          attackType: 'sqli',
          title: 'Database Read-Replica Exfiltration',
          description:
              'Attacker exfiltrating customer rows via SQL sink. Apply parameterized query hotfix.',
          requiredRole: 'patch',
          actionLabel: 'Deploy Parameterized Hotfix',
          dependencyEventId: sink.id,
          severity: 5,
          status: 'active',
          createdAt: now,
        ),
        transaction: transaction,
      );
      final egress = await AttackEvent.db.insertRow(
        session,
        AttackEvent(
          roomId: roomId,
          waveNumber: 2,
          targetNode: 'database',
          attackType: 'sqli',
          title: 'Outbound C2 Egress Tunnel',
          description:
              'Database node opening reverse TCP tunnel on port 4444. Sever egress socket.',
          requiredRole: 'firewall',
          actionLabel: 'Block DB Egress Port 4444',
          dependencyEventId: sink.id,
          severity: 3,
          status: 'active',
          createdAt: now,
        ),
        transaction: transaction,
      );
      return [sink, hotfix, egress];
    }

    // Wave 3: Credential Stuffing
    final correlate = await AttackEvent.db.insertRow(
      session,
      AttackEvent(
        roomId: roomId,
        waveNumber: 3,
        targetNode: 'auth',
        attackType: 'credential_stuffing',
        title: 'Compromised Session Token Replay',
        description:
            'Auth node seeing 8,400 brute-force logins/min. Correlate JA4 residential proxy batch.',
        requiredRole: 'forensics',
        actionLabel: 'Flag Hijacked Token Batch',
        severity: 4,
        status: 'active',
        createdAt: now,
      ),
      transaction: transaction,
    );
    final revoke = await AttackEvent.db.insertRow(
      session,
      AttackEvent(
        roomId: roomId,
        waveNumber: 3,
        targetNode: 'auth',
        attackType: 'credential_stuffing',
        title: 'Admin Session Escalation Attempt',
        description:
            'Privileged session hijack detected on Auth cluster. Revoke tokens and enforce MFA.',
        requiredRole: 'commander',
        actionLabel: 'Revoke Tokens & Lock Auth',
        dependencyEventId: correlate.id,
        severity: 5,
        status: 'active',
        createdAt: now,
      ),
      transaction: transaction,
    );
    final legacy = await AttackEvent.db.insertRow(
      session,
      AttackEvent(
        roomId: roomId,
        waveNumber: 3,
        targetNode: 'api',
        attackType: 'credential_stuffing',
        title: 'Legacy Auth Endpoint Bypass',
        description:
            'Credential stuffing bypassing rate limits via /auth/v1 spoofing. Disable legacy route.',
        requiredRole: 'patch',
        actionLabel: 'Deprecate Legacy Auth Route',
        severity: 4,
        status: 'active',
        createdAt: now,
      ),
      transaction: transaction,
    );
    final tarpit = await AttackEvent.db.insertRow(
      session,
      AttackEvent(
        roomId: roomId,
        waveNumber: 3,
        targetNode: 'gateway',
        attackType: 'credential_stuffing',
        title: 'Residential Proxy Swarm Surge',
        description:
            'Engage JA4 tarpit rule at perimeter gateway to drop flagged bot proxies.',
        requiredRole: 'firewall',
        actionLabel: 'Engage JA4 Tarpit Rule',
        dependencyEventId: correlate.id,
        severity: 4,
        status: 'active',
        createdAt: now,
      ),
      transaction: transaction,
    );
    return [correlate, revoke, legacy, tarpit];
  }

  String _waveAlertMessage(int wave) {
    switch (wave) {
      case 2:
        return 'WAVE 2 ESCALATION: SQL Injection probing API & Database nodes!';
      case 3:
        return 'WAVE 3 CRITICAL: Automated Credential Stuffing attacking Auth & Gateway!';
      default:
        return 'WAVE $wave DETECTED!';
    }
  }

  /// Human-readable label for a SOC role code.
  static String roleLabel(String role) {
    switch (role) {
      case 'forensics':
        return 'Log Forensics';
      case 'firewall':
        return 'Firewall Ops';
      case 'patch':
        return 'Patch Engineer';
      case 'commander':
        return 'Incident Commander';
      default:
        return role;
    }
  }
}
