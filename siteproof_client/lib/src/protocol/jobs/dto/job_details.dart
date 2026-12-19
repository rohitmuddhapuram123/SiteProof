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
import '../../jobs/dto/checklist_item_view.dart' as _irlyoltq;
import '../../jobs/dto/job_summary.dart' as _ip2r9lby;

abstract class JobDetails
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  JobDetails._({
    required this.job,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    this.joinCode,
    required this.items,
  });

  factory JobDetails({
    required _ip2r9lby.JobSummary job,
    required double latitude,
    required double longitude,
    required int radiusMeters,
    String? joinCode,
    required List<_irlyoltq.ChecklistItemView> items,
  }) = _JobDetailsImpl;

  factory JobDetails.fromJson(Map<String, dynamic> jsonSerialization) {
    return JobDetails(
      job: _i0dx4aya.Protocol().deserialize<_ip2r9lby.JobSummary>(
        jsonSerialization['job'],
      ),
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      radiusMeters: jsonSerialization['radiusMeters'] as int,
      joinCode: jsonSerialization['joinCode'] as String?,
      items: _i0dx4aya.Protocol()
          .deserialize<List<_irlyoltq.ChecklistItemView>>(
            jsonSerialization['items'],
          ),
    );
  }

  _ip2r9lby.JobSummary job;

  double latitude;

  double longitude;

  int radiusMeters;

  String? joinCode;

  List<_irlyoltq.ChecklistItemView> items;

  /// Returns a shallow copy of this [JobDetails]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  JobDetails copyWith({
    _ip2r9lby.JobSummary? job,
    double? latitude,
    double? longitude,
    int? radiusMeters,
    String? joinCode,
    List<_irlyoltq.ChecklistItemView>? items,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'JobDetails',
      'job': job.toJson(),
      'latitude': latitude,
      'longitude': longitude,
      'radiusMeters': radiusMeters,
      if (joinCode != null) 'joinCode': joinCode,
      'items': items.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'JobDetails',
      'job': job.toJsonForProtocol(),
      'latitude': latitude,
      'longitude': longitude,
      'radiusMeters': radiusMeters,
      if (joinCode != null) 'joinCode': joinCode,
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _JobDetailsImpl extends JobDetails {
  _JobDetailsImpl({
    required _ip2r9lby.JobSummary job,
    required double latitude,
    required double longitude,
    required int radiusMeters,
    String? joinCode,
    required List<_irlyoltq.ChecklistItemView> items,
  }) : super._(
         job: job,
         latitude: latitude,
         longitude: longitude,
         radiusMeters: radiusMeters,
         joinCode: joinCode,
         items: items,
       );

  /// Returns a shallow copy of this [JobDetails]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  JobDetails copyWith({
    _ip2r9lby.JobSummary? job,
    double? latitude,
    double? longitude,
    int? radiusMeters,
    Object? joinCode = _Undefined,
    List<_irlyoltq.ChecklistItemView>? items,
  }) {
    return JobDetails(
      job: job ?? this.job.copyWith(),
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      joinCode: joinCode is String? ? joinCode : this.joinCode,
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
    );
  }
}
