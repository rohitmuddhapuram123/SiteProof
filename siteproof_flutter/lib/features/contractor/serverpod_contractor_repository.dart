import 'dart:convert';

import 'package:siteproof_client/siteproof_client.dart' as api;

import 'contractor_repository.dart';

class ServerpodContractorRepository implements ContractorRepository {
  ServerpodContractorRepository(this._job);

  final api.EndpointJob _job;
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
  }) async => throw const ContractorFailure(
    'Evidence review is coming in the next backend phase.',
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
      throw ContractorFailure(switch (error.code) {
        api.SiteProofErrorCode.notFoundOrForbidden =>
          'This job is unavailable to your account.',
        _ => error.message,
      });
    } on api.ServerpodClientUnauthorized {
      throw const ContractorFailure('Your session expired. Sign in again.');
    } on api.ServerpodClientException {
      throw const ContractorFailure(
        'The server could not be reached. Try again.',
      );
    }
  }
}
