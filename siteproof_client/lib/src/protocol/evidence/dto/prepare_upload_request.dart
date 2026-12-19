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

abstract class PrepareUploadRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PrepareUploadRequest._({
    required this.checklistItemId,
    required this.contentType,
    required this.byteCount,
  });

  factory PrepareUploadRequest({
    required int checklistItemId,
    required String contentType,
    required int byteCount,
  }) = _PrepareUploadRequestImpl;

  factory PrepareUploadRequest.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return PrepareUploadRequest(
      checklistItemId: jsonSerialization['checklistItemId'] as int,
      contentType: jsonSerialization['contentType'] as String,
      byteCount: jsonSerialization['byteCount'] as int,
    );
  }

  int checklistItemId;

  String contentType;

  int byteCount;

  /// Returns a shallow copy of this [PrepareUploadRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PrepareUploadRequest copyWith({
    int? checklistItemId,
    String? contentType,
    int? byteCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PrepareUploadRequest',
      'checklistItemId': checklistItemId,
      'contentType': contentType,
      'byteCount': byteCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PrepareUploadRequest',
      'checklistItemId': checklistItemId,
      'contentType': contentType,
      'byteCount': byteCount,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PrepareUploadRequestImpl extends PrepareUploadRequest {
  _PrepareUploadRequestImpl({
    required int checklistItemId,
    required String contentType,
    required int byteCount,
  }) : super._(
         checklistItemId: checklistItemId,
         contentType: contentType,
         byteCount: byteCount,
       );

  /// Returns a shallow copy of this [PrepareUploadRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PrepareUploadRequest copyWith({
    int? checklistItemId,
    String? contentType,
    int? byteCount,
  }) {
    return PrepareUploadRequest(
      checklistItemId: checklistItemId ?? this.checklistItemId,
      contentType: contentType ?? this.contentType,
      byteCount: byteCount ?? this.byteCount,
    );
  }
}
