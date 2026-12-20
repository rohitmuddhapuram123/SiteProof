import 'dart:typed_data';

typedef WorkerSite = ({
  double latitude,
  double longitude,
  int radiusMeters,
});

class WorkerJob {
  const WorkerJob({
    required this.id,
    required this.title,
    required this.site,
    required this.items,
    this.siteLocation,
    this.approvedCount = 0,
    this.itemCount = 0,
  });

  final String id;
  final String title;
  final String site;
  final List<ChecklistItem> items;
  final WorkerSite? siteLocation;
  final int approvedCount;
  final int itemCount;
}

class ChecklistItem {
  const ChecklistItem(this.id, this.title, {this.isComplete = false});

  final String id;
  final String title;
  final bool isComplete;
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
  const WorkerFailure(this.message, {this.refreshEvidence = false});

  final String message;
  final bool refreshEvidence;
}
