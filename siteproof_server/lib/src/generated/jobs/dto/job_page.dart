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
import '../../jobs/dto/job_summary.dart' as _ip2r9lby;

abstract class JobPage
    implements _is.SerializableModel, _is.ProtocolSerialization {
  JobPage._({
    required this.items,
    this.nextBeforeId,
  });

  factory JobPage({
    required List<_ip2r9lby.JobSummary> items,
    int? nextBeforeId,
  }) = _JobPageImpl;

  factory JobPage.fromJson(Map<String, dynamic> jsonSerialization) {
    return JobPage(
      items: _iwsyr4n7.Protocol().deserialize<List<_ip2r9lby.JobSummary>>(
        jsonSerialization['items'],
      ),
      nextBeforeId: jsonSerialization['nextBeforeId'] as int?,
    );
  }

  List<_ip2r9lby.JobSummary> items;

  int? nextBeforeId;

  /// Returns a shallow copy of this [JobPage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  JobPage copyWith({
    List<_ip2r9lby.JobSummary>? items,
    int? nextBeforeId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'JobPage',
      'items': items.toJson(valueToJson: (v) => v.toJson()),
      if (nextBeforeId != null) 'nextBeforeId': nextBeforeId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'JobPage',
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (nextBeforeId != null) 'nextBeforeId': nextBeforeId,
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _JobPageImpl extends JobPage {
  _JobPageImpl({
    required List<_ip2r9lby.JobSummary> items,
    int? nextBeforeId,
  }) : super._(
         items: items,
         nextBeforeId: nextBeforeId,
       );

  /// Returns a shallow copy of this [JobPage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  JobPage copyWith({
    List<_ip2r9lby.JobSummary>? items,
    Object? nextBeforeId = _Undefined,
  }) {
    return JobPage(
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
      nextBeforeId: nextBeforeId is int? ? nextBeforeId : this.nextBeforeId,
    );
  }
}
