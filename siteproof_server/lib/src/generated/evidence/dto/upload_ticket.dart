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

abstract class UploadTicket
    implements _is.SerializableModel, _is.ProtocolSerialization {
  UploadTicket._({
    required this.uploadId,
    required this.uploadDescription,
    required this.expiresAt,
  });

  factory UploadTicket({
    required _is.UuidValue uploadId,
    required String uploadDescription,
    required DateTime expiresAt,
  }) = _UploadTicketImpl;

  factory UploadTicket.fromJson(Map<String, dynamic> jsonSerialization) {
    return UploadTicket(
      uploadId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['uploadId'],
      ),
      uploadDescription: jsonSerialization['uploadDescription'] as String,
      expiresAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
    );
  }

  _is.UuidValue uploadId;

  String uploadDescription;

  DateTime expiresAt;

  /// Returns a shallow copy of this [UploadTicket]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  UploadTicket copyWith({
    _is.UuidValue? uploadId,
    String? uploadDescription,
    DateTime? expiresAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UploadTicket',
      'uploadId': uploadId.toJson(),
      'uploadDescription': uploadDescription,
      'expiresAt': expiresAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UploadTicket',
      'uploadId': uploadId.toJson(),
      'uploadDescription': uploadDescription,
      'expiresAt': expiresAt.toJson(),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _UploadTicketImpl extends UploadTicket {
  _UploadTicketImpl({
    required _is.UuidValue uploadId,
    required String uploadDescription,
    required DateTime expiresAt,
  }) : super._(
         uploadId: uploadId,
         uploadDescription: uploadDescription,
         expiresAt: expiresAt,
       );

  /// Returns a shallow copy of this [UploadTicket]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  UploadTicket copyWith({
    _is.UuidValue? uploadId,
    String? uploadDescription,
    DateTime? expiresAt,
  }) {
    return UploadTicket(
      uploadId: uploadId ?? this.uploadId,
      uploadDescription: uploadDescription ?? this.uploadDescription,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }
}
