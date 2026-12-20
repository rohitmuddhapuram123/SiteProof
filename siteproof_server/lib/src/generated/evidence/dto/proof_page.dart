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
import '../../evidence/dto/proof_view.dart' as _i23k0zsf;

abstract class ProofPage
    implements _is.SerializableModel, _is.ProtocolSerialization {
  ProofPage._({
    required this.items,
    this.nextBeforeId,
  });

  factory ProofPage({
    required List<_i23k0zsf.ProofView> items,
    int? nextBeforeId,
  }) = _ProofPageImpl;

  factory ProofPage.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProofPage(
      items: _iwsyr4n7.Protocol().deserialize<List<_i23k0zsf.ProofView>>(
        jsonSerialization['items'],
      ),
      nextBeforeId: jsonSerialization['nextBeforeId'] as int?,
    );
  }

  List<_i23k0zsf.ProofView> items;

  int? nextBeforeId;

  /// Returns a shallow copy of this [ProofPage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ProofPage copyWith({
    List<_i23k0zsf.ProofView>? items,
    int? nextBeforeId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProofPage',
      'items': items.toJson(valueToJson: (v) => v.toJson()),
      if (nextBeforeId != null) 'nextBeforeId': nextBeforeId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ProofPage',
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

class _ProofPageImpl extends ProofPage {
  _ProofPageImpl({
    required List<_i23k0zsf.ProofView> items,
    int? nextBeforeId,
  }) : super._(
         items: items,
         nextBeforeId: nextBeforeId,
       );

  /// Returns a shallow copy of this [ProofPage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ProofPage copyWith({
    List<_i23k0zsf.ProofView>? items,
    Object? nextBeforeId = _Undefined,
  }) {
    return ProofPage(
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
      nextBeforeId: nextBeforeId is int? ? nextBeforeId : this.nextBeforeId,
    );
  }
}
