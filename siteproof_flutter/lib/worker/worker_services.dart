import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image/image.dart' as image;

import '../features/contractor/contractor_repository.dart' as contractor;
import '../features/contractor/contractor_state.dart';
import 'worker_models.dart';

abstract interface class WorkerRepository {
  Future<WorkerJob> join(String code);
  Future<void> submit(
    WorkerJob job,
    ChecklistItem item,
    EvidencePhoto photo,
    EvidenceLocation location,
  );
}

final workerRepositoryProvider = Provider.family<WorkerRepository, bool>(
  (ref, demo) => demo
      ? DemoWorkerRepository(
          ref.watch(demoRepositoryProvider),
          onSaved: () => ref.invalidate(contractorJobsProvider),
        )
      : const UnavailableWorkerRepository(),
  dependencies: [contractorJobsProvider],
);

class UnavailableWorkerRepository implements WorkerRepository {
  const UnavailableWorkerRepository();

  @override
  Future<WorkerJob> join(String code) async {
    throw const WorkerFailure('Job joining is unavailable on this server.');
  }

  @override
  Future<void> submit(
    WorkerJob job,
    ChecklistItem item,
    EvidencePhoto photo,
    EvidenceLocation location,
  ) async {
    throw const WorkerFailure(
      'Evidence submission is unavailable on this server.',
    );
  }
}

class DemoWorkerRepository implements WorkerRepository {
  const DemoWorkerRepository(this._repository, {required this.onSaved});

  static const code = contractor.FixtureContractorRepository.sampleJoinCode;
  final contractor.FixtureContractorRepository _repository;
  final VoidCallback onSaved;

  @override
  Future<WorkerJob> join(String code) async {
    final normalized = code.trim().toUpperCase();
    final job = _repository.findByCode(
      normalized == 'SITE42' ? DemoWorkerRepository.code : normalized,
    );
    if (job == null) {
      throw const WorkerFailure('That code did not match a demo job.');
    }
    return WorkerJob(
      id: job.id,
      title: job.site.title,
      site: job.site.description,
      items: [
        for (final item in job.checklist) ChecklistItem(item.id, item.title),
      ],
    );
  }

  @override
  Future<void> submit(
    WorkerJob job,
    ChecklistItem item,
    EvidencePhoto photo,
    EvidenceLocation location,
  ) async {
    try {
      _repository.saveDemoEvidence(
        jobId: job.id,
        itemId: item.id,
        jpeg: photo.jpeg,
        location: (
          latitude: location.latitude,
          longitude: location.longitude,
          accuracy: location.accuracy,
          recordedAt: location.recordedAt,
        ),
      );
    } on contractor.ContractorFailure catch (error) {
      throw WorkerFailure(error.message);
    }
    onSaved();
  }
}

final evidenceLocationProvider = Provider<Future<EvidenceLocation> Function()>(
  (ref) => readEvidenceLocation,
);

Future<EvidenceLocation> readEvidenceLocation() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const WorkerFailure('Turn on location services and try again.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.unableToDetermine) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const WorkerFailure(
        'Allow location access in your device or browser settings.',
      );
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw const WorkerFailure('Allow location access to attach coordinates.');
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
    if (!position.latitude.isFinite ||
        position.latitude.abs() > 90 ||
        !position.longitude.isFinite ||
        position.longitude.abs() > 180 ||
        !position.accuracy.isFinite ||
        position.accuracy <= 0) {
      throw const WorkerFailure(
        'The device returned an invalid location. Try again.',
      );
    }
    return EvidenceLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
      recordedAt: position.timestamp.toUtc(),
    );
  } on TimeoutException {
    throw const WorkerFailure(
      'A location fix took too long. Move to an open area and retry.',
    );
  } on LocationServiceDisabledException {
    throw const WorkerFailure('Turn on location services and try again.');
  } on PermissionDeniedException {
    throw const WorkerFailure('Allow location access to attach coordinates.');
  } on PlatformException {
    throw const WorkerFailure('Location is unavailable on this device.');
  } on UnsupportedError {
    throw const WorkerFailure('Location is unavailable on this device.');
  }
}

const evidenceByteLimit = 512 * 1024;
const maxCaptureBytes = 24 * 1024 * 1024;

Future<Uint8List> prepareEvidenceJpeg(Uint8List bytes) async {
  if (bytes.isEmpty || bytes.length > maxCaptureBytes) {
    throw const WorkerFailure(
      'This photo is empty or too large. Take another photo.',
    );
  }
  final jpeg = await compute(_compressJpeg, bytes);
  if (jpeg == null) {
    throw const WorkerFailure(
      'The photo could not be prepared. Take another photo.',
    );
  }
  return jpeg;
}

Uint8List? _compressJpeg(Uint8List bytes) {
  try {
    final decoded = image.decodeImage(bytes);
    if (decoded == null) return null;
    final oriented = image.bakeOrientation(decoded);
    for (final edge in [1600, 1200, 900, 640]) {
      final longest = oriented.width > oriented.height
          ? oriented.width
          : oriented.height;
      final resized = longest <= edge
          ? oriented
          : image.copyResize(
              oriented,
              width: oriented.width >= oriented.height ? edge : null,
              height: oriented.width < oriented.height ? edge : null,
              interpolation: image.Interpolation.average,
            );
      // A fresh pixel buffer removes EXIF and other input metadata.
      final clean = image.Image(
        width: resized.width,
        height: resized.height,
        numChannels: 3,
      );
      image.compositeImage(clean, resized);
      for (final quality in [85, 72, 60]) {
        final result = image.encodeJpg(clean, quality: quality);
        if (result.length <= evidenceByteLimit) return result;
      }
    }
  } on Exception {
    return null;
  }
  return null;
}
