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

abstract class BreachRoomException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  BreachRoomException._({
    required this.message,
    this.code,
  });

  factory BreachRoomException({
    required String message,
    String? code,
  }) = _BreachRoomExceptionImpl;

  factory BreachRoomException.fromJson(Map<String, dynamic> jsonSerialization) {
    return BreachRoomException(
      message: jsonSerialization['message'] as String,
      code: jsonSerialization['code'] as String?,
    );
  }

  String message;

  String? code;

  /// Returns a shallow copy of this [BreachRoomException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  BreachRoomException copyWith({
    String? message,
    String? code,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BreachRoomException',
      'message': message,
      if (code != null) 'code': code,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BreachRoomException',
      'message': message,
      if (code != null) 'code': code,
    };
  }

  @override
  String toString() {
    return 'BreachRoomException(message: $message, code: $code)';
  }
}

class _Undefined {}

class _BreachRoomExceptionImpl extends BreachRoomException {
  _BreachRoomExceptionImpl({
    required String message,
    String? code,
  }) : super._(
         message: message,
         code: code,
       );

  /// Returns a shallow copy of this [BreachRoomException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  BreachRoomException copyWith({
    String? message,
    Object? code = _Undefined,
  }) {
    return BreachRoomException(
      message: message ?? this.message,
      code: code is String? ? code : this.code,
    );
  }
}
