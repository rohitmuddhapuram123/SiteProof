import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image/image.dart' as image;
import 'package:siteproof_client/siteproof_client.dart' as api;
import 'package:url_launcher/url_launcher.dart';

import '../client.dart';
import '../location/fresh_location.dart';
import 'worker_models.dart';

abstract interface class LiveWorkerRepository {
  Future<WorkerJob> join(String code);
  Future<List<WorkerJob>> listJoined();
  Future<WorkerJob> getJob(String id);
}

final liveWorkerRepositoryProvider = Provider<LiveWorkerRepository>(
  (ref) => ServerpodWorkerRepository(client.job),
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
    if (!validCoordinates(details.latitude, details.longitude)) {
      throw const WorkerFailure(
        'The assigned site coordinates are invalid. Ask your contractor to check the site location.',
      );
    }
    final ordered = [...items]
      ..sort((a, b) => a.position.compareTo(b.position));
    return WorkerJob(
      id: details.job.id.toString(),
      title: details.job.title,
      site: details.job.siteDescription,
      siteLocation: (
        latitude: details.latitude,
        longitude: details.longitude,
        radiusMeters: details.radiusMeters,
      ),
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

final workerMapsLauncherProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (url) => launchUrl(url, mode: LaunchMode.externalApplication),
);

// Google Maps uses the device location for directions when origin is omitted.
Uri workerDirectionsUrl(WorkerSite site) =>
    Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${site.latitude},${site.longitude}',
      'dir_action': 'navigate',
    });

int workerGpsAccuracyLimit(int radiusMeters) => math.min(30, radiusMeters);

void verifyWorkerArrival(WorkerSite site, EvidenceLocation location) {
  final maxAccuracy = workerGpsAccuracyLimit(site.radiusMeters);
  if (!location.accuracy.isFinite || location.accuracy <= 0) {
    throw const WorkerFailure(
      'GPS did not report a usable accuracy. Try again.',
    );
  }
  if (location.accuracy > maxAccuracy) {
    throw WorkerFailure(
      'GPS accuracy is ±${location.accuracy.ceil()} m. Move to an open area and retry for ±$maxAccuracy m or better.',
    );
  }

  // Match EvidenceValidation's distance formula and inclusive radius check.
  double radians(double degrees) => degrees * math.pi / 180;
  final latitudeTerm = math.sin(radians(location.latitude - site.latitude) / 2);
  final longitudeTerm = math.sin(
    radians(location.longitude - site.longitude) / 2,
  );
  final a =
      latitudeTerm * latitudeTerm +
      math.cos(radians(site.latitude)) *
          math.cos(radians(location.latitude)) *
          longitudeTerm *
          longitudeTerm;
  const earthRadiusMeters = 6371008.8;
  final distance = 2 * earthRadiusMeters * math.asin(math.sqrt(a.clamp(0, 1)));
  if (distance > site.radiusMeters) {
    throw WorkerFailure(
      'You are about ${distance.ceil()} m from the assigned pin. Move within ${site.radiusMeters} m and try again. If the pin looks wrong, ask your contractor to confirm it.',
    );
  }
}

/// Holds a single capture's upload ticket in memory through retries.
class WorkerUploadAttempt {
  WorkerUploadAttempt({this.stage, this.beforeProofId});

  final api.ProofStage? stage;
  final int? beforeProofId;
  api.UploadTicket? _ticket;
}

final pairedEvidenceEnabledProvider = Provider<bool>(
  (ref) => const bool.fromEnvironment('SITEPROOF_PAIRED_EVIDENCE'),
);

final liveEvidenceRepositoryProvider =
    Provider<ServerpodWorkerEvidenceRepository>(
      (ref) => ServerpodWorkerEvidenceRepository(
        client.evidence,
        allowPairing: ref.watch(pairedEvidenceEnabledProvider),
      ),
    );

class ServerpodWorkerEvidenceRepository {
  const ServerpodWorkerEvidenceRepository(
    this._evidence, {
    this.allowPairing = false,
  });

  final api.EndpointEvidence _evidence;
  final bool allowPairing;

  Future<List<api.ProofView>> listProofs(
    String jobId, {
    bool includeBefore = false,
  }) => _read(() async {
    final proofs = <api.ProofView>[];
    int? cursor;
    do {
      final page = await _evidence.getJobProofs(
        api.GetJobProofsRequest(
          jobId: int.parse(jobId),
          includeBefore: includeBefore && allowPairing ? true : null,
          page: api.PageRequest(beforeId: cursor),
        ),
      );
      proofs.addAll(page.items);
      cursor = page.nextBeforeId;
    } while (cursor != null);
    return proofs;
  });

  Future<api.ProofView?> findOpenBeforeProof(
    String jobId,
    String itemId,
  ) async {
    final proofs = await listProofs(jobId, includeBefore: true);
    final id = int.parse(itemId);
    final itemProofs = proofs.where((proof) => proof.checklistItemId == id);
    final linked = <int>{};
    DateTime? lastRejection;
    for (final proof in itemProofs) {
      if (proof.beforeProofId case final beforeId?) {
        linked.add(beforeId);
        if (proof.status == api.ProofStatus.rejected) {
          final rejectedAt = proof.reviewedAt ?? proof.receivedAt;
          if (lastRejection == null || rejectedAt.isAfter(lastRejection)) {
            lastRejection = rejectedAt;
          }
        }
      }
    }
    // History is ordered newest first. A rejected pair requires a fresh before photo.
    return itemProofs
        .where(
          (proof) =>
              proof.stage == api.ProofStage.before &&
              !linked.contains(proof.id) &&
              (lastRejection == null ||
                  proof.capturedAt.isAfter(lastRejection)),
        )
        .firstOrNull;
  }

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
    if (!allowPairing &&
        (attempt.stage != null || attempt.beforeProofId != null)) {
      throw const WorkerFailure(
        'Paired evidence is unavailable in this build.',
      );
    }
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
              stage: attempt.stage,
              beforeProofId: attempt.beforeProofId,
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
      throw WorkerFailure(
        error.message,
        refreshEvidence:
            attempt.stage == api.ProofStage.after &&
            error.code == api.SiteProofErrorCode.requestConflict,
      );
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

Future<EvidenceLocation> readEvidenceLocation() => _readWorkerLocation();

final arrivalLocationProvider =
    Provider<Future<EvidenceLocation> Function(int)>(
      (ref) =>
          (radiusMeters) => _readWorkerLocation(
            arrivalMaxAccuracy: workerGpsAccuracyLimit(radiusMeters),
          ),
    );

const _locationTimeout = Duration(seconds: 20);

Future<EvidenceLocation> _readWorkerLocation({
  int? arrivalMaxAccuracy,
}) async {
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
    final position = arrivalMaxAccuracy != null
        ? await readFreshLocation(maxAccuracy: arrivalMaxAccuracy)
        : await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: _locationTimeout,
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
  } on LocationFixFailure catch (error) {
    throw WorkerFailure(error.message);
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
