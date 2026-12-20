import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' show ImageException, JpegDecoder;

import '../generated/protocol.dart';

abstract final class EvidenceValidation {
  static const contentType = 'image/jpeg';
  static const maxBytes = 409600;
  // Bound decoder allocations even for highly compressed JPEGs.
  static const _maxDimension = 4096;
  static const _maxPixels = _maxDimension * _maxDimension;

  static bool isValidJpeg(ByteData data) {
    final bytes = Uint8List.sublistView(data);
    if (bytes.length < 4 ||
        bytes[0] != 0xff ||
        bytes[1] != 0xd8 ||
        bytes[bytes.length - 2] != 0xff ||
        bytes.last != 0xd9) {
      return false;
    }
    final decoder = JpegDecoder(maxPixels: _maxPixels, scale: 4);
    try {
      final info = decoder.startDecode(bytes);
      return info != null &&
          info.width > 0 &&
          info.width <= _maxDimension &&
          info.height > 0 &&
          info.height <= _maxDimension &&
          decoder.decodeFrame(0) != null;
    } on ImageException {
      return false;
    }
  }

  static double? validateLocation(
    SubmitProofRequest request,
    Job job,
    DateTime receivedAt,
  ) {
    final latitude = request.latitude;
    final longitude = request.longitude;
    final accuracy = request.accuracyMeters;
    final located = request.locationReadAt;
    if (latitude == null &&
        longitude == null &&
        accuracy == null &&
        located == null) {
      final captured = request.capturedAt;
      if (!captured.isUtc ||
          captured.isBefore(receivedAt.subtract(const Duration(minutes: 5))) ||
          captured.isAfter(receivedAt.add(const Duration(seconds: 30)))) {
        throw invalidInput('Take a fresh photo and check the device clock.');
      }
      return null;
    }
    if (latitude == null ||
        longitude == null ||
        accuracy == null ||
        located == null ||
        !latitude.isFinite ||
        latitude.abs() > 90 ||
        !longitude.isFinite ||
        longitude.abs() > 180) {
      throw invalidInput(
        'Use latitude and longitude within their valid ranges.',
      );
    }
    if (!accuracy.isFinite ||
        accuracy <= 0 ||
        accuracy > min(30, job.radiusMeters)) {
      throw SiteProofException(
        code: SiteProofErrorCode.gpsAccuracyTooLow,
        message: 'Wait for a more accurate GPS fix and recapture.',
      );
    }
    final earliest = receivedAt.subtract(const Duration(minutes: 5));
    final latest = receivedAt.add(const Duration(seconds: 30));
    final captured = request.capturedAt;
    if (!captured.isUtc ||
        !located.isUtc ||
        captured.isBefore(earliest) ||
        located.isBefore(earliest) ||
        captured.isAfter(latest) ||
        located.isAfter(latest) ||
        captured.difference(located).abs() > const Duration(seconds: 60)) {
      throw SiteProofException(
        code: SiteProofErrorCode.gpsTimingInvalid,
        message: 'Take a fresh photo and GPS reading. Check the device clock.',
      );
    }

    final latitudeDelta = _radians(latitude - job.latitude);
    final longitudeDelta = _radians(longitude - job.longitude);
    final latitudeTerm = sin(latitudeDelta / 2);
    final longitudeTerm = sin(longitudeDelta / 2);
    final a =
        latitudeTerm * latitudeTerm +
        cos(_radians(job.latitude)) *
            cos(_radians(latitude)) *
            longitudeTerm *
            longitudeTerm;
    const earthRadiusMeters = 6371008.8;
    final distance = 2 * earthRadiusMeters * asin(sqrt(a.clamp(0, 1)));
    if (distance > job.radiusMeters) {
      throw SiteProofException(
        code: SiteProofErrorCode.gpsOutsideRadius,
        message: 'Move within the site radius and recapture.',
      );
    }
    return distance;
  }

  static double _radians(double degrees) => degrees * pi / 180;

  static SiteProofException invalidInput(String message) => SiteProofException(
    code: SiteProofErrorCode.invalidInput,
    message: message,
  );
}
