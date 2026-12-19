import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siteproof/features/contractor/contractor_feature.dart';
import 'package:siteproof/features/contractor/contractor_repository.dart';
import 'package:siteproof/features/contractor/contractor_state.dart';
import 'package:siteproof/features/contractor/contractor_ui.dart';

import 'fixtures/contractor_repository.dart';

Future<void> _showContractor(
  WidgetTester tester, {
  ContractorRepository? repository,
  bool settle = true,
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        contractorRepositoryProvider.overrideWithValue(
          repository ?? FixtureContractorRepository(),
        ),
      ],
      child: MaterialApp(
        theme: contractorTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const ContractorFeature(),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await _tapWithoutSettling(tester, target);
  await tester.pumpAndSettle();
}

Future<void> _tapWithoutSettling(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await tester.pump();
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

class _DelayedCreateRepository extends FixtureContractorRepository {
  _DelayedCreateRepository() : super(seed: false);

  final firstSave = Completer<void>();
  int _calls = 0;

  @override
  Future<ContractorJob> createJob(JobDraft draft) async {
    if (_calls++ == 0) await firstSave.future;
    return super.createJob(draft);
  }
}

class _RetryReviewRepository extends FixtureContractorRepository {
  bool _shouldFail = true;

  @override
  Future<ContractorJob> reviewEvidence({
    required String jobId,
    required String evidenceId,
    required EvidenceReview decision,
    String? note,
  }) async {
    if (_shouldFail) {
      _shouldFail = false;
      throw const ContractorFailure('Review is temporarily unavailable.');
    }
    return super.reviewEvidence(
      jobId: jobId,
      evidenceId: evidenceId,
      decision: decision,
      note: note,
    );
  }
}

Finder get _submitJob => find.widgetWithText(FilledButton, 'Create job');

Future<void> _openPendingEvidence(WidgetTester tester) async {
  await _tap(tester, find.text('Riverside warehouse'));
  await _tap(tester, find.text('View evidence'));
  await _tap(tester, find.text('Check perimeter fencing'));
}

void main() {
  test('progress counts approved checklist items once', () async {
    final repository = FixtureContractorRepository();
    final firstJob = (await repository.listOwned()).first;
    final secondTask = firstJob.evidence.firstWhere(
      (entry) => entry.review == EvidenceReview.pending,
    );
    final reviewed = await repository.reviewEvidence(
      jobId: firstJob.id,
      evidenceId: secondTask.id,
      decision: EvidenceReview.approved,
    );
    final approved = reviewed.evidence.firstWhere(
      (entry) => entry.id == secondTask.id,
    );
    final withDuplicateEvidence = reviewed.withEvidence([
      ...reviewed.evidence,
      ContractorEvidence(
        id: 'another-submission',
        itemId: approved.itemId,
        workerName: 'Demo worker',
        submittedAt: approved.submittedAt,
        distanceMetres: approved.distanceMetres,
        gpsCheck: approved.gpsCheck,
        review: approved.review,
      ),
    ]);
    expect(withDuplicateEvidence.completedCount, 2);
    expect(withDuplicateEvidence.pendingCount, 0);
    await expectLater(
      repository.reviewEvidence(
        jobId: firstJob.id,
        evidenceId: secondTask.id,
        decision: EvidenceReview.rejected,
        note: 'Second decision',
      ),
      throwsA(isA<ContractorFailure>()),
    );
    expect((await repository.listOwned()).first.completedCount, 2);
  });

  testWidgets('shows dashboard totals and navigates through job and gallery', (
    tester,
  ) async {
    await _showContractor(tester);
    expect(find.text('Contractor dashboard'), findsOneWidget);
    expect(find.text('To review'), findsOneWidget);
    expect(find.text('Tasks complete'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(2));
    expect(find.text('1 of 3 tasks complete'), findsOneWidget);

    await _tap(tester, find.text('West campus maintenance'));
    expect(find.text('0 of 2 tasks complete'), findsOneWidget);
    await _tap(tester, find.text('View evidence'));
    expect(find.text('Evidence gallery'), findsOneWidget);
    expect(find.text('Kiran Das'), findsOneWidget);
    expect(find.text('Simulated · outside radius'), findsOneWidget);
    expect(find.text('129 m from the site centre'), findsOneWidget);
    expect(find.textContaining('Submitted '), findsOneWidget);
    expect(find.text('Photo placeholder'), findsOneWidget);

    await _tap(tester, find.text('Inspect the drainage inlet'));
    expect(find.text('Rejected'), findsOneWidget);
    expect(
      find.text('Retake the photo from inside the site boundary.'),
      findsOneWidget,
    );
    expect(find.text('Approve evidence'), findsNothing);

    for (var i = 0; i < 3; i++) {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
    expect(find.text('Contractor dashboard'), findsOneWidget);
  });

  testWidgets(
    'validates required text, finite coordinates, and positive radius',
    (tester) async {
      await _showContractor(tester);
      await _tap(tester, find.text('Create job'));
      await _enter(tester, 'Job name', '   ');
      await _enter(tester, 'Latitude', 'NaN');
      await _enter(tester, 'Longitude', '-180.01');
      await _enter(tester, 'Verification radius (metres)', '0');
      await _tap(tester, _submitJob);

      expect(find.text('Enter a job name.').hitTestable(), findsOneWidget);
      expect(find.text('Describe the site.'), findsOneWidget);
      expect(find.text('Enter a number from -90 to 90.'), findsOneWidget);
      expect(find.text('Enter a number from -180 to 180.'), findsOneWidget);
      expect(find.text('Enter a radius greater than 0.'), findsOneWidget);
      expect(find.text('Enter a task name.'), findsOneWidget);
      expect(find.byTooltip('Remove task 1'), findsNothing);
    },
  );

  testWidgets(
    'keeps a pending save open on system Back and retries without losing input',
    (tester) async {
      final repository = _DelayedCreateRepository();
      await _showContractor(tester, repository: repository);
      await _tap(tester, find.text('Create job'));
      await _enter(tester, 'Job name', '  North gate  ');
      await _enter(tester, 'Site description', 'Fence and main entrance');
      await _enter(tester, 'Latitude', '-90');
      await _enter(tester, 'Longitude', '180');
      await _enter(tester, 'Verification radius (metres)', '37.5');
      await _enter(tester, 'Task 1', 'Photograph the latch');
      await _tapWithoutSettling(tester, _submitJob);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Contractor dashboard'), findsNothing);

      repository.firstSave.completeError(StateError('Fixture write failed'));
      await tester.pumpAndSettle();
      expect(find.text('Could not create the job. Try again.'), findsOneWidget);
      expect(await repository.listOwned(), isEmpty);
      await _tap(tester, _submitJob);
      expect(find.text('North gate'), findsOneWidget);
      expect(find.text('37.5 m radius'), findsOneWidget);
      expect(find.text('Photograph the latch'), findsOneWidget);
      expect(await repository.listOwned(), hasLength(1));
    },
  );

  testWidgets(
    'scrolls a small phone with large text through the form and review',
    (tester) async {
      await _showContractor(tester, size: const Size(320, 568), textScale: 1.6);
      await _tap(tester, find.text('Create job'));
      expect(_submitJob.hitTestable(), findsNothing);
      await tester.drag(find.byType(ListView), const Offset(0, -420));
      await tester.pumpAndSettle();
      final scroll = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(scroll.position.pixels, greaterThan(0));
      await _tap(tester, find.text('Add task'));
      await _enter(tester, 'Task 2', 'Mobile scrolling check');
      await _tap(tester, find.byTooltip('Remove task 2'));
      await _tap(tester, find.byType(BackButton));

      await _openPendingEvidence(tester);
      await _tap(tester, find.text('Reject evidence'));
      await _tap(tester, find.text('Cancel'));
      expect(find.text('Approve evidence'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('preserves pending progress after a failed review and retries', (
    tester,
  ) async {
    await _showContractor(tester, repository: _RetryReviewRepository());
    await _openPendingEvidence(tester);
    await _tap(tester, find.text('Approve evidence'));
    expect(find.text('Review is temporarily unavailable.'), findsOneWidget);
    expect(find.text('Pending review'), findsOneWidget);
    expect(find.text('1 of 3 tasks complete'), findsOneWidget);

    await _tap(tester, find.text('Approve evidence'));
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('2 of 3 tasks complete'), findsOneWidget);
    expect(find.text('Review is temporarily unavailable.'), findsNothing);
  });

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
