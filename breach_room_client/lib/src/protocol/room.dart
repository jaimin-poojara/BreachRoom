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

abstract class Room
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Room._({
    this.id,
    required this.code,
    required this.hostToken,
    String? status,
    int? currentWave,
    int? systemHealth,
    int? containmentScore,
    this.outcome,
    DateTime? createdAt,
  }) : status = status ?? 'waiting',
       currentWave = currentWave ?? 0,
       systemHealth = systemHealth ?? 100,
       containmentScore = containmentScore ?? 0,
       createdAt = createdAt ?? DateTime.now();

  factory Room({
    int? id,
    required String code,
    required String hostToken,
    String? status,
    int? currentWave,
    int? systemHealth,
    int? containmentScore,
    String? outcome,
    DateTime? createdAt,
  }) = _RoomImpl;

  factory Room.fromJson(Map<String, dynamic> jsonSerialization) {
    return Room(
      id: jsonSerialization['id'] as int?,
      code: jsonSerialization['code'] as String,
      hostToken: jsonSerialization['hostToken'] as String,
      status: jsonSerialization['status'] as String?,
      currentWave: jsonSerialization['currentWave'] as int?,
      systemHealth: jsonSerialization['systemHealth'] as int?,
      containmentScore: jsonSerialization['containmentScore'] as int?,
      outcome: jsonSerialization['outcome'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String code;

  String hostToken;

  String status;

  int currentWave;

  int systemHealth;

  int containmentScore;

  String? outcome;

  DateTime createdAt;

  /// Returns a shallow copy of this [Room]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Room copyWith({
    int? id,
    String? code,
    String? hostToken,
    String? status,
    int? currentWave,
    int? systemHealth,
    int? containmentScore,
    String? outcome,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Room',
      if (id != null) 'id': id,
      'code': code,
      'hostToken': hostToken,
      'status': status,
      'currentWave': currentWave,
      'systemHealth': systemHealth,
      'containmentScore': containmentScore,
      if (outcome != null) 'outcome': outcome,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Room',
      if (id != null) 'id': id,
      'code': code,
      'hostToken': hostToken,
      'status': status,
      'currentWave': currentWave,
      'systemHealth': systemHealth,
      'containmentScore': containmentScore,
      if (outcome != null) 'outcome': outcome,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RoomImpl extends Room {
  _RoomImpl({
    int? id,
    required String code,
    required String hostToken,
    String? status,
    int? currentWave,
    int? systemHealth,
    int? containmentScore,
    String? outcome,
    DateTime? createdAt,
  }) : super._(
         id: id,
         code: code,
         hostToken: hostToken,
         status: status,
         currentWave: currentWave,
         systemHealth: systemHealth,
         containmentScore: containmentScore,
         outcome: outcome,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Room]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Room copyWith({
    Object? id = _Undefined,
    String? code,
    String? hostToken,
    String? status,
    int? currentWave,
    int? systemHealth,
    int? containmentScore,
    Object? outcome = _Undefined,
    DateTime? createdAt,
  }) {
    return Room(
      id: id is int? ? id : this.id,
      code: code ?? this.code,
      hostToken: hostToken ?? this.hostToken,
      status: status ?? this.status,
      currentWave: currentWave ?? this.currentWave,
      systemHealth: systemHealth ?? this.systemHealth,
      containmentScore: containmentScore ?? this.containmentScore,
      outcome: outcome is String? ? outcome : this.outcome,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
