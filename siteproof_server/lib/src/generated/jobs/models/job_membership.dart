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
import '../../jobs/models/job.dart' as _i29nx9qh;

abstract class JobMembership
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  JobMembership._({
    this.id,
    required this.jobId,
    this.job,
    required this.workerUserId,
    this.workerUser,
    required this.joinedAt,
  });

  factory JobMembership({
    int? id,
    required int jobId,
    _i29nx9qh.Job? job,
    required _is.UuidValue workerUserId,
    _iacs.AuthUser? workerUser,
    required DateTime joinedAt,
  }) = _JobMembershipImpl;

  factory JobMembership.fromJson(Map<String, dynamic> jsonSerialization) {
    return JobMembership(
      id: jsonSerialization['id'] as int?,
      jobId: jsonSerialization['jobId'] as int,
      job: jsonSerialization['job'] == null
          ? null
          : _iwsyr4n7.Protocol().deserialize<_i29nx9qh.Job>(
              jsonSerialization['job'],
            ),
      workerUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['workerUserId'],
      ),
      workerUser: jsonSerialization['workerUser'] == null
          ? null
          : _iwsyr4n7.Protocol().deserialize<_iacs.AuthUser>(
              jsonSerialization['workerUser'],
            ),
      joinedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['joinedAt'],
      ),
    );
  }

  static final t = JobMembershipTable();

  static const db = JobMembershipRepository._();

  @override
  int? id;

  int jobId;

  _i29nx9qh.Job? job;

  _is.UuidValue workerUserId;

  _iacs.AuthUser? workerUser;

  DateTime joinedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [JobMembership]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  JobMembership copyWith({
    int? id,
    int? jobId,
    _i29nx9qh.Job? job = const _UndefinedJobMembership$job(),
    _is.UuidValue? workerUserId,
    _iacs.AuthUser? workerUser = const _UndefinedJobMembership$workerUser(),
    DateTime? joinedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'JobMembership',
      if (id != null) 'id': id,
      'jobId': jobId,
      if (job != null) 'job': job?.toJson(),
      'workerUserId': workerUserId.toJson(),
      if (workerUser != null) 'workerUser': workerUser?.toJson(),
      'joinedAt': joinedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static JobMembershipInclude include({
    _i29nx9qh.JobInclude? job,
    _iacs.AuthUserInclude? workerUser,
  }) {
    return JobMembershipInclude._(
      job: job,
      workerUser: workerUser,
    );
  }

  static JobMembershipIncludeList includeList({
    _is.WhereExpressionBuilder<JobMembershipTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<JobMembershipTable>? orderBy,
    _is.OrderByListBuilder<JobMembershipTable>? orderByList,
    JobMembershipInclude? include,
  }) {
    return JobMembershipIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(JobMembership.t),
      orderByList: orderByList?.call(JobMembership.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedJobMembership$job extends _is.UndefinedSentinel
    implements _i29nx9qh.Job {
  const _UndefinedJobMembership$job();
}

class _UndefinedJobMembership$workerUser extends _is.UndefinedSentinel
    implements _iacs.AuthUser {
  const _UndefinedJobMembership$workerUser();
}

class _JobMembershipImpl extends JobMembership {
  _JobMembershipImpl({
    int? id,
    required int jobId,
    _i29nx9qh.Job? job,
    required _is.UuidValue workerUserId,
    _iacs.AuthUser? workerUser,
    required DateTime joinedAt,
  }) : super._(
         id: id,
         jobId: jobId,
         job: job,
         workerUserId: workerUserId,
         workerUser: workerUser,
         joinedAt: joinedAt,
       );

  /// Returns a shallow copy of this [JobMembership]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  JobMembership copyWith({
    Object? id = _Undefined,
    int? jobId,
    _i29nx9qh.Job? job = const _UndefinedJobMembership$job(),
    _is.UuidValue? workerUserId,
    _iacs.AuthUser? workerUser = const _UndefinedJobMembership$workerUser(),
    DateTime? joinedAt,
  }) {
    return JobMembership(
      id: id is int? ? id : this.id,
      jobId: jobId ?? this.jobId,
      job: job is _is.UndefinedSentinel ? this.job?.copyWith() : job,
      workerUserId: workerUserId ?? this.workerUserId,
      workerUser: workerUser is _is.UndefinedSentinel
          ? this.workerUser?.copyWith()
          : workerUser,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}

class JobMembershipUpdateTable extends _is.UpdateTable<JobMembershipTable> {
  JobMembershipUpdateTable(super.table);

  _is.ColumnValue<int, int> jobId(int value) => _is.ColumnValue(
    table.jobId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> workerUserId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.workerUserId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> joinedAt(DateTime value) =>
      _is.ColumnValue(
        table.joinedAt,
        value,
      );
}

class JobMembershipTable extends _is.Table<int?> {
  JobMembershipTable({super.tableRelation})
    : super(tableName: 'siteproof_job_membership') {
    updateTable = JobMembershipUpdateTable(this);
    jobId = _is.ColumnInt(
      'jobId',
      this,
    );
    workerUserId = _is.ColumnUuid(
      'workerUserId',
      this,
    );
    joinedAt = _is.ColumnDateTime(
      'joinedAt',
      this,
    );
  }

  late final JobMembershipUpdateTable updateTable;

  late final _is.ColumnInt jobId;

  _i29nx9qh.JobTable? _job;

  late final _is.ColumnUuid workerUserId;

  _iacs.AuthUserTable? _workerUser;

  late final _is.ColumnDateTime joinedAt;

  _i29nx9qh.JobTable get job {
    if (_job != null) return _job!;
    _job = _is.createRelationTable(
      relationFieldName: 'job',
      field: JobMembership.t.jobId,
      foreignField: _i29nx9qh.Job.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i29nx9qh.JobTable(tableRelation: foreignTableRelation),
    );
    return _job!;
  }

  _iacs.AuthUserTable get workerUser {
    if (_workerUser != null) return _workerUser!;
    _workerUser = _is.createRelationTable(
      relationFieldName: 'workerUser',
      field: JobMembership.t.workerUserId,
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
    jobId,
    workerUserId,
    joinedAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'job') {
      return job;
    }
    if (relationField == 'workerUser') {
      return workerUser;
    }
    return null;
  }
}

class JobMembershipInclude extends _is.IncludeObject {
  JobMembershipInclude._({
    _i29nx9qh.JobInclude? job,
    _iacs.AuthUserInclude? workerUser,
  }) {
    _job = job;
    _workerUser = workerUser;
  }

  _i29nx9qh.JobInclude? _job;

  _iacs.AuthUserInclude? _workerUser;

  @override
  Map<String, _is.Include?> get includes => {
    'job': _job,
    'workerUser': _workerUser,
  };

  @override
  _is.Table<int?> get table => JobMembership.t;
}

class JobMembershipIncludeList extends _is.IncludeList {
  JobMembershipIncludeList._({
    _is.WhereExpressionBuilder<JobMembershipTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(JobMembership.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => JobMembership.t;
}

class JobMembershipRepository {
  const JobMembershipRepository._();

  final attachRow = const JobMembershipAttachRowRepository._();

  /// Returns a list of [JobMembership]s matching the given query parameters.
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
  Future<List<JobMembership>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<JobMembershipTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<JobMembershipTable>? orderBy,
    _is.OrderByListBuilder<JobMembershipTable>? orderByList,
    _is.Transaction? transaction,
    JobMembershipInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<JobMembership>(
      where: where?.call(JobMembership.t),
      orderBy: orderBy?.call(JobMembership.t),
      orderByList: orderByList?.call(JobMembership.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [JobMembership]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `JobMembership.t`.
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
  _ida.Stream<List<JobMembership>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<JobMembershipTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<JobMembershipTable>? orderBy,
    _is.OrderByListBuilder<JobMembershipTable>? orderByList,
    JobMembershipInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<JobMembership>(
      where: where?.call(JobMembership.t),
      orderBy: orderBy?.call(JobMembership.t),
      orderByList: orderByList?.call(JobMembership.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [JobMembership] matching the given query parameters.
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
  Future<JobMembership?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<JobMembershipTable>? where,
    int? offset,
    _is.OrderByBuilder<JobMembershipTable>? orderBy,
    _is.OrderByListBuilder<JobMembershipTable>? orderByList,
    _is.Transaction? transaction,
    JobMembershipInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<JobMembership>(
      where: where?.call(JobMembership.t),
      orderBy: orderBy?.call(JobMembership.t),
      orderByList: orderByList?.call(JobMembership.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [JobMembership] by its [id] or null if no such row exists.
  Future<JobMembership?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    JobMembershipInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<JobMembership>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [JobMembership]s in the list and returns the inserted rows.
  ///
  /// The returned [JobMembership]s will have their `id` fields set.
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
  Future<List<JobMembership>> insert(
    _is.DatabaseSession session,
    List<JobMembership> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<JobMembership>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [JobMembership] and returns the inserted row.
  ///
  /// The returned [JobMembership] will have its `id` field set.
  Future<JobMembership> insertRow(
    _is.DatabaseSession session,
    JobMembership row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<JobMembership>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [JobMembership]s in the list and returns the resulting rows.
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
  /// The returned [JobMembership]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<JobMembership>> upsert(
    _is.DatabaseSession session,
    List<JobMembership> rows, {
    required _is.ColumnSelections<JobMembershipTable> conflictColumns,
    _is.ColumnSelections<JobMembershipTable>? updateColumns,
    _is.WhereExpressionBuilder<JobMembershipTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<JobMembership>(
      rows,
      conflictColumns: conflictColumns(JobMembership.t),
      updateColumns: updateColumns?.call(JobMembership.t),
      updateWhere: updateWhere?.call(JobMembership.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [JobMembership] and returns the resulting row.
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
  /// The returned [JobMembership] will have its `id` field set.
  Future<JobMembership?> upsertRow(
    _is.DatabaseSession session,
    JobMembership row, {
    required _is.ColumnSelections<JobMembershipTable> conflictColumns,
    _is.ColumnSelections<JobMembershipTable>? updateColumns,
    _is.WhereExpressionBuilder<JobMembershipTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<JobMembership>(
      row,
      conflictColumns: conflictColumns(JobMembership.t),
      updateColumns: updateColumns?.call(JobMembership.t),
      updateWhere: updateWhere?.call(JobMembership.t),
      transaction: transaction,
    );
  }

  /// Updates all [JobMembership]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<JobMembership>> update(
    _is.DatabaseSession session,
    List<JobMembership> rows, {
    _is.ColumnSelections<JobMembershipTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<JobMembership>(
      rows,
      columns: columns?.call(JobMembership.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [JobMembership]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<JobMembership> updateRow(
    _is.DatabaseSession session,
    JobMembership row, {
    _is.ColumnSelections<JobMembershipTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<JobMembership>(
      row,
      columns: columns?.call(JobMembership.t),
      transaction: transaction,
    );
  }

  /// Updates a single [JobMembership] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<JobMembership?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<JobMembershipUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<JobMembership>(
      id,
      columnValues: columnValues(JobMembership.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [JobMembership]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<JobMembership>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<JobMembershipUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<JobMembershipTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<JobMembershipTable>? orderBy,
    _is.OrderByListBuilder<JobMembershipTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<JobMembership>(
      columnValues: columnValues(JobMembership.t.updateTable),
      where: where(JobMembership.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(JobMembership.t),
      orderByList: orderByList?.call(JobMembership.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [JobMembership]s in the list and returns the deleted rows.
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
  Future<List<JobMembership>> delete(
    _is.DatabaseSession session,
    List<JobMembership> rows, {
    _is.OrderByBuilder<JobMembershipTable>? orderBy,
    _is.OrderByListBuilder<JobMembershipTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<JobMembership>(
      rows,
      orderBy: orderBy?.call(JobMembership.t),
      orderByList: orderByList?.call(JobMembership.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [JobMembership].
  Future<JobMembership> deleteRow(
    _is.DatabaseSession session,
    JobMembership row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<JobMembership>(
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
  Future<List<JobMembership>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<JobMembershipTable> where,
    _is.OrderByBuilder<JobMembershipTable>? orderBy,
    _is.OrderByListBuilder<JobMembershipTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<JobMembership>(
      where: where(JobMembership.t),
      orderBy: orderBy?.call(JobMembership.t),
      orderByList: orderByList?.call(JobMembership.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<JobMembershipTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<JobMembership>(
      where: where?.call(JobMembership.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [JobMembership] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<JobMembershipTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<JobMembership>(
      where: where(JobMembership.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class JobMembershipAttachRowRepository {
  const JobMembershipAttachRowRepository._();

  /// Creates a relation between the given [JobMembership] and [Job]
  /// by setting the [JobMembership]'s foreign key `jobId` to refer to the [Job].
  Future<void> job(
    _is.DatabaseSession session,
    JobMembership jobMembership,
    _i29nx9qh.Job job, {
    _is.Transaction? transaction,
  }) async {
    if (jobMembership.id == null) {
      throw ArgumentError.notNull('jobMembership.id');
    }
    if (job.id == null) {
      throw ArgumentError.notNull('job.id');
    }

    var $jobMembership = jobMembership.copyWith(jobId: job.id);
    await session.db.updateRow<JobMembership>(
      $jobMembership,
      columns: [JobMembership.t.jobId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [JobMembership] and [AuthUser]
  /// by setting the [JobMembership]'s foreign key `workerUserId` to refer to the [AuthUser].
  Future<void> workerUser(
    _is.DatabaseSession session,
    JobMembership jobMembership,
    _iacs.AuthUser workerUser, {
    _is.Transaction? transaction,
  }) async {
    if (jobMembership.id == null) {
      throw ArgumentError.notNull('jobMembership.id');
    }
    if (workerUser.id == null) {
      throw ArgumentError.notNull('workerUser.id');
    }

    var $jobMembership = jobMembership.copyWith(workerUserId: workerUser.id);
    await session.db.updateRow<JobMembership>(
      $jobMembership,
      columns: [JobMembership.t.workerUserId],
      transaction: transaction,
    );
  }
}
