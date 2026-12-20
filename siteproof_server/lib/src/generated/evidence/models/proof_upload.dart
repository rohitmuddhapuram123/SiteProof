/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_null_comparison

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:siteproof_server/src/generated/protocol.dart' as _iwsyr4n7;
import '../../evidence/dto/proof_stage.dart' as _igbpznb8;

abstract class ProofUpload
    implements _is.TableRow<_is.UuidValue>, _is.ProtocolSerialization {
  ProofUpload._({
    _is.UuidValue? id,
    required this.checklistItemId,
    required this.workerUserId,
    this.workerUser,
    required this.storagePath,
    required this.contentType,
    required this.expectedBytes,
    required this.createdAt,
    required this.expiresAt,
    this.stage,
    this.beforeProofId,
  }) : id = id ?? const _is.Uuid().v4obj();

  factory ProofUpload({
    _is.UuidValue? id,
    required int checklistItemId,
    required _is.UuidValue workerUserId,
    _iacs.AuthUser? workerUser,
    required String storagePath,
    required String contentType,
    required int expectedBytes,
    required DateTime createdAt,
    required DateTime expiresAt,
    _igbpznb8.ProofStage? stage,
    int? beforeProofId,
  }) = _ProofUploadImpl;

  factory ProofUpload.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProofUpload(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      checklistItemId: jsonSerialization['checklistItemId'] as int,
      workerUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['workerUserId'],
      ),
      workerUser: jsonSerialization['workerUser'] == null
          ? null
          : _iwsyr4n7.Protocol().deserialize<_iacs.AuthUser>(
              jsonSerialization['workerUser'],
            ),
      storagePath: jsonSerialization['storagePath'] as String,
      contentType: jsonSerialization['contentType'] as String,
      expectedBytes: jsonSerialization['expectedBytes'] as int,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      expiresAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      stage: jsonSerialization['stage'] == null
          ? null
          : _igbpznb8.ProofStage.fromJson(
              (jsonSerialization['stage'] as String),
            ),
      beforeProofId: jsonSerialization['beforeProofId'] as int?,
    );
  }

  static final t = ProofUploadTable();

  static const db = ProofUploadRepository._();

  @override
  _is.UuidValue id;

  int checklistItemId;

  _is.UuidValue workerUserId;

  _iacs.AuthUser? workerUser;

  String storagePath;

  String contentType;

  int expectedBytes;

  DateTime createdAt;

  DateTime expiresAt;

  _igbpznb8.ProofStage? stage;

  int? beforeProofId;

  @override
  _is.Table<_is.UuidValue> get table => t;

  /// Returns a shallow copy of this [ProofUpload]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ProofUpload copyWith({
    _is.UuidValue? id,
    int? checklistItemId,
    _is.UuidValue? workerUserId,
    _iacs.AuthUser? workerUser = const _UndefinedProofUpload$workerUser(),
    String? storagePath,
    String? contentType,
    int? expectedBytes,
    DateTime? createdAt,
    DateTime? expiresAt,
    _igbpznb8.ProofStage? stage,
    int? beforeProofId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProofUpload',
      'id': id.toJson(),
      'checklistItemId': checklistItemId,
      'workerUserId': workerUserId.toJson(),
      if (workerUser != null) 'workerUser': workerUser?.toJson(),
      'storagePath': storagePath,
      'contentType': contentType,
      'expectedBytes': expectedBytes,
      'createdAt': createdAt.toJson(),
      'expiresAt': expiresAt.toJson(),
      if (stage != null) 'stage': stage?.toJson(),
      if (beforeProofId != null) 'beforeProofId': beforeProofId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static ProofUploadInclude include({_iacs.AuthUserInclude? workerUser}) {
    return ProofUploadInclude._(workerUser: workerUser);
  }

  static ProofUploadIncludeList includeList({
    _is.WhereExpressionBuilder<ProofUploadTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProofUploadTable>? orderBy,
    _is.OrderByListBuilder<ProofUploadTable>? orderByList,
    ProofUploadInclude? include,
  }) {
    return ProofUploadIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ProofUpload.t),
      orderByList: orderByList?.call(ProofUpload.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedProofUpload$workerUser extends _is.UndefinedSentinel
    implements _iacs.AuthUser {
  const _UndefinedProofUpload$workerUser();
}

class _ProofUploadImpl extends ProofUpload {
  _ProofUploadImpl({
    _is.UuidValue? id,
    required int checklistItemId,
    required _is.UuidValue workerUserId,
    _iacs.AuthUser? workerUser,
    required String storagePath,
    required String contentType,
    required int expectedBytes,
    required DateTime createdAt,
    required DateTime expiresAt,
    _igbpznb8.ProofStage? stage,
    int? beforeProofId,
  }) : super._(
         id: id,
         checklistItemId: checklistItemId,
         workerUserId: workerUserId,
         workerUser: workerUser,
         storagePath: storagePath,
         contentType: contentType,
         expectedBytes: expectedBytes,
         createdAt: createdAt,
         expiresAt: expiresAt,
         stage: stage,
         beforeProofId: beforeProofId,
       );

  /// Returns a shallow copy of this [ProofUpload]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ProofUpload copyWith({
    _is.UuidValue? id,
    int? checklistItemId,
    _is.UuidValue? workerUserId,
    _iacs.AuthUser? workerUser = const _UndefinedProofUpload$workerUser(),
    String? storagePath,
    String? contentType,
    int? expectedBytes,
    DateTime? createdAt,
    DateTime? expiresAt,
    Object? stage = _Undefined,
    Object? beforeProofId = _Undefined,
  }) {
    return ProofUpload(
      id: id ?? this.id,
      checklistItemId: checklistItemId ?? this.checklistItemId,
      workerUserId: workerUserId ?? this.workerUserId,
      workerUser: workerUser is _is.UndefinedSentinel
          ? this.workerUser?.copyWith()
          : workerUser,
      storagePath: storagePath ?? this.storagePath,
      contentType: contentType ?? this.contentType,
      expectedBytes: expectedBytes ?? this.expectedBytes,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      stage: stage is _igbpznb8.ProofStage? ? stage : this.stage,
      beforeProofId: beforeProofId is int? ? beforeProofId : this.beforeProofId,
    );
  }
}

class ProofUploadUpdateTable extends _is.UpdateTable<ProofUploadTable> {
  ProofUploadUpdateTable(super.table);

  _is.ColumnValue<int, int> checklistItemId(int value) => _is.ColumnValue(
    table.checklistItemId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> workerUserId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.workerUserId,
    value,
  );

  _is.ColumnValue<String, String> storagePath(String value) => _is.ColumnValue(
    table.storagePath,
    value,
  );

  _is.ColumnValue<String, String> contentType(String value) => _is.ColumnValue(
    table.contentType,
    value,
  );

  _is.ColumnValue<int, int> expectedBytes(int value) => _is.ColumnValue(
    table.expectedBytes,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> expiresAt(DateTime value) =>
      _is.ColumnValue(
        table.expiresAt,
        value,
      );

  _is.ColumnValue<_igbpznb8.ProofStage, _igbpznb8.ProofStage> stage(
    _igbpznb8.ProofStage? value,
  ) => _is.ColumnValue(
    table.stage,
    value,
  );

  _is.ColumnValue<int, int> beforeProofId(int? value) => _is.ColumnValue(
    table.beforeProofId,
    value,
  );
}

class ProofUploadTable extends _is.Table<_is.UuidValue> {
  ProofUploadTable({super.tableRelation})
    : super(tableName: 'siteproof_proof_upload') {
    updateTable = ProofUploadUpdateTable(this);
    checklistItemId = _is.ColumnInt(
      'checklistItemId',
      this,
    );
    workerUserId = _is.ColumnUuid(
      'workerUserId',
      this,
    );
    storagePath = _is.ColumnString(
      'storagePath',
      this,
    );
    contentType = _is.ColumnString(
      'contentType',
      this,
    );
    expectedBytes = _is.ColumnInt(
      'expectedBytes',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
    expiresAt = _is.ColumnDateTime(
      'expiresAt',
      this,
    );
    stage = _is.ColumnEnum(
      'stage',
      this,
      _is.EnumSerialization.byName,
    );
    beforeProofId = _is.ColumnInt(
      'beforeProofId',
      this,
    );
  }

  late final ProofUploadUpdateTable updateTable;

  late final _is.ColumnInt checklistItemId;

  late final _is.ColumnUuid workerUserId;

  _iacs.AuthUserTable? _workerUser;

  late final _is.ColumnString storagePath;

  late final _is.ColumnString contentType;

  late final _is.ColumnInt expectedBytes;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime expiresAt;

  late final _is.ColumnEnum<_igbpznb8.ProofStage> stage;

  late final _is.ColumnInt beforeProofId;

  _iacs.AuthUserTable get workerUser {
    if (_workerUser != null) return _workerUser!;
    _workerUser = _is.createRelationTable(
      relationFieldName: 'workerUser',
      field: ProofUpload.t.workerUserId,
      foreignField: _iacs.AuthUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iacs.AuthUserTable(tableRelation: foreignTableRelation),
    );
    return _workerUser!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    checklistItemId,
    workerUserId,
    storagePath,
    contentType,
    expectedBytes,
    createdAt,
    expiresAt,
    stage,
    beforeProofId,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'workerUser') {
      return workerUser;
    }
    return null;
  }
}

class ProofUploadInclude extends _is.IncludeObject {
  ProofUploadInclude._({_iacs.AuthUserInclude? workerUser}) {
    _workerUser = workerUser;
  }

  _iacs.AuthUserInclude? _workerUser;

  @override
  Map<String, _is.Include?> get includes => {'workerUser': _workerUser};

  @override
  _is.Table<_is.UuidValue> get table => ProofUpload.t;
}

class ProofUploadIncludeList extends _is.IncludeList {
  ProofUploadIncludeList._({
    _is.WhereExpressionBuilder<ProofUploadTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ProofUpload.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue> get table => ProofUpload.t;
}

class ProofUploadRepository {
  const ProofUploadRepository._();

  final attachRow = const ProofUploadAttachRowRepository._();

  /// Returns a list of [ProofUpload]s matching the given query parameters.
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
  Future<List<ProofUpload>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProofUploadTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProofUploadTable>? orderBy,
    _is.OrderByListBuilder<ProofUploadTable>? orderByList,
    _is.Transaction? transaction,
    ProofUploadInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ProofUpload>(
      where: where?.call(ProofUpload.t),
      orderBy: orderBy?.call(ProofUpload.t),
      orderByList: orderByList?.call(ProofUpload.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ProofUpload]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ProofUpload.t`.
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
  _ida.Stream<List<ProofUpload>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProofUploadTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProofUploadTable>? orderBy,
    _is.OrderByListBuilder<ProofUploadTable>? orderByList,
    ProofUploadInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ProofUpload>(
      where: where?.call(ProofUpload.t),
      orderBy: orderBy?.call(ProofUpload.t),
      orderByList: orderByList?.call(ProofUpload.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ProofUpload] matching the given query parameters.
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
  Future<ProofUpload?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProofUploadTable>? where,
    int? offset,
    _is.OrderByBuilder<ProofUploadTable>? orderBy,
    _is.OrderByListBuilder<ProofUploadTable>? orderByList,
    _is.Transaction? transaction,
    ProofUploadInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ProofUpload>(
      where: where?.call(ProofUpload.t),
      orderBy: orderBy?.call(ProofUpload.t),
      orderByList: orderByList?.call(ProofUpload.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ProofUpload] by its [id] or null if no such row exists.
  Future<ProofUpload?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    ProofUploadInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ProofUpload>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ProofUpload]s in the list and returns the inserted rows.
  ///
  /// The returned [ProofUpload]s will have their `id` fields set.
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
  Future<List<ProofUpload>> insert(
    _is.DatabaseSession session,
    List<ProofUpload> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ProofUpload>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ProofUpload] and returns the inserted row.
  ///
  /// The returned [ProofUpload] will have its `id` field set.
  Future<ProofUpload> insertRow(
    _is.DatabaseSession session,
    ProofUpload row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ProofUpload>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ProofUpload]s in the list and returns the resulting rows.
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
  /// The returned [ProofUpload]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ProofUpload>> upsert(
    _is.DatabaseSession session,
    List<ProofUpload> rows, {
    required _is.ColumnSelections<ProofUploadTable> conflictColumns,
    _is.ColumnSelections<ProofUploadTable>? updateColumns,
    _is.WhereExpressionBuilder<ProofUploadTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ProofUpload>(
      rows,
      conflictColumns: conflictColumns(ProofUpload.t),
      updateColumns: updateColumns?.call(ProofUpload.t),
      updateWhere: updateWhere?.call(ProofUpload.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ProofUpload] and returns the resulting row.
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
  /// The returned [ProofUpload] will have its `id` field set.
  Future<ProofUpload?> upsertRow(
    _is.DatabaseSession session,
    ProofUpload row, {
    required _is.ColumnSelections<ProofUploadTable> conflictColumns,
    _is.ColumnSelections<ProofUploadTable>? updateColumns,
    _is.WhereExpressionBuilder<ProofUploadTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ProofUpload>(
      row,
      conflictColumns: conflictColumns(ProofUpload.t),
      updateColumns: updateColumns?.call(ProofUpload.t),
      updateWhere: updateWhere?.call(ProofUpload.t),
      transaction: transaction,
    );
  }

  /// Updates all [ProofUpload]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ProofUpload>> update(
    _is.DatabaseSession session,
    List<ProofUpload> rows, {
    _is.ColumnSelections<ProofUploadTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ProofUpload>(
      rows,
      columns: columns?.call(ProofUpload.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ProofUpload]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ProofUpload> updateRow(
    _is.DatabaseSession session,
    ProofUpload row, {
    _is.ColumnSelections<ProofUploadTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ProofUpload>(
      row,
      columns: columns?.call(ProofUpload.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ProofUpload] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ProofUpload?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<ProofUploadUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ProofUpload>(
      id,
      columnValues: columnValues(ProofUpload.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ProofUpload]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ProofUpload>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ProofUploadUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ProofUploadTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProofUploadTable>? orderBy,
    _is.OrderByListBuilder<ProofUploadTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ProofUpload>(
      columnValues: columnValues(ProofUpload.t.updateTable),
      where: where(ProofUpload.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ProofUpload.t),
      orderByList: orderByList?.call(ProofUpload.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ProofUpload]s in the list and returns the deleted rows.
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
  Future<List<ProofUpload>> delete(
    _is.DatabaseSession session,
    List<ProofUpload> rows, {
    _is.OrderByBuilder<ProofUploadTable>? orderBy,
    _is.OrderByListBuilder<ProofUploadTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ProofUpload>(
      rows,
      orderBy: orderBy?.call(ProofUpload.t),
      orderByList: orderByList?.call(ProofUpload.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ProofUpload].
  Future<ProofUpload> deleteRow(
    _is.DatabaseSession session,
    ProofUpload row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ProofUpload>(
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
  Future<List<ProofUpload>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ProofUploadTable> where,
    _is.OrderByBuilder<ProofUploadTable>? orderBy,
    _is.OrderByListBuilder<ProofUploadTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ProofUpload>(
      where: where(ProofUpload.t),
      orderBy: orderBy?.call(ProofUpload.t),
      orderByList: orderByList?.call(ProofUpload.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProofUploadTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ProofUpload>(
      where: where?.call(ProofUpload.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ProofUpload] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ProofUploadTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ProofUpload>(
      where: where(ProofUpload.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class ProofUploadAttachRowRepository {
  const ProofUploadAttachRowRepository._();

  /// Creates a relation between the given [ProofUpload] and [AuthUser]
  /// by setting the [ProofUpload]'s foreign key `workerUserId` to refer to the [AuthUser].
  Future<void> workerUser(
    _is.DatabaseSession session,
    ProofUpload proofUpload,
    _iacs.AuthUser workerUser, {
    _is.Transaction? transaction,
  }) async {
    if (proofUpload.id == null) {
      throw ArgumentError.notNull('proofUpload.id');
    }
    if (workerUser.id == null) {
      throw ArgumentError.notNull('workerUser.id');
    }

    var $proofUpload = proofUpload.copyWith(workerUserId: workerUser.id);
    await session.db.updateRow<ProofUpload>(
      $proofUpload,
      columns: [ProofUpload.t.workerUserId],
      transaction: transaction,
    );
  }
}
