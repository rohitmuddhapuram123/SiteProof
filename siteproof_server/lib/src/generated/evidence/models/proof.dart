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
import '../../evidence/dto/proof_status.dart' as _i4tppuuz;
import '../../evidence/models/proof_upload.dart' as _iq06jnrr;

abstract class Proof implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Proof._({
    this.id,
    required this.uploadId,
    this.upload,
    required this.checklistItemId,
    required this.workerUserId,
    this.workerUser,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    required this.capturedAt,
    this.locationReadAt,
    required this.receivedAt,
    this.distanceMeters,
    required this.status,
    this.reviewedByUserId,
    this.reviewedByUser,
    this.reviewedAt,
    this.reviewNote,
    this.stage,
    this.beforeProofId,
  });

  factory Proof({
    int? id,
    required _is.UuidValue uploadId,
    _iq06jnrr.ProofUpload? upload,
    required int checklistItemId,
    required _is.UuidValue workerUserId,
    _iacs.AuthUser? workerUser,
    double? latitude,
    double? longitude,
    double? accuracyMeters,
    required DateTime capturedAt,
    DateTime? locationReadAt,
    required DateTime receivedAt,
    double? distanceMeters,
    required _i4tppuuz.ProofStatus status,
    _is.UuidValue? reviewedByUserId,
    _iacs.AuthUser? reviewedByUser,
    DateTime? reviewedAt,
    String? reviewNote,
    _igbpznb8.ProofStage? stage,
    int? beforeProofId,
  }) = _ProofImpl;

  factory Proof.fromJson(Map<String, dynamic> jsonSerialization) {
    return Proof(
      id: jsonSerialization['id'] as int?,
      uploadId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['uploadId'],
      ),
      upload: jsonSerialization['upload'] == null
          ? null
          : _iwsyr4n7.Protocol().deserialize<_iq06jnrr.ProofUpload>(
              jsonSerialization['upload'],
            ),
      checklistItemId: jsonSerialization['checklistItemId'] as int,
      workerUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['workerUserId'],
      ),
      workerUser: jsonSerialization['workerUser'] == null
          ? null
          : _iwsyr4n7.Protocol().deserialize<_iacs.AuthUser>(
              jsonSerialization['workerUser'],
            ),
      latitude: (jsonSerialization['latitude'] as num?)?.toDouble(),
      longitude: (jsonSerialization['longitude'] as num?)?.toDouble(),
      accuracyMeters: (jsonSerialization['accuracyMeters'] as num?)?.toDouble(),
      capturedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['capturedAt'],
      ),
      locationReadAt: jsonSerialization['locationReadAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['locationReadAt'],
            ),
      receivedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['receivedAt'],
      ),
      distanceMeters: (jsonSerialization['distanceMeters'] as num?)?.toDouble(),
      status: _i4tppuuz.ProofStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      reviewedByUserId: jsonSerialization['reviewedByUserId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['reviewedByUserId'],
            ),
      reviewedByUser: jsonSerialization['reviewedByUser'] == null
          ? null
          : _iwsyr4n7.Protocol().deserialize<_iacs.AuthUser>(
              jsonSerialization['reviewedByUser'],
            ),
      reviewedAt: jsonSerialization['reviewedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['reviewedAt']),
      reviewNote: jsonSerialization['reviewNote'] as String?,
      stage: jsonSerialization['stage'] == null
          ? null
          : _igbpznb8.ProofStage.fromJson(
              (jsonSerialization['stage'] as String),
            ),
      beforeProofId: jsonSerialization['beforeProofId'] as int?,
    );
  }

  static final t = ProofTable();

  static const db = ProofRepository._();

  @override
  int? id;

  _is.UuidValue uploadId;

  _iq06jnrr.ProofUpload? upload;

  int checklistItemId;

  _is.UuidValue workerUserId;

  _iacs.AuthUser? workerUser;

  double? latitude;

  double? longitude;

  double? accuracyMeters;

  DateTime capturedAt;

  DateTime? locationReadAt;

  DateTime receivedAt;

  double? distanceMeters;

  _i4tppuuz.ProofStatus status;

  _is.UuidValue? reviewedByUserId;

  _iacs.AuthUser? reviewedByUser;

  DateTime? reviewedAt;

  String? reviewNote;

  _igbpznb8.ProofStage? stage;

  int? beforeProofId;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Proof]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Proof copyWith({
    int? id,
    _is.UuidValue? uploadId,
    _iq06jnrr.ProofUpload? upload = const _UndefinedProof$upload(),
    int? checklistItemId,
    _is.UuidValue? workerUserId,
    _iacs.AuthUser? workerUser = const _UndefinedProof$workerUser(),
    double? latitude,
    double? longitude,
    double? accuracyMeters,
    DateTime? capturedAt,
    DateTime? locationReadAt = const _is.$UndefinedDateTime(),
    DateTime? receivedAt,
    double? distanceMeters,
    _i4tppuuz.ProofStatus? status,
    _is.UuidValue? reviewedByUserId = const _is.$UndefinedUuidValue(),
    _iacs.AuthUser? reviewedByUser = const _UndefinedProof$workerUser(),
    DateTime? reviewedAt = const _is.$UndefinedDateTime(),
    String? reviewNote,
    _igbpznb8.ProofStage? stage,
    int? beforeProofId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Proof',
      if (id != null) 'id': id,
      'uploadId': uploadId.toJson(),
      if (upload != null) 'upload': upload?.toJson(),
      'checklistItemId': checklistItemId,
      'workerUserId': workerUserId.toJson(),
      if (workerUser != null) 'workerUser': workerUser?.toJson(),
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyMeters != null) 'accuracyMeters': accuracyMeters,
      'capturedAt': capturedAt.toJson(),
      if (locationReadAt != null) 'locationReadAt': locationReadAt?.toJson(),
      'receivedAt': receivedAt.toJson(),
      if (distanceMeters != null) 'distanceMeters': distanceMeters,
      'status': status.toJson(),
      if (reviewedByUserId != null)
        'reviewedByUserId': reviewedByUserId?.toJson(),
      if (reviewedByUser != null) 'reviewedByUser': reviewedByUser?.toJson(),
      if (reviewedAt != null) 'reviewedAt': reviewedAt?.toJson(),
      if (reviewNote != null) 'reviewNote': reviewNote,
      if (stage != null) 'stage': stage?.toJson(),
      if (beforeProofId != null) 'beforeProofId': beforeProofId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static ProofInclude include({
    _iq06jnrr.ProofUploadInclude? upload,
    _iacs.AuthUserInclude? workerUser,
    _iacs.AuthUserInclude? reviewedByUser,
  }) {
    return ProofInclude._(
      upload: upload,
      workerUser: workerUser,
      reviewedByUser: reviewedByUser,
    );
  }

  static ProofIncludeList includeList({
    _is.WhereExpressionBuilder<ProofTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProofTable>? orderBy,
    _is.OrderByListBuilder<ProofTable>? orderByList,
    ProofInclude? include,
  }) {
    return ProofIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Proof.t),
      orderByList: orderByList?.call(Proof.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedProof$upload extends _is.UndefinedSentinel
    implements _iq06jnrr.ProofUpload {
  const _UndefinedProof$upload();
}

class _UndefinedProof$workerUser extends _is.UndefinedSentinel
    implements _iacs.AuthUser {
  const _UndefinedProof$workerUser();
}

class _ProofImpl extends Proof {
  _ProofImpl({
    int? id,
    required _is.UuidValue uploadId,
    _iq06jnrr.ProofUpload? upload,
    required int checklistItemId,
    required _is.UuidValue workerUserId,
    _iacs.AuthUser? workerUser,
    double? latitude,
    double? longitude,
    double? accuracyMeters,
    required DateTime capturedAt,
    DateTime? locationReadAt,
    required DateTime receivedAt,
    double? distanceMeters,
    required _i4tppuuz.ProofStatus status,
    _is.UuidValue? reviewedByUserId,
    _iacs.AuthUser? reviewedByUser,
    DateTime? reviewedAt,
    String? reviewNote,
    _igbpznb8.ProofStage? stage,
    int? beforeProofId,
  }) : super._(
         id: id,
         uploadId: uploadId,
         upload: upload,
         checklistItemId: checklistItemId,
         workerUserId: workerUserId,
         workerUser: workerUser,
         latitude: latitude,
         longitude: longitude,
         accuracyMeters: accuracyMeters,
         capturedAt: capturedAt,
         locationReadAt: locationReadAt,
         receivedAt: receivedAt,
         distanceMeters: distanceMeters,
         status: status,
         reviewedByUserId: reviewedByUserId,
         reviewedByUser: reviewedByUser,
         reviewedAt: reviewedAt,
         reviewNote: reviewNote,
         stage: stage,
         beforeProofId: beforeProofId,
       );

  /// Returns a shallow copy of this [Proof]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Proof copyWith({
    Object? id = _Undefined,
    _is.UuidValue? uploadId,
    _iq06jnrr.ProofUpload? upload = const _UndefinedProof$upload(),
    int? checklistItemId,
    _is.UuidValue? workerUserId,
    _iacs.AuthUser? workerUser = const _UndefinedProof$workerUser(),
    Object? latitude = _Undefined,
    Object? longitude = _Undefined,
    Object? accuracyMeters = _Undefined,
    DateTime? capturedAt,
    DateTime? locationReadAt = const _is.$UndefinedDateTime(),
    DateTime? receivedAt,
    Object? distanceMeters = _Undefined,
    _i4tppuuz.ProofStatus? status,
    _is.UuidValue? reviewedByUserId = const _is.$UndefinedUuidValue(),
    _iacs.AuthUser? reviewedByUser = const _UndefinedProof$workerUser(),
    DateTime? reviewedAt = const _is.$UndefinedDateTime(),
    Object? reviewNote = _Undefined,
    Object? stage = _Undefined,
    Object? beforeProofId = _Undefined,
  }) {
    return Proof(
      id: id is int? ? id : this.id,
      uploadId: uploadId ?? this.uploadId,
      upload: upload is _is.UndefinedSentinel
          ? this.upload?.copyWith()
          : upload,
      checklistItemId: checklistItemId ?? this.checklistItemId,
      workerUserId: workerUserId ?? this.workerUserId,
      workerUser: workerUser is _is.UndefinedSentinel
          ? this.workerUser?.copyWith()
          : workerUser,
      latitude: latitude is double? ? latitude : this.latitude,
      longitude: longitude is double? ? longitude : this.longitude,
      accuracyMeters: accuracyMeters is double?
          ? accuracyMeters
          : this.accuracyMeters,
      capturedAt: capturedAt ?? this.capturedAt,
      locationReadAt: locationReadAt is _is.UndefinedSentinel
          ? this.locationReadAt
          : locationReadAt,
      receivedAt: receivedAt ?? this.receivedAt,
      distanceMeters: distanceMeters is double?
          ? distanceMeters
          : this.distanceMeters,
      status: status ?? this.status,
      reviewedByUserId: reviewedByUserId is _is.UndefinedSentinel
          ? this.reviewedByUserId
          : reviewedByUserId,
      reviewedByUser: reviewedByUser is _is.UndefinedSentinel
          ? this.reviewedByUser?.copyWith()
          : reviewedByUser,
      reviewedAt: reviewedAt is _is.UndefinedSentinel
          ? this.reviewedAt
          : reviewedAt,
      reviewNote: reviewNote is String? ? reviewNote : this.reviewNote,
      stage: stage is _igbpznb8.ProofStage? ? stage : this.stage,
      beforeProofId: beforeProofId is int? ? beforeProofId : this.beforeProofId,
    );
  }
}

class ProofUpdateTable extends _is.UpdateTable<ProofTable> {
  ProofUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> uploadId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.uploadId,
        value,
      );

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

  _is.ColumnValue<double, double> latitude(double? value) => _is.ColumnValue(
    table.latitude,
    value,
  );

  _is.ColumnValue<double, double> longitude(double? value) => _is.ColumnValue(
    table.longitude,
    value,
  );

  _is.ColumnValue<double, double> accuracyMeters(double? value) =>
      _is.ColumnValue(
        table.accuracyMeters,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> capturedAt(DateTime value) =>
      _is.ColumnValue(
        table.capturedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> locationReadAt(DateTime? value) =>
      _is.ColumnValue(
        table.locationReadAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> receivedAt(DateTime value) =>
      _is.ColumnValue(
        table.receivedAt,
        value,
      );

  _is.ColumnValue<double, double> distanceMeters(double? value) =>
      _is.ColumnValue(
        table.distanceMeters,
        value,
      );

  _is.ColumnValue<_i4tppuuz.ProofStatus, _i4tppuuz.ProofStatus> status(
    _i4tppuuz.ProofStatus value,
  ) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> reviewedByUserId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.reviewedByUserId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> reviewedAt(DateTime? value) =>
      _is.ColumnValue(
        table.reviewedAt,
        value,
      );

  _is.ColumnValue<String, String> reviewNote(String? value) => _is.ColumnValue(
    table.reviewNote,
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

class ProofTable extends _is.Table<int?> {
  ProofTable({super.tableRelation}) : super(tableName: 'siteproof_proof') {
    updateTable = ProofUpdateTable(this);
    uploadId = _is.ColumnUuid(
      'uploadId',
      this,
    );
    checklistItemId = _is.ColumnInt(
      'checklistItemId',
      this,
    );
    workerUserId = _is.ColumnUuid(
      'workerUserId',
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
    accuracyMeters = _is.ColumnDouble(
      'accuracyMeters',
      this,
    );
    capturedAt = _is.ColumnDateTime(
      'capturedAt',
      this,
    );
    locationReadAt = _is.ColumnDateTime(
      'locationReadAt',
      this,
    );
    receivedAt = _is.ColumnDateTime(
      'receivedAt',
      this,
    );
    distanceMeters = _is.ColumnDouble(
      'distanceMeters',
      this,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
    );
    reviewedByUserId = _is.ColumnUuid(
      'reviewedByUserId',
      this,
    );
    reviewedAt = _is.ColumnDateTime(
      'reviewedAt',
      this,
    );
    reviewNote = _is.ColumnString(
      'reviewNote',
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

  late final ProofUpdateTable updateTable;

  late final _is.ColumnUuid uploadId;

  _iq06jnrr.ProofUploadTable? _upload;

  late final _is.ColumnInt checklistItemId;

  late final _is.ColumnUuid workerUserId;

  _iacs.AuthUserTable? _workerUser;

  late final _is.ColumnDouble latitude;

  late final _is.ColumnDouble longitude;

  late final _is.ColumnDouble accuracyMeters;

  late final _is.ColumnDateTime capturedAt;

  late final _is.ColumnDateTime locationReadAt;

  late final _is.ColumnDateTime receivedAt;

  late final _is.ColumnDouble distanceMeters;

  late final _is.ColumnEnum<_i4tppuuz.ProofStatus> status;

  late final _is.ColumnUuid reviewedByUserId;

  _iacs.AuthUserTable? _reviewedByUser;

  late final _is.ColumnDateTime reviewedAt;

  late final _is.ColumnString reviewNote;

  late final _is.ColumnEnum<_igbpznb8.ProofStage> stage;

  late final _is.ColumnInt beforeProofId;

  _iq06jnrr.ProofUploadTable get upload {
    if (_upload != null) return _upload!;
    _upload = _is.createRelationTable(
      relationFieldName: 'upload',
      field: Proof.t.uploadId,
      foreignField: _iq06jnrr.ProofUpload.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iq06jnrr.ProofUploadTable(tableRelation: foreignTableRelation),
    );
    return _upload!;
  }

  _iacs.AuthUserTable get workerUser {
    if (_workerUser != null) return _workerUser!;
    _workerUser = _is.createRelationTable(
      relationFieldName: 'workerUser',
      field: Proof.t.workerUserId,
      foreignField: _iacs.AuthUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iacs.AuthUserTable(tableRelation: foreignTableRelation),
    );
    return _workerUser!;
  }

  _iacs.AuthUserTable get reviewedByUser {
    if (_reviewedByUser != null) return _reviewedByUser!;
    _reviewedByUser = _is.createRelationTable(
      relationFieldName: 'reviewedByUser',
      field: Proof.t.reviewedByUserId,
      foreignField: _iacs.AuthUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iacs.AuthUserTable(tableRelation: foreignTableRelation),
    );
    return _reviewedByUser!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    uploadId,
    checklistItemId,
    workerUserId,
    latitude,
    longitude,
    accuracyMeters,
    capturedAt,
    locationReadAt,
    receivedAt,
    distanceMeters,
    status,
    reviewedByUserId,
    reviewedAt,
    reviewNote,
    stage,
    beforeProofId,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'upload') {
      return upload;
    }
    if (relationField == 'workerUser') {
      return workerUser;
    }
    if (relationField == 'reviewedByUser') {
      return reviewedByUser;
    }
    return null;
  }
}

class ProofInclude extends _is.IncludeObject {
  ProofInclude._({
    _iq06jnrr.ProofUploadInclude? upload,
    _iacs.AuthUserInclude? workerUser,
    _iacs.AuthUserInclude? reviewedByUser,
  }) {
    _upload = upload;
    _workerUser = workerUser;
    _reviewedByUser = reviewedByUser;
  }

  _iq06jnrr.ProofUploadInclude? _upload;

  _iacs.AuthUserInclude? _workerUser;

  _iacs.AuthUserInclude? _reviewedByUser;

  @override
  Map<String, _is.Include?> get includes => {
    'upload': _upload,
    'workerUser': _workerUser,
    'reviewedByUser': _reviewedByUser,
  };

  @override
  _is.Table<int?> get table => Proof.t;
}

class ProofIncludeList extends _is.IncludeList {
  ProofIncludeList._({
    _is.WhereExpressionBuilder<ProofTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Proof.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Proof.t;
}

class ProofRepository {
  const ProofRepository._();

  final attachRow = const ProofAttachRowRepository._();

  final detachRow = const ProofDetachRowRepository._();

  /// Returns a list of [Proof]s matching the given query parameters.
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
  Future<List<Proof>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProofTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProofTable>? orderBy,
    _is.OrderByListBuilder<ProofTable>? orderByList,
    _is.Transaction? transaction,
    ProofInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Proof>(
      where: where?.call(Proof.t),
      orderBy: orderBy?.call(Proof.t),
      orderByList: orderByList?.call(Proof.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Proof]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Proof.t`.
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
  _ida.Stream<List<Proof>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProofTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProofTable>? orderBy,
    _is.OrderByListBuilder<ProofTable>? orderByList,
    ProofInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Proof>(
      where: where?.call(Proof.t),
      orderBy: orderBy?.call(Proof.t),
      orderByList: orderByList?.call(Proof.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Proof] matching the given query parameters.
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
  Future<Proof?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProofTable>? where,
    int? offset,
    _is.OrderByBuilder<ProofTable>? orderBy,
    _is.OrderByListBuilder<ProofTable>? orderByList,
    _is.Transaction? transaction,
    ProofInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Proof>(
      where: where?.call(Proof.t),
      orderBy: orderBy?.call(Proof.t),
      orderByList: orderByList?.call(Proof.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Proof] by its [id] or null if no such row exists.
  Future<Proof?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    ProofInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Proof>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Proof]s in the list and returns the inserted rows.
  ///
  /// The returned [Proof]s will have their `id` fields set.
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
  Future<List<Proof>> insert(
    _is.DatabaseSession session,
    List<Proof> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Proof>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Proof] and returns the inserted row.
  ///
  /// The returned [Proof] will have its `id` field set.
  Future<Proof> insertRow(
    _is.DatabaseSession session,
    Proof row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Proof>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Proof]s in the list and returns the resulting rows.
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
  /// The returned [Proof]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Proof>> upsert(
    _is.DatabaseSession session,
    List<Proof> rows, {
    required _is.ColumnSelections<ProofTable> conflictColumns,
    _is.ColumnSelections<ProofTable>? updateColumns,
    _is.WhereExpressionBuilder<ProofTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Proof>(
      rows,
      conflictColumns: conflictColumns(Proof.t),
      updateColumns: updateColumns?.call(Proof.t),
      updateWhere: updateWhere?.call(Proof.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Proof] and returns the resulting row.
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
  /// The returned [Proof] will have its `id` field set.
  Future<Proof?> upsertRow(
    _is.DatabaseSession session,
    Proof row, {
    required _is.ColumnSelections<ProofTable> conflictColumns,
    _is.ColumnSelections<ProofTable>? updateColumns,
    _is.WhereExpressionBuilder<ProofTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Proof>(
      row,
      conflictColumns: conflictColumns(Proof.t),
      updateColumns: updateColumns?.call(Proof.t),
      updateWhere: updateWhere?.call(Proof.t),
      transaction: transaction,
    );
  }

  /// Updates all [Proof]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Proof>> update(
    _is.DatabaseSession session,
    List<Proof> rows, {
    _is.ColumnSelections<ProofTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Proof>(
      rows,
      columns: columns?.call(Proof.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Proof]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Proof> updateRow(
    _is.DatabaseSession session,
    Proof row, {
    _is.ColumnSelections<ProofTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Proof>(
      row,
      columns: columns?.call(Proof.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Proof] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Proof?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ProofUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Proof>(
      id,
      columnValues: columnValues(Proof.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Proof]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Proof>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ProofUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ProofTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProofTable>? orderBy,
    _is.OrderByListBuilder<ProofTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Proof>(
      columnValues: columnValues(Proof.t.updateTable),
      where: where(Proof.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Proof.t),
      orderByList: orderByList?.call(Proof.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Proof]s in the list and returns the deleted rows.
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
  Future<List<Proof>> delete(
    _is.DatabaseSession session,
    List<Proof> rows, {
    _is.OrderByBuilder<ProofTable>? orderBy,
    _is.OrderByListBuilder<ProofTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Proof>(
      rows,
      orderBy: orderBy?.call(Proof.t),
      orderByList: orderByList?.call(Proof.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Proof].
  Future<Proof> deleteRow(
    _is.DatabaseSession session,
    Proof row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Proof>(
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
  Future<List<Proof>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ProofTable> where,
    _is.OrderByBuilder<ProofTable>? orderBy,
    _is.OrderByListBuilder<ProofTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Proof>(
      where: where(Proof.t),
      orderBy: orderBy?.call(Proof.t),
      orderByList: orderByList?.call(Proof.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProofTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Proof>(
      where: where?.call(Proof.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Proof] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ProofTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Proof>(
      where: where(Proof.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class ProofAttachRowRepository {
  const ProofAttachRowRepository._();

  /// Creates a relation between the given [Proof] and [ProofUpload]
  /// by setting the [Proof]'s foreign key `uploadId` to refer to the [ProofUpload].
  Future<void> upload(
    _is.DatabaseSession session,
    Proof proof,
    _iq06jnrr.ProofUpload upload, {
    _is.Transaction? transaction,
  }) async {
    if (proof.id == null) {
      throw ArgumentError.notNull('proof.id');
    }
    if (upload.id == null) {
      throw ArgumentError.notNull('upload.id');
    }

    var $proof = proof.copyWith(uploadId: upload.id);
    await session.db.updateRow<Proof>(
      $proof,
      columns: [Proof.t.uploadId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [Proof] and [AuthUser]
  /// by setting the [Proof]'s foreign key `workerUserId` to refer to the [AuthUser].
  Future<void> workerUser(
    _is.DatabaseSession session,
    Proof proof,
    _iacs.AuthUser workerUser, {
    _is.Transaction? transaction,
  }) async {
    if (proof.id == null) {
      throw ArgumentError.notNull('proof.id');
    }
    if (workerUser.id == null) {
      throw ArgumentError.notNull('workerUser.id');
    }

    var $proof = proof.copyWith(workerUserId: workerUser.id);
    await session.db.updateRow<Proof>(
      $proof,
      columns: [Proof.t.workerUserId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [Proof] and [AuthUser]
  /// by setting the [Proof]'s foreign key `reviewedByUserId` to refer to the [AuthUser].
  Future<void> reviewedByUser(
    _is.DatabaseSession session,
    Proof proof,
    _iacs.AuthUser reviewedByUser, {
    _is.Transaction? transaction,
  }) async {
    if (proof.id == null) {
      throw ArgumentError.notNull('proof.id');
    }
    if (reviewedByUser.id == null) {
      throw ArgumentError.notNull('reviewedByUser.id');
    }

    var $proof = proof.copyWith(reviewedByUserId: reviewedByUser.id);
    await session.db.updateRow<Proof>(
      $proof,
      columns: [Proof.t.reviewedByUserId],
      transaction: transaction,
    );
  }
}

class ProofDetachRowRepository {
  const ProofDetachRowRepository._();

  /// Detaches the relation between this [Proof] and the [AuthUser] set in `reviewedByUser`
  /// by setting the [Proof]'s foreign key `reviewedByUserId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> reviewedByUser(
    _is.DatabaseSession session,
    Proof proof, {
    _is.Transaction? transaction,
  }) async {
    if (proof.id == null) {
      throw ArgumentError.notNull('proof.id');
    }

    var $proof = proof.copyWith(reviewedByUserId: null);
    await session.db.updateRow<Proof>(
      $proof,
      columns: [Proof.t.reviewedByUserId],
      transaction: transaction,
    );
  }
}
