import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationFixFailure implements Exception {
  const LocationFixFailure(this.message);

  final String message;
}

bool validCoordinates(double latitude, double longitude) =>
    latitude.isFinite &&
    latitude.abs() <= 90 &&
    longitude.isFinite &&
    longitude.abs() <= 180;

Future<Position> readFreshLocation({int? maxAccuracy}) async {
  final startedAt = DateTime.fromMillisecondsSinceEpoch(
    DateTime.now().millisecondsSinceEpoch,
    isUtc: true,
  );
  final settings = kIsWeb
      ? WebSettings(accuracy: LocationAccuracy.high, maximumAge: Duration.zero)
      : defaultTargetPlatform == TargetPlatform.android
      ? AndroidSettings(
          accuracy: LocationAccuracy.high,
          maxUpdateAge: Duration.zero,
        )
      : const LocationSettings(accuracy: LocationAccuracy.high);
  double? bestAccuracy;
  var invalidReading = false;
  try {
    return await Geolocator.getPositionStream(locationSettings: settings)
        .where((position) {
          if (position.timestamp.isBefore(startedAt)) return false;
          if (!validCoordinates(position.latitude, position.longitude) ||
              !position.accuracy.isFinite ||
              position.accuracy <= 0) {
            invalidReading = true;
            return false;
          }
          final best = bestAccuracy;
          if (best == null || position.accuracy < best) {
            bestAccuracy = position.accuracy;
          }
          return maxAccuracy == null || position.accuracy <= maxAccuracy;
        })
        .timeout(const Duration(seconds: 20))
        .first;
  } on TimeoutException {
    if (bestAccuracy case final accuracy?) {
      throw LocationFixFailure(
        'GPS accuracy is ±${accuracy.ceil()} m. Move to an open area and retry for ±$maxAccuracy m or better.',
      );
    }
    if (invalidReading) {
      throw const LocationFixFailure(
        'The device returned an invalid location. Try again.',
      );
    }
    throw const LocationFixFailure(
      'No fresh location fix was available. Move to an open area and retry.',
    );
  }
}
