// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:siteproof/screens/welcome_screen.dart';
import 'package:siteproof/worker/worker_models.dart';
import 'package:siteproof/worker/worker_screen.dart';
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

  testWidgets('welcome preserves demos and opens the live worker entry', (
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
    await tester.tap(find.text('Live worker'));
    expect(tapped, isTrue);
  });

  testWidgets(
    'live worker opens a server checklist and requires a photo and location',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            liveWorkerRepositoryProvider.overrideWithValue(_Worker()),
          ],
          child: const MaterialApp(home: Scaffold(body: WorkerScreen())),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Server gate job'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Photograph the gate'));
      await tester.pumpAndSettle();
      final upload = find.ancestor(
        of: find.text('Upload evidence'),
        matching: find.byWidgetPredicate((widget) => widget is FilledButton),
      );
      expect(tester.widget<FilledButton>(upload).onPressed, isNull);
    },
  );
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
  static const job = WorkerJob(
    id: '1',
    title: 'Server gate job',
    site: 'Gate',
    radiusMeters: 100,
    items: [ChecklistItem('2', 'Photograph the gate')],
    itemCount: 1,
  );

  @override
  Future<List<WorkerJob>> listJoined() async => [job];

  @override
  Future<WorkerJob> getJob(String id) async => job;

  @override
  Future<WorkerJob> join(String code) async => job;

  @override
  Future<void> submit(
    WorkerJob job,
    ChecklistItem item,
    EvidencePhoto photo,
    EvidenceLocation location,
  ) {
    throw StateError('This test must not submit evidence');
  }
}
