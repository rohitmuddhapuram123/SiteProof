import 'dart:typed_data';

class WorkerJob {
  const WorkerJob({
    required this.id,
    required this.title,
    required this.site,
    required this.items,
  });

  final String id;
  final String title;
  final String site;
  final List<ChecklistItem> items;
}

class ChecklistItem {
  const ChecklistItem(this.id, this.title);

  final String id;
  final String title;
}

class EvidenceLocation {
  const EvidenceLocation({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.recordedAt,
  });

  final double latitude;
  final double longitude;
  final double accuracy;
  final DateTime recordedAt;
}

class EvidencePhoto {
  const EvidencePhoto({required this.jpeg, required this.capturedAt});

  final Uint8List jpeg;
  final DateTime capturedAt;
}

class WorkerFailure implements Exception {
  const WorkerFailure(this.message);

  final String message;
}
