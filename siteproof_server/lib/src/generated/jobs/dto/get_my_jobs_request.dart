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
import 'package:serverpod/serverpod.dart' as _is;
import 'package:siteproof_server/src/generated/protocol.dart' as _iwsyr4n7;
import '../../jobs/dto/job_role.dart' as _irasp1oi;
import '../../shared/page_request.dart' as _ibge3pfn;

abstract class GetMyJobsRequest
    implements _is.SerializableModel, _is.ProtocolSerialization {
  GetMyJobsRequest._({
    required this.role,
    this.page,
  });

  factory GetMyJobsRequest({
    required _irasp1oi.JobRole role,
    _ibge3pfn.PageRequest? page,
  }) = _GetMyJobsRequestImpl;

  factory GetMyJobsRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return GetMyJobsRequest(
      role: _irasp1oi.JobRole.fromJson((jsonSerialization['role'] as String)),
      page: jsonSerialization['page'] == null
          ? null
          : _iwsyr4n7.Protocol().deserialize<_ibge3pfn.PageRequest>(
              jsonSerialization['page'],
            ),
    );
  }

  _irasp1oi.JobRole role;

  _ibge3pfn.PageRequest? page;

  /// Returns a shallow copy of this [GetMyJobsRequest]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  GetMyJobsRequest copyWith({
    _irasp1oi.JobRole? role,
    _ibge3pfn.PageRequest? page = const _UndefinedGetMyJobsRequest$page(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GetMyJobsRequest',
      'role': role.toJson(),
      if (page != null) 'page': page?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GetMyJobsRequest',
      'role': role.toJson(),
      if (page != null) 'page': page?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _UndefinedGetMyJobsRequest$page extends _is.UndefinedSentinel
    implements _ibge3pfn.PageRequest {
  const _UndefinedGetMyJobsRequest$page();
}

class _GetMyJobsRequestImpl extends GetMyJobsRequest {
  _GetMyJobsRequestImpl({
    required _irasp1oi.JobRole role,
    _ibge3pfn.PageRequest? page,
  }) : super._(
         role: role,
         page: page,
       );

  /// Returns a shallow copy of this [GetMyJobsRequest]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  GetMyJobsRequest copyWith({
    _irasp1oi.JobRole? role,
    _ibge3pfn.PageRequest? page = const _UndefinedGetMyJobsRequest$page(),
  }) {
    return GetMyJobsRequest(
      role: role ?? this.role,
      page: page is _is.UndefinedSentinel ? this.page?.copyWith() : page,
    );
  }
}
