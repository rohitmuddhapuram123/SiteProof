import 'dart:async';

import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:siteproof/features/contractor/contractor_site_location.dart';
import 'package:siteproof/features/contractor/contractor_ui.dart';
import 'package:siteproof/screens/welcome_screen.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

void main() {
  test('reads exact pins and destinations from supported Maps URLs', () async {
    for (final link in [
      'https://www.google.com/maps/search/?api=1&query=17.123456789%2C-78.25',
      'https://maps.google.com/?q=17.123456789,-78.25',
      'https://www.google.co.in/maps/search/17.123456789,-78.25',
      'https://www.google.com/maps/place/17.123456789,-78.25/@18,79,12z',
      'https://www.google.com/maps/place/Site/@18,79,12z/data=!3d17.123456789!4d-78.25',
      'https://www.google.com/maps/dir/?api=1&origin=18,79&destination=17.123456789,-78.25',
      'https://www.google.com/maps/dir/18,79/17.123456789,-78.25/@18,79,12z',
    ]) {
      final point = await resolveContractorMapsLink(link);
      expect(point.latitude, 17.123456789, reason: link);
      expect(point.longitude, -78.25, reason: link);
    }
  });

  test('rejects map viewports, ambiguous pins and non-Maps URLs', () async {
    for (final link in [
      'https://www.google.com/maps/@17.5,78.4,12z',
      'https://www.google.com/maps/search/?query=Site',
      'https://www.google.com/maps/search/?query=17,78&query_place_id=other',
      'https://www.google.com/maps/place/Site/data=!3d17!4d78!3d18!4d79',
      'https://www.google.com/maps/search/?query=91,78',
      'https://www.google.com.example.com/maps/?q=17,78',
      'https://www.google.com:8080/maps/?q=17,78',
      'http://www.google.com/maps/?q=17,78',
    ]) {
      await expectLater(
        resolveContractorMapsLink(link),
        throwsFormatException,
        reason: link,
      );
    }
  });

  test('short links only follow redirects within the Maps allowlist', () async {
    final requests = <Uri>[];
    final client = MockClient((request) async {
      expect(request.followRedirects, isFalse);
      requests.add(request.url);
      final target = request.url.path == '/blocked'
          ? 'https://example.com/maps?q=17,78'
          : 'https://www.google.com/maps?q=17.123456789,-78.25';
      return http.Response('', 302, headers: {'location': target});
    });
    addTearDown(client.close);
    if (kIsWeb) {
      await expectLater(
        resolveContractorMapsLink(
          'https://maps.app.goo.gl/site',
          client: client,
        ),
        throwsFormatException,
      );
      expect(requests, isEmpty);
      return;
    }
    for (final shortLink in [
      'https://maps.app.goo.gl/site',
      'https://goo.gl/maps/site',
    ]) {
      final point = await resolveContractorMapsLink(shortLink, client: client);
      expect(point.latitude, 17.123456789);
      expect(point.longitude, -78.25);
    }
    await expectLater(
      resolveContractorMapsLink(
        'https://maps.app.goo.gl/blocked',
        client: client,
      ),
      throwsFormatException,
    );
    expect(requests.map((url) => url.host), [
      'maps.app.goo.gl',
      'goo.gl',
      'maps.app.goo.gl',
    ]);
  });

  testWidgets('Maps link fills the location but only confirmation selects it', (
    tester,
  ) async {
    final originalLauncher = UrlLauncherPlatform.instance;
    final launcher = _MapsLauncher();
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = originalLauncher);
    final siteKey = GlobalKey<FormFieldState<SiteLocation>>();
    await _showLocation(tester, siteKey);
    await tester.tap(find.text('Choose a remote site'));
    await tester.pumpAndSettle();

    final link = find.widgetWithText(
      TextField,
      'Paste Google Maps location link',
    );
    final preview = find.text('Preview location on Google Maps');
    await tester.enterText(link, 'https://www.google.com/maps/@17,78,12z');
    await tester.ensureVisible(preview);
    await tester.tap(preview);
    await tester.pumpAndSettle();
    expect(find.textContaining('no supported pin coordinates'), findsOneWidget);
    expect(launcher.urls, isEmpty);
    expect(siteKey.currentState!.value, isNull);

    await tester.enterText(
      link,
      'https://www.google.com/maps?q=17.123456789,-78.25',
    );
    final input = find.widgetWithText(TextFormField, 'Google Maps coordinates');
    expect(
      tester.widget<TextFormField>(input).controller!.text,
      '17.123456789, -78.25',
    );
    await tester.ensureVisible(preview);
    await tester.tap(preview);
    await tester.pumpAndSettle();
    expect(
      launcher.urls.single.queryParameters['query'],
      '17.123456789,-78.25',
    );
    expect(siteKey.currentState!.value, isNull);
    await tester.tap(find.text('Confirm location'));
    await tester.pumpAndSettle();
    expect(siteKey.currentState!.value!.latitude, 17.123456789);
    expect(siteKey.currentState!.value!.longitude, -78.25);
  });

  test('copied Maps coordinates are required to be finite and in range', () {
    final valid = SiteLocation.fromMapsCoordinates('17.3850, -78.4867')!;
    expect(valid.latitude, 17.385);
    expect(valid.longitude, -78.4867);
    expect(valid.mapsUrl.queryParameters['query'], '17.385,-78.4867');
    for (final invalid in [
      'NaN, 78',
      '91, 78',
      '17, -181',
      '17',
      '17, 78, 2',
    ]) {
      expect(SiteLocation.fromMapsCoordinates(invalid), isNull);
    }
  });

  testWidgets('current location can be selected without typing coordinates', (
    tester,
  ) async {
    final originalPlatform = GeolocatorPlatform.instance;
    final geolocator = _ContractorGeolocator();
    GeolocatorPlatform.instance = geolocator;
    addTearDown(() => GeolocatorPlatform.instance = originalPlatform);
    final siteKey = GlobalKey<FormFieldState<SiteLocation>>();
    await _showLocation(tester, siteKey);
    expect(find.text('Latitude'), findsNothing);

    await tester.tap(find.text('Use current location'));
    await tester.pumpAndSettle();

    expect(geolocator.settings?.accuracy, LocationAccuracy.high);
    expect(siteKey.currentState?.value, isNull);
    expect(find.text('Device location estimate · ±50 m'), findsOneWidget);
    await tester.tap(find.text('Confirm location'));
    await tester.pumpAndSettle();
    expect(siteKey.currentState?.value?.latitude, 17.5123456789);
    expect(siteKey.currentState?.value?.longitude, 78.456789123);
    expect(find.text('Site location selected'), findsOneWidget);
    expect(find.text('Preview location on Google Maps'), findsOneWidget);
    expect(find.text('Device location accuracy ±50 m'), findsOneWidget);
  });

  testWidgets(
    'an approximate fix can be previewed and corrected before it is saved',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.reset);
      final originalLocation = GeolocatorPlatform.instance;
      final originalLauncher = UrlLauncherPlatform.instance;
      final readings = StreamController<Position>.broadcast();
      final location = _ContractorGeolocator(readings.stream);
      final launcher = _MapsLauncher();
      GeolocatorPlatform.instance = location;
      UrlLauncherPlatform.instance = launcher;
      addTearDown(() async {
        GeolocatorPlatform.instance = originalLocation;
        UrlLauncherPlatform.instance = originalLauncher;
        await readings.close();
      });

      final siteKey = GlobalKey<FormFieldState<SiteLocation>>();
      await _showLocation(tester, siteKey);
      await tester.tap(find.text('Use current location'));
      await tester.pump();
      readings.add(location.position(17.49, 2000, DateTime.now().toUtc()));
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('Device location estimate · ±2000 m'), findsOneWidget);
      expect(siteKey.currentState!.value, isNull);

      final input = find.byType(TextFormField);
      final preview = find.text('Preview location on Google Maps');
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pumpAndSettle();
      await tester.enterText(input, '17.49, 181');
      await tester.ensureVisible(preview);
      await tester.pumpAndSettle();
      await tester.tap(preview);
      await tester.pumpAndSettle();
      expect(launcher.urls, isEmpty);

      await tester.enterText(input, '17.49, 78.45');
      await tester.ensureVisible(preview);
      await tester.pumpAndSettle();
      await tester.tap(preview);
      await tester.pumpAndSettle();
      expect(launcher.urls.last.queryParameters['query'], '17.49,78.45');
      expect(siteKey.currentState!.value, isNull);

      await tester.enterText(input, '17.5123456789, 78.456789123');
      await tester.ensureVisible(preview);
      await tester.pumpAndSettle();
      await tester.tap(preview);
      await tester.pumpAndSettle();
      expect(
        launcher.urls.last.queryParameters['query'],
        '17.5123456789,78.456789123',
      );
      expect(siteKey.currentState!.value, isNull);
      await tester.tap(find.text('Confirm location'));
      await tester.pumpAndSettle();
      expect(siteKey.currentState!.value!.latitude, 17.5123456789);
      expect(siteKey.currentState!.value!.longitude, 78.456789123);
    },
  );

  testWidgets(
    'remote site uses pasted coordinates and keeps manual input under Advanced',
    (tester) async {
      final siteKey = GlobalKey<FormFieldState<SiteLocation>>();
      await _showLocation(tester, siteKey);
      await tester.tap(find.text('Choose a remote site'));
      await tester.pumpAndSettle();
      expect(find.text('Latitude'), findsNothing);

      await tester.tap(find.text('Advanced settings'));
      await tester.pumpAndSettle();
      expect(find.text('Latitude'), findsOneWidget);
      expect(find.text('Longitude'), findsOneWidget);
      await tester.tap(find.text('Use copied coordinates'));
      await tester.pumpAndSettle();

      final input = find.byType(TextFormField);
      await tester.enterText(input, '17.385, 181');
      await tester.tap(find.text('Confirm location'));
      await tester.pumpAndSettle();
      expect(siteKey.currentState?.value, isNull);
      expect(find.text('Paste a valid pair of coordinates.'), findsOneWidget);

      await tester.enterText(input, '17.385012345, 78.486712345');
      await tester.tap(find.text('Confirm location'));
      await tester.pumpAndSettle();
      expect(siteKey.currentState?.value?.longitude, 78.486712345);
      expect(find.text('Site location selected'), findsOneWidget);
      await tester.tap(find.text('Choose a remote site'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm location'));
      await tester.pumpAndSettle();
      expect(siteKey.currentState?.value?.latitude, 17.385012345);
      expect(siteKey.currentState?.value?.longitude, 78.486712345);
    },
  );

  testWidgets('signed-out welcome offers one sign-in action and no job entry', (
    tester,
  ) async {
    var selected = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: contractorTheme(),
        home: WelcomeScreen(onSignIn: () => selected = true),
      ),
    );
    expect(find.text('Contractor'), findsNothing);
    expect(find.text('Worker'), findsNothing);
    expect(find.text('Development demo'), findsNothing);
    final signIn = find.text('Sign in with email');
    expect(signIn, findsOneWidget);
    await tester.tap(signIn);
    expect(selected, isTrue);
  });
}

Future<void> _showLocation(
  WidgetTester tester,
  GlobalKey<FormFieldState<SiteLocation>> key,
) => tester.pumpWidget(
  ProviderScope(
    child: MaterialApp(
      theme: contractorTheme(),
      home: Scaffold(
        body: ContractorSiteLocationField(fieldKey: key, enabled: true),
      ),
    ),
  ),
);

class _ContractorGeolocator extends GeolocatorPlatform {
  _ContractorGeolocator([this.readings]);

  final Stream<Position>? readings;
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
    return readings ?? _siteReadings();
  }

  Stream<Position> _siteReadings() async* {
    final now = DateTime.now().toUtc();
    yield position(17.49, 5, now.subtract(const Duration(seconds: 3)));
    yield position(double.nan, 5, now);
    yield position(17.5123456789, 50, now);
  }

  Position position(double latitude, double accuracy, DateTime timestamp) =>
      Position(
        latitude: latitude,
        longitude: 78.456789123,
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

class _MapsLauncher extends UrlLauncherPlatform {
  final urls = <Uri>[];

  @override
  Null get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    urls.add(Uri.parse(url));
    return true;
  }
}
