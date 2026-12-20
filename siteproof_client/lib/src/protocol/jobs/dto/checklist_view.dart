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
import '../../jobs/dto/job_progress.dart' as _ibidjc68;

abstract class ChecklistView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ChecklistView._({
    required this.jobId,
    required this.items,
    required this.progress,
  });

  factory ChecklistView({
    required int jobId,
    required List<_irlyoltq.ChecklistItemView> items,
    required _ibidjc68.JobProgress progress,
  }) = _ChecklistViewImpl;

  factory ChecklistView.fromJson(Map<String, dynamic> jsonSerialization) {
    return ChecklistView(
      jobId: jsonSerialization['jobId'] as int,
      items: _i0dx4aya.Protocol()
          .deserialize<List<_irlyoltq.ChecklistItemView>>(
            jsonSerialization['items'],
          ),
      progress: _i0dx4aya.Protocol().deserialize<_ibidjc68.JobProgress>(
        jsonSerialization['progress'],
      ),
    );
  }

  int jobId;

  List<_irlyoltq.ChecklistItemView> items;

  _ibidjc68.JobProgress progress;

  /// Returns a shallow copy of this [ChecklistView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ChecklistView copyWith({
    int? jobId,
    List<_irlyoltq.ChecklistItemView>? items,
    _ibidjc68.JobProgress? progress,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ChecklistView',
      'jobId': jobId,
      'items': items.toJson(valueToJson: (v) => v.toJson()),
      'progress': progress.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ChecklistView',
      'jobId': jobId,
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'progress': progress.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ChecklistViewImpl extends ChecklistView {
  _ChecklistViewImpl({
    required int jobId,
    required List<_irlyoltq.ChecklistItemView> items,
    required _ibidjc68.JobProgress progress,
  }) : super._(
         jobId: jobId,
         items: items,
         progress: progress,
       );

  /// Returns a shallow copy of this [ChecklistView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ChecklistView copyWith({
    int? jobId,
    List<_irlyoltq.ChecklistItemView>? items,
    _ibidjc68.JobProgress? progress,
  }) {
    return ChecklistView(
      jobId: jobId ?? this.jobId,
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
      progress: progress ?? this.progress.copyWith(),
    );
  }
}
