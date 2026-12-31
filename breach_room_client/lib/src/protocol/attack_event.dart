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

abstract class AttackEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AttackEvent._({
    this.id,
    required this.roomId,
    required this.waveNumber,
    required this.targetNode,
    required this.attackType,
    required this.title,
    required this.description,
    required this.requiredRole,
    required this.actionLabel,
    this.dependencyEventId,
    required this.severity,
    String? status,
    DateTime? createdAt,
    this.resolvedAt,
  }) : status = status ?? 'active',
       createdAt = createdAt ?? DateTime.now();

  factory AttackEvent({
    int? id,
    required int roomId,
    required int waveNumber,
    required String targetNode,
    required String attackType,
    required String title,
    required String description,
    required String requiredRole,
    required String actionLabel,
    int? dependencyEventId,
    required int severity,
    String? status,
    DateTime? createdAt,
    DateTime? resolvedAt,
  }) = _AttackEventImpl;

  factory AttackEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return AttackEvent(
      id: jsonSerialization['id'] as int?,
      roomId: jsonSerialization['roomId'] as int,
      waveNumber: jsonSerialization['waveNumber'] as int,
      targetNode: jsonSerialization['targetNode'] as String,
      attackType: jsonSerialization['attackType'] as String,
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      requiredRole: jsonSerialization['requiredRole'] as String,
      actionLabel: jsonSerialization['actionLabel'] as String,
      dependencyEventId: jsonSerialization['dependencyEventId'] as int?,
      severity: jsonSerialization['severity'] as int,
      status: jsonSerialization['status'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      resolvedAt: jsonSerialization['resolvedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['resolvedAt'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int roomId;

  int waveNumber;

  String targetNode;

  String attackType;

  String title;

  String description;

  String requiredRole;

  String actionLabel;

  int? dependencyEventId;

  int severity;

  String status;

  DateTime createdAt;

  DateTime? resolvedAt;

  /// Returns a shallow copy of this [AttackEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AttackEvent copyWith({
    int? id,
    int? roomId,
    int? waveNumber,
    String? targetNode,
    String? attackType,
    String? title,
    String? description,
    String? requiredRole,
    String? actionLabel,
    int? dependencyEventId,
    int? severity,
    String? status,
    DateTime? createdAt,
    DateTime? resolvedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AttackEvent',
      if (id != null) 'id': id,
      'roomId': roomId,
      'waveNumber': waveNumber,
      'targetNode': targetNode,
      'attackType': attackType,
      'title': title,
      'description': description,
      'requiredRole': requiredRole,
      'actionLabel': actionLabel,
      if (dependencyEventId != null) 'dependencyEventId': dependencyEventId,
      'severity': severity,
      'status': status,
      'createdAt': createdAt.toJson(),
      if (resolvedAt != null) 'resolvedAt': resolvedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AttackEvent',
      if (id != null) 'id': id,
      'roomId': roomId,
      'waveNumber': waveNumber,
      'targetNode': targetNode,
      'attackType': attackType,
      'title': title,
      'description': description,
      'requiredRole': requiredRole,
      'actionLabel': actionLabel,
      if (dependencyEventId != null) 'dependencyEventId': dependencyEventId,
      'severity': severity,
      'status': status,
      'createdAt': createdAt.toJson(),
      if (resolvedAt != null) 'resolvedAt': resolvedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AttackEventImpl extends AttackEvent {
  _AttackEventImpl({
    int? id,
    required int roomId,
    required int waveNumber,
    required String targetNode,
    required String attackType,
    required String title,
    required String description,
    required String requiredRole,
    required String actionLabel,
    int? dependencyEventId,
    required int severity,
    String? status,
    DateTime? createdAt,
    DateTime? resolvedAt,
  }) : super._(
         id: id,
         roomId: roomId,
         waveNumber: waveNumber,
         targetNode: targetNode,
         attackType: attackType,
         title: title,
         description: description,
         requiredRole: requiredRole,
         actionLabel: actionLabel,
         dependencyEventId: dependencyEventId,
         severity: severity,
         status: status,
         createdAt: createdAt,
         resolvedAt: resolvedAt,
       );

  /// Returns a shallow copy of this [AttackEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AttackEvent copyWith({
    Object? id = _Undefined,
    int? roomId,
    int? waveNumber,
    String? targetNode,
    String? attackType,
    String? title,
    String? description,
    String? requiredRole,
    String? actionLabel,
    Object? dependencyEventId = _Undefined,
    int? severity,
    String? status,
    DateTime? createdAt,
    DateTime? resolvedAt = const _isc.$UndefinedDateTime(),
  }) {
    return AttackEvent(
      id: id is int? ? id : this.id,
      roomId: roomId ?? this.roomId,
      waveNumber: waveNumber ?? this.waveNumber,
      targetNode: targetNode ?? this.targetNode,
      attackType: attackType ?? this.attackType,
      title: title ?? this.title,
      description: description ?? this.description,
      requiredRole: requiredRole ?? this.requiredRole,
      actionLabel: actionLabel ?? this.actionLabel,
      dependencyEventId: dependencyEventId is int?
          ? dependencyEventId
          : this.dependencyEventId,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      resolvedAt: resolvedAt is _isc.UndefinedSentinel
          ? this.resolvedAt
          : resolvedAt,
    );
  }
}
