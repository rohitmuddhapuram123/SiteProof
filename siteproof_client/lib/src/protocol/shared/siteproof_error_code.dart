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

enum SiteProofErrorCode implements _isc.SerializableModel {
  invalidInput,
  notFoundOrForbidden,
  invalidJoinCode,
  alreadyJobOwner,
  rateLimited,
  requestConflict,
  uploadExpired,
  uploadIncomplete,
  invalidPhoto,
  storageUnavailable,
  gpsOutsideRadius,
  gpsAccuracyTooLow,
  gpsTimingInvalid,
  proofAlreadyReviewed;

  static SiteProofErrorCode fromJson(String name) {
    switch (name) {
      case 'invalidInput':
        return SiteProofErrorCode.invalidInput;
      case 'notFoundOrForbidden':
        return SiteProofErrorCode.notFoundOrForbidden;
      case 'invalidJoinCode':
        return SiteProofErrorCode.invalidJoinCode;
      case 'alreadyJobOwner':
        return SiteProofErrorCode.alreadyJobOwner;
      case 'rateLimited':
        return SiteProofErrorCode.rateLimited;
      case 'requestConflict':
        return SiteProofErrorCode.requestConflict;
      case 'uploadExpired':
        return SiteProofErrorCode.uploadExpired;
      case 'uploadIncomplete':
        return SiteProofErrorCode.uploadIncomplete;
      case 'invalidPhoto':
        return SiteProofErrorCode.invalidPhoto;
      case 'storageUnavailable':
        return SiteProofErrorCode.storageUnavailable;
      case 'gpsOutsideRadius':
        return SiteProofErrorCode.gpsOutsideRadius;
      case 'gpsAccuracyTooLow':
        return SiteProofErrorCode.gpsAccuracyTooLow;
      case 'gpsTimingInvalid':
        return SiteProofErrorCode.gpsTimingInvalid;
      case 'proofAlreadyReviewed':
        return SiteProofErrorCode.proofAlreadyReviewed;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "SiteProofErrorCode"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
