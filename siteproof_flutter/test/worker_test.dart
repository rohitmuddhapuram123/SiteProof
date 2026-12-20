import 'dart:async';

// Match the Material widgets in the Serverpod authentication UI.
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image/image.dart' as image;
import 'package:siteproof/worker/worker_models.dart';
import 'package:siteproof/worker/worker_screen.dart';
import 'package:siteproof/worker/worker_services.dart';
import 'package:siteproof_client/siteproof_client.dart' as api;

void main() {
  test(
    'arrival ignores a cached outside fix and uses a fresh GPS reading',
    () async {
      final originalPlatform = GeolocatorPlatform.instance;
      final originalTarget = debugDefaultTargetPlatformOverride;
      final platform = _ArrivalGeolocator();
      GeolocatorPlatform.instance = platform;
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() {
        GeolocatorPlatform.instance = originalPlatform;
        debugDefaultTargetPlatformOverride = originalTarget;
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final location = await container.read(arrivalLocationProvider)(50);

      expect(platform.settings!.accuracy, LocationAccuracy.high);
      if (kIsWeb) {
        expect((platform.settings! as WebSettings).maximumAge, Duration.zero);
      } else {
        expect(
          (platform.settings! as AndroidSettings).maxUpdateAge,
          Duration.zero,
        );
      }
      expect(location.latitude, 17);
      expect(location.longitude, _longitude25MetresEast);
    },
  );

  testWidgets(
    'accuracy below the required quality times out after 20 seconds',
    (
      tester,
    ) async {
      final original = GeolocatorPlatform.instance;
      final positions = StreamController<Position>.broadcast();
      final platform = _ArrivalGeolocator(positions.stream);
      GeolocatorPlatform.instance = platform;
      addTearDown(() {
        GeolocatorPlatform.instance = original;
        return positions.close();
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);
      Object? failure;
      final result = container
          .read(arrivalLocationProvider)(25)
          .then<void>(
            (_) => fail('Approximate location must not unlock arrival.'),
            onError: (Object error) {
              failure = error;
            },
          );
      await tester.pump();
      expect(positions.hasListener, isTrue);
      positions.add(
        platform.position(78, DateTime.now().toUtc(), accuracy: 29),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 19));
      expect(failure, isNull);
      expect(positions.hasListener, isTrue);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(failure, isA<WorkerFailure>());
      await result;
      final message = (failure as WorkerFailure).message;
      expect(message, contains('GPS accuracy is ±29 m'));
      expect(message, contains('±25 m'));
      expect(positions.hasListener, isFalse);
    },
  );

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

  testWidgets('worker gets directions and must verify arrival before capture', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 1, 1);
    final photo = EvidencePhoto(
      jpeg: image.encodeJpg(image.Image(width: 30, height: 30)),
      capturedAt: now,
    );
    var arrivalAttempts = 0;
    var evidenceLocationAttempts = 0;
    Uri? directions;
    final endpoint = _WorkerEndpoint();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          liveWorkerRepositoryProvider.overrideWithValue(
            ServerpodWorkerRepository(endpoint),
          ),
          workerMapsLauncherProvider.overrideWithValue((url) async {
            directions = url;
            return true;
          }),
          evidenceCaptureProvider.overrideWithValue((_) async => photo),
          arrivalLocationProvider.overrideWithValue((_) async {
            final attempt = ++arrivalAttempts;
            if (attempt == 1) {
              throw const WorkerFailure('Location access was denied.');
            }
            return EvidenceLocation(
              latitude: attempt == 3 ? 17.01798 : 17,
              longitude: attempt == 4 ? _longitude25MetresEast : 78,
              accuracy: attempt == 2 ? 42 : 12,
              recordedAt: now,
            );
          }),
          evidenceLocationProvider.overrideWithValue(() async {
            if (++evidenceLocationAttempts == 1) {
              throw const WorkerFailure('Location access was denied.');
            }
            return EvidenceLocation(
              latitude: 17,
              longitude: _longitude25MetresEast,
              accuracy: 12,
              recordedAt: now,
            );
          }),
        ],
        child: const MaterialApp(
          home: Scaffold(body: WorkerScreen()),
        ),
      ),
    );

    final code = find.byKey(const Key('worker_job_code'));
    final join = find.byKey(const Key('worker_join'));
    await tester.enterText(code, 'WRONG');
    await tester.tap(join);
    await tester.pumpAndSettle();
    expect(
      find.text('Enter the eight-character code from your contractor.'),
      findsOneWidget,
    );
    expect(endpoint.joinedCode, isNull);

    await tester.enterText(code, '  abc234xy  ');
    await tester.tap(join);
    await tester.pumpAndSettle();
    expect(endpoint.joinedCode, 'ABC234XY');
    expect(find.text('Gate job'), findsOneWidget);
    expect(
      find.text('Inspect the latch at the service entrance.'),
      findsOneWidget,
    );
    expect(find.text('0 of 2 items approved'), findsOneWidget);
    expect(find.text('Inspect the latch'), findsOneWidget);

    await tester.tap(find.text('Get location on Google Maps'));
    await tester.pumpAndSettle();
    expect(directions?.host, 'www.google.com');
    expect(directions?.path, '/maps/dir/');
    expect(directions?.queryParameters, {
      'api': '1',
      'destination': '17.0,78.0',
      'dir_action': 'navigate',
    });

    final task = find.widgetWithText(ListTile, 'Photograph the gate');
    final arrival = find.text("I've reached the destination");
    for (final reason in [
      'Location access was denied.',
      'GPS accuracy is ±42 m',
      'about 2000 m from the assigned pin',
    ]) {
      await tester.ensureVisible(arrival);
      await tester.tap(arrival);
      await tester.pumpAndSettle();
      expect(find.textContaining(reason), findsOneWidget);
      expect(tester.widget<ListTile>(task).onTap, isNull);
      expect(find.text('Open camera'), findsNothing);
    }
    await tester.tap(arrival);
    await tester.pumpAndSettle();
    expect(find.textContaining('Arrival confirmed'), findsOneWidget);
    expect(tester.widget<ListTile>(task).onTap, isNotNull);
    await tester.ensureVisible(task);
    await tester.tap(task);
    await tester.pumpAndSettle();

    final submit = find.ancestor(
      of: find.text('Upload evidence'),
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
    expect(find.text('Location attached · accuracy ±12 m'), findsOneWidget);
    await tester.ensureVisible(submit);
    expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);

    final retake = find.text('Retake photo');
    await tester.ensureVisible(retake);
    await tester.tap(retake);
    await tester.pumpAndSettle();
    expect(find.text('Location attached · accuracy ±12 m'), findsNothing);
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
  });
}

// At latitude 17°, this longitude is approximately 25 m east of 78°.
const _longitude25MetresEast = 78.0002351;

class _ArrivalGeolocator extends GeolocatorPlatform {
  _ArrivalGeolocator([this.positions]);

  final Stream<Position>? positions;
  LocationSettings? settings;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Stream<Position> getPositionStream({
    LocationSettings? locationSettings,
  }) {
    settings = locationSettings;
    if (positions case final stream?) return stream;
    final now = DateTime.now().toUtc();
    return Stream.fromIterable([
      position(78.001, now.subtract(const Duration(seconds: 3))),
      position(78.02, now, accuracy: 2000),
      position(_longitude25MetresEast, now),
    ]);
  }

  Position position(
    double longitude,
    DateTime timestamp, {
    double accuracy = 12,
  }) => Position(
    longitude: longitude,
    latitude: 17,
    timestamp: timestamp,
    accuracy: accuracy,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}

class _WorkerEndpoint implements api.EndpointJob {
  String? joinedCode;

  @override
  Future<api.JobDetails> joinJob(api.JoinJobRequest request) async {
    joinedCode = request.code;
    return api.JobDetails(
      job: api.JobSummary(
        id: 1,
        title: 'Gate job',
        siteDescription: 'Inspect the latch at the service entrance.',
        role: api.JobRole.worker,
        createdAt: DateTime.utc(2026, 1, 1),
        progress: api.JobProgress(approvedItems: 0, totalItems: 2, percent: 0),
        pendingReviewCount: 0,
      ),
      latitude: 17,
      longitude: 78,
      radiusMeters: 50,
      items: [
        api.ChecklistItemView(
          id: 3,
          title: 'Inspect the latch',
          position: 1,
          isComplete: false,
        ),
        api.ChecklistItemView(
          id: 2,
          title: 'Photograph the gate',
          position: 0,
          isComplete: false,
        ),
      ],
    );
  }

  @override
  Future<api.JobPage> getMyJobs(api.GetMyJobsRequest request) async =>
      api.JobPage(items: []);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
