import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../../location/fresh_location.dart';
import 'contractor_repository.dart';
import 'contractor_ui.dart';

class SiteLocation {
  const SiteLocation(this.latitude, this.longitude, {this.accuracy});

  final double latitude;
  final double longitude;
  final double? accuracy;

  static SiteLocation? fromCoordinates(String latitude, String longitude) {
    final lat = double.tryParse(latitude.trim());
    final lng = double.tryParse(longitude.trim());
    if (lat == null || lng == null || !validCoordinates(lat, lng)) {
      return null;
    }
    return SiteLocation(lat, lng);
  }

  static SiteLocation? fromMapsCoordinates(String text) {
    final pair = text.trim().split(',');
    return pair.length == 2 ? fromCoordinates(pair[0], pair[1]) : null;
  }

  String get coordinates =>
      '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';

  Uri get mapsUrl => Uri.https(
    'www.google.com',
    '/maps/search/',
    {'api': '1', 'query': '$latitude,$longitude'},
  );
}

const _mapsHosts = {
  'google.com',
  'www.google.com',
  'maps.google.com',
  'google.co.in',
  'www.google.co.in',
  'maps.google.co.in',
};
final _placeCoordinates = RegExp(r'!3d([^!]+)!4d([^!]+)');

bool _isShortMapsLink(Uri uri) =>
    (uri.host == 'maps.app.goo.gl' && uri.path.length > 1) ||
    (uri.host == 'goo.gl' && uri.path.startsWith('/maps/'));

bool _isHttpsLink(Uri uri) =>
    uri.scheme == 'https' && uri.port == 443 && uri.userInfo.isEmpty;

SiteLocation? _mapsLinkPoint(Uri uri) {
  if (!_isHttpsLink(uri) || !_mapsHosts.contains(uri.host)) return null;
  final segments = uri.pathSegments
      .where((segment) => segment.isNotEmpty)
      .toList();
  if (segments.firstOrNull == 'maps') {
    segments.removeAt(0);
  } else if (!uri.host.startsWith('maps.') || segments.isNotEmpty) {
    return null;
  }
  final parameters = uri.queryParametersAll;
  if (['query_place_id', 'destination_place_id', 'cid', 'ftid'].any(
    parameters.containsKey,
  )) {
    return null;
  }

  // Coordinates in an @ segment describe the map camera, not the pin.
  final action = segments.firstOrNull;
  final values = switch (action) {
    null || 'search' => [...?parameters['query'], ...?parameters['q']],
    'dir' => [...?parameters['destination'], ...?parameters['daddr']],
    _ => const <String>[],
  };
  if (values.isNotEmpty) {
    return values.length == 1
        ? SiteLocation.fromMapsCoordinates(values.single)
        : null;
  }
  if (action == 'search' && segments.length >= 2) {
    return SiteLocation.fromMapsCoordinates(segments[1]);
  }
  if (action == 'dir') {
    final route = segments
        .skip(1)
        .takeWhile(
          (segment) => !segment.startsWith('@') && !segment.startsWith('data='),
        )
        .toList();
    return route.length >= 2
        ? SiteLocation.fromMapsCoordinates(route.last)
        : null;
  }
  if (action != 'place' || segments.length < 2) return null;
  final pins = segments
      .skip(2)
      .where((segment) => segment.startsWith('data='))
      .expand(_placeCoordinates.allMatches)
      .toList();
  if (pins.length == 1) {
    return SiteLocation.fromCoordinates(pins.single[1]!, pins.single[2]!);
  }
  return pins.isEmpty ? SiteLocation.fromMapsCoordinates(segments[1]) : null;
}

Future<SiteLocation> resolveContractorMapsLink(
  String input, {
  http.Client? client,
}) async {
  const unsupported = FormatException(
    'This Google Maps link has no supported pin coordinates. Share a specific pin or paste its coordinates.',
  );
  const shortLinkFallback = FormatException(
    'Open this short link in Google Maps, then paste the full pin link or copy its coordinates.',
  );
  final link = Uri.tryParse(input.trim());
  if (link == null ||
      !_isHttpsLink(link) ||
      (!_mapsHosts.contains(link.host) && !_isShortMapsLink(link))) {
    throw const FormatException(
      'Paste a valid HTTPS Google Maps location link.',
    );
  }
  if (!_isShortMapsLink(link)) {
    return _mapsLinkPoint(link) ?? (throw unsupported);
  }
  if (kIsWeb) throw shortLinkFallback;

  var uri = link;
  final requester = client ?? http.Client();
  try {
    for (var hop = 0; hop < 3; hop++) {
      final request = http.Request('GET', uri)..followRedirects = false;
      final response = await requester
          .send(request)
          .timeout(const Duration(seconds: 3));
      await response.stream.listen(null).cancel();
      final target = response.headers['location'];
      if (response.statusCode < 300 ||
          response.statusCode >= 400 ||
          target == null) {
        break;
      }
      final redirect = Uri.tryParse(target);
      if (redirect == null) break;
      uri = uri.resolveUri(redirect);
      if (!_isHttpsLink(uri)) break;
      if (!_isShortMapsLink(uri)) {
        return _mapsLinkPoint(uri) ?? (throw unsupported);
      }
    }
  } on http.ClientException {
    throw shortLinkFallback;
  } on TimeoutException {
    throw shortLinkFallback;
  } finally {
    if (client == null) requester.close();
  }
  throw shortLinkFallback;
}

final contractorLocationProvider = Provider<Future<SiteLocation> Function()>(
  (ref) => _readCurrentSiteLocation,
);

class _LocationFailure extends ContractorFailure {
  const _LocationFailure(super.message, {this.openSettings});
  final Future<bool> Function()? openSettings;
}

Future<SiteLocation> _readCurrentSiteLocation() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const _LocationFailure(
        'Turn on location services and try again.',
        openSettings: Geolocator.openLocationSettings,
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.unableToDetermine) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const _LocationFailure(
        'Allow location access in your device or browser settings, then retry.',
        openSettings: Geolocator.openAppSettings,
      );
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw const _LocationFailure(
        'Allow location access or choose a remote site.',
      );
    }
    // This fix is a starting point for a pin the contractor explicitly confirms.
    final position = await readFreshLocation();
    return SiteLocation(
      position.latitude,
      position.longitude,
      accuracy: position.accuracy,
    );
  } on LocationFixFailure catch (error) {
    throw _LocationFailure(
      '${error.message} Use “Choose a remote site” to preview and confirm the correct pin.',
    );
  } on PermissionDeniedException {
    throw const _LocationFailure(
      'Allow location access or choose a remote site.',
    );
  } on LocationServiceDisabledException {
    throw const _LocationFailure(
      'Turn on location services and try again.',
      openSettings: Geolocator.openLocationSettings,
    );
  }
}

class ContractorSiteLocationField extends ConsumerStatefulWidget {
  const ContractorSiteLocationField({
    super.key,
    required this.fieldKey,
    required this.enabled,
  });

  final GlobalKey<FormFieldState<SiteLocation>> fieldKey;
  final bool enabled;

  @override
  ConsumerState<ContractorSiteLocationField> createState() =>
      _ContractorSiteLocationFieldState();
}

class _ContractorSiteLocationFieldState
    extends ConsumerState<ContractorSiteLocationField> {
  bool _locating = false;
  String? _error;
  Future<bool> Function()? _settings;

  Future<void> _useCurrentLocation(FormFieldState<SiteLocation> field) async {
    field.didChange(null);
    setState(() {
      _locating = true;
      _error = null;
      _settings = null;
    });
    try {
      final location = await ref.read(contractorLocationProvider)();
      if (mounted && widget.enabled && field.mounted) {
        await _confirmSite(field, location, fromDevice: true);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is ContractorFailure
            ? error.message
            : 'Could not get a location. Try again or choose a remote site.';
        _settings = !kIsWeb && error is _LocationFailure
            ? error.openSettings
            : null;
      });
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _confirmSite(
    FormFieldState<SiteLocation> field,
    SiteLocation? initialLocation, {
    bool fromDevice = false,
  }) async {
    final location = await showDialog<SiteLocation>(
      context: context,
      builder: (_) => _RemoteSiteDialog(
        initialLocation: initialLocation,
        fromDevice: fromDevice,
      ),
    );
    if (location == null || !mounted || !widget.enabled || !field.mounted) {
      return;
    }
    setState(() {
      _error = null;
      _settings = null;
    });
    field.didChange(location);
  }

  Future<void> _openSettings() async {
    try {
      if (await _settings?.call() ?? false) return;
    } catch (_) {
      // Some platforms do not expose a settings shortcut.
    }
    if (mounted) {
      showFeedback(
        context,
        'Open your device settings and allow SiteProof to use location.',
      );
    }
  }

  @override
  Widget build(BuildContext context) => FormField<SiteLocation>(
    key: widget.fieldKey,
    validator: (location) =>
        location == null ? 'Choose the site location.' : null,
    builder: (field) {
      final enabled = widget.enabled && !_locating;
      final location = field.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Heading('Site location'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: enabled ? () => _useCurrentLocation(field) : null,
                icon: const Icon(Icons.my_location),
                label: Text(
                  _locating ? 'Finding location…' : 'Use current location',
                ),
              ),
              OutlinedButton.icon(
                onPressed: enabled
                    ? () => _confirmSite(field, field.value)
                    : null,
                icon: const Icon(Icons.add_location_alt_outlined),
                label: const Text('Choose a remote site'),
              ),
            ],
          ),
          if (location != null) ...[
            const SizedBox(height: 8),
            const Text('Site location selected'),
            MutedText(location.coordinates),
            if (location.accuracy case final accuracy?)
              MutedText('Device location accuracy ±${formatMetres(accuracy)}'),
            TextButton(
              onPressed: enabled
                  ? () => openSiteInMaps(context, location)
                  : null,
              child: const Text('Preview location on Google Maps'),
            ),
          ],
          if (_error case final error?) ...[
            const SizedBox(height: 8),
            FormFeedback(error),
            if (_settings != null)
              TextButton(
                onPressed: enabled ? _openSettings : null,
                child: const Text('Open location settings'),
              ),
          ],
          if (field.errorText case final error?) ...[
            const SizedBox(height: 8),
            FormFeedback(error),
          ],
        ],
      );
    },
  );
}

class _RemoteSiteDialog extends StatefulWidget {
  const _RemoteSiteDialog({this.initialLocation, required this.fromDevice});

  final SiteLocation? initialLocation;
  final bool fromDevice;

  @override
  State<_RemoteSiteDialog> createState() => _RemoteSiteDialogState();
}

class _RemoteSiteDialogState extends State<_RemoteSiteDialog> {
  final _form = GlobalKey<FormState>();
  final _mapsLink = TextEditingController();
  late final _coordinates = TextEditingController(
    text: switch (widget.initialLocation) {
      final location? => '${location.latitude}, ${location.longitude}',
      null => null,
    },
  );
  late final _latitude = TextEditingController(
    text: widget.initialLocation?.latitude.toString(),
  );
  late final _longitude = TextEditingController(
    text: widget.initialLocation?.longitude.toString(),
  );
  bool _advanced = false;
  bool _loadingMapsLink = false;
  String? _loadedMapsLink;
  String? _mapsLinkError;

  SiteLocation? get _point => _advanced
      ? SiteLocation.fromCoordinates(_latitude.text, _longitude.text)
      : SiteLocation.fromMapsCoordinates(_coordinates.text);

  @override
  void dispose() {
    _mapsLink.dispose();
    _coordinates.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  Future<void> _pasteCoordinates() async {
    try {
      final value = await Clipboard.getData(Clipboard.kTextPlain);
      if (!mounted) return;
      if (value?.text case final text?) {
        _clearMapsLink();
        _coordinates.text = text.trim();
      }
    } on PlatformException {
      if (mounted) {
        showFeedback(context, 'Paste the coordinates into the field.');
      }
    }
  }

  void _clearMapsLink() {
    _mapsLink.clear();
    _loadedMapsLink = null;
    if (_mapsLinkError != null) setState(() => _mapsLinkError = null);
  }

  void _fillCoordinates(SiteLocation location, String link) {
    _coordinates.text = '${location.latitude}, ${location.longitude}';
    _latitude.text = location.latitude.toString();
    _longitude.text = location.longitude.toString();
    _loadedMapsLink = link;
  }

  void _mapsLinkChanged(String value) {
    if (_mapsLinkError != null) setState(() => _mapsLinkError = null);
    final link = value.trim();
    final uri = Uri.tryParse(link);
    if (uri == null) return;
    try {
      if (_mapsLinkPoint(uri) case final point?) _fillCoordinates(point, link);
    } on FormatException {
      // Show input errors when the user submits or previews the link.
    }
  }

  Future<bool> _loadMapsLink() async {
    if (_loadingMapsLink) return false;
    final link = _mapsLink.text.trim();
    if (link.isEmpty || link == _loadedMapsLink) return true;
    setState(() {
      _loadingMapsLink = true;
      _mapsLinkError = null;
    });
    try {
      final location = await resolveContractorMapsLink(link);
      if (!mounted || _mapsLink.text.trim() != link) return false;
      _fillCoordinates(location, link);
      return true;
    } on FormatException catch (error) {
      if (mounted && _mapsLink.text.trim() == link) {
        setState(() => _mapsLinkError = error.message);
      }
      return false;
    } finally {
      if (mounted) setState(() => _loadingMapsLink = false);
    }
  }

  Future<SiteLocation?> _confirmedPoint() async {
    if (!await _loadMapsLink() || !mounted || !_form.currentState!.validate()) {
      return null;
    }
    final point = _point;
    final initial = widget.initialLocation;
    if (point != null &&
        point.latitude == initial?.latitude &&
        point.longitude == initial?.longitude) {
      return initial;
    }
    return point;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.fromDevice ? 'Confirm site location' : 'Choose a remote site',
    ),
    scrollable: true,
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.fromDevice) ...[
            if (widget.initialLocation?.accuracy case final accuracy?)
              Text('Device location estimate · ±${formatMetres(accuracy)}'),
            const Text(
              'Preview the pin in Google Maps. If it is off, paste the link or coordinates for the correct pin before confirming.',
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _mapsLink,
            enabled: !_loadingMapsLink,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              labelText: 'Paste Google Maps location link',
              errorText: _mapsLinkError,
            ),
            onChanged: _mapsLinkChanged,
            onSubmitted: (_) => _loadMapsLink(),
          ),
          const SizedBox(height: 12),
          if (_advanced) ...[
            TextFormField(
              controller: _latitude,
              onChanged: (_) => _clearMapsLink(),
              decoration: const InputDecoration(labelText: 'Latitude'),
              keyboardType: const TextInputType.numberWithOptions(
                signed: true,
                decimal: true,
              ),
              validator: (_) =>
                  SiteLocation.fromCoordinates(_latitude.text, '0') == null
                  ? 'Enter a latitude from −90 to 90.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _longitude,
              onChanged: (_) => _clearMapsLink(),
              decoration: const InputDecoration(labelText: 'Longitude'),
              keyboardType: const TextInputType.numberWithOptions(
                signed: true,
                decimal: true,
              ),
              validator: (_) =>
                  SiteLocation.fromCoordinates('0', _longitude.text) == null
                  ? 'Enter a longitude from −180 to 180.'
                  : null,
            ),
          ] else ...[
            if (!widget.fromDevice) ...[
              const Text(
                'Drop a pin in Google Maps, then copy and paste its coordinates.',
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _coordinates,
              onChanged: (_) => _clearMapsLink(),
              decoration: const InputDecoration(
                labelText: 'Google Maps coordinates',
                hintText: '17.3850, 78.4867',
              ),
              validator: (_) =>
                  _point == null ? 'Paste a valid pair of coordinates.' : null,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _pasteCoordinates,
                child: const Text('Paste coordinates'),
              ),
            ),
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() => _advanced = !_advanced),
              child: Text(
                _advanced ? 'Use copied coordinates' : 'Advanced settings',
              ),
            ),
          ),
        ],
      ),
    ),
    actions: [
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextButton(
            onPressed: _loadingMapsLink
                ? null
                : () async {
                    final point = await _confirmedPoint();
                    if (point != null && context.mounted) {
                      await openSiteInMaps(context, point);
                    }
                  },
            child: const Text('Preview location on Google Maps'),
          ),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            spacing: 8,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: _loadingMapsLink
                    ? null
                    : () async {
                        final point = await _confirmedPoint();
                        if (point != null && context.mounted) {
                          Navigator.of(context).pop(point);
                        }
                      },
                child: const Text('Confirm location'),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

Future<void> openSiteInMaps(BuildContext context, SiteLocation location) async {
  try {
    if (await launchUrl(
      location.mapsUrl,
      mode: LaunchMode.externalApplication,
    )) {
      return;
    }
  } catch (_) {
    // The platform or embedded preview may block opening another app.
  }
  if (context.mounted) showFeedback(context, 'Could not open Google Maps.');
}
