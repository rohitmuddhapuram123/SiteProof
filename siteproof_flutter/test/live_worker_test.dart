// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:siteproof/screens/welcome_screen.dart';
import 'package:siteproof/worker/worker_models.dart';
import 'package:siteproof/worker/worker_screen.dart';
import 'package:siteproof/worker/worker_proof_history.dart';
import 'package:siteproof/worker/worker_services.dart';
import 'package:siteproof_client/siteproof_client.dart' as api;

void main() {
  test('live codes normalize and demo codes never reach the API', () async {
    final apiEndpoint = _Endpoint();
    final repository = ServerpodWorkerRepository(apiEndpoint);
    await expectLater(repository.join('SP7K42'), throwsA(isA<WorkerFailure>()));
    expect(apiEndpoint.lastCode, isNull);
    await expectLater(
      repository.join(' abC234xy '),
      throwsA(isA<WorkerFailure>()),
    );
    expect(apiEndpoint.lastCode, 'ABC234XY');
  });

  test('JPEG compression enforces the 409,600-byte cap', () async {
    final input = image.Image(width: 1600, height: 1000);
    var state = 13;
    for (final pixel in input) {
      state = (1664525 * state + 1013904223) & 0xffffffff;
      pixel
        ..r = (state >> 24) & 255
        ..g = (state >> 16) & 255
        ..b = (state >> 8) & 255;
    }
    final jpeg = await prepareEvidenceJpeg(image.encodePng(input));
    expect(image.decodeJpg(jpeg), isNotNull);
    expect(jpeg.lengthInBytes, lessThanOrEqualTo(409600));
  });

  testWidgets(
    'role selection opens the live worker and hides development demos',
    (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: WelcomeScreen(
            onOpenLiveWorker: () => tapped = true,
            onOpenLiveContractor: () {},
          ),
        ),
      );
      expect(find.text('Contractor'), findsOneWidget);
      expect(find.text('Worker'), findsOneWidget);
      expect(find.text('Contractor demo'), findsNothing);
      expect(find.text('Worker demo'), findsNothing);
      await tester.tap(find.text('Worker'));
      expect(tapped, isTrue);
    },
  );

  testWidgets(
    'live worker opens a server checklist and requires a photo and location',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            liveWorkerRepositoryProvider.overrideWithValue(_Worker()),
            arrivalLocationProvider.overrideWithValue(
              (_) async => EvidenceLocation(
                latitude: 17,
                longitude: 78,
                accuracy: 10,
                recordedAt: DateTime.now().toUtc(),
              ),
            ),
          ],
          child: const MaterialApp(home: Scaffold(body: WorkerScreen())),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Server gate job'));
      await tester.pumpAndSettle();
      await tester.tap(find.text("I've reached the destination"));
      await tester.pumpAndSettle();
      final task = find.text('Photograph the gate');
      await tester.ensureVisible(task);
      await tester.tap(task);
      await tester.pumpAndSettle();
      final upload = find.ancestor(
        of: find.text('Upload evidence'),
        matching: find.byWidgetPredicate((widget) => widget is FilledButton),
      );
      expect(tester.widget<FilledButton>(upload).onPressed, isNull);
    },
  );

  testWidgets(
    'saves before evidence, recovers it, links after evidence and starts a fresh pair after rejection',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final endpoint = _PairEndpoint();
      var fixes = 0;
      var captures = 0;
      final timestamp = DateTime.utc(2026, 1, 1);
      final jpeg = image.encodeJpg(image.Image(width: 30, height: 30));

      Future<void> runApp() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              pairedEvidenceEnabledProvider.overrideWithValue(true),
              liveWorkerRepositoryProvider.overrideWithValue(_Worker()),
              liveEvidenceRepositoryProvider.overrideWithValue(
                ServerpodWorkerEvidenceRepository(endpoint, allowPairing: true),
              ),
              evidenceCaptureProvider.overrideWithValue(
                (_) async => EvidencePhoto(
                  jpeg: jpeg,
                  capturedAt: timestamp.add(Duration(seconds: ++captures)),
                ),
              ),
              arrivalLocationProvider.overrideWithValue(
                (_) async => EvidenceLocation(
                  latitude: 17,
                  longitude: 78,
                  accuracy: 10,
                  recordedAt: timestamp.add(Duration(seconds: ++fixes)),
                ),
              ),
            ],
            child: const MaterialApp(home: Scaffold(body: WorkerScreen())),
          ),
        );
        await tester.pumpAndSettle();
      }

      Future<void> tap(String label) async {
        final control = find.text(label);
        await tester.ensureVisible(control);
        await tester.tap(control);
        await tester.pumpAndSettle();
      }

      Future<void> openTask() async {
        await tap('Server gate job');
        await tap("I've reached the destination");
        await tap('Photograph the gate');
      }

      await runApp();
      await openTask();
      await tap('Capture before photo');
      await tap('Get current location');
      await tap('Save before photo');
      expect(endpoint.tickets.single.stage, api.ProofStage.before);
      expect(endpoint.tickets.single.beforeProofId, isNull);
      expect(find.text('Before photo saved · Evidence #20'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await runApp();
      await openTask();
      expect(find.text('Before photo saved · Evidence #20'), findsOneWidget);
      await tap('Capture after photo');
      await tap('Get current location');
      await tap('Submit after photo');
      expect(endpoint.tickets.last.stage, api.ProofStage.after);
      expect(endpoint.tickets.last.beforeProofId, 20);
      expect(
        endpoint.submissions.map((proof) => proof.locationReadAt).toSet(),
        hasLength(2),
      );
      expect(find.textContaining('Evidence #21 · pending'), findsOneWidget);

      endpoint.proofs.last.status = api.ProofStatus.rejected;
      await tester.pumpWidget(const SizedBox.shrink());
      await runApp();
      await openTask();
      expect(find.text('Capture before photo'), findsOneWidget);
      expect(find.text('Capture after photo'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'refreshes approved checklist progress and updates the job list',
    (tester) async {
      final worker = _Worker();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [liveWorkerRepositoryProvider.overrideWithValue(worker)],
          child: const MaterialApp(home: Scaffold(body: WorkerScreen())),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Server gate job'));
      await tester.pumpAndSettle();
      expect(find.text('0 of 1 items approved'), findsOneWidget);
      worker.approved = true;
      await tester.tap(find.byTooltip('Refresh checklist'));
      await tester.pumpAndSettle();
      expect(find.text('Approved'), findsOneWidget);
      expect(find.text('1 of 1 items approved'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('1 of 1 items approved'), findsOneWidget);
    },
  );

  testWidgets(
    'opens paginated Worker evidence and retries authorized photo lookup',
    (tester) async {
      final endpoint = _EvidenceEndpoint();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            liveEvidenceRepositoryProvider.overrideWithValue(
              ServerpodWorkerEvidenceRepository(endpoint),
            ),
          ],
          child: const MaterialApp(home: WorkerProofHistory(job: _Worker.job)),
        ),
      );
      await tester.pumpAndSettle();
      expect(endpoint.pages, [null, 12]);
      expect(find.textContaining('Rejected'), findsOneWidget);
      expect(find.textContaining('Retake the gate photo'), findsOneWidget);
      expect(find.textContaining('Pending review'), findsOneWidget);
      await tester.tap(find.textContaining('Evidence #12'));
      await tester.pumpAndSettle();
      expect(find.text('Photo access expired.'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(endpoint.photoIds, [12, 12]);
    },
  );
}

class _PairEndpoint implements api.EndpointEvidence {
  final tickets = <api.PrepareUploadRequest>[];
  final submissions = <api.SubmitProofRequest>[];
  final proofs = <api.ProofView>[];

  @override
  Future<api.ProofPage> getJobProofs(api.GetJobProofsRequest request) async {
    expect(request.includeBefore, isTrue);
    return api.ProofPage(items: proofs.reversed.toList());
  }

  @override
  Future<api.UploadTicket> prepareUpload(
    api.PrepareUploadRequest request,
  ) async {
    expect(request.byteCount, greaterThan(0));
    expect(request.contentType, 'image/jpeg');
    tickets.add(request);
    return api.UploadTicket(
      uploadId: const api.Uuid().v4obj(),
      uploadDescription: 'Widget test does not send a file',
      expiresAt: DateTime.utc(2026, 1, 2),
    );
  }

  @override
  Future<api.ProofView> submitProof(api.SubmitProofRequest request) async {
    submissions.add(request);
    final ticket = tickets.last;
    final proof = api.ProofView(
      id: 20 + proofs.length,
      jobId: 1,
      checklistItemId: ticket.checklistItemId,
      workerUserId: const api.Uuid().v4obj(),
      workerDisplayName: 'Worker',
      latitude: request.latitude,
      longitude: request.longitude,
      accuracyMeters: request.accuracyMeters,
      capturedAt: request.capturedAt,
      locationReadAt: request.locationReadAt,
      receivedAt: request.locationReadAt,
      distanceMeters: 0,
      status: api.ProofStatus.pending,
      stage: ticket.stage,
      beforeProofId: ticket.beforeProofId,
    );
    proofs.add(proof);
    return proof;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EvidenceEndpoint implements api.EndpointEvidence {
  final pages = <int?>[];
  final photoIds = <int>[];
  final timestamp = DateTime.utc(2026, 1, 1);

  @override
  Future<api.ProofPage> getJobProofs(api.GetJobProofsRequest request) async {
    expect(request.jobId, 1);
    final before = request.page?.beforeId;
    pages.add(before);
    final first = before == null;
    return api.ProofPage(
      items: [
        api.ProofView(
          id: first ? 12 : 11,
          jobId: 1,
          checklistItemId: 2,
          workerUserId: const api.Uuid().v4obj(),
          workerDisplayName: 'Worker',
          latitude: 0,
          longitude: 0,
          accuracyMeters: 10,
          capturedAt: timestamp,
          locationReadAt: timestamp,
          receivedAt: timestamp,
          distanceMeters: 5,
          status: first ? api.ProofStatus.rejected : api.ProofStatus.pending,
          reviewNote: first ? 'Retake the gate photo.' : null,
        ),
      ],
      nextBeforeId: first ? 12 : null,
    );
  }

  @override
  Future<api.ProofPhotoUrl> getProofPhotoUrl(api.ProofIdRequest request) async {
    photoIds.add(request.proofId);
    throw api.SiteProofException(
      code: api.SiteProofErrorCode.notFoundOrForbidden,
      message: 'Photo access expired.',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Endpoint implements api.EndpointJob {
  String? lastCode;

  @override
  Future<api.JobDetails> joinJob(api.JoinJobRequest request) async {
    lastCode = request.code;
    throw api.SiteProofException(
      code: api.SiteProofErrorCode.invalidJoinCode,
      message: 'Invalid code',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Worker implements LiveWorkerRepository {
  bool approved = false;
  static const job = WorkerJob(
    id: '1',
    title: 'Server gate job',
    site: 'Gate',
    siteLocation: (latitude: 17, longitude: 78, radiusMeters: 100),
    items: [ChecklistItem('2', 'Photograph the gate')],
    itemCount: 1,
  );

  @override
  Future<List<WorkerJob>> listJoined() async => [job];

  @override
  Future<WorkerJob> getJob(String id) async => approved
      ? const WorkerJob(
          id: '1',
          title: 'Server gate job',
          site: 'Gate',
          siteLocation: (latitude: 17, longitude: 78, radiusMeters: 100),
          items: [ChecklistItem('2', 'Photograph the gate', isComplete: true)],
          approvedCount: 1,
          itemCount: 1,
        )
      : job;

  @override
  Future<WorkerJob> join(String code) async => job;
}
