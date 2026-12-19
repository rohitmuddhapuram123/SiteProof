import 'package:serverpod/serverpod.dart' show Session, Uuid, UuidValue;
import 'package:serverpod_auth_idp_server/core.dart' show AuthUser;
import 'package:siteproof_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod(
    'Given SiteProof job APIs and isolated local data',
    (sessionBuilder, endpoints) {
      late UuidValue contractorId;
      late UuidValue workerId;
      late UuidValue otherId;
      late TestSessionBuilder contractor;
      late TestSessionBuilder worker;
      late TestSessionBuilder other;
      late Session database;

      setUp(() async {
        database = sessionBuilder.build();
        contractorId = (await AuthUser.db.insertRow(
          database,
          AuthUser(scopeNames: {}),
        )).id!;
        workerId = (await AuthUser.db.insertRow(
          database,
          AuthUser(scopeNames: {}),
        )).id!;
        otherId = (await AuthUser.db.insertRow(
          database,
          AuthUser(scopeNames: {}),
        )).id!;
        contractor = sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            contractorId.uuid,
            {},
          ),
        );
        worker = sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            workerId.uuid,
            {},
          ),
        );
        other = sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            otherId.uuid,
            {},
          ),
        );
      });

      tearDown(() async {
        await database.close();
      });

      test('when unauthenticated then all five calls require login', () async {
        final anonymous = sessionBuilder.copyWith(
          authentication: AuthenticationOverride.unauthenticated(),
        );
        final unauthenticated = throwsA(
          isA<ServerpodUnauthenticatedException>(),
        );
        await expectLater(
          endpoints.job.createJob(anonymous, _createRequest()),
          unauthenticated,
        );
        await expectLater(
          endpoints.job.getMyJobs(
            anonymous,
            GetMyJobsRequest(role: JobRole.worker),
          ),
          unauthenticated,
        );
        await expectLater(
          endpoints.job.joinJob(anonymous, JoinJobRequest(code: '23456789')),
          unauthenticated,
        );
        await expectLater(
          endpoints.job.getJobDetails(anonymous, JobIdRequest(jobId: 1)),
          unauthenticated,
        );
        await expectLater(
          endpoints.job.getChecklist(anonymous, JobIdRequest(jobId: 1)),
          unauthenticated,
        );
      });

      test(
        'when creating a job then validation, normalization and retries hold',
        () async {
          final request = _createRequest();
          final job = await endpoints.job.createJob(contractor, request);
          expect(job.job.title, 'North roof');
          expect(job.job.siteDescription, 'Enter through the east gate');
          expect(
            job.joinCode,
            matches(RegExp(r'^[23456789ABCDEFGHJKLMNPQRSTUVWXYZ]{8}$')),
          );
          expect(job.job.role, JobRole.contractor);
          expect(job.job.createdAt.isUtc, isTrue);
          expect(job.items.map((item) => item.title), [
            'Seal joints',
            'Inspect vents',
          ]);
          expect(job.items.map((item) => item.position), [0, 1]);
          expect(job.job.progress.totalItems, 2);
          expect(job.job.progress.percent, 0);
          expect(job.job.pendingReviewCount, 0);

          final retry = await endpoints.job.createJob(
            contractor,
            request.copyWith(
              title: 'North roof',
              siteDescription: 'Enter through the east gate',
              checklistTitles: ['Seal joints', 'Inspect vents'],
            ),
          );
          expect(retry.job.id, job.job.id);
          expect(retry.joinCode, job.joinCode);
          expect(
            retry.items.map((item) => item.id),
            job.items.map((item) => item.id),
          );
          for (final changed in [
            request.copyWith(siteDescription: 'Changed site instructions'),
            request.copyWith(checklistTitles: ['Inspect vents', 'Seal joints']),
            request.copyWith(radiusMeters: 90),
          ]) {
            await expectLater(
              endpoints.job.createJob(contractor, changed),
              throwsA(_siteProofError(SiteProofErrorCode.requestConflict)),
            );
          }

          final ownJob = await endpoints.job.createJob(worker, request);
          expect(ownJob.job.id, isNot(job.job.id));
          expect(ownJob.joinCode, isNot(job.joinCode));
          expect(ownJob.job.role, JobRole.contractor);
          for (final invalid in [
            _createRequest().copyWith(siteDescription: '  '),
            _createRequest().copyWith(
              siteDescription: List.filled(501, 'a').join(),
            ),
            _createRequest().copyWith(latitude: 91),
            _createRequest().copyWith(longitude: 181),
            _createRequest().copyWith(radiusMeters: 24),
            _createRequest().copyWith(checklistTitles: ['  ']),
            _createRequest().copyWith(checklistTitles: []),
          ]) {
            await expectLater(
              endpoints.job.createJob(contractor, invalid),
              throwsA(_siteProofError(SiteProofErrorCode.invalidInput)),
            );
          }
          expect(
            await Job.db.count(
              database,
              where: (job) =>
                  job.contractorUserId.inSet({contractorId, workerId}),
            ),
            2,
          );
        },
      );

      test(
        'when concurrent calls retry then only one job and membership exist',
        () async {
          final request = _createRequest();
          final created = await Future.wait([
            endpoints.job.createJob(contractor, request),
            endpoints.job.createJob(contractor, request),
          ]);
          expect(
            created.map((details) => details.job.id).toSet(),
            hasLength(1),
          );
          final requestToJoin = JoinJobRequest(code: created.first.joinCode!);
          final joined = await Future.wait([
            endpoints.job.joinJob(worker, requestToJoin),
            endpoints.job.joinJob(worker, requestToJoin),
          ]);
          expect(joined.map((details) => details.job.id).toSet(), {
            created.first.job.id,
          });
          expect(
            await JobMembership.db.count(
              database,
              where: (membership) =>
                  membership.jobId.equals(created.first.job.id),
            ),
            1,
          );
        },
      );

      test(
        'when joining then access follows membership and hides the code',
        () async {
          final request = _createRequest().copyWith(
            latitude: 17.423456789,
            longitude: 78.456789123,
          );
          final job = await endpoints.job.createJob(
            contractor,
            request,
          );
          final id = JobIdRequest(jobId: job.job.id);
          for (final caller in [worker, other]) {
            await expectLater(
              endpoints.job.getJobDetails(caller, id),
              throwsA(_siteProofError(SiteProofErrorCode.notFoundOrForbidden)),
            );
            await expectLater(
              endpoints.job.getChecklist(caller, id),
              throwsA(_siteProofError(SiteProofErrorCode.notFoundOrForbidden)),
            );
          }
          await expectLater(
            endpoints.job.getJobDetails(
              contractor,
              JobIdRequest(jobId: 999999),
            ),
            throwsA(_siteProofError(SiteProofErrorCode.notFoundOrForbidden)),
          );
          await expectLater(
            endpoints.job.joinJob(
              contractor,
              JoinJobRequest(code: job.joinCode!),
            ),
            throwsA(_siteProofError(SiteProofErrorCode.alreadyJobOwner)),
          );
          await expectLater(
            endpoints.job.joinJob(worker, JoinJobRequest(code: 'wrong')),
            throwsA(_siteProofError(SiteProofErrorCode.invalidJoinCode)),
          );

          final joined = await endpoints.job.joinJob(
            worker,
            JoinJobRequest(code: ' ${job.joinCode!.toLowerCase()} '),
          );
          final replay = await endpoints.job.joinJob(
            worker,
            JoinJobRequest(code: job.joinCode!),
          );
          expect(replay.job.id, joined.job.id);
          expect(joined.job.role, JobRole.worker);
          expect(joined.job.siteDescription, job.job.siteDescription);
          expect(joined.joinCode, isNull);
          expect(
            await JobMembership.db.count(
              database,
              where: (membership) => membership.jobId.equals(id.jobId),
            ),
            1,
          );

          final workerDetails = await endpoints.job.getJobDetails(worker, id);
          expect(workerDetails.joinCode, isNull);
          final ownerDetails = await endpoints.job.getJobDetails(
            contractor,
            id,
          );
          final persisted = await Job.db.findById(database, id.jobId);
          expect(persisted?.latitude, request.latitude);
          expect(persisted?.longitude, request.longitude);
          for (final details in [
            job,
            joined,
            replay,
            workerDetails,
            ownerDetails,
          ]) {
            expect(details.latitude, request.latitude);
            expect(details.longitude, request.longitude);
            expect(details.radiusMeters, request.radiusMeters);
          }
          expect(ownerDetails.joinCode, job.joinCode);
          final checklist = await endpoints.job.getChecklist(worker, id);
          expect(checklist.jobId, id.jobId);
          expect(
            checklist.items.map((item) => item.id),
            job.items.map((item) => item.id),
          );
          expect(checklist.progress.totalItems, 2);
        },
      );

      test(
        'when paging jobs then role filtering precedes the descending cursor',
        () async {
          final first = await endpoints.job.createJob(
            contractor,
            _createRequest(),
          );
          final workerOwned = await endpoints.job.createJob(
            worker,
            _createRequest(),
          );
          final second = await endpoints.job.createJob(
            contractor,
            _createRequest(),
          );
          final unrelated = await endpoints.job.createJob(
            other,
            _createRequest(),
          );
          await endpoints.job.joinJob(
            worker,
            JoinJobRequest(code: second.joinCode!),
          );
          await endpoints.job.joinJob(
            worker,
            JoinJobRequest(code: first.joinCode!),
          );

          for (final (caller, role) in [
            (contractor, JobRole.contractor),
            (worker, JobRole.worker),
          ]) {
            final page = await endpoints.job.getMyJobs(
              caller,
              GetMyJobsRequest(role: role, page: PageRequest(limit: 1)),
            );
            expect(page.items.single.id, second.job.id);
            expect(page.nextBeforeId, second.job.id);
            final nextPage = await endpoints.job.getMyJobs(
              caller,
              GetMyJobsRequest(
                role: role,
                page: PageRequest(beforeId: page.nextBeforeId, limit: 1),
              ),
            );
            expect(nextPage.items.single.id, first.job.id);
            expect(nextPage.nextBeforeId, isNull);
          }

          final owned = await endpoints.job.getMyJobs(
            worker,
            GetMyJobsRequest(role: JobRole.contractor),
          );
          expect(owned.items.single.id, workerOwned.job.id);
          final joined = await endpoints.job.getMyJobs(
            other,
            GetMyJobsRequest(role: JobRole.worker),
          );
          expect(joined.items, isEmpty);
          expect(joined.nextBeforeId, isNull);
          expect(
            (await endpoints.job.getMyJobs(
              other,
              GetMyJobsRequest(role: JobRole.contractor),
            )).items.single.id,
            unrelated.job.id,
          );
          for (final page in [
            PageRequest(limit: 0),
            PageRequest(limit: 51),
            PageRequest(beforeId: 0),
          ]) {
            await expectLater(
              endpoints.job.getMyJobs(
                worker,
                GetMyJobsRequest(role: JobRole.worker, page: page),
              ),
              throwsA(_siteProofError(SiteProofErrorCode.invalidInput)),
            );
          }
        },
      );

      test(
        'when proofs exist then progress counts distinct items and pending totals remain private',
        () async {
          final job = await endpoints.job.createJob(
            contractor,
            _createRequest(),
          );
          final item = job.items.first.id;
          final otherItem = job.items.last.id;
          await endpoints.job.joinJob(
            worker,
            JoinJobRequest(code: job.joinCode!),
          );
          await endpoints.job.joinJob(
            other,
            JoinJobRequest(code: job.joinCode!),
          );

          await _seedProof(database, item, workerId, ProofStatus.approved);
          await _seedProof(database, item, otherId, ProofStatus.approved);
          await _seedProof(database, otherItem, workerId, ProofStatus.rejected);
          await _seedProof(database, item, workerId, ProofStatus.pending);
          await _seedProof(database, otherItem, otherId, ProofStatus.pending);
          await _seedProof(database, otherItem, otherId, ProofStatus.pending);

          final id = JobIdRequest(jobId: job.job.id);
          final ownerPage = await endpoints.job.getMyJobs(
            contractor,
            GetMyJobsRequest(
              role: JobRole.contractor,
              page: PageRequest(limit: 1),
            ),
          );
          final owner = await endpoints.job.getJobDetails(contractor, id);
          final member = await endpoints.job.getJobDetails(worker, id);
          final workerPage = await endpoints.job.getMyJobs(
            worker,
            GetMyJobsRequest(role: JobRole.worker),
          );
          final checklist = await endpoints.job.getChecklist(worker, id);
          expect(ownerPage.items.single.pendingReviewCount, 3);
          expect(owner.job.pendingReviewCount, 3);
          expect(member.job.pendingReviewCount, 0);
          expect(workerPage.items.single.pendingReviewCount, 0);
          expect(member.job.progress.approvedItems, 1);
          expect(member.job.progress.percent, 50);
          expect(checklist.progress.percent, 50);
          expect(checklist.items.map((item) => item.isComplete), [true, false]);
        },
      );

      test(
        'when a user spends their join budget then the next attempt is rate limited',
        () async {
          for (var attempt = 0; attempt < 10; attempt++) {
            await expectLater(
              endpoints.job.joinJob(worker, JoinJobRequest(code: 'wrong')),
              throwsA(_siteProofError(SiteProofErrorCode.invalidJoinCode)),
            );
          }
          await expectLater(
            endpoints.job.joinJob(worker, JoinJobRequest(code: 'wrong')),
            throwsA(
              _siteProofError(SiteProofErrorCode.rateLimited).having(
                (error) => error.retryAfterSeconds,
                'retryAfterSeconds',
                600,
              ),
            ),
          );
          await expectLater(
            endpoints.job.joinJob(other, JoinJobRequest(code: 'wrong')),
            throwsA(_siteProofError(SiteProofErrorCode.invalidJoinCode)),
          );
        },
      );
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}

CreateJobRequest _createRequest() => CreateJobRequest(
  requestId: const Uuid().v4obj(),
  title: ' North roof ',
  siteDescription: ' Enter through the east gate ',
  latitude: 17.42,
  longitude: 78.45,
  radiusMeters: 75,
  checklistTitles: [' Seal joints ', ' Inspect vents '],
);

TypeMatcher<SiteProofException> _siteProofError(SiteProofErrorCode code) =>
    isA<SiteProofException>().having((error) => error.code, 'code', code);

Future<void> _seedProof(
  Session session,
  int checklistItemId,
  UuidValue workerId,
  ProofStatus status,
) async {
  final now = DateTime.now().toUtc();
  final uploadId = const Uuid().v4obj();
  await ProofUpload.db.insertRow(
    session,
    ProofUpload(
      id: uploadId,
      checklistItemId: checklistItemId,
      workerUserId: workerId,
      storagePath: 'proofs/${uploadId.uuid}.jpg',
      contentType: 'image/jpeg',
      expectedBytes: 100,
      createdAt: now,
      expiresAt: now.add(const Duration(minutes: 5)),
    ),
  );
  await Proof.db.insertRow(
    session,
    Proof(
      uploadId: uploadId,
      checklistItemId: checklistItemId,
      workerUserId: workerId,
      latitude: 17.42,
      longitude: 78.45,
      accuracyMeters: 5,
      capturedAt: now,
      locationReadAt: now,
      receivedAt: now,
      distanceMeters: 0,
      status: status,
    ),
  );
}
