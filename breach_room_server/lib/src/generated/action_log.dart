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

abstract class ActionLog
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
      success: _is.BoolJsonExtension.fromJson(jsonSerialization['success']),
      message: jsonSerialization['message'] as String,
      timestamp: jsonSerialization['timestamp'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['timestamp']),
    );
  }

  static final t = ActionLogTable();

  static const db = ActionLogRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ActionLog]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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

  static ActionLogInclude include() {
    return ActionLogInclude._();
  }

  static ActionLogIncludeList includeList({
    _is.WhereExpressionBuilder<ActionLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ActionLogTable>? orderBy,
    _is.OrderByListBuilder<ActionLogTable>? orderByList,
    ActionLogInclude? include,
  }) {
    return ActionLogIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ActionLog.t),
      orderByList: orderByList?.call(ActionLog.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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

class ActionLogUpdateTable extends _is.UpdateTable<ActionLogTable> {
  ActionLogUpdateTable(super.table);

  _is.ColumnValue<int, int> roomId(int value) => _is.ColumnValue(
    table.roomId,
    value,
  );

  _is.ColumnValue<int, int> participantId(int value) => _is.ColumnValue(
    table.participantId,
    value,
  );

  _is.ColumnValue<String, String> participantName(String value) =>
      _is.ColumnValue(
        table.participantName,
        value,
      );

  _is.ColumnValue<String, String> role(String value) => _is.ColumnValue(
    table.role,
    value,
  );

  _is.ColumnValue<int, int> attackEventId(int value) => _is.ColumnValue(
    table.attackEventId,
    value,
  );

  _is.ColumnValue<String, String> actionName(String value) => _is.ColumnValue(
    table.actionName,
    value,
  );

  _is.ColumnValue<bool, bool> success(bool value) => _is.ColumnValue(
    table.success,
    value,
  );

  _is.ColumnValue<String, String> message(String value) => _is.ColumnValue(
    table.message,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> timestamp(DateTime value) =>
      _is.ColumnValue(
        table.timestamp,
        value,
      );
}

class ActionLogTable extends _is.Table<int?> {
  ActionLogTable({super.tableRelation}) : super(tableName: 'action_logs') {
    updateTable = ActionLogUpdateTable(this);
    roomId = _is.ColumnInt(
      'roomId',
      this,
    );
    participantId = _is.ColumnInt(
      'participantId',
      this,
    );
    participantName = _is.ColumnString(
      'participantName',
      this,
    );
    role = _is.ColumnString(
      'role',
      this,
    );
    attackEventId = _is.ColumnInt(
      'attackEventId',
      this,
    );
    actionName = _is.ColumnString(
      'actionName',
      this,
    );
    success = _is.ColumnBool(
      'success',
      this,
    );
    message = _is.ColumnString(
      'message',
      this,
    );
    timestamp = _is.ColumnDateTime(
      'timestamp',
      this,
      hasDefault: true,
    );
  }

  late final ActionLogUpdateTable updateTable;

  late final _is.ColumnInt roomId;

  late final _is.ColumnInt participantId;

  late final _is.ColumnString participantName;

  late final _is.ColumnString role;

  late final _is.ColumnInt attackEventId;

  late final _is.ColumnString actionName;

  late final _is.ColumnBool success;

  late final _is.ColumnString message;

  late final _is.ColumnDateTime timestamp;

  @override
  List<_is.Column> get columns => [
    id,
    roomId,
    participantId,
    participantName,
    role,
    attackEventId,
    actionName,
    success,
    message,
    timestamp,
  ];
}

class ActionLogInclude extends _is.IncludeObject {
  ActionLogInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ActionLog.t;
}

class ActionLogIncludeList extends _is.IncludeList {
  ActionLogIncludeList._({
    _is.WhereExpressionBuilder<ActionLogTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ActionLog.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ActionLog.t;
}

class ActionLogRepository {
  const ActionLogRepository._();

  /// Returns a list of [ActionLog]s matching the given query parameters.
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
  Future<List<ActionLog>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ActionLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ActionLogTable>? orderBy,
    _is.OrderByListBuilder<ActionLogTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ActionLog>(
      where: where?.call(ActionLog.t),
      orderBy: orderBy?.call(ActionLog.t),
      orderByList: orderByList?.call(ActionLog.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ActionLog]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ActionLog.t`.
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
  _ida.Stream<List<ActionLog>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ActionLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ActionLogTable>? orderBy,
    _is.OrderByListBuilder<ActionLogTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ActionLog>(
      where: where?.call(ActionLog.t),
      orderBy: orderBy?.call(ActionLog.t),
      orderByList: orderByList?.call(ActionLog.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ActionLog] matching the given query parameters.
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
  Future<ActionLog?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ActionLogTable>? where,
    int? offset,
    _is.OrderByBuilder<ActionLogTable>? orderBy,
    _is.OrderByListBuilder<ActionLogTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ActionLog>(
      where: where?.call(ActionLog.t),
      orderBy: orderBy?.call(ActionLog.t),
      orderByList: orderByList?.call(ActionLog.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ActionLog] by its [id] or null if no such row exists.
  Future<ActionLog?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ActionLog>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ActionLog]s in the list and returns the inserted rows.
  ///
  /// The returned [ActionLog]s will have their `id` fields set.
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
  Future<List<ActionLog>> insert(
    _is.DatabaseSession session,
    List<ActionLog> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ActionLog>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ActionLog] and returns the inserted row.
  ///
  /// The returned [ActionLog] will have its `id` field set.
  Future<ActionLog> insertRow(
    _is.DatabaseSession session,
    ActionLog row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ActionLog>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ActionLog]s in the list and returns the resulting rows.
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
  /// The returned [ActionLog]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ActionLog>> upsert(
    _is.DatabaseSession session,
    List<ActionLog> rows, {
    required _is.ColumnSelections<ActionLogTable> conflictColumns,
    _is.ColumnSelections<ActionLogTable>? updateColumns,
    _is.WhereExpressionBuilder<ActionLogTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ActionLog>(
      rows,
      conflictColumns: conflictColumns(ActionLog.t),
      updateColumns: updateColumns?.call(ActionLog.t),
      updateWhere: updateWhere?.call(ActionLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ActionLog] and returns the resulting row.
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
  /// The returned [ActionLog] will have its `id` field set.
  Future<ActionLog?> upsertRow(
    _is.DatabaseSession session,
    ActionLog row, {
    required _is.ColumnSelections<ActionLogTable> conflictColumns,
    _is.ColumnSelections<ActionLogTable>? updateColumns,
    _is.WhereExpressionBuilder<ActionLogTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ActionLog>(
      row,
      conflictColumns: conflictColumns(ActionLog.t),
      updateColumns: updateColumns?.call(ActionLog.t),
      updateWhere: updateWhere?.call(ActionLog.t),
      transaction: transaction,
    );
  }

  /// Updates all [ActionLog]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ActionLog>> update(
    _is.DatabaseSession session,
    List<ActionLog> rows, {
    _is.ColumnSelections<ActionLogTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ActionLog>(
      rows,
      columns: columns?.call(ActionLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ActionLog]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ActionLog> updateRow(
    _is.DatabaseSession session,
    ActionLog row, {
    _is.ColumnSelections<ActionLogTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ActionLog>(
      row,
      columns: columns?.call(ActionLog.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ActionLog] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ActionLog?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ActionLogUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ActionLog>(
      id,
      columnValues: columnValues(ActionLog.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ActionLog]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ActionLog>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ActionLogUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ActionLogTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ActionLogTable>? orderBy,
    _is.OrderByListBuilder<ActionLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ActionLog>(
      columnValues: columnValues(ActionLog.t.updateTable),
      where: where(ActionLog.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ActionLog.t),
      orderByList: orderByList?.call(ActionLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ActionLog]s in the list and returns the deleted rows.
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
  Future<List<ActionLog>> delete(
    _is.DatabaseSession session,
    List<ActionLog> rows, {
    _is.OrderByBuilder<ActionLogTable>? orderBy,
    _is.OrderByListBuilder<ActionLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ActionLog>(
      rows,
      orderBy: orderBy?.call(ActionLog.t),
      orderByList: orderByList?.call(ActionLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ActionLog].
  Future<ActionLog> deleteRow(
    _is.DatabaseSession session,
    ActionLog row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ActionLog>(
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
  Future<List<ActionLog>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ActionLogTable> where,
    _is.OrderByBuilder<ActionLogTable>? orderBy,
    _is.OrderByListBuilder<ActionLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ActionLog>(
      where: where(ActionLog.t),
      orderBy: orderBy?.call(ActionLog.t),
      orderByList: orderByList?.call(ActionLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ActionLogTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ActionLog>(
      where: where?.call(ActionLog.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ActionLog] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ActionLogTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ActionLog>(
      where: where(ActionLog.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
