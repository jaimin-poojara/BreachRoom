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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class Participant
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Participant._({
    this.id,
    required this.roomId,
    required this.nickname,
    required this.role,
    required this.sessionToken,
    int? actionsTaken,
    DateTime? joinedAt,
  }) : actionsTaken = actionsTaken ?? 0,
       joinedAt = joinedAt ?? DateTime.now();

  factory Participant({
    int? id,
    required int roomId,
    required String nickname,
    required String role,
    required String sessionToken,
    int? actionsTaken,
    DateTime? joinedAt,
  }) = _ParticipantImpl;

  factory Participant.fromJson(Map<String, dynamic> jsonSerialization) {
    return Participant(
      id: jsonSerialization['id'] as int?,
      roomId: jsonSerialization['roomId'] as int,
      nickname: jsonSerialization['nickname'] as String,
      role: jsonSerialization['role'] as String,
      sessionToken: jsonSerialization['sessionToken'] as String,
      actionsTaken: jsonSerialization['actionsTaken'] as int?,
      joinedAt: jsonSerialization['joinedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['joinedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int roomId;

  String nickname;

  String role;

  String sessionToken;

  int actionsTaken;

  DateTime joinedAt;

  /// Returns a shallow copy of this [Participant]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Participant copyWith({
    int? id,
    int? roomId,
    String? nickname,
    String? role,
    String? sessionToken,
    int? actionsTaken,
    DateTime? joinedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Participant',
      if (id != null) 'id': id,
      'roomId': roomId,
      'nickname': nickname,
      'role': role,
      'sessionToken': sessionToken,
      'actionsTaken': actionsTaken,
      'joinedAt': joinedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Participant',
      if (id != null) 'id': id,
      'roomId': roomId,
      'nickname': nickname,
      'role': role,
      'sessionToken': sessionToken,
      'actionsTaken': actionsTaken,
      'joinedAt': joinedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ParticipantImpl extends Participant {
  _ParticipantImpl({
    int? id,
    required int roomId,
    required String nickname,
    required String role,
    required String sessionToken,
    int? actionsTaken,
    DateTime? joinedAt,
  }) : super._(
         id: id,
         roomId: roomId,
         nickname: nickname,
         role: role,
         sessionToken: sessionToken,
         actionsTaken: actionsTaken,
         joinedAt: joinedAt,
       );

  /// Returns a shallow copy of this [Participant]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Participant copyWith({
    Object? id = _Undefined,
    int? roomId,
    String? nickname,
    String? role,
    String? sessionToken,
    int? actionsTaken,
    DateTime? joinedAt,
  }) {
    return Participant(
      id: id is int? ? id : this.id,
      roomId: roomId ?? this.roomId,
      nickname: nickname ?? this.nickname,
      role: role ?? this.role,
      sessionToken: sessionToken ?? this.sessionToken,
      actionsTaken: actionsTaken ?? this.actionsTaken,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}
