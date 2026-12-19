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

class FixtureContractorRepository implements ContractorRepository {
  FixtureContractorRepository({bool seed = true})
    : _jobs = seed ? _fixtureJobs() : [];

  final List<ContractorJob> _jobs;
  int _nextJob = 3;
  int _nextSubmission = 1;

  static const sampleJoinCode = 'SP7K42';

  @override
  bool get isDemo => true;

  Future<List<ContractorJob>> listOwned() async => List.unmodifiable(_jobs);

  @override
  Future<ContractorJobsPage> listOwnedPage({String? beforeId}) async =>
      ContractorJobsPage(await listOwned());

  @override
  Future<ContractorJob> getJob(String jobId) async =>
      _jobs.where((job) => job.id == jobId).firstOrNull ??
      (throw const ContractorFailure('Job could not be found.'));

  ContractorJob? findByCode(String code) =>
      _jobs.where((job) => job.joinCode == code).firstOrNull;

  void saveDemoEvidence({
    required String jobId,
    required String itemId,
    required Uint8List jpeg,
    required ReportedLocation location,
  }) {
    final index = _jobs.indexWhere((job) => job.id == jobId);
    if (index == -1 ||
        !_jobs[index].checklist.any((item) => item.id == itemId)) {
      throw const ContractorFailure('This checklist item is unavailable.');
    }
    final job = _jobs[index];
    _jobs[index] = job.withEvidence([
      ContractorEvidence(
        id: 'worker-demo-${_nextSubmission++}',
        itemId: itemId,
        workerName: 'Demo worker',
        submittedAt: DateTime.now().toUtc(),
        gpsCheck: GpsCheck.unverified,
        reportedLocation: location,
        localPhoto: Uint8List.fromList(jpeg),
      ),
      ...job.evidence,
    ]);
  }

  @override
  Future<ContractorJob> createJob(JobDraft draft) async {
    if (draft.title.trim().isEmpty ||
        draft.description.trim().isEmpty ||
        !draft.latitude.isFinite ||
        draft.latitude.abs() > 90 ||
        !draft.longitude.isFinite ||
        draft.longitude.abs() > 180 ||
        !draft.radiusMetres.isFinite ||
        draft.radiusMetres <= 0 ||
        draft.checklistTitles.isEmpty ||
        draft.checklistTitles.any((title) => title.trim().isEmpty)) {
      throw const ContractorFailure('Check the site details and checklist.');
    }

    final number = _nextJob++;
    final job = ContractorJob(
      id: 'demo-$number',
      joinCode: 'SP${number.toString().padLeft(4, '0')}',
      site: draft,
      checklist: [
        for (final (index, title) in draft.checklistTitles.indexed)
          (id: '$number-${index + 1}', title: title.trim()),
      ],
    );
    _jobs.insert(0, job);
    return job;
  }

  @override
  Future<ContractorJob> reviewEvidence({
    required String jobId,
    required String evidenceId,
    required EvidenceReview decision,
    String? note,
  }) async {
    final index = _jobs.indexWhere((job) => job.id == jobId);
    if (index == -1) throw const ContractorFailure('Job could not be found.');

    final job = _jobs[index];
    final evidence = job.evidence
        .where((item) => item.id == evidenceId)
        .firstOrNull;
    if (evidence == null) {
      throw const ContractorFailure('Evidence could not be found.');
    }
    if (evidence.review != EvidenceReview.pending) {
      throw const ContractorFailure(
        'This submission has already been reviewed.',
      );
    }
    final reason = note?.trim();
    switch (decision) {
      case EvidenceReview.pending:
        throw const ContractorFailure('Choose approve or reject.');
      case EvidenceReview.approved:
        if (evidence.gpsCheck == GpsCheck.outsideRadius) {
          throw const ContractorFailure(
            'The submission is outside the site radius.',
          );
        }
      case EvidenceReview.rejected:
        if (reason == null || reason.isEmpty) {
          throw const ContractorFailure('Enter a reason for rejection.');
        }
    }

    final updated = job.withEvidence([
      for (final item in job.evidence)
        item.id == evidenceId ? item.withReview(decision, reason) : item,
    ]);
    _jobs[index] = updated;
    return updated;
  }
}

List<ContractorJob> _fixtureJobs() {
  const firstChecklist = [
    (id: '1-1', title: 'Photograph the site entrance'),
    (id: '1-2', title: 'Check perimeter fencing'),
    (id: '1-3', title: 'Document the material laydown area'),
  ];
  const secondChecklist = [
    (id: '2-1', title: 'Inspect the drainage inlet'),
    (id: '2-2', title: 'Photograph the service access'),
  ];

  return [
    ContractorJob(
      id: 'demo-1',
      joinCode: FixtureContractorRepository.sampleJoinCode,
      site: JobDraft(
        title: 'Riverside warehouse',
        description: 'North gate and delivery yard',
        latitude: 17.4486,
        longitude: 78.3908,
        radiusMetres: 100,
        checklistTitles: firstChecklist.map((item) => item.title),
      ),
      checklist: firstChecklist,
      evidence: [
        ContractorEvidence(
          id: 'e-2',
          itemId: '1-2',
          workerName: 'Anika Rao',
          submittedAt: DateTime.utc(2026, 12, 19, 8, 35),
          distanceMetres: 42,
          gpsCheck: GpsCheck.withinRadius,
        ),
        ContractorEvidence(
          id: 'e-1',
          itemId: '1-1',
          workerName: 'Dev Patel',
          submittedAt: DateTime.utc(2026, 12, 19, 7, 10),
          distanceMetres: 18,
          gpsCheck: GpsCheck.withinRadius,
          review: EvidenceReview.approved,
        ),
      ],
    ),
    ContractorJob(
      id: 'demo-2',
      joinCode: 'SP3M86',
      site: JobDraft(
        title: 'West campus maintenance',
        description: 'Service lane behind Building C',
        latitude: 17.4302,
        longitude: 78.3674,
        radiusMetres: 75,
        checklistTitles: secondChecklist.map((item) => item.title),
      ),
      checklist: secondChecklist,
      evidence: [
        ContractorEvidence(
          id: 'e-3',
          itemId: '2-1',
          workerName: 'Kiran Das',
          submittedAt: DateTime.utc(2026, 12, 19, 9, 5),
          distanceMetres: 129,
          gpsCheck: GpsCheck.outsideRadius,
          review: EvidenceReview.rejected,
          reviewNote: 'Retake the photo from inside the site boundary.',
        ),
      ],
    ),
  ];
}
