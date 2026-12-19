import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' show Image, encodeJpg;
import 'package:serverpod/protocol.dart' show CloudStorageDirectDownloadEntry;
import 'package:serverpod/serverpod.dart' show Session, Uuid, UuidValue;
import 'package:serverpod_auth_idp_server/core.dart' show AuthUser, UserProfile;
import 'package:siteproof_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod(
    'Given SiteProof evidence and local private storage',
    (sessionBuilder, endpoints) {
      late Session db;
      late TestSessionBuilder owner;
      late TestSessionBuilder worker;
      late TestSessionBuilder otherWorker;
      late TestSessionBuilder outsider;
      late UuidValue workerId;
      late UuidValue otherId;
      late JobDetails job;
      late int itemId;
      final jpeg = encodeJpg(Image(width: 16, height: 16));

      setUp(() async {
        db = sessionBuilder.build();
        Future<UuidValue> user() async =>
            (await AuthUser.db.insertRow(db, AuthUser(scopeNames: {}))).id!;
        TestSessionBuilder caller(UuidValue identity) =>
            sessionBuilder.copyWith(
              authentication: AuthenticationOverride.authenticationInfo(
                identity.uuid,
                {},
              ),
            );

        owner = caller(await user());
        workerId = await user();
        worker = caller(workerId);
        otherId = await user();
        otherWorker = caller(otherId);
        outsider = caller(await user());
        job = await endpoints.job.createJob(
          owner,
          CreateJobRequest(
            requestId: const Uuid().v4obj(),
            title: 'Loading bay',
            siteDescription: 'Enter by the south stairs',
            latitude: 17.42,
            longitude: 78.45,
            radiusMeters: 25,
            checklistTitles: ['Check gate', 'Check lights'],
          ),
        );
        itemId = job.items.first.id;
        for (final member in [worker, otherWorker]) {
          await endpoints.job.joinJob(
            member,
            JoinJobRequest(code: job.joinCode!),
          );
        }
      });
      tearDown(() async => db.close());

      Future<UploadTicket> prepare(
        TestSessionBuilder caller, {
        int? target,
        int? length,
        String type = 'image/jpeg',
      }) => endpoints.evidence.prepareUpload(
        caller,
        PrepareUploadRequest(
          checklistItemId: target ?? itemId,
          contentType: type,
          byteCount: length ?? jpeg.length,
        ),
      );

      SubmitProofRequest submission(UploadTicket ticket) {
        final now = DateTime.now().toUtc();
        return SubmitProofRequest(
          uploadId: ticket.uploadId,
          latitude: 17.42,
          longitude: 78.45,
          accuracyMeters: 25,
          capturedAt: now,
          locationReadAt: now,
        );
      }

      Future<UploadTicket> uploaded(
        TestSessionBuilder caller, {
        int? target,
      }) async {
        final ticket = await prepare(caller, target: target);
        expect(await _upload(db, ticket, jpeg), 200);
        return ticket;
      }

      Future<ProofView> submit(TestSessionBuilder caller, {int? target}) async {
        final ticket = await uploaded(caller, target: target);
        return endpoints.evidence.submitProof(caller, submission(ticket));
      }

      Future<void> expire(UploadTicket ticket) async {
        final row = (await ProofUpload.db.findById(db, ticket.uploadId))!;
        await ProofUpload.db.updateRow(
          db,
          row.copyWith(
            expiresAt: DateTime.now().toUtc().subtract(
              const Duration(seconds: 1),
            ),
          ),
        );
      }

      test(
        'when anonymous then all five evidence RPCs require login',
        () async {
          final anonymous = sessionBuilder.copyWith(
            authentication: AuthenticationOverride.unauthenticated(),
          );
          final denied = throwsA(isA<ServerpodUnauthenticatedException>());
          final ticket = await prepare(worker);
          await expectLater(prepare(anonymous), denied);
          await expectLater(
            endpoints.evidence.submitProof(anonymous, submission(ticket)),
            denied,
          );
          await expectLater(
            endpoints.evidence.getJobProofs(
              anonymous,
              GetJobProofsRequest(jobId: job.job.id),
            ),
            denied,
          );
          await expectLater(
            endpoints.evidence.getProofPhotoUrl(
              anonymous,
              ProofIdRequest(proofId: 1),
            ),
            denied,
          );
          await expectLater(
            endpoints.evidence.reviewProof(
              anonymous,
              ReviewProofRequest(proofId: 1, decision: ReviewDecision.approve),
            ),
            denied,
          );
        },
      );

      test(
        'when preparing and listing then job membership and valid items are required',
        () async {
          final hidden = throwsA(
            _error(SiteProofErrorCode.notFoundOrForbidden),
          );
          final invalid = throwsA(_error(SiteProofErrorCode.invalidInput));
          await expectLater(prepare(owner), hidden);
          await expectLater(prepare(outsider), hidden);
          await expectLater(prepare(worker, target: 0), invalid);
          await expectLater(prepare(worker, target: 99999999), hidden);
          await expectLater(prepare(worker, type: 'image/png'), invalid);
          await expectLater(prepare(worker, length: 0), invalid);
          await expectLater(prepare(worker, length: 409601), invalid);
          await expectLater(
            endpoints.evidence.getJobProofs(
              outsider,
              GetJobProofsRequest(jobId: job.job.id),
            ),
            hidden,
          );
          await expectLater(
            endpoints.evidence.getJobProofs(
              worker,
              GetJobProofsRequest(
                jobId: job.job.id,
                page: PageRequest(limit: 51),
              ),
            ),
            invalid,
          );
        },
      );

      test(
        'when uploading a JPEG then the server accepts it once and signs private reads',
        () async {
          await UserProfile.db.insertRow(
            db,
            UserProfile(
              authUserId: workerId,
              fullName: '  Gate Inspector  ',
              email: 'private@example.invalid',
            ),
          );
          final ticket = await uploaded(worker);
          final remaining = ticket.expiresAt.difference(DateTime.now().toUtc());
          expect(remaining.inSeconds, inInclusiveRange(285, 300));
          expect(await _upload(db, ticket, jpeg), isNot(200));
          final proof = await endpoints.evidence.submitProof(
            worker,
            submission(ticket),
          );
          expect(proof.status, ProofStatus.pending);
          expect(proof.workerDisplayName, 'Gate Inspector');
          expect(proof.jobId, job.job.id);
          expect(proof.distanceMeters, 0);
          expect(proof.receivedAt.isUtc, isTrue);

          final request = ProofIdRequest(proofId: proof.id);
          final workerUrl = await endpoints.evidence.getProofPhotoUrl(
            worker,
            request,
          );
          final ownerUrl = await endpoints.evidence.getProofPhotoUrl(
            owner,
            request,
          );
          expect(
            workerUrl.expiresAt.difference(DateTime.now().toUtc()).inSeconds,
            inInclusiveRange(110, 120),
          );
          expect(workerUrl.url != ownerUrl.url, isTrue);
          final (status, bytes) = await _http(db, 'GET', ownerUrl.url);
          expect(status, 200);
          expect(bytes, jpeg);
          final unsigned = ownerUrl.url.replace(
            queryParameters: {
              ...ownerUrl.url.queryParameters,
              'key': 'invalid',
            },
          );
          final (denied, _) = await _http(db, 'GET', unsigned);
          expect(denied, isNot(200));
          await CloudStorageDirectDownloadEntry.db.updateWhere(
            db,
            where: (grant) =>
                grant.authKey.equals(ownerUrl.url.queryParameters['key']!),
            columnValues: (grant) => [
              grant.expiration(
                DateTime.now().toUtc().subtract(const Duration(seconds: 1)),
              ),
            ],
          );
          final (expired, _) = await _http(db, 'GET', ownerUrl.url);
          expect(expired, isNot(200));
          final refreshed = await endpoints.evidence.getProofPhotoUrl(
            owner,
            request,
          );
          final (freshStatus, freshBytes) = await _http(
            db,
            'GET',
            refreshed.url,
          );
          expect(freshStatus, 200);
          expect(freshBytes, jpeg);
        },
      );

      test(
        'when upload is missing, wrong-sized, or corrupt then no proof is stored',
        () async {
          final ticket = await prepare(worker);
          final incomplete = throwsA(
            _error(SiteProofErrorCode.uploadIncomplete),
          );
          final invalid = throwsA(_error(SiteProofErrorCode.invalidPhoto));
          await expectLater(
            endpoints.evidence.submitProof(worker, submission(ticket)),
            incomplete,
          );
          expect(await _upload(db, ticket, Uint8List(409601)), isNot(200));

          final wrongLength = await prepare(worker, length: jpeg.length - 1);
          final record = (await ProofUpload.db.findById(
            db,
            wrongLength.uploadId,
          ))!;
          await db.storage.storeFile(
            storageId: 'private',
            path: record.storagePath,
            byteData: ByteData.sublistView(jpeg),
          );
          await expectLater(
            endpoints.evidence.submitProof(worker, submission(wrongLength)),
            invalid,
          );

          final corrupt = Uint8List.fromList([
            0xff,
            0xd8,
            0xff,
            0xc0,
            0,
            4,
            8,
            0xff,
            0xd9,
          ]);
          final corruptTicket = await prepare(worker, length: corrupt.length);
          expect(await _upload(db, corruptTicket, corrupt), 200);
          await expectLater(
            endpoints.evidence.submitProof(worker, submission(corruptTicket)),
            invalid,
          );

          final tooWide = encodeJpg(Image(width: 4097, height: 1));
          final wideTicket = await prepare(worker, length: tooWide.length);
          expect(await _upload(db, wideTicket, tooWide), 200);
          await expectLater(
            endpoints.evidence.submitProof(worker, submission(wideTicket)),
            invalid,
          );
          expect(
            await Proof.db.count(
              db,
              where: (row) => row.workerUserId.equals(workerId),
            ),
            0,
          );
        },
      );

      test(
        'when a ticket expired or belongs to another worker then it cannot submit',
        () async {
          final ticket = await uploaded(worker);
          final hidden = throwsA(
            _error(SiteProofErrorCode.notFoundOrForbidden),
          );
          await expectLater(
            endpoints.evidence.submitProof(otherWorker, submission(ticket)),
            hidden,
          );
          await expectLater(
            endpoints.evidence.submitProof(owner, submission(ticket)),
            hidden,
          );
          await expire(ticket);
          await expectLater(
            endpoints.evidence.submitProof(worker, submission(ticket)),
            throwsA(_error(SiteProofErrorCode.uploadExpired)),
          );
        },
      );

      test(
        'when submissions race or a response is lost then they share one proof',
        () async {
          final ticket = await uploaded(worker);
          final request = submission(ticket);
          final outcomes = await Future.wait([
            endpoints.evidence.submitProof(worker, request),
            endpoints.evidence.submitProof(worker, request),
          ]);
          expect(outcomes.map((proof) => proof.id).toSet(), hasLength(1));
          expect(
            await Proof.db.count(
              db,
              where: (proof) => proof.uploadId.equals(ticket.uploadId),
            ),
            1,
          );
          await expire(ticket);
          final saved = await endpoints.evidence.submitProof(
            worker,
            request.copyWith(latitude: 91),
          );
          expect(saved.id, outcomes.first.id);

          await JobMembership.db.deleteWhere(
            db,
            where: (membership) =>
                membership.jobId.equals(job.job.id) &
                membership.workerUserId.equals(workerId),
          );
          await expectLater(
            endpoints.evidence.submitProof(worker, request),
            throwsA(_error(SiteProofErrorCode.notFoundOrForbidden)),
          );
        },
      );

      test(
        'when GPS coordinates, accuracy, radius, or timestamps fail then typed errors are returned',
        () async {
          final ticket = await uploaded(worker);
          final valid = submission(ticket);
          final old = valid.capturedAt.subtract(const Duration(minutes: 6));
          final future = valid.capturedAt.add(const Duration(seconds: 31));
          final skew = valid.capturedAt.subtract(const Duration(seconds: 61));
          for (final (request, code) in [
            (valid.copyWith(latitude: -91), SiteProofErrorCode.invalidInput),
            (valid.copyWith(longitude: 181), SiteProofErrorCode.invalidInput),
            (
              valid.copyWith(accuracyMeters: 0),
              SiteProofErrorCode.gpsAccuracyTooLow,
            ),
            (
              valid.copyWith(accuracyMeters: 25.1),
              SiteProofErrorCode.gpsAccuracyTooLow,
            ),
            (
              valid.copyWith(latitude: 17.421),
              SiteProofErrorCode.gpsOutsideRadius,
            ),
            (
              valid.copyWith(capturedAt: old, locationReadAt: old),
              SiteProofErrorCode.gpsTimingInvalid,
            ),
            (
              valid.copyWith(capturedAt: future, locationReadAt: future),
              SiteProofErrorCode.gpsTimingInvalid,
            ),
            (
              valid.copyWith(locationReadAt: skew),
              SiteProofErrorCode.gpsTimingInvalid,
            ),
          ]) {
            await expectLater(
              endpoints.evidence.submitProof(worker, request),
              throwsA(_error(code)),
            );
          }
          expect(
            await Proof.db.count(
              db,
              where: (proof) => proof.uploadId.equals(ticket.uploadId),
            ),
            0,
          );
          final proof = await endpoints.evidence.submitProof(
            worker,
            valid.copyWith(latitude: 17.4201),
          );
          expect(proof.distanceMeters, closeTo(11.12, 0.05));
          expect(proof.accuracyMeters, 25);
        },
      );

      test(
        'when sharing job membership then proof rows and URLs remain private',
        () async {
          await UserProfile.db.insertRow(
            db,
            UserProfile(
              authUserId: otherId,
              fullName: 'Name private@example.invalid',
              userName: 'private@example.invalid',
              email: 'private@example.invalid',
            ),
          );
          final mine = await submit(worker);
          final theirs = await submit(otherWorker);
          expect(theirs.workerDisplayName, 'Worker');
          final page = await endpoints.evidence.getJobProofs(
            worker,
            GetJobProofsRequest(jobId: job.job.id),
          );
          expect(page.items.map((proof) => proof.id), [mine.id]);
          final hidden = throwsA(
            _error(SiteProofErrorCode.notFoundOrForbidden),
          );
          await expectLater(
            endpoints.evidence.getProofPhotoUrl(
              worker,
              ProofIdRequest(proofId: theirs.id),
            ),
            hidden,
          );
          await expectLater(
            endpoints.evidence.getProofPhotoUrl(
              outsider,
              ProofIdRequest(proofId: mine.id),
            ),
            hidden,
          );
          await expectLater(
            endpoints.evidence.reviewProof(
              worker,
              ReviewProofRequest(
                proofId: mine.id,
                decision: ReviewDecision.approve,
              ),
            ),
            hidden,
          );
        },
      );

      test(
        'when the owner pages then job and status filters precede the cursor',
        () async {
          final first = await submit(worker);
          final second = await submit(otherWorker);
          final third = await submit(worker, target: job.items.last.id);
          await endpoints.evidence.reviewProof(
            owner,
            ReviewProofRequest(
              proofId: second.id,
              decision: ReviewDecision.approve,
            ),
          );
          final page = await endpoints.evidence.getJobProofs(
            owner,
            GetJobProofsRequest(
              jobId: job.job.id,
              status: ProofStatus.pending,
              page: PageRequest(limit: 1),
            ),
          );
          expect(page.items.map((proof) => proof.id), [third.id]);
          expect(page.nextBeforeId, third.id);
          final next = await endpoints.evidence.getJobProofs(
            owner,
            GetJobProofsRequest(
              jobId: job.job.id,
              status: ProofStatus.pending,
              page: PageRequest(limit: 1, beforeId: page.nextBeforeId),
            ),
          );
          expect(next.items.map((proof) => proof.id), [first.id]);
          expect(next.nextBeforeId, isNull);
          final approved = await endpoints.evidence.getJobProofs(
            owner,
            GetJobProofsRequest(
              jobId: job.job.id,
              status: ProofStatus.approved,
            ),
          );
          expect(approved.items.single.id, second.id);
        },
      );

      test(
        'when the owner rejects proof then a reason is required and exact repeats are saved',
        () async {
          final proof = await submit(worker);
          final request = ReviewProofRequest(
            proofId: proof.id,
            decision: ReviewDecision.reject,
          );
          for (final note in [null, '  ', List.filled(501, 'a').join()]) {
            await expectLater(
              endpoints.evidence.reviewProof(
                owner,
                request.copyWith(note: note),
              ),
              throwsA(_error(SiteProofErrorCode.invalidInput)),
            );
          }
          final rejected = await endpoints.evidence.reviewProof(
            owner,
            request.copyWith(note: '  Retake at the gate  '),
          );
          final replay = await endpoints.evidence.reviewProof(
            owner,
            request.copyWith(note: 'Retake at the gate'),
          );
          expect(rejected.reviewNote, 'Retake at the gate');
          expect(rejected.status, ProofStatus.rejected);
          expect(replay.reviewedAt, rejected.reviewedAt);
          await expectLater(
            endpoints.evidence.reviewProof(
              owner,
              request.copyWith(note: 'A different reason'),
            ),
            throwsA(_error(SiteProofErrorCode.proofAlreadyReviewed)),
          );
          final fresh = await submit(worker);
          expect(fresh.status, ProofStatus.pending);
          expect(fresh.id, isNot(proof.id));
        },
      );

      test(
        'when reviews race then exact repeats agree and conflicts lose',
        () async {
          final first = await submit(worker);
          final same = ReviewProofRequest(
            proofId: first.id,
            decision: ReviewDecision.approve,
          );
          final matching = await Future.wait([
            endpoints.evidence.reviewProof(owner, same),
            endpoints.evidence.reviewProof(owner, same.copyWith(note: '   ')),
          ]);
          expect(matching.map((view) => view.status).toSet(), {
            ProofStatus.approved,
          });
          expect(matching.map((view) => view.reviewedAt).toSet(), hasLength(1));
          expect(matching.first.reviewNote, isNull);

          final second = await submit(worker);
          Future<Object> review(ReviewProofRequest request) async {
            try {
              return await endpoints.evidence.reviewProof(owner, request);
            } on SiteProofException catch (error) {
              return error;
            }
          }

          final conflicting = await Future.wait([
            review(
              ReviewProofRequest(
                proofId: second.id,
                decision: ReviewDecision.approve,
              ),
            ),
            review(
              ReviewProofRequest(
                proofId: second.id,
                decision: ReviewDecision.reject,
                note: 'Retake',
              ),
            ),
          ]);
          expect(conflicting.whereType<ProofView>(), hasLength(1));
          expect(
            conflicting.whereType<SiteProofException>().single.code,
            SiteProofErrorCode.proofAlreadyReviewed,
          );
        },
      );

      test(
        'when proof states change then progress counts items and pending totals stay private',
        () async {
          final first = await submit(worker);
          final duplicate = await submit(otherWorker);
          final rejected = await submit(worker, target: job.items.last.id);
          await submit(worker);
          await submit(otherWorker, target: job.items.last.id);
          for (final proof in [first, duplicate]) {
            await endpoints.evidence.reviewProof(
              owner,
              ReviewProofRequest(
                proofId: proof.id,
                decision: ReviewDecision.approve,
              ),
            );
          }
          await endpoints.evidence.reviewProof(
            owner,
            ReviewProofRequest(
              proofId: rejected.id,
              decision: ReviewDecision.reject,
              note: 'Retake',
            ),
          );
          final request = JobIdRequest(jobId: job.job.id);
          final contractor = await endpoints.job.getJobDetails(owner, request);
          final member = await endpoints.job.getJobDetails(worker, request);
          final checklist = await endpoints.job.getChecklist(worker, request);
          expect(contractor.job.pendingReviewCount, 2);
          expect(member.job.pendingReviewCount, 0);
          expect(checklist.progress.approvedItems, 1);
          expect(checklist.progress.percent, 50);
          expect(checklist.items.map((item) => item.isComplete), [true, false]);
        },
      );

      test(
        'when a worker exceeds the ticket budget then only that worker is limited',
        () async {
          for (var attempt = 0; attempt < 20; attempt++) {
            await prepare(worker);
          }
          await expectLater(
            prepare(worker),
            throwsA(_error(SiteProofErrorCode.rateLimited)),
          );
          await prepare(otherWorker);
        },
      );
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}

TypeMatcher<SiteProofException> _error(SiteProofErrorCode code) =>
    isA<SiteProofException>().having((error) => error.code, 'code', code);

Future<int> _upload(
  Session session,
  UploadTicket ticket,
  Uint8List bytes,
) async {
  final description =
      jsonDecode(ticket.uploadDescription) as Map<String, dynamic>;
  expect(description['type'], 'binary');
  final (status, _) = await _http(
    session,
    description['method'] as String? ?? 'POST',
    Uri.parse(description['url'] as String),
    body: bytes,
    headers:
        (description['headers'] as Map?)?.cast<String, String>() ?? const {},
  );
  return status;
}

Future<(int, Uint8List)> _http(
  Session session,
  String method,
  Uri uri, {
  Uint8List? body,
  Map<String, String> headers = const {},
}) async {
  // The test config lets Serverpod bind an ephemeral loopback port.
  final url = uri.port == 0 ? uri.replace(port: session.server.port) : uri;
  final client = HttpClient();
  try {
    final request = await client.openUrl(method, url);
    headers.forEach(request.headers.set);
    if (body != null) {
      request.headers.contentType ??= ContentType.binary;
      request.contentLength = body.length;
      request.add(body);
    }
    final result = await request.close();
    final received = BytesBuilder(copy: false);
    await for (final chunk in result) {
      received.add(chunk);
    }
    return (result.statusCode, received.takeBytes());
  } finally {
    client.close(force: true);
  }
}
