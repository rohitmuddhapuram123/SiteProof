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
import '../../evidence/dto/proof_stage.dart' as _igbpznb8;
import '../../evidence/dto/proof_status.dart' as _i4tppuuz;

abstract class ProofView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ProofView._({
    required this.id,
    required this.jobId,
    required this.checklistItemId,
    required this.workerUserId,
    required this.workerDisplayName,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    required this.capturedAt,
    this.locationReadAt,
    required this.receivedAt,
    this.distanceMeters,
    required this.status,
    this.reviewedAt,
    this.reviewNote,
    this.stage,
    this.beforeProofId,
  });

  factory ProofView({
    required int id,
    required int jobId,
    required int checklistItemId,
    required _isc.UuidValue workerUserId,
    required String workerDisplayName,
    double? latitude,
    double? longitude,
    double? accuracyMeters,
    required DateTime capturedAt,
    DateTime? locationReadAt,
    required DateTime receivedAt,
    double? distanceMeters,
    required _i4tppuuz.ProofStatus status,
    DateTime? reviewedAt,
    String? reviewNote,
    _igbpznb8.ProofStage? stage,
    int? beforeProofId,
  }) = _ProofViewImpl;

  factory ProofView.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProofView(
      id: jsonSerialization['id'] as int,
      jobId: jsonSerialization['jobId'] as int,
      checklistItemId: jsonSerialization['checklistItemId'] as int,
      workerUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['workerUserId'],
      ),
      workerDisplayName: jsonSerialization['workerDisplayName'] as String,
      latitude: (jsonSerialization['latitude'] as num?)?.toDouble(),
      longitude: (jsonSerialization['longitude'] as num?)?.toDouble(),
      accuracyMeters: (jsonSerialization['accuracyMeters'] as num?)?.toDouble(),
      capturedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['capturedAt'],
      ),
      locationReadAt: jsonSerialization['locationReadAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['locationReadAt'],
            ),
      receivedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['receivedAt'],
      ),
      distanceMeters: (jsonSerialization['distanceMeters'] as num?)?.toDouble(),
      status: _i4tppuuz.ProofStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      reviewedAt: jsonSerialization['reviewedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['reviewedAt'],
            ),
      reviewNote: jsonSerialization['reviewNote'] as String?,
      stage: jsonSerialization['stage'] == null
          ? null
          : _igbpznb8.ProofStage.fromJson(
              (jsonSerialization['stage'] as String),
            ),
      beforeProofId: jsonSerialization['beforeProofId'] as int?,
    );
  }

  int id;

  int jobId;

  int checklistItemId;

  _isc.UuidValue workerUserId;

  String workerDisplayName;

  double? latitude;

  double? longitude;

  double? accuracyMeters;

  DateTime capturedAt;

  DateTime? locationReadAt;

  DateTime receivedAt;

  double? distanceMeters;

  _i4tppuuz.ProofStatus status;

  DateTime? reviewedAt;

  String? reviewNote;

  _igbpznb8.ProofStage? stage;

  int? beforeProofId;

  /// Returns a shallow copy of this [ProofView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ProofView copyWith({
    int? id,
    int? jobId,
    int? checklistItemId,
    _isc.UuidValue? workerUserId,
    String? workerDisplayName,
    double? latitude,
    double? longitude,
    double? accuracyMeters,
    DateTime? capturedAt,
    DateTime? locationReadAt = const _isc.$UndefinedDateTime(),
    DateTime? receivedAt,
    double? distanceMeters,
    _i4tppuuz.ProofStatus? status,
    DateTime? reviewedAt = const _isc.$UndefinedDateTime(),
    String? reviewNote,
    _igbpznb8.ProofStage? stage,
    int? beforeProofId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProofView',
      'id': id,
      'jobId': jobId,
      'checklistItemId': checklistItemId,
      'workerUserId': workerUserId.toJson(),
      'workerDisplayName': workerDisplayName,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyMeters != null) 'accuracyMeters': accuracyMeters,
      'capturedAt': capturedAt.toJson(),
      if (locationReadAt != null) 'locationReadAt': locationReadAt?.toJson(),
      'receivedAt': receivedAt.toJson(),
      if (distanceMeters != null) 'distanceMeters': distanceMeters,
      'status': status.toJson(),
      if (reviewedAt != null) 'reviewedAt': reviewedAt?.toJson(),
      if (reviewNote != null) 'reviewNote': reviewNote,
      if (stage != null) 'stage': stage?.toJson(),
      if (beforeProofId != null) 'beforeProofId': beforeProofId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ProofView',
      'id': id,
      'jobId': jobId,
      'checklistItemId': checklistItemId,
      'workerUserId': workerUserId.toJson(),
      'workerDisplayName': workerDisplayName,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyMeters != null) 'accuracyMeters': accuracyMeters,
      'capturedAt': capturedAt.toJson(),
      if (locationReadAt != null) 'locationReadAt': locationReadAt?.toJson(),
      'receivedAt': receivedAt.toJson(),
      if (distanceMeters != null) 'distanceMeters': distanceMeters,
      'status': status.toJson(),
      if (reviewedAt != null) 'reviewedAt': reviewedAt?.toJson(),
      if (reviewNote != null) 'reviewNote': reviewNote,
      if (stage != null) 'stage': stage?.toJson(),
      if (beforeProofId != null) 'beforeProofId': beforeProofId,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ProofViewImpl extends ProofView {
  _ProofViewImpl({
    required int id,
    required int jobId,
    required int checklistItemId,
    required _isc.UuidValue workerUserId,
    required String workerDisplayName,
    double? latitude,
    double? longitude,
    double? accuracyMeters,
    required DateTime capturedAt,
    DateTime? locationReadAt,
    required DateTime receivedAt,
    double? distanceMeters,
    required _i4tppuuz.ProofStatus status,
    DateTime? reviewedAt,
    String? reviewNote,
    _igbpznb8.ProofStage? stage,
    int? beforeProofId,
  }) : super._(
         id: id,
         jobId: jobId,
         checklistItemId: checklistItemId,
         workerUserId: workerUserId,
         workerDisplayName: workerDisplayName,
         latitude: latitude,
         longitude: longitude,
         accuracyMeters: accuracyMeters,
         capturedAt: capturedAt,
         locationReadAt: locationReadAt,
         receivedAt: receivedAt,
         distanceMeters: distanceMeters,
         status: status,
         reviewedAt: reviewedAt,
         reviewNote: reviewNote,
         stage: stage,
         beforeProofId: beforeProofId,
       );

  /// Returns a shallow copy of this [ProofView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ProofView copyWith({
    int? id,
    int? jobId,
    int? checklistItemId,
    _isc.UuidValue? workerUserId,
    String? workerDisplayName,
    Object? latitude = _Undefined,
    Object? longitude = _Undefined,
    Object? accuracyMeters = _Undefined,
    DateTime? capturedAt,
    DateTime? locationReadAt = const _isc.$UndefinedDateTime(),
    DateTime? receivedAt,
    Object? distanceMeters = _Undefined,
    _i4tppuuz.ProofStatus? status,
    DateTime? reviewedAt = const _isc.$UndefinedDateTime(),
    Object? reviewNote = _Undefined,
    Object? stage = _Undefined,
    Object? beforeProofId = _Undefined,
  }) {
    return ProofView(
      id: id ?? this.id,
      jobId: jobId ?? this.jobId,
      checklistItemId: checklistItemId ?? this.checklistItemId,
      workerUserId: workerUserId ?? this.workerUserId,
      workerDisplayName: workerDisplayName ?? this.workerDisplayName,
      latitude: latitude is double? ? latitude : this.latitude,
      longitude: longitude is double? ? longitude : this.longitude,
      accuracyMeters: accuracyMeters is double?
          ? accuracyMeters
          : this.accuracyMeters,
      capturedAt: capturedAt ?? this.capturedAt,
      locationReadAt: locationReadAt is _isc.UndefinedSentinel
          ? this.locationReadAt
          : locationReadAt,
      receivedAt: receivedAt ?? this.receivedAt,
      distanceMeters: distanceMeters is double?
          ? distanceMeters
          : this.distanceMeters,
      status: status ?? this.status,
      reviewedAt: reviewedAt is _isc.UndefinedSentinel
          ? this.reviewedAt
          : reviewedAt,
      reviewNote: reviewNote is String? ? reviewNote : this.reviewNote,
      stage: stage is _igbpznb8.ProofStage? ? stage : this.stage,
      beforeProofId: beforeProofId is int? ? beforeProofId : this.beforeProofId,
    );
  }
}
