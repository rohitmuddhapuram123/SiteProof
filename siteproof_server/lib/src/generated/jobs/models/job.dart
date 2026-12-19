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

abstract class Job implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Job._({
    this.id,
    required this.contractorUserId,
    this.contractorUser,
    required this.createRequestId,
    required this.title,
    required this.siteDescription,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.joinCode,
    required this.createdAt,
  });

  factory Job({
    int? id,
    required _is.UuidValue contractorUserId,
    _iacs.AuthUser? contractorUser,
    required _is.UuidValue createRequestId,
    required String title,
    required String siteDescription,
    required double latitude,
    required double longitude,
    required int radiusMeters,
    required String joinCode,
    required DateTime createdAt,
  }) = _JobImpl;

  factory Job.fromJson(Map<String, dynamic> jsonSerialization) {
    return Job(
      id: jsonSerialization['id'] as int?,
      contractorUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['contractorUserId'],
      ),
      contractorUser: jsonSerialization['contractorUser'] == null
          ? null
          : _iwsyr4n7.Protocol().deserialize<_iacs.AuthUser>(
              jsonSerialization['contractorUser'],
            ),
      createRequestId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['createRequestId'],
      ),
      title: jsonSerialization['title'] as String,
      siteDescription: jsonSerialization['siteDescription'] as String,
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      radiusMeters: jsonSerialization['radiusMeters'] as int,
      joinCode: jsonSerialization['joinCode'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = JobTable();

  static const db = JobRepository._();

  @override
  int? id;

  _is.UuidValue contractorUserId;

  _iacs.AuthUser? contractorUser;

  _is.UuidValue createRequestId;

  String title;

  String siteDescription;

  double latitude;

  double longitude;

  int radiusMeters;

  String joinCode;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Job]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Job copyWith({
    int? id,
    _is.UuidValue? contractorUserId,
    _iacs.AuthUser? contractorUser = const _UndefinedJob$contractorUser(),
    _is.UuidValue? createRequestId,
    String? title,
    String? siteDescription,
    double? latitude,
    double? longitude,
    int? radiusMeters,
    String? joinCode,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Job',
      if (id != null) 'id': id,
      'contractorUserId': contractorUserId.toJson(),
      if (contractorUser != null) 'contractorUser': contractorUser?.toJson(),
      'createRequestId': createRequestId.toJson(),
      'title': title,
      'siteDescription': siteDescription,
      'latitude': latitude,
      'longitude': longitude,
      'radiusMeters': radiusMeters,
      'joinCode': joinCode,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static JobInclude include({_iacs.AuthUserInclude? contractorUser}) {
    return JobInclude._(contractorUser: contractorUser);
  }

  static JobIncludeList includeList({
    _is.WhereExpressionBuilder<JobTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<JobTable>? orderBy,
    _is.OrderByListBuilder<JobTable>? orderByList,
    JobInclude? include,
  }) {
    return JobIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Job.t),
      orderByList: orderByList?.call(Job.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedJob$contractorUser extends _is.UndefinedSentinel
    implements _iacs.AuthUser {
  const _UndefinedJob$contractorUser();
}

class _JobImpl extends Job {
  _JobImpl({
    int? id,
    required _is.UuidValue contractorUserId,
    _iacs.AuthUser? contractorUser,
    required _is.UuidValue createRequestId,
    required String title,
    required String siteDescription,
    required double latitude,
    required double longitude,
    required int radiusMeters,
    required String joinCode,
    required DateTime createdAt,
  }) : super._(
         id: id,
         contractorUserId: contractorUserId,
         contractorUser: contractorUser,
         createRequestId: createRequestId,
         title: title,
         siteDescription: siteDescription,
         latitude: latitude,
         longitude: longitude,
         radiusMeters: radiusMeters,
         joinCode: joinCode,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Job]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Job copyWith({
    Object? id = _Undefined,
    _is.UuidValue? contractorUserId,
    _iacs.AuthUser? contractorUser = const _UndefinedJob$contractorUser(),
    _is.UuidValue? createRequestId,
    String? title,
    String? siteDescription,
    double? latitude,
    double? longitude,
    int? radiusMeters,
    String? joinCode,
    DateTime? createdAt,
  }) {
    return Job(
      id: id is int? ? id : this.id,
      contractorUserId: contractorUserId ?? this.contractorUserId,
      contractorUser: contractorUser is _is.UndefinedSentinel
          ? this.contractorUser?.copyWith()
          : contractorUser,
      createRequestId: createRequestId ?? this.createRequestId,
      title: title ?? this.title,
      siteDescription: siteDescription ?? this.siteDescription,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      joinCode: joinCode ?? this.joinCode,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class JobUpdateTable extends _is.UpdateTable<JobTable> {
  JobUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> contractorUserId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.contractorUserId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> createRequestId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.createRequestId,
    value,
  );

  _is.ColumnValue<String, String> title(String value) => _is.ColumnValue(
    table.title,
    value,
  );

  _is.ColumnValue<String, String> siteDescription(String value) =>
      _is.ColumnValue(
        table.siteDescription,
        value,
      );

  _is.ColumnValue<double, double> latitude(double value) => _is.ColumnValue(
    table.latitude,
    value,
  );

  _is.ColumnValue<double, double> longitude(double value) => _is.ColumnValue(
    table.longitude,
    value,
  );

  _is.ColumnValue<int, int> radiusMeters(int value) => _is.ColumnValue(
    table.radiusMeters,
    value,
  );

  _is.ColumnValue<String, String> joinCode(String value) => _is.ColumnValue(
    table.joinCode,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class JobTable extends _is.Table<int?> {
  JobTable({super.tableRelation}) : super(tableName: 'siteproof_job') {
    updateTable = JobUpdateTable(this);
    contractorUserId = _is.ColumnUuid(
      'contractorUserId',
      this,
    );
    createRequestId = _is.ColumnUuid(
      'createRequestId',
      this,
    );
    title = _is.ColumnString(
      'title',
      this,
    );
    siteDescription = _is.ColumnString(
      'siteDescription',
      this,
    );
    latitude = _is.ColumnDouble(
      'latitude',
      this,
    );
    longitude = _is.ColumnDouble(
      'longitude',
      this,
    );
    radiusMeters = _is.ColumnInt(
      'radiusMeters',
      this,
    );
    joinCode = _is.ColumnString(
      'joinCode',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final JobUpdateTable updateTable;

  late final _is.ColumnUuid contractorUserId;

  _iacs.AuthUserTable? _contractorUser;

  late final _is.ColumnUuid createRequestId;

  late final _is.ColumnString title;

  late final _is.ColumnString siteDescription;

  late final _is.ColumnDouble latitude;

  late final _is.ColumnDouble longitude;

  late final _is.ColumnInt radiusMeters;

  late final _is.ColumnString joinCode;

  late final _is.ColumnDateTime createdAt;

  _iacs.AuthUserTable get contractorUser {
    if (_contractorUser != null) return _contractorUser!;
    _contractorUser = _is.createRelationTable(
      relationFieldName: 'contractorUser',
      field: Job.t.contractorUserId,
      foreignField: _iacs.AuthUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iacs.AuthUserTable(tableRelation: foreignTableRelation),
    );
    return _contractorUser!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    contractorUserId,
    createRequestId,
    title,
    siteDescription,
    latitude,
    longitude,
    radiusMeters,
    joinCode,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'contractorUser') {
      return contractorUser;
    }
    return null;
  }
}

class JobInclude extends _is.IncludeObject {
  JobInclude._({_iacs.AuthUserInclude? contractorUser}) {
    _contractorUser = contractorUser;
  }

  _iacs.AuthUserInclude? _contractorUser;

  @override
  Map<String, _is.Include?> get includes => {'contractorUser': _contractorUser};

  @override
  _is.Table<int?> get table => Job.t;
}

class JobIncludeList extends _is.IncludeList {
  JobIncludeList._({
    _is.WhereExpressionBuilder<JobTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Job.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Job.t;
}

class JobRepository {
  const JobRepository._();

  final attachRow = const JobAttachRowRepository._();

  /// Returns a list of [Job]s matching the given query parameters.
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
  Future<List<Job>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<JobTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<JobTable>? orderBy,
    _is.OrderByListBuilder<JobTable>? orderByList,
    _is.Transaction? transaction,
    JobInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Job>(
      where: where?.call(Job.t),
      orderBy: orderBy?.call(Job.t),
      orderByList: orderByList?.call(Job.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Job]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Job.t`.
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
  _ida.Stream<List<Job>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<JobTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<JobTable>? orderBy,
    _is.OrderByListBuilder<JobTable>? orderByList,
    JobInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Job>(
      where: where?.call(Job.t),
      orderBy: orderBy?.call(Job.t),
      orderByList: orderByList?.call(Job.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Job] matching the given query parameters.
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
  Future<Job?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<JobTable>? where,
    int? offset,
    _is.OrderByBuilder<JobTable>? orderBy,
    _is.OrderByListBuilder<JobTable>? orderByList,
    _is.Transaction? transaction,
    JobInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Job>(
      where: where?.call(Job.t),
      orderBy: orderBy?.call(Job.t),
      orderByList: orderByList?.call(Job.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Job] by its [id] or null if no such row exists.
  Future<Job?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    JobInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Job>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Job]s in the list and returns the inserted rows.
  ///
  /// The returned [Job]s will have their `id` fields set.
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
  Future<List<Job>> insert(
    _is.DatabaseSession session,
    List<Job> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Job>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Job] and returns the inserted row.
  ///
  /// The returned [Job] will have its `id` field set.
  Future<Job> insertRow(
    _is.DatabaseSession session,
    Job row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Job>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Job]s in the list and returns the resulting rows.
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
  /// The returned [Job]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Job>> upsert(
    _is.DatabaseSession session,
    List<Job> rows, {
    required _is.ColumnSelections<JobTable> conflictColumns,
    _is.ColumnSelections<JobTable>? updateColumns,
    _is.WhereExpressionBuilder<JobTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Job>(
      rows,
      conflictColumns: conflictColumns(Job.t),
      updateColumns: updateColumns?.call(Job.t),
      updateWhere: updateWhere?.call(Job.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Job] and returns the resulting row.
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
  /// The returned [Job] will have its `id` field set.
  Future<Job?> upsertRow(
    _is.DatabaseSession session,
    Job row, {
    required _is.ColumnSelections<JobTable> conflictColumns,
    _is.ColumnSelections<JobTable>? updateColumns,
    _is.WhereExpressionBuilder<JobTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Job>(
      row,
      conflictColumns: conflictColumns(Job.t),
      updateColumns: updateColumns?.call(Job.t),
      updateWhere: updateWhere?.call(Job.t),
      transaction: transaction,
    );
  }

  /// Updates all [Job]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Job>> update(
    _is.DatabaseSession session,
    List<Job> rows, {
    _is.ColumnSelections<JobTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Job>(
      rows,
      columns: columns?.call(Job.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Job]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Job> updateRow(
    _is.DatabaseSession session,
    Job row, {
    _is.ColumnSelections<JobTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Job>(
      row,
      columns: columns?.call(Job.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Job] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Job?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<JobUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Job>(
      id,
      columnValues: columnValues(Job.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Job]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Job>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<JobUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<JobTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<JobTable>? orderBy,
    _is.OrderByListBuilder<JobTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Job>(
      columnValues: columnValues(Job.t.updateTable),
      where: where(Job.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Job.t),
      orderByList: orderByList?.call(Job.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Job]s in the list and returns the deleted rows.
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
  Future<List<Job>> delete(
    _is.DatabaseSession session,
    List<Job> rows, {
    _is.OrderByBuilder<JobTable>? orderBy,
    _is.OrderByListBuilder<JobTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Job>(
      rows,
      orderBy: orderBy?.call(Job.t),
      orderByList: orderByList?.call(Job.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Job].
  Future<Job> deleteRow(
    _is.DatabaseSession session,
    Job row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Job>(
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
  Future<List<Job>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<JobTable> where,
    _is.OrderByBuilder<JobTable>? orderBy,
    _is.OrderByListBuilder<JobTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Job>(
      where: where(Job.t),
      orderBy: orderBy?.call(Job.t),
      orderByList: orderByList?.call(Job.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<JobTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Job>(
      where: where?.call(Job.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Job] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<JobTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Job>(
      where: where(Job.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class JobAttachRowRepository {
  const JobAttachRowRepository._();

  /// Creates a relation between the given [Job] and [AuthUser]
  /// by setting the [Job]'s foreign key `contractorUserId` to refer to the [AuthUser].
  Future<void> contractorUser(
    _is.DatabaseSession session,
    Job job,
    _iacs.AuthUser contractorUser, {
    _is.Transaction? transaction,
  }) async {
    if (job.id == null) {
      throw ArgumentError.notNull('job.id');
    }
    if (contractorUser.id == null) {
      throw ArgumentError.notNull('contractorUser.id');
    }

    var $job = job.copyWith(contractorUserId: contractorUser.id);
    await session.db.updateRow<Job>(
      $job,
      columns: [Job.t.contractorUserId],
      transaction: transaction,
    );
  }
}
