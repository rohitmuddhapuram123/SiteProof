// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:siteproof/features/contractor/contractor_ui.dart';
import 'package:siteproof/screens/welcome_screen.dart';
import 'package:siteproof/worker/worker_models.dart';
import 'package:siteproof/worker/worker_screen.dart';
import 'package:siteproof/worker/worker_services.dart';

void main() {
  testWidgets('both roles share a job and review demo evidence on a phone', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final now = DateTime.utc(2026, 12, 19);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          evidenceCaptureProvider.overrideWithValue(
            (_) async => EvidencePhoto(
              jpeg: image.encodeJpg(image.Image(width: 30, height: 30)),
              capturedAt: now,
            ),
          ),
          evidenceLocationProvider.overrideWithValue(
            () async => EvidenceLocation(
              latitude: 17,
              longitude: 78,
              accuracy: 12,
              recordedAt: now,
            ),
          ),
        ],
        child: MaterialApp(
          theme: contractorTheme(),
          home: const WelcomeScreen(),
        ),
      ),
    );

    Future<void> tap(String text, {Finder? finder}) async {
      final target = finder ?? find.text(text);
      await tester.ensureVisible(target);
      await tester.pump();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> back() async {
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
    }

    expect(find.text("Don't just report work. Prove it."), findsOneWidget);
    await tap('Contractor');
    await tap('Create job');
    for (final (label, value) in [
      ('Job name', 'North gate'),
      ('Site description', 'Service entrance'),
      ('Latitude', '17'),
      ('Longitude', '78'),
      ('Verification radius (metres)', '50'),
      ('Task 1', 'Photograph the latch'),
    ]) {
      final field = find.ancestor(
        of: find.text(label),
        matching: find.byType(TextFormField),
      );
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
      await tester.pumpAndSettle();
    }
    await tap(
      'Create job',
      finder: find.widgetWithText(FilledButton, 'Create job'),
    );
    final code = tester
        .widget<SelectableText>(find.byType(SelectableText))
        .data!;
    await back();
    await back();

    await tap('Worker');
    await tester.enterText(find.byKey(const Key('worker_job_code')), code);
    await tap('Join job');
    expect(find.text('North gate'), findsOneWidget);
    await tap('Photograph the latch');
    await tap('Open camera');
    await tap('Get current location');
    await tap('Save demo evidence');
    expect(find.text('Saved in demo'), findsOneWidget);
    await back();
    await back();

    await tap('Contractor');
    await tap('North gate');
    await tap('View evidence');
    expect(find.text('Location unverified'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    await tap('View submission');
    await tap('Approve in demo');
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('Location unverified'), findsOneWidget);
    await back();
    await back();
    await back();
    await back();

    await tap('Worker');
    expect(find.text('North gate'), findsOneWidget);
    expect(find.text('1 of 1 items submitted'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
