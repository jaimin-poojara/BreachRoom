/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'action_log.dart' as _iganvg86;
import 'attack_event.dart' as _i9fgj5r1;
import 'breach_room_exception.dart' as _i44atk1n;
import 'debrief_report.dart' as _iav6f7hc;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'participant.dart' as _ih83ei55;
import 'room.dart' as _ieflxecy;
import 'room_snapshot.dart' as _idho5v64;
export 'action_log.dart';
export 'attack_event.dart';
export 'breach_room_exception.dart';
export 'debrief_report.dart';
export 'greetings/greeting.dart';
export 'participant.dart';
export 'room.dart';
export 'room_snapshot.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_iganvg86.ActionLog>,
          _isc.getType<_i9fgj5r1.AttackEvent>,
          _isc.getType<_i44atk1n.BreachRoomException>,
          _isc.getType<_iav6f7hc.DebriefReport>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_ih83ei55.Participant>,
          _isc.getType<_ieflxecy.Room>,
          _isc.getType<_idho5v64.RoomSnapshot>,
          _isc.getType<_iganvg86.ActionLog?>,
          _isc.getType<_i9fgj5r1.AttackEvent?>,
          _isc.getType<_i44atk1n.BreachRoomException?>,
          _isc.getType<_iav6f7hc.DebriefReport?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_ih83ei55.Participant?>,
          _isc.getType<_ieflxecy.Room?>,
          _isc.getType<_idho5v64.RoomSnapshot?>,
          _isc.getType<List<_ih83ei55.Participant>>,
          _isc.getType<List<_iganvg86.ActionLog>>,
          _isc.getType<List<_i9fgj5r1.AttackEvent>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'ActionLog',
          'AttackEvent',
          'BreachRoomException',
          'DebriefReport',
          'Greeting',
          'Participant',
          'Room',
          'RoomSnapshot',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _iganvg86.ActionLog) {
      return _iganvg86.ActionLog.fromJson(data) as T;
    }
    if (t == _i9fgj5r1.AttackEvent) {
      return _i9fgj5r1.AttackEvent.fromJson(data) as T;
    }
    if (t == _i44atk1n.BreachRoomException) {
      return _i44atk1n.BreachRoomException.fromJson(data) as T;
    }
    if (t == _iav6f7hc.DebriefReport) {
      return _iav6f7hc.DebriefReport.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _ih83ei55.Participant) {
      return _ih83ei55.Participant.fromJson(data) as T;
    }
    if (t == _ieflxecy.Room) {
      return _ieflxecy.Room.fromJson(data) as T;
    }
    if (t == _idho5v64.RoomSnapshot) {
      return _idho5v64.RoomSnapshot.fromJson(data) as T;
    }
    if (t == _isc.getType<_iganvg86.ActionLog?>()) {
      return (data != null ? _iganvg86.ActionLog.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i9fgj5r1.AttackEvent?>()) {
      return (data != null ? _i9fgj5r1.AttackEvent.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i44atk1n.BreachRoomException?>()) {
      return (data != null
              ? _i44atk1n.BreachRoomException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iav6f7hc.DebriefReport?>()) {
      return (data != null ? _iav6f7hc.DebriefReport.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ih83ei55.Participant?>()) {
      return (data != null ? _ih83ei55.Participant.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ieflxecy.Room?>()) {
      return (data != null ? _ieflxecy.Room.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_idho5v64.RoomSnapshot?>()) {
      return (data != null ? _idho5v64.RoomSnapshot.fromJson(data) : null) as T;
    }
    if (t == List<_ih83ei55.Participant>) {
      return (data as List)
              .map((e) => deserialize<_ih83ei55.Participant>(e))
              .toList()
          as T;
    }
    if (t == List<_iganvg86.ActionLog>) {
      return (data as List)
              .map((e) => deserialize<_iganvg86.ActionLog>(e))
              .toList()
          as T;
    }
    if (t == List<_i9fgj5r1.AttackEvent>) {
      return (data as List)
              .map((e) => deserialize<_i9fgj5r1.AttackEvent>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _iganvg86.ActionLog => 'ActionLog',
      _i9fgj5r1.AttackEvent => 'AttackEvent',
      _i44atk1n.BreachRoomException => 'BreachRoomException',
      _iav6f7hc.DebriefReport => 'DebriefReport',
      _izw8z7ou.Greeting => 'Greeting',
      _ih83ei55.Participant => 'Participant',
      _ieflxecy.Room => 'Room',
      _idho5v64.RoomSnapshot => 'RoomSnapshot',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('breach_room.', '');
    }

    switch (data) {
      case _iganvg86.ActionLog():
        return 'ActionLog';
      case _i9fgj5r1.AttackEvent():
        return 'AttackEvent';
      case _i44atk1n.BreachRoomException():
        return 'BreachRoomException';
      case _iav6f7hc.DebriefReport():
        return 'DebriefReport';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _ih83ei55.Participant():
        return 'Participant';
      case _ieflxecy.Room():
        return 'Room';
      case _idho5v64.RoomSnapshot():
        return 'RoomSnapshot';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'ActionLog') {
      return deserialize<_iganvg86.ActionLog>(data['data']);
    }
    if (dataClassName == 'AttackEvent') {
      return deserialize<_i9fgj5r1.AttackEvent>(data['data']);
    }
    if (dataClassName == 'BreachRoomException') {
      return deserialize<_i44atk1n.BreachRoomException>(data['data']);
    }
    if (dataClassName == 'DebriefReport') {
      return deserialize<_iav6f7hc.DebriefReport>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'Participant') {
      return deserialize<_ih83ei55.Participant>(data['data']);
    }
    if (dataClassName == 'Room') {
      return deserialize<_ieflxecy.Room>(data['data']);
    }
    if (dataClassName == 'RoomSnapshot') {
      return deserialize<_idho5v64.RoomSnapshot>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('breach_room', this);
    _iacc.Protocol().registerHostProtocol('breach_room', this);
  }

  @override
  String getModuleName() => 'breach_room';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
