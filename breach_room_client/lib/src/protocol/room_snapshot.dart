/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:breach_room_client/src/protocol/protocol.dart' as _ibkkb3ky;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'action_log.dart' as _iganvg86;
import 'attack_event.dart' as _i9fgj5r1;
import 'participant.dart' as _ih83ei55;
import 'room.dart' as _ieflxecy;

abstract class RoomSnapshot
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RoomSnapshot._({
    required this.room,
    required this.participants,
    required this.attackEvents,
    required this.recentLogs,
  });

  factory RoomSnapshot({
    required _ieflxecy.Room room,
    required List<_ih83ei55.Participant> participants,
    required List<_i9fgj5r1.AttackEvent> attackEvents,
    required List<_iganvg86.ActionLog> recentLogs,
  }) = _RoomSnapshotImpl;

  factory RoomSnapshot.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomSnapshot(
      room: _ibkkb3ky.Protocol().deserialize<_ieflxecy.Room>(
        jsonSerialization['room'],
      ),
      participants: _ibkkb3ky.Protocol()
          .deserialize<List<_ih83ei55.Participant>>(
            jsonSerialization['participants'],
          ),
      attackEvents: _ibkkb3ky.Protocol()
          .deserialize<List<_i9fgj5r1.AttackEvent>>(
            jsonSerialization['attackEvents'],
          ),
      recentLogs: _ibkkb3ky.Protocol().deserialize<List<_iganvg86.ActionLog>>(
        jsonSerialization['recentLogs'],
      ),
    );
  }

  _ieflxecy.Room room;

  List<_ih83ei55.Participant> participants;

  List<_i9fgj5r1.AttackEvent> attackEvents;

  List<_iganvg86.ActionLog> recentLogs;

  /// Returns a shallow copy of this [RoomSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoomSnapshot copyWith({
    _ieflxecy.Room? room,
    List<_ih83ei55.Participant>? participants,
    List<_i9fgj5r1.AttackEvent>? attackEvents,
    List<_iganvg86.ActionLog>? recentLogs,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomSnapshot',
      'room': room.toJson(),
      'participants': participants.toJson(valueToJson: (v) => v.toJson()),
      'attackEvents': attackEvents.toJson(valueToJson: (v) => v.toJson()),
      'recentLogs': recentLogs.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomSnapshot',
      'room': room.toJsonForProtocol(),
      'participants': participants.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'attackEvents': attackEvents.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'recentLogs': recentLogs.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _RoomSnapshotImpl extends RoomSnapshot {
  _RoomSnapshotImpl({
    required _ieflxecy.Room room,
    required List<_ih83ei55.Participant> participants,
    required List<_i9fgj5r1.AttackEvent> attackEvents,
    required List<_iganvg86.ActionLog> recentLogs,
  }) : super._(
         room: room,
         participants: participants,
         attackEvents: attackEvents,
         recentLogs: recentLogs,
       );

  /// Returns a shallow copy of this [RoomSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RoomSnapshot copyWith({
    _ieflxecy.Room? room,
    List<_ih83ei55.Participant>? participants,
    List<_i9fgj5r1.AttackEvent>? attackEvents,
    List<_iganvg86.ActionLog>? recentLogs,
  }) {
    return RoomSnapshot(
      room: room ?? this.room.copyWith(),
      participants:
          participants ?? this.participants.map((e0) => e0.copyWith()).toList(),
      attackEvents:
          attackEvents ?? this.attackEvents.map((e0) => e0.copyWith()).toList(),
      recentLogs:
          recentLogs ?? this.recentLogs.map((e0) => e0.copyWith()).toList(),
    );
  }
}
