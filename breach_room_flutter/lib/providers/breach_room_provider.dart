import 'dart:async';

import 'package:breach_room_client/breach_room_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../client.dart';
import '../core/theme.dart';

/// Modes representing the user's current role in the command room lifecycle.
enum SessionMode {
  home,
  host,
  player,
}

/// Live connection state of the Serverpod `watchRoom` stream.
enum StreamConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
  ended,
}

/// Immutable Riverpod state driving all 5 BreachRoom screens.
class BreachRoomState {
  final SessionMode mode;
  final String? roomCode;
  final String? hostToken;
  final Participant? participant;
  final RoomSnapshot? snapshot;
  final DebriefReport? debrief;
  final bool isLoading;
  final bool isDebriefLoading;
  final int? mitigatingEventId;
  final String? errorMessage;
  final String? infoMessage;
  final StreamConnectionState streamState;
  final String? prefilledCode;

  const BreachRoomState({
    this.mode = SessionMode.home,
    this.roomCode,
    this.hostToken,
    this.participant,
    this.snapshot,
    this.debrief,
    this.isLoading = false,
    this.isDebriefLoading = false,
    this.mitigatingEventId,
    this.errorMessage,
    this.infoMessage,
    this.streamState = StreamConnectionState.disconnected,
    this.prefilledCode,
  });

  BreachRoomState copyWith({
    SessionMode? mode,
    String? roomCode,
    bool clearRoomCode = false,
    String? hostToken,
    bool clearHostToken = false,
    Participant? participant,
    bool clearParticipant = false,
    RoomSnapshot? snapshot,
    bool clearSnapshot = false,
    DebriefReport? debrief,
    bool clearDebrief = false,
    bool? isLoading,
    bool? isDebriefLoading,
    int? mitigatingEventId,
    bool clearMitigatingEventId = false,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? infoMessage,
    bool clearInfoMessage = false,
    StreamConnectionState? streamState,
    String? prefilledCode,
    bool clearPrefilledCode = false,
  }) {
    return BreachRoomState(
      mode: mode ?? this.mode,
      roomCode: clearRoomCode ? null : (roomCode ?? this.roomCode),
      hostToken: clearHostToken ? null : (hostToken ?? this.hostToken),
      participant: clearParticipant ? null : (participant ?? this.participant),
      snapshot: clearSnapshot ? null : (snapshot ?? this.snapshot),
      debrief: clearDebrief ? null : (debrief ?? this.debrief),
      isLoading: isLoading ?? this.isLoading,
      isDebriefLoading: isDebriefLoading ?? this.isDebriefLoading,
      mitigatingEventId: clearMitigatingEventId
          ? null
          : (mitigatingEventId ?? this.mitigatingEventId),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfoMessage ? null : (infoMessage ?? this.infoMessage),
      streamState: streamState ?? this.streamState,
      prefilledCode: clearPrefilledCode
          ? null
          : (prefilledCode ?? this.prefilledCode),
    );
  }
}

final serverpodClientProvider = Provider<Client>((ref) => client);

final breachRoomProvider =
    NotifierProvider<BreachRoomController, BreachRoomState>(
      BreachRoomController.new,
    );

/// Extracts uppercase alphanumeric room characters from text or a `?code=` QR URL.
String? extractRoomCodeFromInput(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;

  final uri = Uri.tryParse(trimmed);
  if (uri != null && uri.queryParameters.containsKey('code')) {
    final param = uri.queryParameters['code']?.trim().toUpperCase().replaceAll(
      RegExp(r'[^A-Z0-9]'),
      '',
    );
    if (param != null && param.isNotEmpty) {
      return param.length > 6 ? param.substring(0, 6) : param;
    }
  }

  final cleaned = trimmed.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  if (cleaned.isEmpty) return null;
  return cleaned.length > 6 ? cleaned.substring(0, 6) : cleaned;
}

/// Manages room creation, joining, live Serverpod streaming, mitigations,
/// simulation start, debrief loading, and cleanup.
class BreachRoomController extends Notifier<BreachRoomState> {
  StreamSubscription<RoomSnapshot>? _roomSubscription;
  Timer? _reconnectTimer;
  bool _disposed = false;
  int _streamGeneration = 0;

  Client get _client => ref.read(serverpodClientProvider);

  @override
  BreachRoomState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _teardownStream();
    });

    final queryCode = kIsWeb
        ? extractRoomCodeFromInput(Uri.base.queryParameters['code'] ?? '')
        : null;

    return BreachRoomState(
      prefilledCode: (queryCode != null && queryCode.length == 6)
          ? queryCode
          : null,
    );
  }

  void clearMessages() {
    state = state.copyWith(clearErrorMessage: true, clearInfoMessage: true);
  }

  /// Creates a room as Host and subscribes to real-time updates.
  Future<void> createRoom() async {
    if (state.isLoading) return;
    _teardownStream();
    state = state.copyWith(
      isLoading: true,
      clearErrorMessage: true,
      clearInfoMessage: true,
      clearDebrief: true,
    );

    try {
      final room = await _client.room.createRoom();
      final initialSnapshot = await _client.room.getRoomState(room.code);
      if (_disposed) return;

      state = state.copyWith(
        mode: SessionMode.host,
        roomCode: room.code,
        hostToken: room.hostToken,
        clearParticipant: true,
        snapshot: initialSnapshot,
        isLoading: false,
        infoMessage: 'War-Room ${room.code} online. Share code or QR to begin.',
        streamState: StreamConnectionState.connecting,
      );
      _subscribeToRoom(room.code);
    } catch (e) {
      if (_disposed) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: _formatError(e),
      );
    }
  }

  /// Joins an existing room as a Player with a callsign/nickname.
  Future<void> joinRoom({
    required String rawCode,
    required String rawNickname,
  }) async {
    if (state.isLoading) return;
    final code = extractRoomCodeFromInput(rawCode) ?? '';
    final nickname = rawNickname.trim();

    if (code.length != 6) {
      state = state.copyWith(
        errorMessage: 'Enter a valid 6-character room code.',
      );
      return;
    }
    if (nickname.isEmpty || nickname.length > 24) {
      state = state.copyWith(
        errorMessage: 'Enter a callsign between 1 and 24 characters.',
      );
      return;
    }

    _teardownStream();
    state = state.copyWith(
      isLoading: true,
      clearErrorMessage: true,
      clearInfoMessage: true,
      clearDebrief: true,
    );

    try {
      final participant = await _client.room.joinRoom(code, nickname);
      final initialSnapshot = await _client.room.getRoomState(code);
      if (_disposed) return;

      final roleTitle = SocRoleMeta.of(participant.role).title;
      state = state.copyWith(
        mode: SessionMode.player,
        roomCode: code,
        clearHostToken: true,
        participant: participant,
        snapshot: initialSnapshot,
        isLoading: false,
        infoMessage: 'Assigned specialist role: $roleTitle.',
        streamState: StreamConnectionState.connecting,
      );
      _subscribeToRoom(code);

      if (initialSnapshot.room.status == 'ended' &&
          initialSnapshot.room.currentWave > 0) {
        unawaited(loadDebrief());
      }
    } catch (e) {
      if (_disposed) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: _formatError(e),
      );
    }
  }

  /// Host-only: Launches Wave 1 of the simulation.
  Future<void> startSimulation() async {
    final code = state.roomCode;
    final hostToken = state.hostToken;
    if (code == null || hostToken == null || state.isLoading) return;

    state = state.copyWith(
      isLoading: true,
      clearErrorMessage: true,
      clearInfoMessage: true,
    );

    try {
      final updated = await _client.simulation.startSimulation(code, hostToken);
      if (_disposed) return;
      state = state.copyWith(
        snapshot: updated,
        isLoading: false,
      );
    } catch (e) {
      if (_disposed) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: _formatError(e),
      );
    }
  }

  /// Player: Executes a mitigation against [attackEventId].
  Future<void> executeMitigation(int attackEventId) async {
    final code = state.roomCode;
    final sessionToken = state.participant?.sessionToken;
    if (code == null || sessionToken == null) return;
    if (state.mitigatingEventId != null) return;

    state = state.copyWith(
      mitigatingEventId: attackEventId,
      clearErrorMessage: true,
      clearInfoMessage: true,
    );

    try {
      final updated = await _client.simulation.executeMitigation(
        code,
        sessionToken,
        attackEventId,
      );
      if (_disposed) return;
      state = state.copyWith(
        snapshot: updated,
        clearMitigatingEventId: true,
        infoMessage: 'Mitigation deployed (+8% Integrity, +100 Score)',
      );
      if (updated.room.status == 'ended' && updated.room.currentWave > 0) {
        unawaited(loadDebrief());
      }
    } catch (e) {
      if (_disposed) return;
      state = state.copyWith(
        clearMitigatingEventId: true,
        errorMessage: _formatError(e),
      );
    }
  }

  /// Host-only: Terminates the room cleanly and closes active streams.
  Future<void> endRoom({bool returnToHome = false}) async {
    final code = state.roomCode;
    final hostToken = state.hostToken;
    if (code == null || hostToken == null) {
      leaveToHome();
      return;
    }

    state = state.copyWith(isLoading: true, clearErrorMessage: true);
    try {
      final updated = await _client.room.resetOrCloseRoom(code, hostToken);
      if (_disposed) return;
      if (returnToHome || updated.room.currentWave == 0) {
        leaveToHome(
          infoMessage: 'Command room $code closed.',
        );
      } else {
        state = state.copyWith(
          snapshot: updated,
          isLoading: false,
          streamState: StreamConnectionState.ended,
        );
        unawaited(loadDebrief());
      }
    } catch (e) {
      if (_disposed) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: _formatError(e),
      );
    }
  }

  /// Loads the post-incident debrief summary for the current room.
  Future<void> loadDebrief() async {
    final code = state.roomCode;
    if (code == null || state.isDebriefLoading) return;

    state = state.copyWith(isDebriefLoading: true, clearErrorMessage: true);
    try {
      final report = await _client.simulation.getDebrief(code);
      if (_disposed) return;
      state = state.copyWith(
        debrief: report,
        isDebriefLoading: false,
      );
    } catch (e) {
      if (_disposed) return;
      state = state.copyWith(
        isDebriefLoading: false,
        errorMessage: _formatError(e),
      );
    }
  }

  /// Disconnects locally and returns to the Home screen.
  void leaveToHome({String? infoMessage}) {
    _teardownStream();
    state = BreachRoomState(
      mode: SessionMode.home,
      infoMessage: infoMessage,
      prefilledCode: state.prefilledCode,
    );
  }

  void _subscribeToRoom(String code) {
    _teardownStream();
    final gen = ++_streamGeneration;

    _roomSubscription = _client.room
        .watchRoom(code)
        .listen(
          (snapshot) {
            if (_disposed || gen != _streamGeneration) return;

            if (snapshot.room.status == 'ended' &&
                snapshot.room.currentWave == 0) {
              leaveToHome(infoMessage: 'Host closed room $code.');
              return;
            }

            final prevSnapshot = state.snapshot;
            String? eventToast;
            if (prevSnapshot != null) {
              if (snapshot.participants.length >
                  prevSnapshot.participants.length) {
                final latest = snapshot.participants.last;
                if (latest.id != state.participant?.id) {
                  eventToast =
                      '${latest.nickname} joined as ${SocRoleMeta.of(latest.role).title}.';
                }
              } else if (snapshot.room.currentWave >
                  prevSnapshot.room.currentWave) {
                eventToast =
                    'Wave ${snapshot.room.currentWave} escalated across network nodes!';
              }
            }

            final updatedMe = state.participant == null
                ? null
                : snapshot.participants.cast<Participant?>().firstWhere(
                    (p) => p?.id == state.participant!.id,
                    orElse: () => state.participant,
                  );

            state = state.copyWith(
              snapshot: snapshot,
              participant: updatedMe?.copyWith(
                sessionToken: state.participant!.sessionToken,
              ),
              infoMessage: eventToast,
              streamState: snapshot.room.status == 'ended'
                  ? StreamConnectionState.ended
                  : StreamConnectionState.connected,
            );

            if (snapshot.room.status == 'ended' &&
                snapshot.room.currentWave > 0 &&
                state.debrief == null &&
                !state.isDebriefLoading) {
              unawaited(loadDebrief());
            }
          },
          onError: (Object error) {
            if (_disposed || gen != _streamGeneration) return;
            _scheduleReconnect(code, gen);
          },
          onDone: () {
            if (_disposed || gen != _streamGeneration) return;
            final status = state.snapshot?.room.status;
            if (status != 'ended') {
              _scheduleReconnect(code, gen);
            } else {
              state = state.copyWith(streamState: StreamConnectionState.ended);
            }
          },
        );
  }

  void _scheduleReconnect(String code, int generation) {
    if (_disposed || generation != _streamGeneration) return;
    state = state.copyWith(streamState: StreamConnectionState.reconnecting);
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 1), () async {
      if (_disposed || generation != _streamGeneration) return;
      try {
        final latest = await _client.room.getRoomState(code);
        if (_disposed || generation != _streamGeneration) return;
        state = state.copyWith(snapshot: latest);
        if (latest.room.status == 'ended') {
          if (latest.room.currentWave == 0) {
            leaveToHome(infoMessage: 'Host closed room $code.');
          } else {
            state = state.copyWith(streamState: StreamConnectionState.ended);
            unawaited(loadDebrief());
          }
          return;
        }
        _subscribeToRoom(code);
      } catch (_) {
        _scheduleReconnect(code, generation);
      }
    });
  }

  void _teardownStream() {
    _streamGeneration++;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    unawaited(_roomSubscription?.cancel());
    _roomSubscription = null;
  }

  String _formatError(Object error) {
    if (error is BreachRoomException) {
      return error.message;
    }
    if (error is ServerpodClientException) {
      return error.message.isNotEmpty
          ? error.message
          : 'Unable to reach BreachRoom server. Check your connection.';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }
}
