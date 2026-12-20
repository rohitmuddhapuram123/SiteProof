// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siteproof/features/contractor/contractor_feature.dart';
import 'package:siteproof/features/contractor/contractor_repository.dart';
import 'package:siteproof/features/contractor/contractor_state.dart';
import 'package:siteproof/features/contractor/contractor_ui.dart';
import 'package:siteproof/worker/worker_services.dart';
import 'package:siteproof/features/contractor/serverpod_contractor_repository.dart';
import 'package:siteproof_client/siteproof_client.dart' as api;

void main() {
  late _JobEndpoint endpoint;
  late _EvidenceEndpoint evidence;
  late ServerpodContractorRepository repository;

  setUp(() {
    endpoint = _JobEndpoint();
    evidence = _EvidenceEndpoint(endpoint.caller);
    repository = ServerpodContractorRepository(endpoint, evidence: evidence);
  });

  test(
    'reports a changed site coordinate and reuses the create request on retry',
    () async {
      endpoint.responseLatitude = 17.52;
      await expectLater(
        repository.createJob(_draft()),
        throwsA(
          isA<ContractorFailure>().having(
            (failure) => failure.message,
            'message',
            contains('saved site location differs'),
          ),
        ),
      );
      endpoint.responseLatitude = 17.5;
      final job = await repository.createJob(_draft());
      expect(endpoint.creates.first.requestId, endpoint.creates.last.requestId);
      expect(job.site.latitude, endpoint.creates.last.latitude);
      expect(job.site.longitude, endpoint.creates.last.longitude);
    },
  );

  test(
    'lists contractor pages and maps server progress and review counts',
    () async {
      final first = await repository.listOwnedPage();
      final second = await repository.listOwnedPage(
        beforeId: first.nextBeforeId,
      );

      expect(endpoint.lists.map((request) => request.role), [
        api.JobRole.contractor,
        api.JobRole.contractor,
      ]);
      expect(endpoint.lists.map((request) => request.page?.beforeId), [
        null,
        12,
      ]);
      expect(first.items.single, isA<ContractorJobSummary>());
      expect(first.items.single.id, '12');
      expect(first.items.single.description, 'Service entrance');
      expect(first.items.single.completedCount, 1);
      expect(first.items.single.totalCount, 3);
      expect(first.items.single.completionFraction, .33);
      expect(first.items.single.pendingCount, 4);
      expect(second.items.single.id, '7');
      expect(second.nextBeforeId, isNull);
    },
  );

  test(
    'reads details and the current checklist with server completion',
    () async {
      final job = await repository.getJob('12');

      expect(endpoint.detailIds, [12]);
      expect(endpoint.checklistIds, [12]);
      expect(job.joinCode, 'ABC234XY');
      expect(job.site.latitude, 17.5);
      expect(job.site.longitude, 78.4);
      expect(job.site.radiusMetres, 75);
      expect(job.checklist.map((item) => item.id), ['32', '81', '94']);
      expect(job.completedItemIds, {'32', '81'});
      expect(job.completedCount, 2);
      expect(job.totalCount, 3);
      expect(job.completionFraction, .66);
      expect(job.pendingCount, 4);
      expect(job.evidence, isEmpty);
    },
  );

  test(
    'reuses an ambiguous create UUID and uses a new UUID for a new draft',
    () async {
      endpoint.failNextCreate = true;
      await expectLater(
        repository.createJob(_draft()),
        throwsA(isA<ContractorFailure>()),
      );
      final other = await repository.createJob(_draft(title: 'Side gate'));
      final recovered = await repository.createJob(_draft());
      await repository.createJob(_draft());

      final [first, changed, retry, newCreate] = endpoint.creates;
      expect(first.requestId, retry.requestId);
      expect(changed.requestId, isNot(first.requestId));
      expect(newCreate.requestId, isNot(first.requestId));
      expect(first.title, 'North gate');
      expect(first.siteDescription, 'Service entrance');
      expect(first.latitude, 17.5);
      expect(first.longitude, 78.4);
      expect(first.radiusMeters, 75);
      expect(first.checklistTitles, ['Inspect latch', 'Photograph sign']);
      expect(other.joinCode, 'ABC234XY');
      expect(recovered.evidence, isEmpty);
    },
  );

  test(
    'rejects a fractional radius and presents typed API errors safely',
    () async {
      await expectLater(
        repository.createJob(_draft(radius: 75.5)),
        throwsA(
          isA<ContractorFailure>().having(
            (error) => error.message,
            'message',
            contains('whole number'),
          ),
        ),
      );
      expect(endpoint.creates, isEmpty);

      endpoint.failure = api.SiteProofException(
        code: api.SiteProofErrorCode.invalidInput,
        message: 'Use a job title from 1 to 100 characters.',
      );
      await expectLater(
        repository.createJob(_draft()),
        throwsA(
          isA<ContractorFailure>().having(
            (error) => error.message,
            'message',
            startsWith('Use a job title'),
          ),
        ),
      );

      endpoint.failure = api.SiteProofException(
        code: api.SiteProofErrorCode.notFoundOrForbidden,
        message: 'Server detail',
      );
      await expectLater(
        repository.getJob('12'),
        throwsA(
          isA<ContractorFailure>().having(
            (error) => error.message,
            'message',
            'This job is unavailable to your account.',
          ),
        ),
      );
      expect(endpoint.checklistIds, isEmpty);

      endpoint.failure = api.ServerpodClientUnauthorized();
      await expectLater(
        repository.listOwnedPage(),
        throwsA(
          isA<ContractorFailure>().having(
            (error) => error.message,
            'message',
            contains('Sign in again'),
          ),
        ),
      );
    },
  );
  test(
    'maps the server proof fields and paginates within the selected filter',
    () async {
      final container = ProviderContainer(
        overrides: [
          contractorRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      final pending = liveContractorProofsProvider((
        jobId: '12',
        status: EvidenceReview.pending,
      ));
      final listener = container.listen(pending, (_, _) {});
      addTearDown(listener.close);

      final first = await container.read(pending.future);
      await container.read(pending.notifier).loadMore();
      final all = container.read(pending).requireValue;

      expect(evidence.lists.map((req) => req.status), [
        api.ProofStatus.pending,
        api.ProofStatus.pending,
      ]);
      expect(evidence.lists.map((req) => req.page?.beforeId), [null, 35]);
      expect(first.items.single.itemId, '32');
      expect(first.items.single.workerName, 'Test worker');
      expect(first.items.single.submittedAt, _receivedAt);
      expect(first.items.single.distanceMetres, 8.4);
      expect(first.items.single.reportedLocation?.accuracy, 3.5);
      expect(first.items.single.gpsCheck, GpsCheck.withinRadius);
      expect(first.items.single.review, EvidenceReview.pending);
      expect(first.items.single.photoUri, isNull);
      expect(all.items.map((entry) => entry.id), ['35', '32']);
      expect(all.nextBeforeId, isNull);
    },
  );

  test(
    'requests each photo grant by proof ID without retaining a previous URL',
    () async {
      final first = await repository.getEvidencePhoto('35');
      final refreshed = await repository.getEvidencePhoto('35');

      expect(evidence.photos.map((request) => request.proofId), [35, 35]);
      expect(first.url, isNot(refreshed.url));
      expect(first.expiresAt, _receivedAt.add(const Duration(minutes: 2)));
      expect(refreshed.expiresAt.isAfter(first.expiresAt), isTrue);
    },
  );

  test(
    'sends review decisions, trims notes, and rejects a blank reason',
    () async {
      await expectLater(
        repository.decideEvidence(
          evidenceId: '35',
          decision: EvidenceReview.rejected,
          note: '  ',
        ),
        throwsA(isA<ContractorFailure>()),
      );
      expect(evidence.reviews, isEmpty);

      final approved = await repository.decideEvidence(
        evidenceId: '35',
        decision: EvidenceReview.approved,
      );
      final rejected = await repository.decideEvidence(
        evidenceId: '32',
        decision: EvidenceReview.rejected,
        note: '  Please retake the photo.  ',
      );
      expect(evidence.reviews.first.decision, api.ReviewDecision.approve);
      expect(evidence.reviews.first.note, isNull);
      expect(evidence.reviews.last.note, 'Please retake the photo.');
      expect(approved.reviewedAt, _receivedAt.add(const Duration(minutes: 1)));
      expect(approved.review, EvidenceReview.approved);
      expect(rejected.review, EvidenceReview.rejected);
      expect(rejected.reviewNote, 'Please retake the photo.');
    },
  );

  test(
    'reports a review conflict and reads back only the matching saved proof',
    () async {
      evidence.failure = api.SiteProofException(
        code: api.SiteProofErrorCode.proofAlreadyReviewed,
        message: 'Already reviewed',
      );
      await expectLater(
        repository.decideEvidence(
          evidenceId: '35',
          decision: EvidenceReview.approved,
        ),
        throwsA(
          isA<ContractorFailure>().having(
            (error) => error.kind,
            'kind',
            ContractorFailureKind.alreadyReviewed,
          ),
        ),
      );
      evidence.failure = null;
      final saved = await repository.getEvidence('12', '35');
      expect(evidence.lists.last.page?.beforeId, 36);
      expect(evidence.lists.last.page?.limit, 1);
      expect(saved.id, '35');
      expect(saved.review, EvidenceReview.rejected);
      await expectLater(
        repository.getEvidence('12', '40'),
        throwsA(
          isA<ContractorFailure>().having(
            (error) => error.kind,
            'kind',
            ContractorFailureKind.accessDenied,
          ),
        ),
      );
    },
  );

  test(
    'the exact live contractor code is accepted by the live Worker adapter',
    () async {
      final job = await repository.createJob(_draft());
      final workerJob = await ServerpodWorkerRepository(
        endpoint,
      ).join(job.joinCode);

      expect(job.joinCode, 'ABC234XY');
      expect(endpoint.joinCodes, [job.joinCode]);
      expect(workerJob.id, job.id);
    },
  );

  test('the live Contractor adapter refuses an invalid DTO code', () async {
    endpoint.serverJoinCode = 'SP7K42';

    await expectLater(
      repository.getJob('12'),
      throwsA(
        isA<ContractorFailure>().having(
          (error) => error.message,
          'message',
          contains('invalid join code'),
        ),
      ),
    );
  });

  testWidgets('live review refreshes checklist and dashboard counts', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    evidence.onReview = () => endpoint.reviewApplied = true;
    evidence.photoUnavailable = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [contractorRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          theme: contractorTheme(),
          home: const ContractorFeature(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pump();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.text('North gate'));
    await tap(find.text('View evidence'));
    await tap(find.widgetWithText(ChoiceChip, 'Pending'));
    await tap(find.text('View submission'));

    expect(find.text('GPS verified'), findsOneWidget);
    expect(find.text('Reported GPS accuracy ±3.5 m'), findsOneWidget);
    expect(find.text('4 pending reviews'), findsOneWidget);
    expect(find.text('2 of 3 tasks complete'), findsOneWidget);
    expect(find.text('Private photo unavailable.'), findsOneWidget);

    await tap(find.text('Approve evidence'));
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('0 pending reviews'), findsOneWidget);
    expect(find.text('3 of 3 tasks complete'), findsOneWidget);
    expect(evidence.reviews.single.proofId, 35);

    await tap(find.byTooltip('Back'));
    expect(find.text('No matching submissions'), findsOneWidget);
    await tap(find.byTooltip('Back'));
    await tap(find.byTooltip('Back'));
    expect(find.text('No pending reviews'), findsOneWidget);
    expect(find.text('3 of 3 tasks complete'), findsOneWidget);
  });

  testWidgets(
    'paired review requests each photo and rejects only the after proof',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      evidence.paired = true;
      evidence.photoUnavailable = true;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            contractorRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp(
            theme: contractorTheme(),
            home: const ContractorFeature(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pump();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap(find.text('North gate'));
      await tap(find.text('View evidence'));
      await tap(find.text('View submission').first);
      expect(find.text('Before photo'), findsOneWidget);
      expect(find.text('After photo'), findsOneWidget);
      expect(
        evidence.photos.map((request) => request.proofId),
        unorderedEquals([34, 35]),
      );
      await tap(find.text('Retry photo').first);
      expect(evidence.photos.last.proofId, 34);
      await tap(find.text('Reject evidence'));
      await tap(find.text('Confirm rejection'));
      expect(evidence.reviews, isEmpty);
      final field = find.widgetWithText(TextFormField, 'Rejection reason');
      await tester.ensureVisible(field);
      await tester.enterText(
        field,
        'Photograph the full gate before corrective work.',
      );
      await tap(find.text('Confirm rejection'));
      expect(evidence.reviews.single.proofId, 35);
      expect(evidence.reviews.single.decision, api.ReviewDecision.reject);
      expect(
        evidence.reviews.single.note,
        'Photograph the full gate before corrective work.',
      );
      expect(tester.takeException(), isNull);
    },
  );
}

JobDraft _draft({String title = ' North gate ', double radius = 75}) =>
    JobDraft(
      title: title,
      description: ' Service entrance ',
      latitude: 17.5,
      longitude: 78.4,
      radiusMetres: radius,
      checklistTitles: [' Inspect latch ', ' Photograph sign '],
    );

class _JobEndpoint extends api.EndpointJob {
  _JobEndpoint() : super(api.Client('http://localhost:8080/'));

  final lists = <api.GetMyJobsRequest>[];
  final creates = <api.CreateJobRequest>[];
  final detailIds = <int>[];
  final checklistIds = <int>[];
  final joinCodes = <String>[];
  String serverJoinCode = 'ABC234XY';
  double responseLatitude = 17.5;
  bool failNextCreate = false;
  bool reviewApplied = false;
  Object? failure;

  @override
  Future<api.JobPage> getMyJobs(api.GetMyJobsRequest request) async {
    lists.add(request);
    if (failure case final error?) throw error;
    final first = request.page?.beforeId == null;
    return api.JobPage(
      items: [_summary(first ? 12 : 7)],
      nextBeforeId: first ? 12 : null,
    );
  }

  @override
  Future<api.JobDetails> createJob(api.CreateJobRequest request) async {
    creates.add(request);
    if (failure case final error?) throw error;
    if (failNextCreate) {
      failNextCreate = false;
      throw api.ServerpodClientNetworkException('Response lost');
    }
    return _details(12);
  }

  @override
  Future<api.JobDetails> getJobDetails(api.JobIdRequest request) async {
    detailIds.add(request.jobId);
    if (failure case final error?) throw error;
    return _details(request.jobId);
  }

  @override
  Future<api.ChecklistView> getChecklist(api.JobIdRequest request) async {
    checklistIds.add(request.jobId);
    return api.ChecklistView(
      jobId: request.jobId,
      items: [
        _item(94, 2, reviewApplied),
        _item(32, 0, true),
        _item(81, 1, true),
      ],
      progress: api.JobProgress(
        approvedItems: reviewApplied ? 3 : 2,
        totalItems: 3,
        percent: reviewApplied ? 100 : 66,
      ),
    );
  }

  @override
  Future<api.JobDetails> joinJob(api.JoinJobRequest request) async {
    joinCodes.add(request.code);
    final details = _details(12);
    details.job.role = api.JobRole.worker;
    details.joinCode = null;
    return details;
  }

  api.JobDetails _details(int id) => api.JobDetails(
    job: _summary(id),
    latitude: responseLatitude,
    longitude: 78.4,
    radiusMeters: 75,
    joinCode: serverJoinCode,
    items: [_item(32, 0, false)],
  );

  api.ChecklistItemView _item(int id, int position, bool isComplete) =>
      api.ChecklistItemView(
        id: id,
        title: 'Checklist item ${position + 1}',
        position: position,
        isComplete: isComplete,
      );

  api.JobSummary _summary(int id) => api.JobSummary(
    id: id,
    title: 'North gate',
    siteDescription: 'Service entrance',
    role: api.JobRole.contractor,
    createdAt: DateTime.utc(2026),
    progress: api.JobProgress(approvedItems: 1, totalItems: 3, percent: 33),
    pendingReviewCount: reviewApplied ? 0 : 4,
  );
}

final _receivedAt = DateTime.utc(2026, 12, 19, 9);

class _EvidenceEndpoint extends api.EndpointEvidence {
  _EvidenceEndpoint(super.caller);

  final lists = <api.GetJobProofsRequest>[];
  final photos = <api.ProofIdRequest>[];
  final reviews = <api.ReviewProofRequest>[];
  Object? failure;
  VoidCallback? onReview;
  bool photoUnavailable = false;
  bool paired = false;
  api.ProofStatus? reviewedStatus;

  @override
  Future<api.ProofPage> getJobProofs(api.GetJobProofsRequest request) async {
    lists.add(request);
    final before = request.page?.beforeId;
    if (reviewedStatus case final status?) {
      return api.ProofPage(
        items: [
          if (request.status == null || request.status == status)
            _proof(35, status),
        ],
      );
    }
    if (request.page?.limit == 1) {
      return api.ProofPage(items: [_proof(35, api.ProofStatus.rejected)]);
    }
    return api.ProofPage(
      items: [_proof(before == null ? 35 : 32, api.ProofStatus.pending)],
      nextBeforeId: before == null ? 35 : null,
    );
  }

  @override
  Future<api.ProofPhotoUrl> getProofPhotoUrl(api.ProofIdRequest request) async {
    photos.add(request);
    if (photoUnavailable) {
      throw api.SiteProofException(
        code: api.SiteProofErrorCode.storageUnavailable,
        message: 'Private photo unavailable.',
      );
    }
    return api.ProofPhotoUrl(
      url: Uri.parse('https://example.invalid/photo/${photos.length}'),
      expiresAt: _receivedAt.add(Duration(minutes: photos.length + 1)),
    );
  }

  @override
  Future<api.ProofView> reviewProof(api.ReviewProofRequest request) async {
    reviews.add(request);
    if (failure case final error?) throw error;
    final status = request.decision == api.ReviewDecision.approve
        ? api.ProofStatus.approved
        : api.ProofStatus.rejected;
    reviewedStatus = status;
    onReview?.call();
    return _proof(request.proofId, status, note: request.note);
  }

  api.ProofView _proof(int id, api.ProofStatus status, {String? note}) =>
      api.ProofView(
        id: id,
        jobId: 12,
        checklistItemId: 32,
        workerUserId: const api.Uuid().v4obj(),
        workerDisplayName: 'Test worker',
        latitude: 17.5,
        longitude: 78.4,
        accuracyMeters: 3.5,
        capturedAt: _receivedAt.subtract(const Duration(seconds: 20)),
        locationReadAt: _receivedAt.subtract(const Duration(seconds: 10)),
        receivedAt: _receivedAt,
        distanceMeters: 8.4,
        status: status,
        reviewedAt: status == api.ProofStatus.pending
            ? null
            : _receivedAt.add(const Duration(minutes: 1)),
        reviewNote: note,
        stage: paired && id == 35 ? api.ProofStage.after : null,
        beforeProofId: paired && id == 35 ? 34 : null,
      );
}
