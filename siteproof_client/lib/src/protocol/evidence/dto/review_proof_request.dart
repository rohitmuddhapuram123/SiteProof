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
import '../../evidence/dto/review_decision.dart' as _i01fb1x1;

abstract class ReviewProofRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ReviewProofRequest._({
    required this.proofId,
    required this.decision,
    this.note,
  });

  factory ReviewProofRequest({
    required int proofId,
    required _i01fb1x1.ReviewDecision decision,
    String? note,
  }) = _ReviewProofRequestImpl;

  factory ReviewProofRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReviewProofRequest(
      proofId: jsonSerialization['proofId'] as int,
      decision: _i01fb1x1.ReviewDecision.fromJson(
        (jsonSerialization['decision'] as String),
      ),
      note: jsonSerialization['note'] as String?,
    );
  }

  int proofId;

  _i01fb1x1.ReviewDecision decision;

  String? note;

  /// Returns a shallow copy of this [ReviewProofRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ReviewProofRequest copyWith({
    int? proofId,
    _i01fb1x1.ReviewDecision? decision,
    String? note,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReviewProofRequest',
      'proofId': proofId,
      'decision': decision.toJson(),
      if (note != null) 'note': note,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReviewProofRequest',
      'proofId': proofId,
      'decision': decision.toJson(),
      if (note != null) 'note': note,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ReviewProofRequestImpl extends ReviewProofRequest {
  _ReviewProofRequestImpl({
    required int proofId,
    required _i01fb1x1.ReviewDecision decision,
    String? note,
  }) : super._(
         proofId: proofId,
         decision: decision,
         note: note,
       );

  /// Returns a shallow copy of this [ReviewProofRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ReviewProofRequest copyWith({
    int? proofId,
    _i01fb1x1.ReviewDecision? decision,
    Object? note = _Undefined,
  }) {
    return ReviewProofRequest(
      proofId: proofId ?? this.proofId,
      decision: decision ?? this.decision,
      note: note is String? ? note : this.note,
    );
  }
}
