import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' show Image, encodeJpg;
import 'package:serverpod/protocol.dart' show CloudStorageDirectDownloadEntry;
import 'package:serverpod/serverpod.dart'
    show QueryParameters, Session, UploadOptions, Uuid, UuidValue;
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
        ProofStage? stage,
        int? beforeProofId,
      }) => endpoints.evidence.prepareUpload(
        caller,
        PrepareUploadRequest(
          checklistItemId: target ?? itemId,
          contentType: type,
          byteCount: length ?? jpeg.length,
          stage: stage,
          beforeProofId: beforeProofId,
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
        ProofStage? stage,
        int? beforeProofId,
      }) async {
        final ticket = await prepare(
          caller,
          target: target,
          stage: stage,
          beforeProofId: beforeProofId,
        );
        expect(await _upload(db, ticket, jpeg), 200);
        return ticket;
      }

      Future<ProofView> submit(
        TestSessionBuilder caller, {
        int? target,
        ProofStage? stage,
        int? beforeProofId,
      }) async {
        final ticket = await uploaded(
          caller,
          target: target,
          stage: stage,
          beforeProofId: beforeProofId,
        );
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
        'browser RPC stores private JPEGs safely and supports retries',
        () async {
          final ticket = await prepare(worker, stage: ProofStage.before);
          final bytes = ByteData.sublistView(jpeg);
          final hidden = throwsA(
            _error(SiteProofErrorCode.notFoundOrForbidden),
          );
          final invalid = throwsA(_error(SiteProofErrorCode.invalidPhoto));
          final anonymous = sessionBuilder.copyWith(
            authentication: AuthenticationOverride.unauthenticated(),
          );
          await expectLater(
            endpoints.evidence.uploadProofPhoto(
              anonymous,
              ticket.uploadId,
              bytes,
            ),
            throwsA(isA<ServerpodUnauthenticatedException>()),
          );
          await expectLater(
            endpoints.evidence.uploadProofPhoto(
              otherWorker,
              ticket.uploadId,
              bytes,
            ),
            hidden,
          );
          await expectLater(
            endpoints.evidence.uploadProofPhoto(
              worker,
              ticket.uploadId,
              ByteData(jpeg.length),
            ),
            invalid,
          );
          await expectLater(
            endpoints.evidence.uploadProofPhoto(
              worker,
              ticket.uploadId,
              ByteData(jpeg.length - 1),
            ),
            invalid,
          );
          await Future.wait([
            endpoints.evidence.uploadProofPhoto(worker, ticket.uploadId, bytes),
            endpoints.evidence.uploadProofPhoto(worker, ticket.uploadId, bytes),
          ]);
          final before = await endpoints.evidence.submitProof(
            worker,
            submission(ticket),
          );
          final afterTicket = await prepare(
            worker,
            stage: ProofStage.after,
            beforeProofId: before.id,
          );
          await endpoints.evidence.uploadProofPhoto(
            worker,
            afterTicket.uploadId,
            bytes,
          );
          final afterRequest = submission(afterTicket).copyWith(
            capturedAt: before.capturedAt.add(const Duration(seconds: 1)),
            locationReadAt: before.capturedAt.add(const Duration(seconds: 1)),
          );
          final after = await endpoints.evidence.submitProof(
            worker,
            afterRequest,
          );
          expect(after.beforeProofId, before.id);
          final access = await endpoints.evidence.getProofPhotoUrl(
            owner,
            ProofIdRequest(proofId: after.id),
          );
          final (status, downloaded) = await _http(db, 'GET', access.url);
          expect(status, 200);
          expect(downloaded, jpeg);
          await expectLater(
            endpoints.evidence.getProofPhotoUrl(
              outsider,
              ProofIdRequest(proofId: after.id),
            ),
            hidden,
          );
          await expire(ticket);
          await expectLater(
            endpoints.evidence.uploadProofPhoto(worker, ticket.uploadId, bytes),
            throwsA(_error(SiteProofErrorCode.uploadExpired)),
          );
        },
      );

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

      test('a worker can submit photo evidence without GPS', () async {
        final ticket = await uploaded(worker);
        final proof = await endpoints.evidence.submitProof(
          worker,
          SubmitProofRequest(
            uploadId: ticket.uploadId,
            capturedAt: DateTime.now().toUtc(),
          ),
        );
        expect(proof.status, ProofStatus.pending);
        expect(proof.latitude, isNull);
        expect(proof.longitude, isNull);
        expect(proof.accuracyMeters, isNull);
        expect(proof.locationReadAt, isNull);
        expect(proof.distanceMeters, isNull);
      });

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
        'migrated schema accepts legacy wire requests and consumes an outstanding standalone ticket',
        () async {
          final uploadId = const Uuid().v4obj();
          final path = 'proofs/${uploadId.uuid}.jpg';
          // Write the same columns as the pre-V2 server for an outstanding ticket.
          await db.db.unsafeExecute(
            '''
            INSERT INTO siteproof_proof_upload
                ("id", "checklistItemId", "workerUserId", "storagePath",
                 "contentType", "expectedBytes", "createdAt", "expiresAt")
            VALUES (@id::uuid, @item, @worker::uuid, @path, 'image/jpeg', @bytes,
                    now() AT TIME ZONE 'UTC', (now() AT TIME ZONE 'UTC') + interval '5 minutes')
            ''',
            parameters: QueryParameters.named({
              'id': uploadId.uuid,
              'item': itemId,
              'worker': workerId.uuid,
              'path': path,
              'bytes': jpeg.length,
            }),
          );
          final description = await db.storage.createUploadDescription(
            storageId: 'private',
            path: path,
            options: UploadOptions(
              contentLength: jpeg.length,
              maxFileSize: 409600,
              preventOverwrite: true,
            ),
          );
          final outstanding = UploadTicket(
            uploadId: uploadId,
            uploadDescription: description,
            expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 5)),
          );
          expect(await _upload(db, outstanding, jpeg), 200);
          final legacyInput = submission(outstanding);
          final proof = await endpoints.evidence.submitProof(
            worker,
            SubmitProofRequest.fromJson(legacyInput.toJsonForProtocol()),
          );
          expect(proof.stage, isNull);
          expect(proof.beforeProofId, isNull);
          expect(proof.toJsonForProtocol(), isNot(contains('stage')));
          expect(proof.toJsonForProtocol(), isNot(contains('beforeProofId')));
          final fresh = await endpoints.evidence.prepareUpload(
            worker,
            PrepareUploadRequest.fromJson({
              'checklistItemId': itemId,
              'contentType': 'image/jpeg',
              'byteCount': jpeg.length,
            }),
          );
          expect(
            (await ProofUpload.db.findById(db, fresh.uploadId))?.stage,
            isNull,
          );
          final history = await endpoints.evidence.getJobProofs(
            owner,
            GetJobProofsRequest.fromJson({'jobId': job.job.id}),
          );
          expect(history.items.single.id, proof.id);
          final url = await endpoints.evidence.getProofPhotoUrl(
            owner,
            ProofIdRequest.fromJson({'proofId': proof.id}),
          );
          expect((await _http(db, 'GET', url.url)).$2, jpeg);
          final reviewed = await endpoints.evidence.reviewProof(
            owner,
            ReviewProofRequest.fromJson({
              'proofId': proof.id,
              'decision': 'approve',
            }),
          );
          expect(reviewed.status, ProofStatus.approved);
          expect(reviewed.stage, isNull);
        },
      );

      test(
        'a before photo is saved immediately and recovered through fresh history requests',
        () async {
          final ticket = await uploaded(worker, stage: ProofStage.before);
          final request = submission(ticket).copyWith(
            capturedAt: DateTime.now().toUtc().subtract(
              const Duration(minutes: 4),
            ),
            locationReadAt: DateTime.now().toUtc().subtract(
              const Duration(minutes: 4),
            ),
          );
          final before = await endpoints.evidence.submitProof(worker, request);
          expect(before.stage, ProofStage.before);
          expect(before.beforeProofId, isNull);
          final persisted = await Proof.db.findById(db, before.id);
          expect(persisted?.uploadId, ticket.uploadId);
          expect(persisted?.stage, ProofStage.before);
          await expire(ticket);
          final restarted = sessionBuilder.copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              workerId.uuid,
              {},
            ),
          );
          final recovered = await endpoints.evidence.getJobProofs(
            restarted,
            GetJobProofsRequest(jobId: job.job.id, includeBefore: true),
          );
          expect(recovered.items.single.id, before.id);
          expect(
            (await endpoints.evidence.submitProof(restarted, request)).id,
            before.id,
          );
          final expired = await uploaded(
            restarted,
            stage: ProofStage.after,
            beforeProofId: before.id,
          );
          await expire(expired);
          await expectLater(
            endpoints.evidence.submitProof(restarted, submission(expired)),
            throwsA(_error(SiteProofErrorCode.uploadExpired)),
          );
          final after = await submit(
            restarted,
            stage: ProofStage.after,
            beforeProofId: before.id,
          );
          expect(after.stage, ProofStage.after);
          expect(after.beforeProofId, before.id);
          expect(after.status, ProofStatus.pending);
        },
      );

      test(
        'pair scopes, stage combinations, capture ordering and membership are enforced',
        () async {
          final before = await submit(worker, stage: ProofStage.before);
          final standalone = await submit(worker);
          final otherJob = await endpoints.job.createJob(
            owner,
            CreateJobRequest(
              requestId: const Uuid().v4obj(),
              title: 'Other site',
              siteDescription: 'Other site',
              latitude: 17.42,
              longitude: 78.45,
              radiusMeters: 25,
              checklistTitles: ['Other item'],
            ),
          );
          await endpoints.job.joinJob(
            worker,
            JoinJobRequest(code: otherJob.joinCode!),
          );
          for (final invalid in <(ProofStage?, int?)>[
            (null, before.id),
            (ProofStage.before, before.id),
            (ProofStage.after, null),
            (ProofStage.after, 0),
            (ProofStage.after, standalone.id),
          ]) {
            await expectLater(
              prepare(worker, stage: invalid.$1, beforeProofId: invalid.$2),
              throwsA(_error(SiteProofErrorCode.invalidInput)),
            );
          }
          for (final (caller, target, anchor) in [
            (otherWorker, itemId, before.id),
            (outsider, itemId, before.id),
            (owner, itemId, before.id),
            (worker, job.items.last.id, before.id),
            (worker, otherJob.items.single.id, before.id),
            (worker, itemId, 9000000000),
          ]) {
            await expectLater(
              prepare(
                caller,
                target: target,
                stage: ProofStage.after,
                beforeProofId: anchor,
              ),
              throwsA(_error(SiteProofErrorCode.notFoundOrForbidden)),
            );
          }
          final ticket = await uploaded(
            worker,
            stage: ProofStage.after,
            beforeProofId: before.id,
          );
          final bound = (await ProofUpload.db.findById(db, ticket.uploadId))!;
          expect(bound.stage, ProofStage.after);
          expect(bound.beforeProofId, before.id);
          for (final offset in [0, 1]) {
            final capture = before.capturedAt.subtract(
              Duration(seconds: offset),
            );
            await expectLater(
              endpoints.evidence.submitProof(
                worker,
                submission(ticket).copyWith(
                  capturedAt: capture,
                  locationReadAt: capture,
                ),
              ),
              throwsA(_error(SiteProofErrorCode.gpsTimingInvalid)),
            );
          }
          final after = await endpoints.evidence.submitProof(
            worker,
            submission(ticket),
          );
          await expectLater(
            prepare(worker, stage: ProofStage.after, beforeProofId: after.id),
            throwsA(_error(SiteProofErrorCode.invalidInput)),
          );
          for (final photo in [before, after]) {
            final photoRequest = ProofIdRequest(proofId: photo.id);
            for (final caller in [worker, owner]) {
              final url = await endpoints.evidence.getProofPhotoUrl(
                caller,
                photoRequest,
              );
              expect((await _http(db, 'GET', url.url)).$2, jpeg);
              await CloudStorageDirectDownloadEntry.db.updateWhere(
                db,
                where: (grant) =>
                    grant.authKey.equals(url.url.queryParameters['key']!),
                columnValues: (grant) => [
                  grant.expiration(
                    DateTime.now().toUtc().subtract(const Duration(seconds: 1)),
                  ),
                ],
              );
              expect((await _http(db, 'GET', url.url)).$1, isNot(200));
              final refreshed = await endpoints.evidence.getProofPhotoUrl(
                caller,
                photoRequest,
              );
              expect(refreshed.url, isNot(url.url));
              expect((await _http(db, 'GET', refreshed.url)).$2, jpeg);
            }
            await expectLater(
              endpoints.evidence.getProofPhotoUrl(
                otherWorker,
                ProofIdRequest(proofId: photo.id),
              ),
              throwsA(_error(SiteProofErrorCode.notFoundOrForbidden)),
            );
          }
          await JobMembership.db.deleteWhere(
            db,
            where: (member) =>
                member.jobId.equals(job.job.id) &
                member.workerUserId.equals(workerId),
          );
          await expectLater(
            endpoints.evidence.submitProof(worker, submission(ticket)),
            throwsA(_error(SiteProofErrorCode.notFoundOrForbidden)),
          );
          await expectLater(
            endpoints.evidence.getProofPhotoUrl(
              worker,
              ProofIdRequest(proofId: before.id),
            ),
            throwsA(_error(SiteProofErrorCode.notFoundOrForbidden)),
          );
        },
      );

      test(
        'both stages retain GPS, JPEG, byte count and private upload validation',
        () async {
          final anchor = await submit(worker, stage: ProofStage.before);
          final wideJpeg = encodeJpg(Image(width: 4097, height: 1));
          const degreesPerMeter = 180 / (pi * 6371008.8);
          for (final (stage, anchorId) in [
            (ProofStage.before, null),
            (ProofStage.after, anchor.id),
          ]) {
            final ticket = await prepare(
              worker,
              stage: stage,
              beforeProofId: anchorId,
            );
            await expectLater(
              endpoints.evidence.submitProof(worker, submission(ticket)),
              throwsA(_error(SiteProofErrorCode.uploadIncomplete)),
            );
            final corrupt = Uint8List(jpeg.length);
            expect(await _upload(db, ticket, corrupt), 200);
            expect(await _upload(db, ticket, jpeg), isNot(200));
            await expectLater(
              endpoints.evidence.submitProof(worker, submission(ticket)),
              throwsA(_error(SiteProofErrorCode.invalidPhoto)),
            );
            final wrongLength = await prepare(
              worker,
              stage: stage,
              beforeProofId: anchorId,
              length: jpeg.length - 1,
            );
            final delivery = await _upload(db, wrongLength, jpeg);
            await expectLater(
              endpoints.evidence.submitProof(worker, submission(wrongLength)),
              throwsA(
                _error(
                  delivery == 200
                      ? SiteProofErrorCode.invalidPhoto
                      : SiteProofErrorCode.uploadIncomplete,
                ),
              ),
            );
            await expectLater(
              prepare(
                worker,
                stage: stage,
                beforeProofId: anchorId,
                length: 409601,
              ),
              throwsA(_error(SiteProofErrorCode.invalidInput)),
            );
            final wide = await prepare(
              worker,
              stage: stage,
              beforeProofId: anchorId,
              length: wideJpeg.length,
            );
            expect(await _upload(db, wide, wideJpeg), 200);
            await expectLater(
              endpoints.evidence.submitProof(worker, submission(wide)),
              throwsA(_error(SiteProofErrorCode.invalidPhoto)),
            );
            final validJpeg = await uploaded(
              worker,
              stage: stage,
              beforeProofId: anchorId,
            );
            final fix = submission(validJpeg);
            final stale = fix.capturedAt.subtract(const Duration(minutes: 6));
            for (final (input, code) in [
              (
                fix.copyWith(latitude: 91),
                SiteProofErrorCode.invalidInput,
              ),
              (
                fix.copyWith(accuracyMeters: 25.1),
                SiteProofErrorCode.gpsAccuracyTooLow,
              ),
              (
                fix.copyWith(
                  latitude: fix.latitude! + 25.001 * degreesPerMeter,
                ),
                SiteProofErrorCode.gpsOutsideRadius,
              ),
              (
                fix.copyWith(capturedAt: stale, locationReadAt: stale),
                SiteProofErrorCode.gpsTimingInvalid,
              ),
              (
                fix.copyWith(
                  locationReadAt: fix.capturedAt.subtract(
                    const Duration(seconds: 61),
                  ),
                ),
                SiteProofErrorCode.gpsTimingInvalid,
              ),
            ]) {
              await expectLater(
                endpoints.evidence.submitProof(worker, input),
                throwsA(_error(code)),
              );
            }
            for (final rejected in [ticket, wrongLength, wide, validJpeg]) {
              expect(
                await Proof.db.count(
                  db,
                  where: (proof) => proof.uploadId.equals(rejected.uploadId),
                ),
                0,
              );
            }
            final withinRadius = await endpoints.evidence.submitProof(
              worker,
              fix.copyWith(latitude: fix.latitude! + 24.999 * degreesPerMeter),
            );
            expect(withinRadius.distanceMeters, closeTo(24.999, 0.00001));
          }
        },
      );

      test(
        'simultaneous after submissions of the same ticket both return the saved proof',
        () async {
          final before = await submit(worker, stage: ProofStage.before);
          final ticket = await uploaded(
            worker,
            stage: ProofStage.after,
            beforeProofId: before.id,
          );
          final request = submission(ticket);
          final results = await Future.wait([
            endpoints.evidence.submitProof(worker, request),
            endpoints.evidence.submitProof(worker, request),
          ]);
          expect(results.first.id, results.last.id);
          expect(
            await Proof.db.count(
              db,
              where: (row) => row.beforeProofId.equals(before.id),
            ),
            1,
          );
          await expire(ticket);
          final replay = await endpoints.evidence.submitProof(
            worker,
            request.copyWith(latitude: 91),
          );
          expect(replay.id, results.first.id);
          await expectLater(
            endpoints.evidence.submitProof(otherWorker, request),
            throwsA(_error(SiteProofErrorCode.notFoundOrForbidden)),
          );
        },
      );

      test(
        'a filled pair takes precedence over both GPS and upload validation',
        () async {
          final before = await submit(worker, stage: ProofStage.before);
          final losing = await prepare(
            worker,
            stage: ProofStage.after,
            beforeProofId: before.id,
          );
          final winning = await submit(
            worker,
            stage: ProofStage.after,
            beforeProofId: before.id,
          );
          for (final input in [
            submission(losing),
            submission(losing).copyWith(latitude: 91),
          ]) {
            await expectLater(
              endpoints.evidence.submitProof(worker, input),
              throwsA(_error(SiteProofErrorCode.requestConflict)),
            );
          }
          await expectLater(
            endpoints.evidence.submitProof(otherWorker, submission(losing)),
            throwsA(_error(SiteProofErrorCode.notFoundOrForbidden)),
          );
          expect(
            (await Proof.db.findFirstRow(
              db,
              where: (row) => row.beforeProofId.equals(before.id),
            ))?.id,
            winning.id,
          );
          expect(
            await Proof.db.count(
              db,
              where: (row) => row.uploadId.equals(losing.uploadId),
            ),
            0,
          );
        },
      );

      test(
        'worker history recovers open anchors across pages and keeps other evidence private',
        () async {
          final linked = await submit(worker, stage: ProofStage.before);
          final open = await submit(worker, stage: ProofStage.before);
          final private = await submit(otherWorker, stage: ProofStage.before);
          final after = await submit(
            worker,
            stage: ProofStage.after,
            beforeProofId: linked.id,
          );
          final freshSession = sessionBuilder.copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              workerId.uuid,
              {},
            ),
          );
          final matched = <int>{};
          final openIds = <int>[];
          final ids = <int>[];
          int? cursor;
          do {
            final page = await endpoints.evidence.getJobProofs(
              freshSession,
              GetJobProofsRequest(
                jobId: job.job.id,
                includeBefore: true,
                page: PageRequest(limit: 1, beforeId: cursor),
              ),
            );
            final proof = page.items.single;
            ids.add(proof.id);
            if (proof.beforeProofId case final anchor?) matched.add(anchor);
            if (proof.stage == ProofStage.before &&
                !matched.contains(proof.id)) {
              openIds.add(proof.id);
            }
            expect(
              proof.toJsonForProtocol().keys,
              isNot(
                contains(
                  anyOf(
                    'storagePath',
                    'uploadDescription',
                    'url',
                    'email',
                    'authKey',
                  ),
                ),
              ),
            );
            cursor = page.nextBeforeId;
          } while (cursor != null);
          expect(ids, [after.id, open.id, linked.id]);
          expect(openIds, [open.id]);
          for (final id in [private.id, 9000000000]) {
            await expectLater(
              endpoints.evidence.getProofPhotoUrl(
                worker,
                ProofIdRequest(proofId: id),
              ),
              throwsA(_error(SiteProofErrorCode.notFoundOrForbidden)),
            );
          }
          await expectLater(
            endpoints.evidence.getJobProofs(
              outsider,
              GetJobProofsRequest(jobId: job.job.id, includeBefore: true),
            ),
            throwsA(_error(SiteProofErrorCode.notFoundOrForbidden)),
          );
        },
      );

      test(
        'concurrent contractor decisions on a pair retain exactly one review',
        () async {
          final before = await submit(worker, stage: ProofStage.before);
          final after = await submit(
            worker,
            stage: ProofStage.after,
            beforeProofId: before.id,
          );
          final approve = ReviewProofRequest(
            proofId: after.id,
            decision: ReviewDecision.approve,
          );
          final reject = ReviewProofRequest(
            proofId: after.id,
            decision: ReviewDecision.reject,
            note: 'Repair required',
          );
          for (final caller in [worker, otherWorker, outsider]) {
            await expectLater(
              endpoints.evidence.reviewProof(caller, approve),
              throwsA(_error(SiteProofErrorCode.notFoundOrForbidden)),
            );
          }
          Future<Object> attempt(ReviewProofRequest request) async {
            try {
              return await endpoints.evidence.reviewProof(owner, request);
            } on SiteProofException catch (error) {
              return error;
            }
          }

          final results = await Future.wait([
            attempt(approve),
            attempt(reject),
          ]);
          final saved = results.whereType<ProofView>().single;
          expect(saved.beforeProofId, before.id);
          expect(
            results.whereType<SiteProofException>().single.code,
            SiteProofErrorCode.proofAlreadyReviewed,
          );
          final replay =
              await attempt(
                    saved.status == ProofStatus.approved ? approve : reject,
                  )
                  as ProofView;
          expect(replay.reviewedAt, saved.reviewedAt);
          expect(replay.reviewNote, saved.reviewNote);
          final anchor = (await Proof.db.findById(db, before.id))!;
          expect(anchor.status, ProofStatus.pending);
          expect(anchor.reviewedAt, isNull);
          final summary = await endpoints.job.getJobDetails(
            owner,
            JobIdRequest(jobId: job.job.id),
          );
          expect(summary.job.pendingReviewCount, 0);
          expect(
            summary.job.progress.approvedItems,
            saved.status == ProofStatus.approved ? 1 : 0,
          );
        },
      );

      test(
        'same-ticket retries and competing after tickets resolve to one saved pair',
        () async {
          final before = await submit(worker, stage: ProofStage.before);
          final first = await uploaded(
            worker,
            stage: ProofStage.after,
            beforeProofId: before.id,
          );
          final second = await uploaded(
            worker,
            stage: ProofStage.after,
            beforeProofId: before.id,
          );
          final a = submission(first);
          final b = submission(second);
          Future<Object> attempt(SubmitProofRequest request) async {
            try {
              return await endpoints.evidence.submitProof(worker, request);
            } on SiteProofException catch (error) {
              return error;
            }
          }

          final outcomes = await Future.wait([
            attempt(a),
            attempt(a),
            attempt(b),
          ]);
          expect(
            outcomes.whereType<ProofView>().map((proof) => proof.id).toSet(),
            hasLength(1),
          );
          for (final error in outcomes.whereType<SiteProofException>()) {
            expect(error.code, SiteProofErrorCode.requestConflict);
          }
          expect(outcomes[0].runtimeType, outcomes[1].runtimeType);
          expect(outcomes[0] is ProofView, isNot(outcomes[2] is ProofView));
          final linked = await Proof.db.find(
            db,
            where: (proof) => proof.beforeProofId.equals(before.id),
          );
          expect(linked, hasLength(1));
          final winningRequest = linked.single.uploadId == first.uploadId
              ? a
              : b;
          await expire(
            linked.single.uploadId == first.uploadId ? first : second,
          );
          expect(
            (await attempt(winningRequest) as ProofView).id,
            linked.single.id,
          );
          await expectLater(
            prepare(worker, stage: ProofStage.after, beforeProofId: before.id),
            throwsA(_error(SiteProofErrorCode.requestConflict)),
          );
        },
      );

      test(
        'before photos stay out of queues and counters while paired reviews retain history',
        () async {
          final jobRequest = JobIdRequest(jobId: job.job.id);
          Future<JobSummary> summary(TestSessionBuilder caller) async =>
              (await endpoints.job.getJobDetails(caller, jobRequest)).job;
          final before = await submit(worker, stage: ProofStage.before);
          expect((await summary(owner)).pendingReviewCount, 0);
          expect((await summary(owner)).progress.approvedItems, 0);
          final rejected = await submit(
            worker,
            stage: ProofStage.after,
            beforeProofId: before.id,
          );
          final secondBefore = await submit(worker, stage: ProofStage.before);
          final thirdBefore = await submit(
            otherWorker,
            stage: ProofStage.before,
          );
          final secondAfter = await submit(
            worker,
            stage: ProofStage.after,
            beforeProofId: secondBefore.id,
          );
          final thirdAfter = await submit(
            otherWorker,
            stage: ProofStage.after,
            beforeProofId: thirdBefore.id,
          );
          final openBefore = await submit(worker, stage: ProofStage.before);
          final legacy = await submit(otherWorker);
          expect(legacy.stage, isNull);
          expect(legacy.beforeProofId, isNull);
          expect((await summary(owner)).pendingReviewCount, 4);
          expect((await summary(worker)).pendingReviewCount, 0);
          int? cursor;
          final queueIds = <int>[];
          do {
            final page = await endpoints.evidence.getJobProofs(
              owner,
              GetJobProofsRequest(
                jobId: job.job.id,
                status: ProofStatus.pending,
                includeBefore: true,
                page: PageRequest(limit: 1, beforeId: cursor),
              ),
            );
            queueIds.addAll(page.items.map((proof) => proof.id));
            cursor = page.nextBeforeId;
          } while (cursor != null);
          expect(queueIds, [
            legacy.id,
            thirdAfter.id,
            secondAfter.id,
            rejected.id,
          ]);
          final defaultPage = await endpoints.evidence.getJobProofs(
            owner,
            GetJobProofsRequest(jobId: job.job.id),
          );
          expect(defaultPage.items.map((proof) => proof.id), queueIds);
          final history = await endpoints.evidence.getJobProofs(
            worker,
            GetJobProofsRequest(jobId: job.job.id, includeBefore: true),
          );
          expect(history.items.map((proof) => proof.id), [
            openBefore.id,
            secondAfter.id,
            secondBefore.id,
            rejected.id,
            before.id,
          ]);
          Future<ProofView> review(
            int id,
            ReviewDecision decision, [
            String? note,
          ]) => endpoints.evidence.reviewProof(
            owner,
            ReviewProofRequest(
              proofId: id,
              decision: decision,
              note: note,
            ),
          );
          await expectLater(
            review(before.id, ReviewDecision.approve),
            throwsA(_error(SiteProofErrorCode.invalidInput)),
          );
          await expectLater(
            review(rejected.id, ReviewDecision.reject, '  '),
            throwsA(_error(SiteProofErrorCode.invalidInput)),
          );
          expect(
            (await review(
              rejected.id,
              ReviewDecision.reject,
              ' Correct the gate ',
            )).reviewNote,
            'Correct the gate',
          );
          expect(
            (await review(
              rejected.id,
              ReviewDecision.reject,
              'Correct the gate',
            )).id,
            rejected.id,
          );
          await expectLater(
            review(rejected.id, ReviewDecision.approve),
            throwsA(_error(SiteProofErrorCode.proofAlreadyReviewed)),
          );
          for (final proof in [secondAfter, thirdAfter, legacy]) {
            expect(
              (await review(proof.id, ReviewDecision.approve)).status,
              ProofStatus.approved,
            );
          }
          expect((await summary(owner)).pendingReviewCount, 0);
          expect((await summary(owner)).progress.approvedItems, 1);
          expect(
            (await endpoints.job.getChecklist(
              worker,
              jobRequest,
            )).progress.approvedItems,
            1,
          );
          final saved = await Proof.db.findById(db, rejected.id);
          expect(saved?.reviewNote, 'Correct the gate');
          expect(saved?.beforeProofId, before.id);
          await expectLater(
            prepare(worker, stage: ProofStage.after, beforeProofId: before.id),
            throwsA(_error(SiteProofErrorCode.requestConflict)),
          );
          final freshBefore = await submit(worker, stage: ProofStage.before);
          final freshAfter = await submit(
            worker,
            stage: ProofStage.after,
            beforeProofId: freshBefore.id,
          );
          expect(freshAfter.beforeProofId, freshBefore.id);
          expect((await summary(owner)).pendingReviewCount, 1);
          expect((await summary(owner)).progress.approvedItems, 1);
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
