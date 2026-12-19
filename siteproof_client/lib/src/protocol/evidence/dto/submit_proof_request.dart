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

abstract class SubmitProofRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SubmitProofRequest._({
    required this.uploadId,
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.capturedAt,
    required this.locationReadAt,
  });

  factory SubmitProofRequest({
    required _isc.UuidValue uploadId,
    required double latitude,
    required double longitude,
    required double accuracyMeters,
    required DateTime capturedAt,
    required DateTime locationReadAt,
  }) = _SubmitProofRequestImpl;

  factory SubmitProofRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return SubmitProofRequest(
      uploadId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['uploadId'],
      ),
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      accuracyMeters: (jsonSerialization['accuracyMeters'] as num).toDouble(),
      capturedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['capturedAt'],
      ),
      locationReadAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['locationReadAt'],
      ),
    );
  }

  _isc.UuidValue uploadId;

  double latitude;

  double longitude;

  double accuracyMeters;

  DateTime capturedAt;

  DateTime locationReadAt;

  /// Returns a shallow copy of this [SubmitProofRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SubmitProofRequest copyWith({
    _isc.UuidValue? uploadId,
    double? latitude,
    double? longitude,
    double? accuracyMeters,
    DateTime? capturedAt,
    DateTime? locationReadAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SubmitProofRequest',
      'uploadId': uploadId.toJson(),
      'latitude': latitude,
      'longitude': longitude,
      'accuracyMeters': accuracyMeters,
      'capturedAt': capturedAt.toJson(),
      'locationReadAt': locationReadAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SubmitProofRequest',
      'uploadId': uploadId.toJson(),
      'latitude': latitude,
      'longitude': longitude,
      'accuracyMeters': accuracyMeters,
      'capturedAt': capturedAt.toJson(),
      'locationReadAt': locationReadAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SubmitProofRequestImpl extends SubmitProofRequest {
  _SubmitProofRequestImpl({
    required _isc.UuidValue uploadId,
    required double latitude,
    required double longitude,
    required double accuracyMeters,
    required DateTime capturedAt,
    required DateTime locationReadAt,
  }) : super._(
         uploadId: uploadId,
         latitude: latitude,
         longitude: longitude,
         accuracyMeters: accuracyMeters,
         capturedAt: capturedAt,
         locationReadAt: locationReadAt,
       );

  /// Returns a shallow copy of this [SubmitProofRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SubmitProofRequest copyWith({
    _isc.UuidValue? uploadId,
    double? latitude,
    double? longitude,
    double? accuracyMeters,
    DateTime? capturedAt,
    DateTime? locationReadAt,
  }) {
    return SubmitProofRequest(
      uploadId: uploadId ?? this.uploadId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
      capturedAt: capturedAt ?? this.capturedAt,
      locationReadAt: locationReadAt ?? this.locationReadAt,
    );
  }
}
