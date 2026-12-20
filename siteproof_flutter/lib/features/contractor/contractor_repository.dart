import 'dart:typed_data';

enum EvidenceReview { pending, approved, rejected }

enum GpsCheck { withinRadius, outsideRadius, unverified }

typedef ReportedLocation = ({
  double latitude,
  double longitude,
  double accuracy,
  DateTime recordedAt,
});

typedef ChecklistItem = ({String id, String title});

class JobDraft {
  JobDraft({
    required this.title,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.radiusMetres,
    required Iterable<String> checklistTitles,
  }) : checklistTitles = List.unmodifiable(checklistTitles);

  final String title;
  final String description;
  final double latitude;
  final double longitude;
  final double radiusMetres;
  final List<String> checklistTitles;
}

class ContractorJobSummary {
  const ContractorJobSummary({
    required this.id,
    required this.title,
    required this.description,
    required this.completedCount,
    required this.totalCount,
    required this.completionFraction,
    required this.pendingCount,
  });

  final String id;
  final String title;
  final String description;
  final int completedCount;
  final int totalCount;
  final double completionFraction;
  final int pendingCount;
}

class ContractorJob implements ContractorJobSummary {
  ContractorJob({
    required this.id,
    required this.joinCode,
    required this.site,
    required Iterable<ChecklistItem> checklist,
    Iterable<ContractorEvidence> evidence = const [],
    this.serverSummary,
    Set<String>? serverCompletedItemIds,
  }) : checklist = List.unmodifiable(checklist),
       evidence = List.unmodifiable(evidence),
       _serverCompletedItemIds = serverCompletedItemIds == null
           ? null
           : Set.unmodifiable(serverCompletedItemIds);

  @override
  final String id;
  final String joinCode;
  final JobDraft site;
  final List<ChecklistItem> checklist;
  final List<ContractorEvidence> evidence;
  final ContractorJobSummary? serverSummary;
  final Set<String>? _serverCompletedItemIds;

  @override
  String get title => site.title;

  @override
  String get description => site.description;

  Set<String> get completedItemIds =>
      _serverCompletedItemIds ??
      {
        for (final submission in evidence)
          if (submission.review == EvidenceReview.approved) submission.itemId,
      };

  @override
  int get completedCount {
    if (serverSummary case final summary?) return summary.completedCount;
    final completed = completedItemIds;
    return checklist.where((item) => completed.contains(item.id)).length;
  }

  @override
  int get totalCount => serverSummary?.totalCount ?? checklist.length;

  @override
  double get completionFraction =>
      serverSummary?.completionFraction ??
      (totalCount == 0 ? 0 : completedCount / totalCount);

  @override
  int get pendingCount =>
      serverSummary?.pendingCount ??
      evidence.where((entry) => entry.review == EvidenceReview.pending).length;

  String taskTitle(String itemId) =>
      checklist.where((item) => item.id == itemId).firstOrNull?.title ??
      'Checklist item';

  ContractorJob withEvidence(Iterable<ContractorEvidence> next) =>
      ContractorJob(
        id: id,
        joinCode: joinCode,
        site: site,
        checklist: checklist,
        evidence: next,
        serverSummary: serverSummary,
        serverCompletedItemIds: _serverCompletedItemIds,
      );
}

class ContractorEvidence {
  const ContractorEvidence({
    required this.id,
    required this.itemId,
    required this.workerName,
    required this.submittedAt,
    required this.gpsCheck,
    this.distanceMetres,
    this.reportedLocation,
    this.reviewedAt,
    this.localPhoto,
    this.review = EvidenceReview.pending,
    this.reviewNote,
    this.photoUri,
    this.beforeProofId,
  });

  final String id;
  final String itemId;
  final String workerName;
  final DateTime submittedAt;
  final double? distanceMetres;
  final GpsCheck gpsCheck;
  final ReportedLocation? reportedLocation;
  final DateTime? reviewedAt;
  final Uint8List? localPhoto;
  final EvidenceReview review;
  final String? reviewNote;
  final Uri? photoUri;
  final String? beforeProofId;

  ContractorEvidence withReview(EvidenceReview decision, String? note) =>
      ContractorEvidence(
        id: id,
        itemId: itemId,
        workerName: workerName,
        submittedAt: submittedAt,
        distanceMetres: distanceMetres,
        gpsCheck: gpsCheck,
        reportedLocation: reportedLocation,
        reviewedAt: reviewedAt,
        localPhoto: localPhoto,
        review: decision,
        reviewNote: note,
        photoUri: photoUri,
        beforeProofId: beforeProofId,
      );
}

enum ContractorFailureKind { accessDenied, alreadyReviewed }

class ContractorFailure implements Exception {
  const ContractorFailure(this.message, {this.kind});
  final String message;
  final ContractorFailureKind? kind;
}

typedef ContractorEvidencePage = ({
  List<ContractorEvidence> items,
  String? nextBeforeId,
});

typedef ContractorPhotoAccess = ({Uri url, DateTime expiresAt});

abstract interface class LiveContractorEvidenceRepository {
  Future<ContractorEvidencePage> listEvidence(
    String jobId, {
    EvidenceReview? status,
    String? beforeId,
  });

  Future<ContractorEvidence> getEvidence(String jobId, String evidenceId);

  Future<ContractorPhotoAccess> getEvidencePhoto(String evidenceId);

  Future<ContractorEvidence> decideEvidence({
    required String evidenceId,
    required EvidenceReview decision,
    String? note,
  });
}

abstract interface class ContractorRepository {
  bool get isDemo;

  Future<ContractorJobsPage> listOwnedPage({String? beforeId});

  Future<ContractorJob> getJob(String jobId);

  Future<ContractorJob> createJob(JobDraft draft);

  Future<ContractorJob> reviewEvidence({
    required String jobId,
    required String evidenceId,
    required EvidenceReview decision,
    String? note,
  });
}

class ContractorJobsPage {
  ContractorJobsPage(Iterable<ContractorJobSummary> items, {this.nextBeforeId})
    : items = List.unmodifiable(items);

  final List<ContractorJobSummary> items;
  final String? nextBeforeId;
}
