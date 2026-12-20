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

abstract class CreateJobRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CreateJobRequest._({
    required this.requestId,
    required this.title,
    required this.siteDescription,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.checklistTitles,
  });

  factory CreateJobRequest({
    required _isc.UuidValue requestId,
    required String title,
    required String siteDescription,
    required double latitude,
    required double longitude,
    required int radiusMeters,
    required List<String> checklistTitles,
  }) = _CreateJobRequestImpl;

  factory CreateJobRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return CreateJobRequest(
      requestId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['requestId'],
      ),
      title: jsonSerialization['title'] as String,
      siteDescription: jsonSerialization['siteDescription'] as String,
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      radiusMeters: jsonSerialization['radiusMeters'] as int,
      checklistTitles: _i0dx4aya.Protocol().deserialize<List<String>>(
        jsonSerialization['checklistTitles'],
      ),
    );
  }

  _isc.UuidValue requestId;

  String title;

  String siteDescription;

  double latitude;

  double longitude;

  int radiusMeters;

  List<String> checklistTitles;

  /// Returns a shallow copy of this [CreateJobRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CreateJobRequest copyWith({
    _isc.UuidValue? requestId,
    String? title,
    String? siteDescription,
    double? latitude,
    double? longitude,
    int? radiusMeters,
    List<String>? checklistTitles,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CreateJobRequest',
      'requestId': requestId.toJson(),
      'title': title,
      'siteDescription': siteDescription,
      'latitude': latitude,
      'longitude': longitude,
      'radiusMeters': radiusMeters,
      'checklistTitles': checklistTitles.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CreateJobRequest',
      'requestId': requestId.toJson(),
      'title': title,
      'siteDescription': siteDescription,
      'latitude': latitude,
      'longitude': longitude,
      'radiusMeters': radiusMeters,
      'checklistTitles': checklistTitles.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CreateJobRequestImpl extends CreateJobRequest {
  _CreateJobRequestImpl({
    required _isc.UuidValue requestId,
    required String title,
    required String siteDescription,
    required double latitude,
    required double longitude,
    required int radiusMeters,
    required List<String> checklistTitles,
  }) : super._(
         requestId: requestId,
         title: title,
         siteDescription: siteDescription,
         latitude: latitude,
         longitude: longitude,
         radiusMeters: radiusMeters,
         checklistTitles: checklistTitles,
       );

  /// Returns a shallow copy of this [CreateJobRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CreateJobRequest copyWith({
    _isc.UuidValue? requestId,
    String? title,
    String? siteDescription,
    double? latitude,
    double? longitude,
    int? radiusMeters,
    List<String>? checklistTitles,
  }) {
    return CreateJobRequest(
      requestId: requestId ?? this.requestId,
      title: title ?? this.title,
      siteDescription: siteDescription ?? this.siteDescription,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      checklistTitles:
          checklistTitles ?? this.checklistTitles.map((e0) => e0).toList(),
    );
  }
}
