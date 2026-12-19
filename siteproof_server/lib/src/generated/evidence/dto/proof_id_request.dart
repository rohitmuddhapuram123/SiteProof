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

abstract class ProofIdRequest
    implements _is.SerializableModel, _is.ProtocolSerialization {
  ProofIdRequest._({required this.proofId});

  factory ProofIdRequest({required int proofId}) = _ProofIdRequestImpl;

  factory ProofIdRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProofIdRequest(proofId: jsonSerialization['proofId'] as int);
  }

  int proofId;

  /// Returns a shallow copy of this [ProofIdRequest]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ProofIdRequest copyWith({int? proofId});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProofIdRequest',
      'proofId': proofId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ProofIdRequest',
      'proofId': proofId,
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _ProofIdRequestImpl extends ProofIdRequest {
  _ProofIdRequestImpl({required int proofId}) : super._(proofId: proofId);

  /// Returns a shallow copy of this [ProofIdRequest]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ProofIdRequest copyWith({int? proofId}) {
    return ProofIdRequest(proofId: proofId ?? this.proofId);
  }
}
