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

abstract class JobIdRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  JobIdRequest._({required this.jobId});

  factory JobIdRequest({required int jobId}) = _JobIdRequestImpl;

  factory JobIdRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return JobIdRequest(jobId: jsonSerialization['jobId'] as int);
  }

  int jobId;

  /// Returns a shallow copy of this [JobIdRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  JobIdRequest copyWith({int? jobId});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'JobIdRequest',
      'jobId': jobId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'JobIdRequest',
      'jobId': jobId,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _JobIdRequestImpl extends JobIdRequest {
  _JobIdRequestImpl({required int jobId}) : super._(jobId: jobId);

  /// Returns a shallow copy of this [JobIdRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  JobIdRequest copyWith({int? jobId}) {
    return JobIdRequest(jobId: jobId ?? this.jobId);
  }
}
