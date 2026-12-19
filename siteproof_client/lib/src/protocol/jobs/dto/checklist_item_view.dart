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

abstract class ChecklistItemView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ChecklistItemView._({
    required this.id,
    required this.title,
    required this.position,
    required this.isComplete,
  });

  factory ChecklistItemView({
    required int id,
    required String title,
    required int position,
    required bool isComplete,
  }) = _ChecklistItemViewImpl;

  factory ChecklistItemView.fromJson(Map<String, dynamic> jsonSerialization) {
    return ChecklistItemView(
      id: jsonSerialization['id'] as int,
      title: jsonSerialization['title'] as String,
      position: jsonSerialization['position'] as int,
      isComplete: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isComplete'],
      ),
    );
  }

  int id;

  String title;

  int position;

  bool isComplete;

  /// Returns a shallow copy of this [ChecklistItemView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ChecklistItemView copyWith({
    int? id,
    String? title,
    int? position,
    bool? isComplete,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ChecklistItemView',
      'id': id,
      'title': title,
      'position': position,
      'isComplete': isComplete,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ChecklistItemView',
      'id': id,
      'title': title,
      'position': position,
      'isComplete': isComplete,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ChecklistItemViewImpl extends ChecklistItemView {
  _ChecklistItemViewImpl({
    required int id,
    required String title,
    required int position,
    required bool isComplete,
  }) : super._(
         id: id,
         title: title,
         position: position,
         isComplete: isComplete,
       );

  /// Returns a shallow copy of this [ChecklistItemView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ChecklistItemView copyWith({
    int? id,
    String? title,
    int? position,
    bool? isComplete,
  }) {
    return ChecklistItemView(
      id: id ?? this.id,
      title: title ?? this.title,
      position: position ?? this.position,
      isComplete: isComplete ?? this.isComplete,
    );
  }
}
