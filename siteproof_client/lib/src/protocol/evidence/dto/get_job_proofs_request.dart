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
import '../../evidence/dto/proof_status.dart' as _i4tppuuz;
import '../../shared/page_request.dart' as _ibge3pfn;

abstract class GetJobProofsRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  GetJobProofsRequest._({
    required this.jobId,
    this.status,
    this.page,
    this.includeBefore,
  });

  factory GetJobProofsRequest({
    required int jobId,
    _i4tppuuz.ProofStatus? status,
    _ibge3pfn.PageRequest? page,
    bool? includeBefore,
  }) = _GetJobProofsRequestImpl;

  factory GetJobProofsRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return GetJobProofsRequest(
      jobId: jsonSerialization['jobId'] as int,
      status: jsonSerialization['status'] == null
          ? null
          : _i4tppuuz.ProofStatus.fromJson(
              (jsonSerialization['status'] as String),
            ),
      page: jsonSerialization['page'] == null
          ? null
          : _i0dx4aya.Protocol().deserialize<_ibge3pfn.PageRequest>(
              jsonSerialization['page'],
            ),
      includeBefore: jsonSerialization['includeBefore'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['includeBefore']),
    );
  }

  int jobId;

  _i4tppuuz.ProofStatus? status;

  _ibge3pfn.PageRequest? page;

  bool? includeBefore;

  /// Returns a shallow copy of this [GetJobProofsRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  GetJobProofsRequest copyWith({
    int? jobId,
    _i4tppuuz.ProofStatus? status,
    _ibge3pfn.PageRequest? page = const _UndefinedGetJobProofsRequest$page(),
    bool? includeBefore,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GetJobProofsRequest',
      'jobId': jobId,
      if (status != null) 'status': status?.toJson(),
      if (page != null) 'page': page?.toJson(),
      if (includeBefore != null) 'includeBefore': includeBefore,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GetJobProofsRequest',
      'jobId': jobId,
      if (status != null) 'status': status?.toJson(),
      if (page != null) 'page': page?.toJsonForProtocol(),
      if (includeBefore != null) 'includeBefore': includeBefore,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedGetJobProofsRequest$page extends _isc.UndefinedSentinel
    implements _ibge3pfn.PageRequest {
  const _UndefinedGetJobProofsRequest$page();
}

class _GetJobProofsRequestImpl extends GetJobProofsRequest {
  _GetJobProofsRequestImpl({
    required int jobId,
    _i4tppuuz.ProofStatus? status,
    _ibge3pfn.PageRequest? page,
    bool? includeBefore,
  }) : super._(
         jobId: jobId,
         status: status,
         page: page,
         includeBefore: includeBefore,
       );

  /// Returns a shallow copy of this [GetJobProofsRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  GetJobProofsRequest copyWith({
    int? jobId,
    Object? status = _Undefined,
    _ibge3pfn.PageRequest? page = const _UndefinedGetJobProofsRequest$page(),
    Object? includeBefore = _Undefined,
  }) {
    return GetJobProofsRequest(
      jobId: jobId ?? this.jobId,
      status: status is _i4tppuuz.ProofStatus? ? status : this.status,
      page: page is _isc.UndefinedSentinel ? this.page?.copyWith() : page,
      includeBefore: includeBefore is bool?
          ? includeBefore
          : this.includeBefore,
    );
  }
}
