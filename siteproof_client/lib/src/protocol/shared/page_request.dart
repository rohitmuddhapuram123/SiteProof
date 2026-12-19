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

abstract class PageRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PageRequest._({
    this.beforeId,
    this.limit,
  });

  factory PageRequest({
    int? beforeId,
    int? limit,
  }) = _PageRequestImpl;

  factory PageRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return PageRequest(
      beforeId: jsonSerialization['beforeId'] as int?,
      limit: jsonSerialization['limit'] as int?,
    );
  }

  int? beforeId;

  int? limit;

  /// Returns a shallow copy of this [PageRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PageRequest copyWith({
    int? beforeId,
    int? limit,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PageRequest',
      if (beforeId != null) 'beforeId': beforeId,
      if (limit != null) 'limit': limit,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PageRequest',
      if (beforeId != null) 'beforeId': beforeId,
      if (limit != null) 'limit': limit,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PageRequestImpl extends PageRequest {
  _PageRequestImpl({
    int? beforeId,
    int? limit,
  }) : super._(
         beforeId: beforeId,
         limit: limit,
       );

  /// Returns a shallow copy of this [PageRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PageRequest copyWith({
    Object? beforeId = _Undefined,
    Object? limit = _Undefined,
  }) {
    return PageRequest(
      beforeId: beforeId is int? ? beforeId : this.beforeId,
      limit: limit is int? ? limit : this.limit,
    );
  }
}
