import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart'
    show DatabaseRateLimiter, RateLimiterConfig, UserProfile;

import '../generated/protocol.dart';
import '../jobs/job_access.dart';
import 'evidence_validation.dart';

final class EvidenceEndpoint extends Endpoint {
  static const _storageId = 'private';
  static const _uploadLifetime = Duration(minutes: 5);
  static const _photoUrlLifetime = Duration(minutes: 2);
  static const _uploadWindow = Duration(minutes: 10);
  static final _uploadLimiter = DatabaseRateLimiter(
    RateLimiterConfig(
      domain: 'siteproof',
      source: 'prepareUpload',
      maxAttempts: 20,
      timeframe: _uploadWindow,
    ),
  );

  @override
  bool get requireLogin => true;

  Future<UploadTicket> prepareUpload(
    Session session,
    PrepareUploadRequest request,
  ) async {
    final workerId = JobAccess.authenticatedUserId(session);
    if (request.checklistItemId < 1 ||
        request.contentType != EvidenceValidation.contentType ||
        request.byteCount < 1 ||
        request.byteCount > EvidenceValidation.maxBytes) {
      throw EvidenceValidation.invalidInput(
        'Select a checklist item and a JPEG between 1 and 409600 bytes.',
      );
    }
    final job = await _jobForItem(session, request.checklistItemId);
    await _requireWorker(session, job, workerId);
    final beforeProofId = request.beforeProofId;
    if (request.stage == ProofStage.after
        ? beforeProofId == null || beforeProofId < 1
        : beforeProofId != null) {
      throw EvidenceValidation.invalidInput(
        'An after photo requires a positive before proof ID. '
        'Leave this ID empty for other photos.',
      );
    }
    if (beforeProofId != null) {
      await _requireBeforeProof(
        session,
        beforeProofId,
        request.checklistItemId,
        workerId,
      );
      if (await _findByBeforeProof(session, beforeProofId) != null) {
        throw _pairConflict();
      }
    }
    if (!await _uploadLimiter.tryRecordAttempt(session, key: workerId.uuid)) {
      throw SiteProofException(
        code: SiteProofErrorCode.rateLimited,
        message: 'Too many upload requests. Wait before trying again.',
        retryAfterSeconds: _uploadWindow.inSeconds,
      );
    }

    final id = const Uuid().v4obj();
    final now = DateTime.now().toUtc();
    final ticket = ProofUpload(
      id: id,
      checklistItemId: request.checklistItemId,
      workerUserId: workerId,
      storagePath: 'proofs/${id.uuid}.jpg',
      contentType: EvidenceValidation.contentType,
      expectedBytes: request.byteCount,
      createdAt: now,
      expiresAt: now.add(_uploadLifetime),
      stage: request.stage,
      beforeProofId: beforeProofId,
    );
    final description = await _storageCall(
      () => session.storage.createUploadDescription(
        storageId: _storageId,
        path: ticket.storagePath,
        options: UploadOptions(
          expirationDuration: _uploadLifetime,
          maxFileSize: EvidenceValidation.maxBytes,
          contentLength: ticket.expectedBytes,
          preventOverwrite: true,
          metadata: const FileMetadata(
            contentType: EvidenceValidation.contentType,
            cacheControl: 'private, no-store',
          ),
        ),
      ),
    );
    await ProofUpload.db.insertRow(session, ticket);
    return UploadTicket(
      uploadId: id,
      uploadDescription: description,
      expiresAt: ticket.expiresAt,
    );
  }

  /// Browser uploads use the authenticated API instead of a cross-origin PUT.
  Future<void> uploadProofPhoto(
    Session session,
    UuidValue uploadId,
    ByteData jpeg,
  ) async {
    final workerId = JobAccess.authenticatedUserId(session);
    final ticket = await ProofUpload.db.findById(session, uploadId);
    if (ticket == null || ticket.workerUserId != workerId) {
      throw JobAccess.notFoundOrForbidden();
    }
    final job = await _jobForItem(session, ticket.checklistItemId);
    await _requireWorker(session, job, workerId);
    if (!DateTime.now().toUtc().isBefore(ticket.expiresAt)) {
      throw SiteProofException(
        code: SiteProofErrorCode.uploadExpired,
        message: 'This upload ticket expired. Request a fresh one.',
      );
    }
    if (ticket.contentType != EvidenceValidation.contentType ||
        jpeg.lengthInBytes != ticket.expectedBytes ||
        jpeg.lengthInBytes > EvidenceValidation.maxBytes ||
        !EvidenceValidation.isValidJpeg(jpeg)) {
      throw _invalidPhoto();
    }

    await _storageCall(() async {
      try {
        await session.storage.storeFile(
          storageId: _storageId,
          path: ticket.storagePath,
          byteData: jpeg,
          options: const StoreFileOptions(
            preventOverwrite: true,
            metadata: FileMetadata(
              contentType: EvidenceValidation.contentType,
              cacheControl: 'private, no-store',
            ),
          ),
        );
      } on CloudStorageFileAlreadyExistsException {
        // A retry can follow a successful transfer whose response was lost.
        // Only identical bytes may reuse an existing private object.
        await _verifyPhoto(session, ticket);
        final existing = await session.storage.retrieveFile(
          storageId: _storageId,
          path: ticket.storagePath,
        );
        if (existing.lengthInBytes != jpeg.lengthInBytes) {
          throw _invalidPhoto();
        }
        for (var i = 0; i < jpeg.lengthInBytes; i++) {
          if (existing.getUint8(i) != jpeg.getUint8(i)) {
            throw _invalidPhoto();
          }
        }
      }
    });
  }

  Future<ProofView> submitProof(
    Session session,
    SubmitProofRequest request,
  ) async {
    final receivedAt = DateTime.now().toUtc();
    final workerId = JobAccess.authenticatedUserId(session);
    final ticket = await ProofUpload.db.findById(session, request.uploadId);
    if (ticket == null || ticket.workerUserId != workerId) {
      throw JobAccess.notFoundOrForbidden();
    }
    final job = await _jobForItem(session, ticket.checklistItemId);
    await _requireWorker(session, job, workerId);
    final existing = await _findByUpload(session, ticket.id);
    if (existing != null) return _view(session, existing, job.id!);

    final beforeProofId = ticket.beforeProofId;
    if (beforeProofId != null) {
      final linked = await _findByBeforeProof(session, beforeProofId);
      if (linked != null) {
        // A concurrent request may have saved this ticket after the first lookup.
        if (linked.uploadId == ticket.id) {
          return _view(session, linked, job.id!);
        }
        throw _pairConflict();
      }
    }

    if (!receivedAt.isBefore(ticket.expiresAt)) {
      throw SiteProofException(
        code: SiteProofErrorCode.uploadExpired,
        message: 'This upload ticket expired. Request a fresh one.',
      );
    }
    final distance = EvidenceValidation.validateLocation(
      request,
      job,
      receivedAt,
    );
    await _verifyPhoto(session, ticket);

    final candidate = Proof(
      uploadId: ticket.id,
      checklistItemId: ticket.checklistItemId,
      workerUserId: workerId,
      latitude: request.latitude,
      longitude: request.longitude,
      accuracyMeters: request.accuracyMeters,
      capturedAt: request.capturedAt,
      locationReadAt: request.locationReadAt,
      receivedAt: receivedAt,
      distanceMeters: distance,
      status: ProofStatus.pending,
      stage: ticket.stage,
      beforeProofId: beforeProofId,
    );
    final Proof proof;
    try {
      proof = beforeProofId == null
          ? await Proof.db.insertRow(session, candidate)
          : await session.db.transaction((transaction) async {
              final before = await _requireBeforeProof(
                session,
                beforeProofId,
                ticket.checklistItemId,
                workerId,
                transaction: transaction,
              );
              if (!request.capturedAt.isAfter(before.capturedAt)) {
                throw SiteProofException(
                  code: SiteProofErrorCode.gpsTimingInvalid,
                  message:
                      'Capture the after photo later than the before photo.',
                );
              }
              return Proof.db.insertRow(
                session,
                candidate,
                transaction: transaction,
              );
            });
    } on DatabaseUniqueViolationException catch (error) {
      if (error.constraintName != 'siteproof_proof_upload_uidx' &&
          error.constraintName != 'siteproof_proof_before_uidx') {
        rethrow;
      }
      final winner = await _findByUpload(session, ticket.id);
      if (winner != null) return _view(session, winner, job.id!);
      if (beforeProofId != null &&
          await _findByBeforeProof(session, beforeProofId) != null) {
        throw _pairConflict();
      }
      rethrow;
    }
    return _view(session, proof, job.id!);
  }

  Future<ProofPage> getJobProofs(
    Session session,
    GetJobProofsRequest request,
  ) async {
    final userId = JobAccess.authenticatedUserId(session);
    final limit = request.page?.limit ?? 20;
    final beforeId = request.page?.beforeId;
    if (request.jobId < 1 ||
        limit < 1 ||
        limit > 50 ||
        (beforeId != null && beforeId < 1)) {
      throw EvidenceValidation.invalidInput(
        'Use a positive job ID and cursor, and a page size from 1 to 50.',
      );
    }
    final job = await Job.db.findById(session, request.jobId);
    if (job == null) throw JobAccess.notFoundOrForbidden();
    final role = await JobAccess.requireRole(session, job, userId);
    final items = await ChecklistItem.db.find(
      session,
      where: (item) => item.jobId.equals(request.jobId),
    );
    if (items.isEmpty) return ProofPage(items: []);

    final itemIds = items.map((item) => item.id!).toSet();
    final requestedStatus = request.status;
    final includeBefore =
        request.includeBefore == true && requestedStatus == null;
    final proofs = await Proof.db.find(
      session,
      where: (proof) {
        var filter = proof.checklistItemId.inSet(itemIds);
        if (role == JobRole.worker) filter &= proof.workerUserId.equals(userId);
        if (!includeBefore) {
          filter &=
              proof.stage.equals(null) | proof.stage.equals(ProofStage.after);
        }
        if (requestedStatus != null) {
          filter &= proof.status.equals(requestedStatus);
        }
        if (beforeId != null) filter &= proof.id < beforeId;
        return filter;
      },
      orderBy: (proof) => proof.id.desc(),
      limit: limit + 1,
    );
    final page = proofs.take(limit).toList();
    return ProofPage(
      items: await _views(session, page, request.jobId),
      nextBeforeId: proofs.length > limit ? page.last.id : null,
    );
  }

  Future<ProofPhotoUrl> getProofPhotoUrl(
    Session session,
    ProofIdRequest request,
  ) async {
    final (proof, _, _) = await _proofAccess(session, request.proofId);
    final upload = await ProofUpload.db.findById(session, proof.uploadId);
    if (upload == null ||
        upload.workerUserId != proof.workerUserId ||
        upload.checklistItemId != proof.checklistItemId) {
      throw JobAccess.notFoundOrForbidden();
    }
    final expiresAt = DateTime.now().toUtc().add(_photoUrlLifetime);
    final url = await _storageCall(
      () => session.storage.temporaryDownloadUrl(
        storageId: _storageId,
        path: upload.storagePath,
        options: const TemporaryDownloadUrlOptions(
          expirationDuration: _photoUrlLifetime,
          contentType: EvidenceValidation.contentType,
        ),
      ),
    );
    return ProofPhotoUrl(url: url, expiresAt: expiresAt);
  }

  Future<ProofView> reviewProof(
    Session session,
    ReviewProofRequest request,
  ) async {
    final (proof, job, reviewer) = await _proofAccess(
      session,
      request.proofId,
      ownerOnly: true,
    );
    if (proof.stage == ProofStage.before) {
      throw EvidenceValidation.invalidInput(
        'Review the after photo for this pair.',
      );
    }
    final trimmedNote = request.note?.trim();
    final note = trimmedNote == null || trimmedNote.isEmpty
        ? null
        : trimmedNote;
    if ((note != null && note.runes.length > 500) ||
        (request.decision == ReviewDecision.reject && note == null)) {
      throw EvidenceValidation.invalidInput(
        'Use a non-empty rejection reason and a note of at most 500 characters.',
      );
    }

    final status = switch (request.decision) {
      ReviewDecision.approve => ProofStatus.approved,
      ReviewDecision.reject => ProofStatus.rejected,
    };
    if (proof.status != ProofStatus.pending) {
      return _reviewReplay(session, proof, job.id!, reviewer, status, note);
    }

    final updated = await Proof.db.updateWhere(
      session,
      where: (row) =>
          row.id.equals(request.proofId) &
          row.status.equals(ProofStatus.pending),
      columnValues: (row) => [
        row.status(status),
        row.reviewedByUserId(reviewer),
        row.reviewedAt(DateTime.now().toUtc()),
        row.reviewNote(note),
      ],
    );
    if (updated.isNotEmpty) return _view(session, updated.single, job.id!);
    final winner = await Proof.db.findById(session, request.proofId);
    if (winner == null) throw JobAccess.notFoundOrForbidden();
    return _reviewReplay(session, winner, job.id!, reviewer, status, note);
  }

  static Future<Job> _jobForItem(Session session, int itemId) async {
    final item = await ChecklistItem.db.findById(session, itemId);
    if (item == null) throw JobAccess.notFoundOrForbidden();
    final job = await Job.db.findById(session, item.jobId);
    if (job == null) throw JobAccess.notFoundOrForbidden();
    return job;
  }

  static Future<void> _requireWorker(
    Session session,
    Job job,
    UuidValue userId,
  ) async {
    if (await JobAccess.requireRole(session, job, userId) != JobRole.worker) {
      throw JobAccess.notFoundOrForbidden();
    }
  }

  static Future<(Proof, Job, UuidValue)> _proofAccess(
    Session session,
    int proofId, {
    bool ownerOnly = false,
  }) async {
    final userId = JobAccess.authenticatedUserId(session);
    if (proofId < 1) {
      throw EvidenceValidation.invalidInput('Use a positive proof ID.');
    }
    final proof = await Proof.db.findById(session, proofId);
    if (proof == null) throw JobAccess.notFoundOrForbidden();
    final job = await _jobForItem(session, proof.checklistItemId);
    final role = await JobAccess.requireRole(session, job, userId);
    if (role != JobRole.contractor &&
        (ownerOnly || proof.workerUserId != userId)) {
      throw JobAccess.notFoundOrForbidden();
    }
    return (proof, job, userId);
  }

  static Future<Proof?> _findByUpload(Session session, UuidValue uploadId) =>
      Proof.db.findFirstRow(
        session,
        where: (proof) => proof.uploadId.equals(uploadId),
      );

  static Future<Proof?> _findByBeforeProof(
    Session session,
    int beforeProofId,
  ) => Proof.db.findFirstRow(
    session,
    where: (proof) => proof.beforeProofId.equals(beforeProofId),
  );

  static Future<Proof> _requireBeforeProof(
    Session session,
    int beforeProofId,
    int checklistItemId,
    UuidValue workerId, {
    Transaction? transaction,
  }) async {
    final before = await Proof.db.findById(
      session,
      beforeProofId,
      transaction: transaction,
    );
    if (before == null ||
        before.checklistItemId != checklistItemId ||
        before.workerUserId != workerId) {
      throw JobAccess.notFoundOrForbidden();
    }
    if (before.stage != ProofStage.before) {
      throw EvidenceValidation.invalidInput('Select a saved before photo.');
    }
    return before;
  }

  static SiteProofException _pairConflict() => SiteProofException(
    code: SiteProofErrorCode.requestConflict,
    message:
        'This before photo already has an after photo. Refresh proof history.',
  );

  static Future<void> _verifyPhoto(Session session, ProofUpload upload) async {
    await _storageCall(() async {
      await session.storage.verifyUpload(
        storageId: _storageId,
        path: upload.storagePath,
      );
      // The database provider only reports true on the transition to verified.
      // statFile reads only verified entries, including successful prior attempts.
      final file = await session.storage.statFile(
        storageId: _storageId,
        path: upload.storagePath,
      );
      if (file.size != upload.expectedBytes ||
          file.size < 1 ||
          file.size > EvidenceValidation.maxBytes) {
        throw _invalidPhoto();
      }
      final data = await session.storage.retrieveFile(
        storageId: _storageId,
        path: upload.storagePath,
      );
      if (data.lengthInBytes != file.size ||
          !EvidenceValidation.isValidJpeg(data)) {
        throw _invalidPhoto();
      }
    }, pendingUpload: true);
  }

  static Future<T> _storageCall<T>(
    Future<T> Function() operation, {
    bool pendingUpload = false,
  }) async {
    try {
      return await operation();
    } on CloudStorageFileNotFoundException {
      if (pendingUpload) {
        throw SiteProofException(
          code: SiteProofErrorCode.uploadIncomplete,
          message: 'The upload is incomplete. Retry while the ticket is valid.',
        );
      }
      throw _storageUnavailable();
    } on CloudStorageException {
      throw _storageUnavailable();
    }
  }

  static SiteProofException _invalidPhoto() => SiteProofException(
    code: SiteProofErrorCode.invalidPhoto,
    message: 'Recapture and upload a valid, correctly sized JPEG.',
  );

  static SiteProofException _storageUnavailable() => SiteProofException(
    code: SiteProofErrorCode.storageUnavailable,
    message: 'Private photo storage is temporarily unavailable. Try again.',
  );

  static Future<ProofView> _reviewReplay(
    Session session,
    Proof proof,
    int jobId,
    UuidValue reviewer,
    ProofStatus status,
    String? note,
  ) async {
    if (proof.reviewedByUserId != reviewer ||
        proof.status != status ||
        proof.reviewNote != note) {
      throw SiteProofException(
        code: SiteProofErrorCode.proofAlreadyReviewed,
        message: 'This proof has already been reviewed. Refresh the queue.',
      );
    }
    return _view(session, proof, jobId);
  }

  static Future<ProofView> _view(
    Session session,
    Proof proof,
    int jobId,
  ) async => (await _views(session, [proof], jobId)).single;

  static Future<List<ProofView>> _views(
    Session session,
    List<Proof> proofs,
    int jobId,
  ) async {
    if (proofs.isEmpty) return [];
    final ids = proofs.map((proof) => proof.workerUserId).toSet();
    final profiles = await UserProfile.db.find(
      session,
      where: (profile) => profile.authUserId.inSet(ids),
    );
    final names = {
      for (final profile in profiles) profile.authUserId: _displayName(profile),
    };
    return [
      for (final proof in proofs)
        ProofView(
          id: proof.id!,
          jobId: jobId,
          checklistItemId: proof.checklistItemId,
          workerUserId: proof.workerUserId,
          workerDisplayName: names[proof.workerUserId] ?? 'Worker',
          latitude: proof.latitude,
          longitude: proof.longitude,
          accuracyMeters: proof.accuracyMeters,
          capturedAt: proof.capturedAt,
          locationReadAt: proof.locationReadAt,
          receivedAt: proof.receivedAt,
          distanceMeters: proof.distanceMeters,
          status: proof.status,
          reviewedAt: proof.reviewedAt,
          reviewNote: proof.reviewNote,
          stage: proof.stage,
          beforeProofId: proof.beforeProofId,
        ),
    ];
  }

  static String _displayName(UserProfile profile) {
    for (final value in [profile.userName, profile.fullName]) {
      final name = value?.trim();
      if (name != null &&
          name.isNotEmpty &&
          !name.contains('@') &&
          !name.contains('＠')) {
        return name;
      }
    }
    return 'Worker';
  }
}
