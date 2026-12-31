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
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

abstract class AttackEvent
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      resolvedAt: jsonSerialization['resolvedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['resolvedAt']),
    );
  }

  static final t = AttackEventTable();

  static const db = AttackEventRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [AttackEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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
    DateTime? resolvedAt = const _is.$UndefinedDateTime(),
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

  static AttackEventInclude include() {
    return AttackEventInclude._();
  }

  static AttackEventIncludeList includeList({
    _is.WhereExpressionBuilder<AttackEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AttackEventTable>? orderBy,
    _is.OrderByListBuilder<AttackEventTable>? orderByList,
    AttackEventInclude? include,
  }) {
    return AttackEventIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AttackEvent.t),
      orderByList: orderByList?.call(AttackEvent.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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
    DateTime? resolvedAt = const _is.$UndefinedDateTime(),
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
      resolvedAt: resolvedAt is _is.UndefinedSentinel
          ? this.resolvedAt
          : resolvedAt,
    );
  }
}

class AttackEventUpdateTable extends _is.UpdateTable<AttackEventTable> {
  AttackEventUpdateTable(super.table);

  _is.ColumnValue<int, int> roomId(int value) => _is.ColumnValue(
    table.roomId,
    value,
  );

  _is.ColumnValue<int, int> waveNumber(int value) => _is.ColumnValue(
    table.waveNumber,
    value,
  );

  _is.ColumnValue<String, String> targetNode(String value) => _is.ColumnValue(
    table.targetNode,
    value,
  );

  _is.ColumnValue<String, String> attackType(String value) => _is.ColumnValue(
    table.attackType,
    value,
  );

  _is.ColumnValue<String, String> title(String value) => _is.ColumnValue(
    table.title,
    value,
  );

  _is.ColumnValue<String, String> description(String value) => _is.ColumnValue(
    table.description,
    value,
  );

  _is.ColumnValue<String, String> requiredRole(String value) => _is.ColumnValue(
    table.requiredRole,
    value,
  );

  _is.ColumnValue<String, String> actionLabel(String value) => _is.ColumnValue(
    table.actionLabel,
    value,
  );

  _is.ColumnValue<int, int> dependencyEventId(int? value) => _is.ColumnValue(
    table.dependencyEventId,
    value,
  );

  _is.ColumnValue<int, int> severity(int value) => _is.ColumnValue(
    table.severity,
    value,
  );

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> resolvedAt(DateTime? value) =>
      _is.ColumnValue(
        table.resolvedAt,
        value,
      );
}

class AttackEventTable extends _is.Table<int?> {
  AttackEventTable({super.tableRelation}) : super(tableName: 'attack_events') {
    updateTable = AttackEventUpdateTable(this);
    roomId = _is.ColumnInt(
      'roomId',
      this,
    );
    waveNumber = _is.ColumnInt(
      'waveNumber',
      this,
    );
    targetNode = _is.ColumnString(
      'targetNode',
      this,
    );
    attackType = _is.ColumnString(
      'attackType',
      this,
    );
    title = _is.ColumnString(
      'title',
      this,
    );
    description = _is.ColumnString(
      'description',
      this,
    );
    requiredRole = _is.ColumnString(
      'requiredRole',
      this,
    );
    actionLabel = _is.ColumnString(
      'actionLabel',
      this,
    );
    dependencyEventId = _is.ColumnInt(
      'dependencyEventId',
      this,
    );
    severity = _is.ColumnInt(
      'severity',
      this,
    );
    status = _is.ColumnString(
      'status',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    resolvedAt = _is.ColumnDateTime(
      'resolvedAt',
      this,
    );
  }

  late final AttackEventUpdateTable updateTable;

  late final _is.ColumnInt roomId;

  late final _is.ColumnInt waveNumber;

  late final _is.ColumnString targetNode;

  late final _is.ColumnString attackType;

  late final _is.ColumnString title;

  late final _is.ColumnString description;

  late final _is.ColumnString requiredRole;

  late final _is.ColumnString actionLabel;

  late final _is.ColumnInt dependencyEventId;

  late final _is.ColumnInt severity;

  late final _is.ColumnString status;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime resolvedAt;

  @override
  List<_is.Column> get columns => [
    id,
    roomId,
    waveNumber,
    targetNode,
    attackType,
    title,
    description,
    requiredRole,
    actionLabel,
    dependencyEventId,
    severity,
    status,
    createdAt,
    resolvedAt,
  ];
}

class AttackEventInclude extends _is.IncludeObject {
  AttackEventInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => AttackEvent.t;
}

class AttackEventIncludeList extends _is.IncludeList {
  AttackEventIncludeList._({
    _is.WhereExpressionBuilder<AttackEventTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AttackEvent.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => AttackEvent.t;
}

class AttackEventRepository {
  const AttackEventRepository._();

  /// Returns a list of [AttackEvent]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<AttackEvent>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AttackEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AttackEventTable>? orderBy,
    _is.OrderByListBuilder<AttackEventTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AttackEvent>(
      where: where?.call(AttackEvent.t),
      orderBy: orderBy?.call(AttackEvent.t),
      orderByList: orderByList?.call(AttackEvent.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [AttackEvent]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `AttackEvent.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<AttackEvent>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AttackEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AttackEventTable>? orderBy,
    _is.OrderByListBuilder<AttackEventTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<AttackEvent>(
      where: where?.call(AttackEvent.t),
      orderBy: orderBy?.call(AttackEvent.t),
      orderByList: orderByList?.call(AttackEvent.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [AttackEvent] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<AttackEvent?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AttackEventTable>? where,
    int? offset,
    _is.OrderByBuilder<AttackEventTable>? orderBy,
    _is.OrderByListBuilder<AttackEventTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AttackEvent>(
      where: where?.call(AttackEvent.t),
      orderBy: orderBy?.call(AttackEvent.t),
      orderByList: orderByList?.call(AttackEvent.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AttackEvent] by its [id] or null if no such row exists.
  Future<AttackEvent?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AttackEvent>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AttackEvent]s in the list and returns the inserted rows.
  ///
  /// The returned [AttackEvent]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AttackEvent>> insert(
    _is.DatabaseSession session,
    List<AttackEvent> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<AttackEvent>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [AttackEvent] and returns the inserted row.
  ///
  /// The returned [AttackEvent] will have its `id` field set.
  Future<AttackEvent> insertRow(
    _is.DatabaseSession session,
    AttackEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<AttackEvent>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [AttackEvent]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [AttackEvent]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AttackEvent>> upsert(
    _is.DatabaseSession session,
    List<AttackEvent> rows, {
    required _is.ColumnSelections<AttackEventTable> conflictColumns,
    _is.ColumnSelections<AttackEventTable>? updateColumns,
    _is.WhereExpressionBuilder<AttackEventTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<AttackEvent>(
      rows,
      conflictColumns: conflictColumns(AttackEvent.t),
      updateColumns: updateColumns?.call(AttackEvent.t),
      updateWhere: updateWhere?.call(AttackEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [AttackEvent] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [AttackEvent] will have its `id` field set.
  Future<AttackEvent?> upsertRow(
    _is.DatabaseSession session,
    AttackEvent row, {
    required _is.ColumnSelections<AttackEventTable> conflictColumns,
    _is.ColumnSelections<AttackEventTable>? updateColumns,
    _is.WhereExpressionBuilder<AttackEventTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<AttackEvent>(
      row,
      conflictColumns: conflictColumns(AttackEvent.t),
      updateColumns: updateColumns?.call(AttackEvent.t),
      updateWhere: updateWhere?.call(AttackEvent.t),
      transaction: transaction,
    );
  }

  /// Updates all [AttackEvent]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AttackEvent>> update(
    _is.DatabaseSession session,
    List<AttackEvent> rows, {
    _is.ColumnSelections<AttackEventTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<AttackEvent>(
      rows,
      columns: columns?.call(AttackEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [AttackEvent]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AttackEvent> updateRow(
    _is.DatabaseSession session,
    AttackEvent row, {
    _is.ColumnSelections<AttackEventTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<AttackEvent>(
      row,
      columns: columns?.call(AttackEvent.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AttackEvent] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AttackEvent?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<AttackEventUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<AttackEvent>(
      id,
      columnValues: columnValues(AttackEvent.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AttackEvent]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AttackEvent>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<AttackEventUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<AttackEventTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AttackEventTable>? orderBy,
    _is.OrderByListBuilder<AttackEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<AttackEvent>(
      columnValues: columnValues(AttackEvent.t.updateTable),
      where: where(AttackEvent.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AttackEvent.t),
      orderByList: orderByList?.call(AttackEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [AttackEvent]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AttackEvent>> delete(
    _is.DatabaseSession session,
    List<AttackEvent> rows, {
    _is.OrderByBuilder<AttackEventTable>? orderBy,
    _is.OrderByListBuilder<AttackEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<AttackEvent>(
      rows,
      orderBy: orderBy?.call(AttackEvent.t),
      orderByList: orderByList?.call(AttackEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [AttackEvent].
  Future<AttackEvent> deleteRow(
    _is.DatabaseSession session,
    AttackEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AttackEvent>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AttackEvent>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AttackEventTable> where,
    _is.OrderByBuilder<AttackEventTable>? orderBy,
    _is.OrderByListBuilder<AttackEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<AttackEvent>(
      where: where(AttackEvent.t),
      orderBy: orderBy?.call(AttackEvent.t),
      orderByList: orderByList?.call(AttackEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AttackEventTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<AttackEvent>(
      where: where?.call(AttackEvent.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AttackEvent] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AttackEventTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AttackEvent>(
      where: where(AttackEvent.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
