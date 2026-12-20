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
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    required this.capturedAt,
    this.locationReadAt,
  });

  factory SubmitProofRequest({
    required _isc.UuidValue uploadId,
    double? latitude,
    double? longitude,
    double? accuracyMeters,
    required DateTime capturedAt,
    DateTime? locationReadAt,
  }) = _SubmitProofRequestImpl;

  factory SubmitProofRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return SubmitProofRequest(
      uploadId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['uploadId'],
      ),
      latitude: (jsonSerialization['latitude'] as num?)?.toDouble(),
      longitude: (jsonSerialization['longitude'] as num?)?.toDouble(),
      accuracyMeters: (jsonSerialization['accuracyMeters'] as num?)?.toDouble(),
      capturedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['capturedAt'],
      ),
      locationReadAt: jsonSerialization['locationReadAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['locationReadAt'],
            ),
    );
  }

  _isc.UuidValue uploadId;

  double? latitude;

  double? longitude;

  double? accuracyMeters;

  DateTime capturedAt;

  DateTime? locationReadAt;

  /// Returns a shallow copy of this [SubmitProofRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SubmitProofRequest copyWith({
    _isc.UuidValue? uploadId,
    double? latitude,
    double? longitude,
    double? accuracyMeters,
    DateTime? capturedAt,
    DateTime? locationReadAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SubmitProofRequest',
      'uploadId': uploadId.toJson(),
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyMeters != null) 'accuracyMeters': accuracyMeters,
      'capturedAt': capturedAt.toJson(),
      if (locationReadAt != null) 'locationReadAt': locationReadAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SubmitProofRequest',
      'uploadId': uploadId.toJson(),
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyMeters != null) 'accuracyMeters': accuracyMeters,
      'capturedAt': capturedAt.toJson(),
      if (locationReadAt != null) 'locationReadAt': locationReadAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SubmitProofRequestImpl extends SubmitProofRequest {
  _SubmitProofRequestImpl({
    required _isc.UuidValue uploadId,
    double? latitude,
    double? longitude,
    double? accuracyMeters,
    required DateTime capturedAt,
    DateTime? locationReadAt,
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
    Object? latitude = _Undefined,
    Object? longitude = _Undefined,
    Object? accuracyMeters = _Undefined,
    DateTime? capturedAt,
    DateTime? locationReadAt = const _isc.$UndefinedDateTime(),
  }) {
    return SubmitProofRequest(
      uploadId: uploadId ?? this.uploadId,
      latitude: latitude is double? ? latitude : this.latitude,
      longitude: longitude is double? ? longitude : this.longitude,
      accuracyMeters: accuracyMeters is double?
          ? accuracyMeters
          : this.accuracyMeters,
      capturedAt: capturedAt ?? this.capturedAt,
      locationReadAt: locationReadAt is _isc.UndefinedSentinel
          ? this.locationReadAt
          : locationReadAt,
    );
  }
}
