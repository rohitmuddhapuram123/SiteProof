// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:siteproof/client.dart' as app;
import 'package:siteproof/features/contractor/contractor_site_location.dart';
import 'package:siteproof/main.dart';
import 'package:siteproof/worker/worker_services.dart';
import 'package:siteproof_client/siteproof_client.dart' as api;

void main() {
  late final _SiteProofClient server;
  setUpAll(() => app.client = server = _SiteProofClient());

  for (final size in [const Size(320, 640), const Size(390, 844)]) {
    testWidgets('email and OTP stay usable with the keyboard at $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const ProviderScope(child: MyApp()));
      await tester.tap(find.text('Sign in with email'));
      await tester.pumpAndSettle();

      final field = find.byType(EditableText);
      final send = find.text('Send verification code');
      await tester.enterText(field, 'contractor@example.comx');
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      if (kIsWeb) {
        // The browser sends the edited value through its text input element.
        await tester.enterText(field, 'contractor@example.com');
      } else {
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      }
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        tester.widget<EditableText>(field).controller.text,
        'contractor@example.com',
      );
      await tester.ensureVisible(send);
      await tester.pumpAndSettle();
      expect(send.hitTestable(), findsOneWidget);
      await tester.tap(send);
      await tester.pumpAndSettle();

      final verify = find.text('Verify & continue');
      expect(find.text('Enter verification code'), findsOneWidget);
      await tester.enterText(field, '123');
      if (kIsWeb) {
        await tester.enterText(field, '1');
      } else {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      }
      await tester.pumpAndSettle();
      expect(tester.widget<EditableText>(field).controller.text, '1');
      await tester.ensureVisible(verify);
      await tester.pumpAndSettle();
      expect(verify.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('email OTP signs in and creates accounts before choosing a role', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const selectedSite = SiteLocation(17.123456789, 78.234567891, accuracy: 12);
    String? clipboard;
    Uri? workerDirections;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        clipboard = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contractorLocationProvider.overrideWithValue(
            () async => selectedSite,
          ),
          workerMapsLauncherProvider.overrideWithValue((url) async {
            workerDirections = url;
            return true;
          }),
        ],
        child: const MyApp(),
      ),
    );

    Future<void> tap(String label, {Finder? finder}) async {
      final target = finder ?? find.text(label);
      await tester.ensureVisible(target);
      await tester.pump();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    expect(find.text("Don't just report work. Prove it."), findsOneWidget);
    expect(find.text('Choose your role'), findsNothing);
    await tap('Sign in with email');
    await tester.enterText(find.byType(EditableText), 'contractor@example.com');
    await tester.pump(const Duration(milliseconds: 500));
    await tap('Send verification code');
    expect(find.text('Enter verification code'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), '123456');
    await tester.pumpAndSettle();

    expect(find.text('Choose your role'), findsOneWidget);
    expect(find.text('Contractor'), findsOneWidget);
    expect(find.text('Worker'), findsOneWidget);
    expect(find.textContaining('demo', findRichText: true), findsNothing);
    expect(find.text('Worker workspace'), findsNothing);

    await tap('Contractor');
    await tap('Create job');
    for (final (label, value) in [
      ('Job name', 'North gate'),
      ('Site description', 'Service entrance'),
      ('Verification radius (metres)', '50'),
      ('Task 1', 'Photograph the latch'),
    ]) {
      final field = find.widgetWithText(TextFormField, label);
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
      await tester.pumpAndSettle();
    }
    await tap('Use current location');
    await tap('Confirm location');
    expect(find.text('Site location selected'), findsOneWidget);
    expect(find.text('Preview location on Google Maps'), findsOneWidget);
    await tap(
      'Create job',
      finder: find.widgetWithText(FilledButton, 'Create job'),
    );
    final displayedCode = tester
        .widget<SelectableText>(
          find.widgetWithText(SelectableText, _SiteProofClient.joinCode),
        )
        .data;
    expect(displayedCode, _SiteProofClient.joinCode);
    await tap('Copy code');
    expect(clipboard, displayedCode);
    expect(server.created?.latitude, selectedSite.latitude);
    expect(server.created?.longitude, selectedSite.longitude);
    expect(server.created?.radiusMeters, 50);

    // Android system back travels through both nested navigators.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Choose your role'), findsOneWidget);

    await tap('Worker');
    await tester.enterText(
      find.byKey(const Key('worker_job_code')),
      clipboard!,
    );
    await tap('Join job');
    expect(server.joinedCode, displayedCode);
    expect(
      find.text(
        'Sign in with a different account to join this job as a worker.',
      ),
      findsOneWidget,
    );
    expect(
      server.authenticatedUsers,
      everyElement(server.signedInUser),
    );
    expect(server.roleRequests, [api.JobRole.contractor, api.JobRole.worker]);

    // Production requires a separate worker account to join a contractor's job.
    await server.auth.updateSignedInUser(
      server.auth.authInfo!.copyWith(authUserId: const api.Uuid().v4obj()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Choose your role'), findsOneWidget);
    await tap('Worker');
    await tester.enterText(
      find.byKey(const Key('worker_job_code')),
      clipboard!,
    );
    await tap('Join job');
    expect(server.joinedCode, displayedCode);
    expect(find.text('Photograph the latch'), findsOneWidget);
    await tap('Get location on Google Maps');
    expect(
      workerDirections?.queryParameters['destination'],
      selectedSite.mapsUrl.queryParameters['query'],
    );
    expect(tester.takeException(), isNull);

    // Reset the same app client for a first-time signup on a smaller screen.
    await tester.pumpWidget(const SizedBox.shrink());
    await server.auth.updateSignedInUser(null);
    server.accountExists = false;
    await tester.binding.setSurfaceSize(const Size(320, 640));
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    await tap('Sign in with email');
    final field = find.byType(EditableText);
    expect(tester.widget<EditableText>(field).controller.text, isEmpty);
    await tester.enterText(field, 'new@example.com');
    await tester.pump(const Duration(milliseconds: 500));
    await tap('Send verification code');
    expect(find.text('Enter verification code'), findsOneWidget);
    await tester.enterText(field, '123456');
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Choose your role'), findsNothing);
    await tap('Create account');
    expect(find.text('Choose your role'), findsOneWidget);
  });
}

class _SiteProofClient extends api.Client {
  _SiteProofClient() : super('https://example.com/') {
    authSessionManager = FlutterAuthSessionManager(storage: _AuthStorage());
  }

  bool accountExists = true;

  static const joinCode = 'ABC234XY';
  final signedInUser = const api.Uuid().v4obj();
  final roleRequests = <api.JobRole>[];
  final authenticatedUsers = <api.UuidValue>[];
  api.CreateJobRequest? created;
  String? joinedCode;

  @override
  Future<T> callServerEndpoint<T>(
    String endpoint,
    String method,
    Map<String, dynamic> args, {
    bool authenticated = true,
  }) async {
    if (endpoint == 'job') {
      authenticatedUsers.add(auth.authInfo!.authUserId);
    }
    final response = switch ((endpoint, method)) {
      ('emailIdp', 'startOtpLogin') => const api.Uuid().v4obj(),
      ('emailIdp', 'verifyOtpLoginCode') => EmailAccountOtpVerificationResult(
        token: 'verified-for-test',
        accountExists: accountExists,
        allowPassword: false,
      ),
      ('emailIdp', 'finishOtpLogin' || 'finishOtpRegistration') => AuthSuccess(
        authStrategy: AuthStrategy.session.name,
        token: 'session-for-test',
        authUserId: signedInUser,
        scopeNames: {},
      ),
      ('job', 'getMyJobs') => _list(args['request'] as api.GetMyJobsRequest),
      ('job', 'createJob') => _create(args['request'] as api.CreateJobRequest),
      ('job', 'getJobDetails') => _details(api.JobRole.contractor),
      ('job', 'getChecklist') => api.ChecklistView(
        jobId: 1,
        items: [_item],
        progress: _progress,
      ),
      ('job', 'joinJob') => _join(args['request'] as api.JoinJobRequest),
      _ => throw StateError('Unexpected call to $endpoint.$method'),
    };
    return response as T;
  }

  api.JobPage _list(api.GetMyJobsRequest request) {
    roleRequests.add(request.role);
    return api.JobPage(items: []);
  }

  api.JobDetails _create(api.CreateJobRequest request) {
    created = request;
    return _details(api.JobRole.contractor);
  }

  api.JobDetails _join(api.JoinJobRequest request) {
    joinedCode = request.code;
    if (auth.authInfo!.authUserId == signedInUser) {
      throw api.SiteProofException(
        code: api.SiteProofErrorCode.alreadyJobOwner,
        message: 'Open this job from your contractor dashboard.',
      );
    }
    return _details(api.JobRole.worker);
  }

  api.JobProgress get _progress =>
      api.JobProgress(approvedItems: 0, totalItems: 1, percent: 0);

  api.ChecklistItemView get _item => api.ChecklistItemView(
    id: 2,
    position: 0,
    title: created!.checklistTitles.single,
    isComplete: false,
  );

  api.JobDetails _details(api.JobRole role) => api.JobDetails(
    job: api.JobSummary(
      id: 1,
      title: created!.title,
      siteDescription: created!.siteDescription,
      role: role,
      createdAt: DateTime.utc(2026),
      progress: _progress,
      pendingReviewCount: 0,
    ),
    latitude: created!.latitude,
    longitude: created!.longitude,
    radiusMeters: created!.radiusMeters,
    joinCode: role == api.JobRole.contractor ? joinCode : null,
    items: [_item],
  );
}

class _AuthStorage implements ClientAuthSuccessStorage {
  AuthSuccess? _value;

  @override
  Future<AuthSuccess?> get() async => _value;

  @override
  Future<void> set(AuthSuccess? value) async => _value = value;
}
