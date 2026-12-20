import 'dart:convert';

import 'package:siteproof_client/siteproof_client.dart' as api;

import 'contractor_repository.dart';

class ServerpodContractorRepository
    implements ContractorRepository, LiveContractorEvidenceRepository {
  ServerpodContractorRepository(this._job, {api.EndpointEvidence? evidence})
    : _evidence = evidence ?? (_job.caller as api.Client).evidence;

  static final _liveJoinCode = RegExp(
    r'^[23456789ABCDEFGHJKLMNPQRSTUVWXYZ]{8}$',
  );

  final api.EndpointJob _job;
  final api.EndpointEvidence _evidence;
  final _pendingCreates = <String, api.UuidValue>{};

  @override
  bool get isDemo => false;

  @override
  Future<ContractorJobsPage> listOwnedPage({String? beforeId}) =>
      _call(() async {
        final page = await _job.getMyJobs(
          api.GetMyJobsRequest(
            role: api.JobRole.contractor,
            page: api.PageRequest(
              beforeId: beforeId == null ? null : int.parse(beforeId),
            ),
          ),
        );
        return ContractorJobsPage(
          page.items.map(_summary),
          nextBeforeId: page.nextBeforeId?.toString(),
        );
      });

  @override
  Future<ContractorJob> createJob(JobDraft draft) async {
    final radius = draft.radiusMetres;
    if (!radius.isFinite || radius < 25 || radius > 500 || radius % 1 != 0) {
      throw const ContractorFailure('Enter a whole number from 25 to 500.');
    }
    final title = draft.title.trim();
    final description = draft.description.trim();
    final checklist = draft.checklistTitles.map((item) => item.trim()).toList();
    final fingerprint = jsonEncode([
      title,
      description,
      draft.latitude,
      draft.longitude,
      radius.toInt(),
      checklist,
    ]);
    final requestId = _pendingCreates.putIfAbsent(
      fingerprint,
      () => const api.Uuid().v4obj(),
    );
    return _call(() async {
      final api.JobDetails details;
      try {
        details = await _job.createJob(
          api.CreateJobRequest(
            requestId: requestId,
            title: title,
            siteDescription: description,
            latitude: draft.latitude,
            longitude: draft.longitude,
            radiusMeters: radius.toInt(),
            checklistTitles: checklist,
          ),
        );
      } on api.SiteProofException catch (error) {
        if (error.code == api.SiteProofErrorCode.requestConflict) {
          _forgetCreate(fingerprint, requestId);
        }
        rethrow;
      }
      if (details.latitude != draft.latitude ||
          details.longitude != draft.longitude) {
        throw const ContractorFailure(
          'The saved site location differs from the selected coordinates. Check the job before sharing its code.',
        );
      }
      final job = _details(details);
      _forgetCreate(fingerprint, requestId);
      return job;
    });
  }

  void _forgetCreate(String fingerprint, api.UuidValue requestId) {
    if (_pendingCreates[fingerprint] == requestId) {
      _pendingCreates.remove(fingerprint);
    }
  }

  @override
  Future<ContractorJob> getJob(String jobId) => _call(() async {
    final request = api.JobIdRequest(jobId: int.parse(jobId));
    final details = await _job.getJobDetails(request);
    _ownerCode(details);
    final checklist = await _job.getChecklist(request);
    return _details(details, checklist: checklist);
  });

  @override
  Future<ContractorJob> reviewEvidence({
    required String jobId,
    required String evidenceId,
    required EvidenceReview decision,
    String? note,
  }) async {
    await decideEvidence(
      evidenceId: evidenceId,
      decision: decision,
      note: note,
    );
    return getJob(jobId);
  }

  @override
  Future<ContractorEvidencePage> listEvidence(
    String jobId, {
    EvidenceReview? status,
    String? beforeId,
  }) => _call(() async {
    final page = await _evidence.getJobProofs(
      api.GetJobProofsRequest(
        jobId: int.parse(jobId),
        status: switch (status) {
          EvidenceReview.pending => api.ProofStatus.pending,
          EvidenceReview.approved => api.ProofStatus.approved,
          EvidenceReview.rejected => api.ProofStatus.rejected,
          null => null,
        },
        page: api.PageRequest(
          limit: 20,
          beforeId: beforeId == null ? null : int.parse(beforeId),
        ),
      ),
    );
    return (
      items: List<ContractorEvidence>.unmodifiable(page.items.map(_proof)),
      nextBeforeId: page.nextBeforeId?.toString(),
    );
  });

  @override
  Future<ContractorEvidence> getEvidence(String jobId, String evidenceId) =>
      _call(() async {
        final id = int.parse(evidenceId);
        // The exclusive descending cursor can look up this proof without
        // scanning all pages or adding a separate server endpoint.
        final page = await _evidence.getJobProofs(
          api.GetJobProofsRequest(
            jobId: int.parse(jobId),
            page: api.PageRequest(beforeId: id + 1, limit: 1),
          ),
        );
        final proof = page.items.firstOrNull;
        if (proof == null || proof.id != id) {
          throw const ContractorFailure(
            'This submission is no longer available.',
            kind: ContractorFailureKind.accessDenied,
          );
        }
        return _proof(proof);
      });

  @override
  Future<ContractorPhotoAccess> getEvidencePhoto(String evidenceId) =>
      _call(() async {
        final photo = await _evidence.getProofPhotoUrl(
          api.ProofIdRequest(proofId: int.parse(evidenceId)),
        );
        return (url: photo.url, expiresAt: photo.expiresAt);
      });

  @override
  Future<ContractorEvidence> decideEvidence({
    required String evidenceId,
    required EvidenceReview decision,
    String? note,
  }) => _call(() async {
    final reason = note?.trim() ?? '';
    if (decision == EvidenceReview.rejected && reason.isEmpty) {
      throw const ContractorFailure('Enter a reason for rejection.');
    }
    if (reason.runes.length > 500) {
      throw const ContractorFailure('Use at most 500 characters.');
    }
    return _proof(
      await _evidence.reviewProof(
        api.ReviewProofRequest(
          proofId: int.parse(evidenceId),
          decision: switch (decision) {
            EvidenceReview.approved => api.ReviewDecision.approve,
            EvidenceReview.rejected => api.ReviewDecision.reject,
            EvidenceReview.pending => throw const ContractorFailure(
              'Choose approve or reject.',
            ),
          },
          note: reason.isEmpty ? null : reason,
        ),
      ),
    );
  });

  static ContractorEvidence _proof(api.ProofView proof) => ContractorEvidence(
    id: proof.id.toString(),
    itemId: proof.checklistItemId.toString(),
    workerName: proof.workerDisplayName,
    submittedAt: proof.receivedAt,
    distanceMetres: proof.distanceMeters,
    gpsCheck: proof.distanceMeters == null
        ? GpsCheck.unverified
        : GpsCheck.withinRadius,
    reportedLocation:
        proof.latitude != null &&
            proof.longitude != null &&
            proof.accuracyMeters != null &&
            proof.locationReadAt != null
        ? (
            latitude: proof.latitude!,
            longitude: proof.longitude!,
            accuracy: proof.accuracyMeters!,
            recordedAt: proof.locationReadAt!,
          )
        : null,
    review: switch (proof.status) {
      api.ProofStatus.pending => EvidenceReview.pending,
      api.ProofStatus.approved => EvidenceReview.approved,
      api.ProofStatus.rejected => EvidenceReview.rejected,
    },
    reviewedAt: proof.reviewedAt,
    reviewNote: proof.reviewNote,
    beforeProofId: proof.beforeProofId?.toString(),
  );

  static ContractorJobSummary _summary(
    api.JobSummary job, {
    api.JobProgress? progress,
  }) {
    final counts = progress ?? job.progress;
    return ContractorJobSummary(
      id: job.id.toString(),
      title: job.title,
      description: job.siteDescription,
      completedCount: counts.approvedItems,
      totalCount: counts.totalItems,
      completionFraction: counts.percent / 100,
      pendingCount: job.pendingReviewCount,
    );
  }

  static String _ownerCode(api.JobDetails details) {
    final code = details.joinCode;
    if (details.job.role != api.JobRole.contractor || code == null) {
      throw const ContractorFailure('This job is unavailable to your account.');
    }
    if (code.length != 8 || !_liveJoinCode.hasMatch(code)) {
      throw const ContractorFailure(
        'The server returned an invalid join code. Refresh the job and contact support if it persists.',
      );
    }
    return code;
  }

  static ContractorJob _details(
    api.JobDetails details, {
    api.ChecklistView? checklist,
  }) {
    final items = (checklist?.items ?? details.items).toList()
      ..sort((left, right) => left.position.compareTo(right.position));
    final summary = _summary(details.job, progress: checklist?.progress);
    return ContractorJob(
      id: summary.id,
      joinCode: _ownerCode(details),
      site: JobDraft(
        title: summary.title,
        description: summary.description,
        latitude: details.latitude,
        longitude: details.longitude,
        radiusMetres: details.radiusMeters.toDouble(),
        checklistTitles: items.map((item) => item.title),
      ),
      checklist: items.map(
        (item) => (id: item.id.toString(), title: item.title),
      ),
      serverSummary: summary,
      serverCompletedItemIds: {
        for (final item in items)
          if (item.isComplete) item.id.toString(),
      },
    );
  }

  static Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on api.SiteProofException catch (error) {
      throw switch (error.code) {
        api.SiteProofErrorCode.notFoundOrForbidden => const ContractorFailure(
          'This job is unavailable to your account.',
          kind: ContractorFailureKind.accessDenied,
        ),
        api.SiteProofErrorCode.proofAlreadyReviewed => const ContractorFailure(
          'This submission has already been reviewed.',
          kind: ContractorFailureKind.alreadyReviewed,
        ),
        _ => ContractorFailure(error.message),
      };
    } on api.ServerpodClientUnauthorized {
      throw const ContractorFailure('Your session expired. Sign in again.');
    } on api.ServerpodClientException {
      throw const ContractorFailure(
        'The server could not be reached. Try again.',
      );
    }
  }
}
