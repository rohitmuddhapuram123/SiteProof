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

abstract class JobProgress
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  JobProgress._({
    required this.approvedItems,
    required this.totalItems,
    required this.percent,
  });

  factory JobProgress({
    required int approvedItems,
    required int totalItems,
    required int percent,
  }) = _JobProgressImpl;

  factory JobProgress.fromJson(Map<String, dynamic> jsonSerialization) {
    return JobProgress(
      approvedItems: jsonSerialization['approvedItems'] as int,
      totalItems: jsonSerialization['totalItems'] as int,
      percent: jsonSerialization['percent'] as int,
    );
  }

  int approvedItems;

  int totalItems;

  int percent;

  /// Returns a shallow copy of this [JobProgress]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  JobProgress copyWith({
    int? approvedItems,
    int? totalItems,
    int? percent,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'JobProgress',
      'approvedItems': approvedItems,
      'totalItems': totalItems,
      'percent': percent,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'JobProgress',
      'approvedItems': approvedItems,
      'totalItems': totalItems,
      'percent': percent,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _JobProgressImpl extends JobProgress {
  _JobProgressImpl({
    required int approvedItems,
    required int totalItems,
    required int percent,
  }) : super._(
         approvedItems: approvedItems,
         totalItems: totalItems,
         percent: percent,
       );

  /// Returns a shallow copy of this [JobProgress]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  JobProgress copyWith({
    int? approvedItems,
    int? totalItems,
    int? percent,
  }) {
    return JobProgress(
      approvedItems: approvedItems ?? this.approvedItems,
      totalItems: totalItems ?? this.totalItems,
      percent: percent ?? this.percent,
    );
  }
}
