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
import 'participant.dart' as _ih83ei55;
import 'room.dart' as _ieflxecy;

abstract class DebriefReport
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DebriefReport._({
    required this.room,
    required this.participants,
    this.mvpParticipant,
    required this.timeline,
    required this.totalMitigated,
  });

  factory DebriefReport({
    required _ieflxecy.Room room,
    required List<_ih83ei55.Participant> participants,
    _ih83ei55.Participant? mvpParticipant,
    required List<_iganvg86.ActionLog> timeline,
    required int totalMitigated,
  }) = _DebriefReportImpl;

  factory DebriefReport.fromJson(Map<String, dynamic> jsonSerialization) {
    return DebriefReport(
      room: _ibkkb3ky.Protocol().deserialize<_ieflxecy.Room>(
        jsonSerialization['room'],
      ),
      participants: _ibkkb3ky.Protocol()
          .deserialize<List<_ih83ei55.Participant>>(
            jsonSerialization['participants'],
          ),
      mvpParticipant: jsonSerialization['mvpParticipant'] == null
          ? null
          : _ibkkb3ky.Protocol().deserialize<_ih83ei55.Participant>(
              jsonSerialization['mvpParticipant'],
            ),
      timeline: _ibkkb3ky.Protocol().deserialize<List<_iganvg86.ActionLog>>(
        jsonSerialization['timeline'],
      ),
      totalMitigated: jsonSerialization['totalMitigated'] as int,
    );
  }

  _ieflxecy.Room room;

  List<_ih83ei55.Participant> participants;

  _ih83ei55.Participant? mvpParticipant;

  List<_iganvg86.ActionLog> timeline;

  int totalMitigated;

  /// Returns a shallow copy of this [DebriefReport]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DebriefReport copyWith({
    _ieflxecy.Room? room,
    List<_ih83ei55.Participant>? participants,
    _ih83ei55.Participant? mvpParticipant =
        const _UndefinedDebriefReport$mvpParticipant(),
    List<_iganvg86.ActionLog>? timeline,
    int? totalMitigated,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DebriefReport',
      'room': room.toJson(),
      'participants': participants.toJson(valueToJson: (v) => v.toJson()),
      if (mvpParticipant != null) 'mvpParticipant': mvpParticipant?.toJson(),
      'timeline': timeline.toJson(valueToJson: (v) => v.toJson()),
      'totalMitigated': totalMitigated,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DebriefReport',
      'room': room.toJsonForProtocol(),
      'participants': participants.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      if (mvpParticipant != null)
        'mvpParticipant': mvpParticipant?.toJsonForProtocol(),
      'timeline': timeline.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'totalMitigated': totalMitigated,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _UndefinedDebriefReport$mvpParticipant extends _isc.UndefinedSentinel
    implements _ih83ei55.Participant {
  const _UndefinedDebriefReport$mvpParticipant();
}

class _DebriefReportImpl extends DebriefReport {
  _DebriefReportImpl({
    required _ieflxecy.Room room,
    required List<_ih83ei55.Participant> participants,
    _ih83ei55.Participant? mvpParticipant,
    required List<_iganvg86.ActionLog> timeline,
    required int totalMitigated,
  }) : super._(
         room: room,
         participants: participants,
         mvpParticipant: mvpParticipant,
         timeline: timeline,
         totalMitigated: totalMitigated,
       );

  /// Returns a shallow copy of this [DebriefReport]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DebriefReport copyWith({
    _ieflxecy.Room? room,
    List<_ih83ei55.Participant>? participants,
    _ih83ei55.Participant? mvpParticipant =
        const _UndefinedDebriefReport$mvpParticipant(),
    List<_iganvg86.ActionLog>? timeline,
    int? totalMitigated,
  }) {
    return DebriefReport(
      room: room ?? this.room.copyWith(),
      participants:
          participants ?? this.participants.map((e0) => e0.copyWith()).toList(),
      mvpParticipant: mvpParticipant is _isc.UndefinedSentinel
          ? this.mvpParticipant?.copyWith()
          : mvpParticipant,
      timeline: timeline ?? this.timeline.map((e0) => e0.copyWith()).toList(),
      totalMitigated: totalMitigated ?? this.totalMitigated,
    );
  }
}
