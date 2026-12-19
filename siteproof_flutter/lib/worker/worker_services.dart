import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image/image.dart' as image;
import 'package:siteproof_client/siteproof_client.dart' as api;

import '../client.dart';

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

abstract interface class LiveWorkerRepository implements WorkerRepository {
  Future<List<WorkerJob>> listJoined();
  Future<WorkerJob> getJob(String id);
}

final liveWorkerRepositoryProvider = Provider<LiveWorkerRepository>(
  (ref) => ServerpodWorkerRepository(client.job),
);

final workerRepositoryProvider = Provider.family<WorkerRepository, bool>(
  (ref, demo) => demo
      ? DemoWorkerRepository(
          ref.watch(demoRepositoryProvider),
          onSaved: () => ref.invalidate(contractorJobsProvider),
        )
      : ref.watch(liveWorkerRepositoryProvider),
  dependencies: [contractorJobsProvider],
);

class ServerpodWorkerRepository implements LiveWorkerRepository {
  const ServerpodWorkerRepository(this._job);

  final api.EndpointJob _job;
  static final _joinCodePattern = RegExp(
    r'^[23456789ABCDEFGHJKLMNPQRSTUVWXYZ]{8}$',
  );

  static bool isLiveJobCode(String code) =>
      _joinCodePattern.hasMatch(code.trim().toUpperCase());

  @override
  Future<WorkerJob> join(String code) async {
    final normalized = code.trim().toUpperCase();
    if (!isLiveJobCode(normalized)) {
      throw const WorkerFailure(
        'Enter the eight-character code from your contractor.',
      );
    }
    return _call(() async {
      final details = await _job.joinJob(api.JoinJobRequest(code: normalized));
      return _details(details, details.items);
    });
  }

  @override
  Future<List<WorkerJob>> listJoined() => _call(() async {
    final jobs = <WorkerJob>[];
    int? cursor;
    do {
      final page = await _job.getMyJobs(
        api.GetMyJobsRequest(
          role: api.JobRole.worker,
          page: api.PageRequest(beforeId: cursor),
        ),
      );
      jobs.addAll(
        page.items.map(
          (job) => WorkerJob(
            id: job.id.toString(),
            title: job.title,
            site: job.siteDescription,
            items: const [],
            approvedCount: job.progress.approvedItems,
            itemCount: job.progress.totalItems,
          ),
        ),
      );
      cursor = page.nextBeforeId;
    } while (cursor != null);
    return jobs;
  });

  @override
  Future<WorkerJob> getJob(String id) => _call(() async {
    final request = api.JobIdRequest(jobId: int.parse(id));
    final details = await _job.getJobDetails(request);
    if (details.job.role != api.JobRole.worker) {
      throw const WorkerFailure(
        'This job is unavailable to your worker account.',
      );
    }
    final checklist = await _job.getChecklist(request);
    return _details(details, checklist.items);
  });

  static WorkerJob _details(
    api.JobDetails details,
    List<api.ChecklistItemView> items,
  ) {
    final ordered = [...items]
      ..sort((a, b) => a.position.compareTo(b.position));
    return WorkerJob(
      id: details.job.id.toString(),
      title: details.job.title,
      site: details.job.siteDescription,
      radiusMeters: details.radiusMeters,
      items: [
        for (final item in ordered)
          ChecklistItem(
            item.id.toString(),
            item.title,
            isComplete: item.isComplete,
          ),
      ],
      approvedCount: ordered.where((item) => item.isComplete).length,
      itemCount: ordered.length,
    );
  }

  @override
  Future<void> submit(
    WorkerJob job,
    ChecklistItem item,
    EvidencePhoto photo,
    EvidenceLocation location,
  ) async => throw const WorkerFailure('Live evidence upload is unavailable.');

  static Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on api.SiteProofException catch (error) {
      throw WorkerFailure(switch (error.code) {
        api.SiteProofErrorCode.alreadyJobOwner =>
          'Sign in with a different account to join this job as a worker.',
        api.SiteProofErrorCode.notFoundOrForbidden =>
          'This job is unavailable to your worker account.',
        _ => error.message,
      });
    } on api.ServerpodClientUnauthorized {
      throw const WorkerFailure('Your session expired. Sign in again.');
    } on api.ServerpodClientException {
      throw const WorkerFailure('The server could not be reached. Try again.');
    }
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
      if (ServerpodWorkerRepository.isLiveJobCode(normalized)) {
        throw const WorkerFailure(
          'Use Live worker from the welcome screen to join a live contractor job.',
        );
      }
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

/// Holds a single capture's upload ticket in memory through retries.
class WorkerUploadAttempt {
  api.UploadTicket? _ticket;
}

final liveEvidenceRepositoryProvider =
    Provider<ServerpodWorkerEvidenceRepository>(
      (ref) => ServerpodWorkerEvidenceRepository(client.evidence),
    );

class ServerpodWorkerEvidenceRepository {
  const ServerpodWorkerEvidenceRepository(this._evidence);

  final api.EndpointEvidence _evidence;

  Future<List<api.ProofView>> listProofs(String jobId) => _read(() async {
    final proofs = <api.ProofView>[];
    int? cursor;
    do {
      final page = await _evidence.getJobProofs(
        api.GetJobProofsRequest(
          jobId: int.parse(jobId),
          page: api.PageRequest(beforeId: cursor),
        ),
      );
      proofs.addAll(page.items);
      cursor = page.nextBeforeId;
    } while (cursor != null);
    return proofs;
  });

  Future<api.ProofPhotoUrl> getPhoto(int proofId) => _read(
    () => _evidence.getProofPhotoUrl(api.ProofIdRequest(proofId: proofId)),
  );

  static Future<T> _read<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on api.SiteProofException catch (error) {
      throw WorkerFailure(error.message);
    } on api.ServerpodClientUnauthorized {
      throw const WorkerFailure('Your session expired. Sign in again.');
    } on api.ServerpodClientException {
      throw const WorkerFailure('The server could not be reached. Retry.');
    }
  }

  Future<api.ProofView> submit(
    WorkerUploadAttempt attempt,
    ChecklistItem item,
    EvidencePhoto photo,
    EvidenceLocation location,
  ) async {
    final itemId = int.parse(item.id);
    try {
      final previous = attempt._ticket;
      if (previous != null) {
        try {
          return await _finish(previous, photo, location);
        } on api.SiteProofException catch (error) {
          if (error.code != api.SiteProofErrorCode.uploadIncomplete) rethrow;
        }
      }

      final active =
          previous ??
          await _evidence.prepareUpload(
            api.PrepareUploadRequest(
              checklistItemId: itemId,
              contentType: 'image/jpeg',
              byteCount: photo.jpeg.lengthInBytes,
            ),
          );
      attempt._ticket = active;
      try {
        await api.FileUploader(
          active.uploadDescription,
        ).uploadByteData(ByteData.sublistView(photo.jpeg));
      } on Exception {
        // The server can still confirm an upload with a lost transfer response.
      }
      return await _finish(active, photo, location);
    } on api.SiteProofException catch (error) {
      if (error.code == api.SiteProofErrorCode.uploadExpired ||
          error.code == api.SiteProofErrorCode.invalidPhoto) {
        attempt._ticket = null;
      }
      throw WorkerFailure(error.message);
    } on api.ServerpodClientUnauthorized {
      throw const WorkerFailure('Your session expired. Sign in again.');
    } on api.ServerpodClientException {
      throw const WorkerFailure(
        'The server could not be reached. Retry this submission.',
      );
    }
  }

  Future<api.ProofView> _finish(
    api.UploadTicket ticket,
    EvidencePhoto photo,
    EvidenceLocation location,
  ) => _evidence.submitProof(
    api.SubmitProofRequest(
      uploadId: ticket.uploadId,
      latitude: location.latitude,
      longitude: location.longitude,
      accuracyMeters: location.accuracy,
      capturedAt: photo.capturedAt.toUtc(),
      locationReadAt: location.recordedAt.toUtc(),
    ),
  );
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
  } on MissingPluginException {
    throw const WorkerFailure('Location is unavailable on this device.');
  } on PlatformException {
    throw const WorkerFailure('Location is unavailable on this device.');
  } on UnsupportedError {
    throw const WorkerFailure('Location is unavailable on this device.');
  }
}

const evidenceByteLimit = 409600;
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
