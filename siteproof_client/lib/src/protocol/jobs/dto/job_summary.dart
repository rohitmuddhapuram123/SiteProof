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
import 'package:siteproof_client/src/protocol/protocol.dart' as _i0dx4aya;
import '../../jobs/dto/job_progress.dart' as _ibidjc68;
import '../../jobs/dto/job_role.dart' as _irasp1oi;

abstract class JobSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  JobSummary._({
    required this.id,
    required this.title,
    required this.siteDescription,
    required this.role,
    required this.createdAt,
    required this.progress,
    required this.pendingReviewCount,
  });

  factory JobSummary({
    required int id,
    required String title,
    required String siteDescription,
    required _irasp1oi.JobRole role,
    required DateTime createdAt,
    required _ibidjc68.JobProgress progress,
    required int pendingReviewCount,
  }) = _JobSummaryImpl;

  factory JobSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return JobSummary(
      id: jsonSerialization['id'] as int,
      title: jsonSerialization['title'] as String,
      siteDescription: jsonSerialization['siteDescription'] as String,
      role: _irasp1oi.JobRole.fromJson((jsonSerialization['role'] as String)),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      progress: _i0dx4aya.Protocol().deserialize<_ibidjc68.JobProgress>(
        jsonSerialization['progress'],
      ),
      pendingReviewCount: jsonSerialization['pendingReviewCount'] as int,
    );
  }

  int id;

  String title;

  String siteDescription;

  _irasp1oi.JobRole role;

  DateTime createdAt;

  _ibidjc68.JobProgress progress;

  int pendingReviewCount;

  /// Returns a shallow copy of this [JobSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  JobSummary copyWith({
    int? id,
    String? title,
    String? siteDescription,
    _irasp1oi.JobRole? role,
    DateTime? createdAt,
    _ibidjc68.JobProgress? progress,
    int? pendingReviewCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'JobSummary',
      'id': id,
      'title': title,
      'siteDescription': siteDescription,
      'role': role.toJson(),
      'createdAt': createdAt.toJson(),
      'progress': progress.toJson(),
      'pendingReviewCount': pendingReviewCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'JobSummary',
      'id': id,
      'title': title,
      'siteDescription': siteDescription,
      'role': role.toJson(),
      'createdAt': createdAt.toJson(),
      'progress': progress.toJsonForProtocol(),
      'pendingReviewCount': pendingReviewCount,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _JobSummaryImpl extends JobSummary {
  _JobSummaryImpl({
    required int id,
    required String title,
    required String siteDescription,
    required _irasp1oi.JobRole role,
    required DateTime createdAt,
    required _ibidjc68.JobProgress progress,
    required int pendingReviewCount,
  }) : super._(
         id: id,
         title: title,
         siteDescription: siteDescription,
         role: role,
         createdAt: createdAt,
         progress: progress,
         pendingReviewCount: pendingReviewCount,
       );

  /// Returns a shallow copy of this [JobSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  JobSummary copyWith({
    int? id,
    String? title,
    String? siteDescription,
    _irasp1oi.JobRole? role,
    DateTime? createdAt,
    _ibidjc68.JobProgress? progress,
    int? pendingReviewCount,
  }) {
    return JobSummary(
      id: id ?? this.id,
      title: title ?? this.title,
      siteDescription: siteDescription ?? this.siteDescription,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      progress: progress ?? this.progress.copyWith(),
      pendingReviewCount: pendingReviewCount ?? this.pendingReviewCount,
    );
  }
}
