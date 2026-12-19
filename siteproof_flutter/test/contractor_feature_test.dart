import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siteproof/features/contractor/contractor_feature.dart';
import 'package:siteproof/features/contractor/contractor_repository.dart';

Future<void> _showContractor(
  WidgetTester tester, {
  ContractorRepository? repository,
  bool settle = true,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(home: ContractorFeature(repository: repository)),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String label, String value) async {
  final field = find.ancestor(
    of: find.text(label),
    matching: find.byType(TextFormField),
  );
  await tester.ensureVisible(field);
  await tester.pump();
  await tester.enterText(field, value);
}

class _RetryRepository extends FixtureContractorRepository {
  final firstLoad = Completer<List<ContractorJob>>();
  int _calls = 0;

  @override
  Future<List<ContractorJob>> listOwned() =>
      _calls++ == 0 ? firstLoad.future : super.listOwned();
}

void main() {
  testWidgets('shows loading and offers recovery from a list error', (
    tester,
  ) async {
    final repository = _RetryRepository();
    await _showContractor(tester, repository: repository, settle: false);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.firstLoad.completeError(StateError('Fixture unavailable'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load jobs'), findsOneWidget);

    await _tap(tester, find.text('Retry'));
    expect(find.text('Riverside warehouse'), findsOneWidget);
    expect(find.text('Could not load jobs'), findsNothing);
  });

  testWidgets('creates a site with an edited checklist and copies its code', (
    tester,
  ) async {
    String? copied;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await _showContractor(
      tester,
      repository: FixtureContractorRepository(seed: false),
    );
    expect(find.text('No jobs yet'), findsOneWidget);
    await _tap(tester, find.text('Create job'));
    expect(find.text('100'), findsOneWidget);

    await _enter(tester, 'Job name', 'East gate inspection');
    await _enter(tester, 'Site description', 'Main entrance and fence');
    await _enter(tester, 'Latitude', '91');
    await _enter(tester, 'Longitude', '78.4');
    await _enter(tester, 'Task 1', 'Check the fence');

    await _tap(tester, find.widgetWithText(FilledButton, 'Create job'));
    expect(find.text('Enter a number from -90 to 90.'), findsOneWidget);
    await _enter(tester, 'Latitude', '17.45');

    await _tap(tester, find.text('Add task'));
    await _enter(tester, 'Task 2', 'Inspect discarded task');
    await _tap(tester, find.byTooltip('Remove task 2'));
    await _tap(tester, find.text('Add task'));
    await _enter(tester, 'Task 2', 'Inspect gate');
    await _enter(tester, 'Task 2', 'Photograph gate');

    await _tap(tester, find.widgetWithText(FilledButton, 'Create job'));
    expect(find.text('East gate inspection'), findsOneWidget);
    expect(find.text('0 of 2 tasks complete'), findsOneWidget);
    expect(find.text('Photograph gate'), findsOneWidget);
    expect(find.text('100 m radius'), findsOneWidget);

    await _tap(tester, find.text('Copy code'));
    expect(copied, 'SP0003');
    expect(find.text('Join code copied.'), findsOneWidget);

    await _tap(tester, find.text('View evidence'));
    expect(find.text('No evidence yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'approves evidence and refreshes gallery and checklist progress',
    (tester) async {
      await _showContractor(tester);
      await _tap(tester, find.text('Riverside warehouse'));
      await _tap(tester, find.text('View evidence'));
      expect(find.text('Photo placeholder'), findsWidgets);
      expect(find.text('Simulated · within radius'), findsWidgets);
      await _tap(tester, find.text('Check perimeter fencing'));

      await _tap(tester, find.text('Approve evidence'));
      expect(find.text('Approved'), findsOneWidget);
      expect(find.text('2 of 3 tasks complete'), findsOneWidget);
      await _tap(tester, find.byType(BackButton));
      expect(find.text('2 submissions · 0 to review'), findsOneWidget);
      await _tap(tester, find.byType(BackButton));
      expect(find.text('2 of 3 tasks complete'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('requires a rejection reason and preserves completion', (
    tester,
  ) async {
    await _showContractor(tester);
    await _tap(tester, find.text('Riverside warehouse'));
    await _tap(tester, find.text('View evidence'));
    await _tap(tester, find.text('Check perimeter fencing'));
    await _tap(tester, find.text('Reject evidence'));
    await _tap(tester, find.text('Confirm rejection'));
    expect(find.text('Enter a reason for rejection.'), findsOneWidget);

    await _enter(
      tester,
      'Rejection reason',
      'Retake with the full fence in view.',
    );
    await _tap(tester, find.text('Confirm rejection'));
    expect(find.text('Rejected'), findsOneWidget);
    expect(find.text('Retake with the full fence in view.'), findsOneWidget);
    expect(find.text('1 of 3 tasks complete'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
