import 'dart:math';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart'
    show AuthenticationInfoAuthUserId, DatabaseRateLimiter, RateLimiterConfig;

import '../generated/protocol.dart';

final class JobEndpoint extends Endpoint {
  static const _joinCodeAlphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
  static const _joinCodeLength = 8;
  static const _joinCodeAttempts = 8;
  static const _joinWindow = Duration(minutes: 10);
  static final _joinCodePattern = RegExp(
    '^[$_joinCodeAlphabet]{$_joinCodeLength}\$',
  );
  static final _secureRandom = Random.secure();
  static final _joinLimiter = DatabaseRateLimiter(
    RateLimiterConfig(
      domain: 'siteproof',
      source: 'joinJob',
      maxAttempts: 10,
      timeframe: _joinWindow,
    ),
  );

  @override
  bool get requireLogin => true;

  Future<JobDetails> createJob(
    Session session,
    CreateJobRequest request,
  ) async {
    final userId = _authenticatedUserId(session);
    final input = request.copyWith(
      title: request.title.trim(),
      siteDescription: request.siteDescription.trim(),
      checklistTitles: request.checklistTitles
          .map((title) => title.trim())
          .toList(),
    );

    final existing = await _findCreateRequest(session, userId, input.requestId);
    if (existing != null) return _replayCreate(session, existing, input);
    _validateCreate(input);

    for (var attempt = 0; attempt < _joinCodeAttempts; attempt++) {
      late final Job job;
      try {
        job = await session.db.transaction((transaction) async {
          final job = await Job.db.insertRow(
            session,
            Job(
              contractorUserId: userId,
              createRequestId: input.requestId,
              title: input.title,
              siteDescription: input.siteDescription,
              latitude: input.latitude,
              longitude: input.longitude,
              radiusMeters: input.radiusMeters,
              joinCode: _generateJoinCode(),
              createdAt: DateTime.now().toUtc(),
            ),
            transaction: transaction,
          );
          await ChecklistItem.db.insert(
            session,
            [
              for (final (position, title) in input.checklistTitles.indexed)
                ChecklistItem(jobId: job.id!, title: title, position: position),
            ],
            transaction: transaction,
          );
          return job;
        });
      } on DatabaseUniqueViolationException catch (error) {
        if (error.constraintName != 'siteproof_job_join_code_uidx' &&
            error.constraintName != 'siteproof_job_create_request_uidx') {
          rethrow;
        }
        final winner = await _findCreateRequest(
          session,
          userId,
          input.requestId,
        );
        if (winner != null) return _replayCreate(session, winner, input);
        if (error.constraintName != 'siteproof_job_join_code_uidx') rethrow;
        continue;
      }
      return _details(session, job, JobRole.contractor);
    }

    throw StateError('Could not allocate a unique SiteProof join code.');
  }

  Future<JobPage> getMyJobs(Session session, GetMyJobsRequest request) async {
    final userId = _authenticatedUserId(session);
    final limit = request.page?.limit ?? 20;
    final beforeId = request.page?.beforeId;
    if (limit < 1 || limit > 50 || (beforeId != null && beforeId < 1)) {
      throw _invalidInput(
        'Use a positive cursor and a page size from 1 to 50.',
      );
    }

    final role = request.role;
    final List<Job> jobs;
    if (role == JobRole.contractor) {
      jobs = await Job.db.find(
        session,
        where: (job) =>
            job.contractorUserId.equals(userId) &
            (beforeId == null ? Constant.bool(true) : job.id < beforeId),
        orderBy: (job) => job.id.desc(),
        limit: limit + 1,
      );
    } else {
      final memberships = await JobMembership.db.find(
        session,
        where: (membership) =>
            membership.workerUserId.equals(userId) &
            (beforeId == null
                ? Constant.bool(true)
                : membership.jobId < beforeId),
        orderBy: (membership) => membership.jobId.desc(),
        limit: limit + 1,
        include: JobMembership.include(job: Job.include()),
      );
      jobs = [for (final membership in memberships) membership.job!];
    }
    final hasMore = jobs.length > limit;
    final page = jobs.take(limit).toList();
    final statuses = await _readChecklistStatuses(
      session,
      page.map((job) => job.id!).toList(),
      includePending: role == JobRole.contractor,
    );
    return JobPage(
      items: [
        for (final job in page)
          _summary(job, role, statuses[job.id] ?? const []),
      ],
      nextBeforeId: hasMore ? page.last.id : null,
    );
  }

  Future<JobDetails> joinJob(Session session, JoinJobRequest request) async {
    final userId = _authenticatedUserId(session);
    final admitted = await _joinLimiter.tryRecordAttempt(
      session,
      key: userId.uuid,
    );
    if (!admitted) {
      throw SiteProofException(
        code: SiteProofErrorCode.rateLimited,
        message: 'Too many attempts. Wait before trying another job code.',
        retryAfterSeconds: _joinWindow.inSeconds,
      );
    }

    final code = request.code.trim().toUpperCase();
    if (!_joinCodePattern.hasMatch(code) || code.length != _joinCodeLength) {
      throw _invalidJoinCode();
    }
    final job = await Job.db.findFirstRow(
      session,
      where: (job) => job.joinCode.equals(code),
    );
    if (job == null) throw _invalidJoinCode();
    final jobId = job.id!;
    if (job.contractorUserId == userId) {
      throw SiteProofException(
        code: SiteProofErrorCode.alreadyJobOwner,
        message: 'Open this job from your contractor dashboard.',
      );
    }

    if (!await _hasMembership(session, jobId, userId)) {
      try {
        await session.db.transaction((transaction) async {
          await JobMembership.db.insertRow(
            session,
            JobMembership(
              jobId: jobId,
              workerUserId: userId,
              joinedAt: DateTime.now().toUtc(),
            ),
            transaction: transaction,
          );
        });
      } on DatabaseUniqueViolationException catch (error) {
        // A parallel join already created this same membership.
        if (error.constraintName != 'siteproof_membership_job_worker_uidx') {
          rethrow;
        }
      }
    }
    return _details(session, job, JobRole.worker);
  }

  Future<JobDetails> getJobDetails(
    Session session,
    JobIdRequest request,
  ) async {
    final (job, role) = await _requireJobAccess(session, request.jobId);
    return _details(session, job, role);
  }

  Future<ChecklistView> getChecklist(
    Session session,
    JobIdRequest request,
  ) async {
    final (job, _) = await _requireJobAccess(session, request.jobId);
    final statuses = await _readChecklistStatuses(
      session,
      [job.id!],
      includePending: false,
    );
    final checklist = statuses[job.id] ?? const [];
    return ChecklistView(
      jobId: job.id!,
      items: [for (final item in checklist) item.view],
      progress: _progress(checklist),
    );
  }

  static UuidValue _authenticatedUserId(Session session) {
    final userId = session.authenticated?.authUserId;
    if (userId == null) throw _notFoundOrForbidden();
    return userId;
  }

  static Future<(Job, JobRole)> _requireJobAccess(
    Session session,
    int jobId,
  ) async {
    final userId = _authenticatedUserId(session);
    if (jobId < 1) throw _invalidInput('Use a positive job ID.');
    final job = await Job.db.findById(session, jobId);
    if (job == null) throw _notFoundOrForbidden();
    if (job.contractorUserId == userId) return (job, JobRole.contractor);
    if (await _hasMembership(session, jobId, userId)) {
      return (job, JobRole.worker);
    }
    throw _notFoundOrForbidden();
  }

  static Future<bool> _hasMembership(
    Session session,
    int jobId,
    UuidValue userId,
  ) async {
    final membership = await JobMembership.db.findFirstRow(
      session,
      where: (membership) =>
          membership.jobId.equals(jobId) &
          membership.workerUserId.equals(userId),
    );
    return membership != null;
  }

  static Future<Job?> _findCreateRequest(
    Session session,
    UuidValue userId,
    UuidValue requestId,
  ) => Job.db.findFirstRow(
    session,
    where: (job) =>
        job.contractorUserId.equals(userId) &
        job.createRequestId.equals(requestId),
  );

  static Future<JobDetails> _replayCreate(
    Session session,
    Job job,
    CreateJobRequest input,
  ) async {
    final details = await _details(session, job, JobRole.contractor);
    if (job.title != input.title ||
        job.siteDescription != input.siteDescription ||
        job.latitude != input.latitude ||
        job.longitude != input.longitude ||
        job.radiusMeters != input.radiusMeters ||
        details.items.length != input.checklistTitles.length ||
        details.items.indexed.any(
          (entry) => entry.$2.title != input.checklistTitles[entry.$1],
        )) {
      throw SiteProofException(
        code: SiteProofErrorCode.requestConflict,
        message: 'This request ID was already used for a different job.',
      );
    }
    return details;
  }

  static void _validateCreate(CreateJobRequest input) {
    if (input.title.isEmpty || input.title.runes.length > 100) {
      throw _invalidInput('Use a job title from 1 to 100 characters.');
    }
    if (input.siteDescription.isEmpty ||
        input.siteDescription.runes.length > 500) {
      throw _invalidInput('Use a site description from 1 to 500 characters.');
    }
    if (input.checklistTitles.isEmpty ||
        input.checklistTitles.length > 20 ||
        input.checklistTitles.any(
          (title) => title.isEmpty || title.runes.length > 100,
        )) {
      throw _invalidInput(
        'Use 1 to 20 checklist items, each 1 to 100 characters.',
      );
    }
    if (!input.latitude.isFinite ||
        input.latitude.abs() > 90 ||
        !input.longitude.isFinite ||
        input.longitude.abs() > 180) {
      throw _invalidInput(
        'Use latitude and longitude within their valid ranges.',
      );
    }
    if (input.radiusMeters < 25 || input.radiusMeters > 500) {
      throw _invalidInput('Use a site radius from 25 to 500 meters.');
    }
  }

  static String _generateJoinCode() => String.fromCharCodes(
    List.generate(
      _joinCodeLength,
      (_) => _joinCodeAlphabet.codeUnitAt(
        _secureRandom.nextInt(_joinCodeAlphabet.length),
      ),
    ),
  );

  static Future<JobDetails> _details(
    Session session,
    Job job,
    JobRole role,
  ) async {
    final isContractor = role == JobRole.contractor;
    final statuses = await _readChecklistStatuses(
      session,
      [job.id!],
      includePending: isContractor,
    );
    final checklist = statuses[job.id] ?? const [];
    return JobDetails(
      job: _summary(job, role, checklist),
      latitude: job.latitude,
      longitude: job.longitude,
      radiusMeters: job.radiusMeters,
      joinCode: isContractor ? job.joinCode : null,
      items: [for (final item in checklist) item.view],
    );
  }

  static JobSummary _summary(
    Job job,
    JobRole role,
    List<_ChecklistStatus> checklist,
  ) => JobSummary(
    id: job.id!,
    title: job.title,
    siteDescription: job.siteDescription,
    role: role,
    createdAt: job.createdAt,
    progress: _progress(checklist),
    pendingReviewCount: checklist.fold(
      0,
      (total, item) => total + item.pending,
    ),
  );

  static JobProgress _progress(List<_ChecklistStatus> checklist) {
    final approved = checklist.where((item) => item.view.isComplete).length;
    return JobProgress(
      approvedItems: approved,
      totalItems: checklist.length,
      percent: checklist.isEmpty ? 0 : approved * 100 ~/ checklist.length,
    );
  }

  static Future<Map<int, List<_ChecklistStatus>>> _readChecklistStatuses(
    Session session,
    List<int> jobIds, {
    required bool includePending,
  }) async {
    if (jobIds.isEmpty) return {};
    // One row per checklist item, including items without any proofs.
    // The job ID list comes from the authorized jobs on the requested page.
    final rows = await session.db.unsafeQuery(
      '''
      SELECT i."jobId", i.id, i.title, i.position,
             COALESCE(bool_or(p.status = 'approved'), false),
             count(p.id) FILTER (WHERE p.status = 'pending')
      FROM siteproof_checklist_item AS i
      LEFT JOIN siteproof_proof AS p
        ON p."checklistItemId" = i.id
        AND (p.status = 'approved' OR (@include_pending AND p.status = 'pending'))
      WHERE i."jobId" = ANY(@job_ids::bigint[])
      GROUP BY i.id
      ORDER BY i."jobId", i.position
      ''',
      parameters: QueryParameters.named({
        'job_ids': jobIds,
        'include_pending': includePending,
      }),
    );
    final statuses = <int, List<_ChecklistStatus>>{};
    for (final row in rows) {
      final jobId = row[0] as int;
      (statuses[jobId] ??= []).add((
        view: ChecklistItemView(
          id: row[1] as int,
          title: row[2] as String,
          position: row[3] as int,
          isComplete: row[4] as bool,
        ),
        pending: row[5] as int,
      ));
    }
    return statuses;
  }

  static SiteProofException _invalidInput(String message) => SiteProofException(
    code: SiteProofErrorCode.invalidInput,
    message: message,
  );

  static SiteProofException _notFoundOrForbidden() => SiteProofException(
    code: SiteProofErrorCode.notFoundOrForbidden,
    message: 'This job is unavailable.',
  );

  static SiteProofException _invalidJoinCode() => SiteProofException(
    code: SiteProofErrorCode.invalidJoinCode,
    message: 'Check the job code with the contractor.',
  );
}

typedef _ChecklistStatus = ({ChecklistItemView view, int pending});
