// Match the Material widgets in the Serverpod authentication UI.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as image;
import 'package:siteproof/worker/worker_models.dart';
import 'package:siteproof/worker/worker_screen.dart';
import 'package:siteproof/worker/worker_services.dart';

void main() {
  test(
    'JPEG preparation preserves aspect ratio and respects the byte cap',
    () async {
      final original = image.Image(width: 2200, height: 1100);
      image.fill(original, color: image.ColorRgb8(35, 102, 91));

      final result = await prepareEvidenceJpeg(image.encodePng(original));
      final decoded = image.decodeJpg(result)!;

      expect(result.length, lessThanOrEqualTo(evidenceByteLimit));
      expect(decoded.width, 1600);
      expect(decoded.height, 800);
      await expectLater(
        prepareEvidenceJpeg(image.encodeJpg(original).sublist(0, 2)),
        throwsA(isA<WorkerFailure>()),
      );
    },
  );

  testWidgets('demo validates the code and records only complete evidence', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 1, 1);
    final photo = EvidencePhoto(
      jpeg: image.encodeJpg(image.Image(width: 30, height: 30)),
      capturedAt: now,
    );
    var locationAttempts = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          evidenceCaptureProvider.overrideWithValue((_) async => photo),
          evidenceLocationProvider.overrideWithValue(() async {
            if (++locationAttempts == 1) {
              throw const WorkerFailure('Location access was denied.');
            }
            return EvidenceLocation(
              latitude: 17,
              longitude: 78,
              accuracy: 12,
              recordedAt: now,
            );
          }),
        ],
        child: const MaterialApp(
          home: Scaffold(body: WorkerScreen(demo: true)),
        ),
      ),
    );

    final code = find.byKey(const Key('worker_job_code'));
    final join = find.byKey(const Key('worker_join'));
    await tester.enterText(code, 'WRONG');
    await tester.tap(join);
    await tester.pumpAndSettle();
    expect(find.text('That code did not match the demo job.'), findsOneWidget);

    await tester.enterText(code, '  site42  ');
    await tester.tap(join);
    await tester.pumpAndSettle();
    expect(find.text('Riverside site inspection'), findsOneWidget);
    await tester.tap(find.text('Photograph the site entrance'));
    await tester.pumpAndSettle();

    final submit = find.ancestor(
      of: find.text('Save demo evidence'),
      matching: find.byWidgetPredicate((widget) => widget is FilledButton),
    );
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    await tester.tap(find.text('Open camera'));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);

    final locate = find.text('Get current location');
    await tester.ensureVisible(locate);
    await tester.tap(locate);
    await tester.pumpAndSettle();
    expect(find.text('Location access was denied.'), findsOneWidget);

    await tester.tap(locate);
    await tester.pumpAndSettle();
    expect(find.text('Location attached Â· accuracy Â±12 m'), findsOneWidget);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Saved in demo'), findsOneWidget);
    expect(find.text('1 of 3 items submitted'), findsOneWidget);
  });
}
