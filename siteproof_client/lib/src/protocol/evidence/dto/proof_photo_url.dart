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

abstract class ProofPhotoUrl
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ProofPhotoUrl._({
    required this.url,
    required this.expiresAt,
  });

  factory ProofPhotoUrl({
    required Uri url,
    required DateTime expiresAt,
  }) = _ProofPhotoUrlImpl;

  factory ProofPhotoUrl.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProofPhotoUrl(
      url: _isc.UriJsonExtension.fromJson(jsonSerialization['url']),
      expiresAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
    );
  }

  Uri url;

  DateTime expiresAt;

  /// Returns a shallow copy of this [ProofPhotoUrl]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ProofPhotoUrl copyWith({
    Uri? url,
    DateTime? expiresAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProofPhotoUrl',
      'url': url.toJson(),
      'expiresAt': expiresAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ProofPhotoUrl',
      'url': url.toJson(),
      'expiresAt': expiresAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ProofPhotoUrlImpl extends ProofPhotoUrl {
  _ProofPhotoUrlImpl({
    required Uri url,
    required DateTime expiresAt,
  }) : super._(
         url: url,
         expiresAt: expiresAt,
       );

  /// Returns a shallow copy of this [ProofPhotoUrl]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ProofPhotoUrl copyWith({
    Uri? url,
    DateTime? expiresAt,
  }) {
    return ProofPhotoUrl(
      url: url ?? this.url,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }
}
