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

abstract class ActionLog
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ActionLog._({
    this.id,
    required this.roomId,
    required this.participantId,
    required this.participantName,
    required this.role,
    required this.attackEventId,
    required this.actionName,
    required this.success,
    required this.message,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory ActionLog({
    int? id,
    required int roomId,
    required int participantId,
    required String participantName,
    required String role,
    required int attackEventId,
    required String actionName,
    required bool success,
    required String message,
    DateTime? timestamp,
  }) = _ActionLogImpl;

  factory ActionLog.fromJson(Map<String, dynamic> jsonSerialization) {
    return ActionLog(
      id: jsonSerialization['id'] as int?,
      roomId: jsonSerialization['roomId'] as int,
      participantId: jsonSerialization['participantId'] as int,
      participantName: jsonSerialization['participantName'] as String,
      role: jsonSerialization['role'] as String,
      attackEventId: jsonSerialization['attackEventId'] as int,
      actionName: jsonSerialization['actionName'] as String,
      success: _isc.BoolJsonExtension.fromJson(jsonSerialization['success']),
      message: jsonSerialization['message'] as String,
      timestamp: jsonSerialization['timestamp'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['timestamp']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int roomId;

  int participantId;

  String participantName;

  String role;

  int attackEventId;

  String actionName;

  bool success;

  String message;

  DateTime timestamp;

  /// Returns a shallow copy of this [ActionLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ActionLog copyWith({
    int? id,
    int? roomId,
    int? participantId,
    String? participantName,
    String? role,
    int? attackEventId,
    String? actionName,
    bool? success,
    String? message,
    DateTime? timestamp,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ActionLog',
      if (id != null) 'id': id,
      'roomId': roomId,
      'participantId': participantId,
      'participantName': participantName,
      'role': role,
      'attackEventId': attackEventId,
      'actionName': actionName,
      'success': success,
      'message': message,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ActionLog',
      if (id != null) 'id': id,
      'roomId': roomId,
      'participantId': participantId,
      'participantName': participantName,
      'role': role,
      'attackEventId': attackEventId,
      'actionName': actionName,
      'success': success,
      'message': message,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ActionLogImpl extends ActionLog {
  _ActionLogImpl({
    int? id,
    required int roomId,
    required int participantId,
    required String participantName,
    required String role,
    required int attackEventId,
    required String actionName,
    required bool success,
    required String message,
    DateTime? timestamp,
  }) : super._(
         id: id,
         roomId: roomId,
         participantId: participantId,
         participantName: participantName,
         role: role,
         attackEventId: attackEventId,
         actionName: actionName,
         success: success,
         message: message,
         timestamp: timestamp,
       );

  /// Returns a shallow copy of this [ActionLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ActionLog copyWith({
    Object? id = _Undefined,
    int? roomId,
    int? participantId,
    String? participantName,
    String? role,
    int? attackEventId,
    String? actionName,
    bool? success,
    String? message,
    DateTime? timestamp,
  }) {
    return ActionLog(
      id: id is int? ? id : this.id,
      roomId: roomId ?? this.roomId,
      participantId: participantId ?? this.participantId,
      participantName: participantName ?? this.participantName,
      role: role ?? this.role,
      attackEventId: attackEventId ?? this.attackEventId,
      actionName: actionName ?? this.actionName,
      success: success ?? this.success,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
