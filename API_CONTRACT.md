# SiteProof API contract

**Approved API contract V2.** The existing job and evidence RPCs run on Serverpod 4.2.0. V2 adds before-and-after evidence with the existing authenticated Flutter client, PostgreSQL records, and Serverpod private photo storage. Sarvani and Mani approved the V2 contract. Android compression, GPS accuracy, and upload compatibility still require physical-device verification.

## Database schema

Each timestamp is UTC. Application table IDs are server-generated PostgreSQL-backed `int` values unless specified. Authentication references use `UuidValue` and refer to the existing Serverpod `AuthUser`. Define table models and response types in `.spy.yaml` files. Keep persistence fields such as storage paths out of client response types.

| Entity | Fields | Relationships and constraints |
| --- | --- | --- |
| Job | `id int`, `contractorUserId UuidValue`, `createRequestId UuidValue`, `title String`, `siteDescription String`, `latitude double`, `longitude double`, `radiusMeters int`, `joinCode String`, `createdAt DateTime` | One owner, many checklist items and worker memberships. Unique `joinCode` and unique `(contractorUserId, createRequestId)`. Index owned jobs by owner and ID. |
| ChecklistItem | `id int`, `jobId int`, `title String`, `position int` | FK to Job. Unique `(jobId, position)`. Positions start at 0. |
| JobMembership | `id int`, `jobId int`, `workerUserId UuidValue`, `joinedAt DateTime` | FK to Job. Unique `(jobId, workerUserId)`. Index by worker and job for the worker dashboard. |
| ProofUpload | `id UuidValue`, `checklistItemId int`, `workerUserId UuidValue`, `storagePath String`, `contentType String`, `expectedBytes int`, `createdAt DateTime`, `expiresAt DateTime`, `stage ProofStage?`, `beforeProofId int?` | Server-generated random UUID. FK to ChecklistItem. Unique storage path. Index expiry. A ticket can have zero or one Proof. Optional FK from `beforeProofId` to Proof. |
| Proof | `id int`, `uploadId UuidValue`, `checklistItemId int`, `workerUserId UuidValue`, `latitude double`, `longitude double`, `accuracyMeters double`, `capturedAt DateTime`, `locationReadAt DateTime`, `receivedAt DateTime`, `distanceMeters double`, `status ProofStatus`, `reviewedByUserId UuidValue?`, `reviewedAt DateTime?`, `reviewNote String?`, `stage ProofStage?`, `beforeProofId int?` | FK to ProofUpload and ChecklistItem. Unique `uploadId`. Copy the item and worker from the ticket on insertion. Index `(checklistItemId, status)` and worker submissions. The associated ticket retains the private storage reference. Optional FK from `beforeProofId` to Proof with a unique index that permits multiple null values. |

Derive a proof's job through its checklist item. A signed-in auth account serves as the worker identity, with one membership per joined job. Create the job and checklist in one transaction. Checklist items and site coordinates are fixed after creation so historical GPS checks and progress keep their meaning.

## Authentication and authorization

Keep the repository's `EmailOtpIdpBaseEndpoint`, `JwtRefreshEndpoint`, and Flutter auth session manager. SiteProof endpoint classes require login. Read the user from `session.authenticated?.authUserId` and evaluate access on every call.

| Action | Job owner | Worker with membership | Other signed-in user |
| --- | --- | --- | --- |
| Create a job | Any authenticated account may create its own job under the approved per-job role policy. | Same | Same |
| List jobs | Their owned and joined jobs, filtered by the selected role | Their joined and owned jobs, filtered by the selected role | Their own qualifying jobs |
| Join a job | Can join another owner's job using its valid code | Repeat join returns their existing membership and job details | Can join using a valid code |
| Read job details and checklist | Yes. Job details include the join code and the job-wide pending review count. | Yes. Join code is null and the pending review count is zero. | Denied |
| Prepare or submit a photo | Permitted when acting as a worker on another owner's job | Own uploads only | Denied |
| List proofs or fetch a photo URL | All proofs in this job | Own proofs in this job | Denied |
| Review a proof | Pending after and standalone proofs in this job | Denied | Denied |

An account may own one job and work on another. The selected Flutter dashboard is a display preference. Owner and worker authorization comes from the job and membership rows. Require current membership even for a repeat proof submission or a worker's photo URL request.

## Generated client methods

The method receiver is under `client.job` or `client.evidence`. The server versions take `Session session` as the first argument. Each approved RPC has a single positional request object.

| Client method | Exact request | Exact response | Availability |
| --- | --- | --- | --- |
| `job.createJob` | `CreateJobRequest` | `Future<JobDetails>` | Phase 1 |
| `job.getMyJobs` | `GetMyJobsRequest` | `Future<JobPage>` | Phase 1 |
| `job.joinJob` | `JoinJobRequest` | `Future<JobDetails>` | Phase 1 |
| `job.getJobDetails` | `JobIdRequest` | `Future<JobDetails>` | Phase 1 |
| `job.getChecklist` | `JobIdRequest` | `Future<ChecklistView>` | Phase 1 |
| `evidence.prepareUpload` | `PrepareUploadRequest` | `Future<UploadTicket>` | Phase 2 |
| `evidence.submitProof` | `SubmitProofRequest` | `Future<ProofView>` | Phase 2 |
| `evidence.getJobProofs` | `GetJobProofsRequest` | `Future<ProofPage>` | Phase 2 |
| `evidence.getProofPhotoUrl` | `ProofIdRequest` | `Future<ProofPhotoUrl>` | Phase 2 |
| `evidence.reviewProof` | `ReviewProofRequest` | `Future<ProofView>` | Phase 2 |

`getJobDetails` lets either dashboard reopen a job directly and refresh progress. When a photo URL expires, the gallery or worker history calls `getProofPhotoUrl` again with the same `proofId` for a fresh URL. Each refresh rechecks access. `getJobProofs` doubles as the worker's submission history and the owner's review queue. The earlier draft's owned and joined lists are covered by the role filter in `getMyJobs`.

### Requests

| Type | Fields |
| --- | --- |
| `CreateJobRequest` | `requestId UuidValue`, `title String`, `siteDescription String`, `latitude double`, `longitude double`, `radiusMeters int`, `checklistTitles List<String>` |
| `GetMyJobsRequest` | `role JobRole`, `page PageRequest?` |
| `JoinJobRequest` | `code String` |
| `JobIdRequest` | `jobId int` |
| `ProofIdRequest` | `proofId int` |
| `PrepareUploadRequest` | `checklistItemId int`, `contentType String`, `byteCount int`, `stage ProofStage?`, `beforeProofId int?` |
| `SubmitProofRequest` | `uploadId UuidValue`, `latitude double`, `longitude double`, `accuracyMeters double`, `capturedAt DateTime`, `locationReadAt DateTime` |
| `GetJobProofsRequest` | `jobId int`, `status ProofStatus?`, `page PageRequest?`, `includeBefore bool?` |
| `ReviewProofRequest` | `proofId int`, `decision ReviewDecision`, `note String?` |
| `PageRequest` | `beforeId int?`, `limit int?` |

### Responses

| Type | Fields |
| --- | --- |
| `JobSummary` | `id int`, `title String`, `siteDescription String`, `role JobRole`, `createdAt DateTime`, `progress JobProgress`, `pendingReviewCount int` |
| `JobDetails` | `job JobSummary`, `latitude double`, `longitude double`, `radiusMeters int`, `joinCode String?`, `items List<ChecklistItemView>` |
| `ChecklistView` | `jobId int`, `items List<ChecklistItemView>`, `progress JobProgress` |
| `ChecklistItemView` | `id int`, `title String`, `position int`, `isComplete bool` |
| `JobProgress` | `approvedItems int`, `totalItems int`, `percent int` |
| `JobPage` | `items List<JobSummary>`, `nextBeforeId int?` |
| `UploadTicket` | `uploadId UuidValue`, `uploadDescription String`, `expiresAt DateTime` |
| `ProofView` | `id int`, `jobId int`, `checklistItemId int`, `workerUserId UuidValue`, `workerDisplayName String`, `latitude double`, `longitude double`, `accuracyMeters double`, `capturedAt DateTime`, `locationReadAt DateTime`, `receivedAt DateTime`, `distanceMeters double`, `status ProofStatus`, `reviewedAt DateTime?`, `reviewNote String?`, `stage ProofStage?`, `beforeProofId int?` |
| `ProofPage` | `items List<ProofView>`, `nextBeforeId int?` |
| `ProofPhotoUrl` | `url Uri`, `expiresAt DateTime` |

`JobRole` is `contractor | worker`. `ProofStatus` is `pending | approved | rejected`. `ReviewDecision` is `approve | reject`. Page by descending ID, default 20 and maximum 50. A non-null cursor is the last returned ID when another row exists. Filter by access and requested status before paging. Items are sorted by ascending position. Clear cursors when switching filters or refreshing from the first page.

`JobDetails` includes the site description as `job.siteDescription` through its existing `JobSummary`.

Resolve `ProofView.workerDisplayName` from the submitting worker's authenticated profile or a display-name field on the worker's job membership if the team agrees to add one. Use `Worker` when no valid display name is available. Exclude email addresses from this field and never fall back to the account email.

## Job creation and joining

- Trim the job title and checklist titles. Accept 1–100 characters per title and 1–20 checklist items. Trim `siteDescription` and accept 1–500 characters after trimming. Accept a radius of 25–500 m and finite site coordinates in the bounds below.
- The client creates one `requestId` per create action and reuses it after a network failure. Compare the entire normalized create payload, including the trimmed `siteDescription`, for the same owner and key. An identical retry returns the existing job details. Any change to the normalized payload returns `requestConflict`.
- Generate eight characters using Dart's secure randomness and the alphabet `23456789ABCDEFGHJKLMNPQRSTUVWXYZ`. Enforce uniqueness in PostgreSQL and retry collisions with a new code in a fresh insert attempt. Trim and uppercase on join. Keep the code valid throughout the demo. Only the authenticated owner receives it in API results.
- Use the existing 4.2.0 `DatabaseRateLimiter` in a separate SiteProof namespace. Phase 1 allows 10 join attempts per signed-in user per 10 minutes. The proposed Phase 2 limit is 20 upload tickets per worker per 10 minutes. Key both by auth user ID. Reject the owner's attempt to join their own job. An admitted repeat join returns the same membership using the unique constraint.

## GPS and timestamps

The Phase 2 thresholds below are pending Mani's confirmation on the physical Android demo device.

1. Require finite latitude in −90…90 and finite longitude in −180…180. Require finite horizontal accuracy greater than zero and at most the smaller of 30 m and the job radius.
2. Generate `receivedAt` from the server clock at submission. Accept capture and GPS timestamps up to five minutes old and up to 30 seconds ahead of that time for clock skew. Require the GPS reading to be within 60 seconds of the reported capture. Flutter sends both timestamps in UTC.
3. Calculate Haversine distance in meters from the job point to the reported point using mean Earth radius 6,371,008.8 m. Compare the unrounded distance to the radius. Accept `distanceMeters <= radiusMeters`. GPS accuracy gates the reading and leaves the job radius fixed.
4. Store the phone-reported readings, the server receipt time, and calculated distance. Outside-radius, inaccurate, or stale submissions produce typed errors and no Proof row. The live camera flow is enforced in the Flutter UI. Server checks establish proximity based on the submitted fix. Device and photo authenticity are outside the MVP's verification capabilities.

## Private evidence upload

1. Mani's Flutter flow captures a photo in the app, obtains a fresh GPS reading, and exports a JPEG with unnecessary metadata removed. The proposed limit is 409,600 bytes (400 KiB). This fits within the repository's 512 KiB request limit with room for overhead when local database storage carries the upload body.
2. `prepareUpload` checks membership and the checklist item, accepts `image/jpeg` and a positive byte count within the cap, and creates a five-minute ticket bound to the authenticated worker and item. The server chooses a fresh object path such as `proofs/<uploadId>.jpg` in `private`. Call `session.storage.createUploadDescription` with `UploadOptions` for the TTL, exact length, maximum size, JPEG metadata, and `preventOverwrite: true`. Return the opaque description and ticket ID.
3. Flutter passes the description to Serverpod's `FileUploader` and awaits `upload(stream, byteCount)` or `uploadByteData(bytes)`. A false result can be an ambiguous transfer failure. The client can call `submitProof` to check completion before deciding to retry. If the upload is missing, retry while the ticket is valid. Keep the upload description out of logs and persistent client state.
4. `submitProof` rechecks access and ticket ownership. If a proof already exists for this ticket, return it before checking expiry or GPS again. For a fresh submission, require an unexpired ticket and valid GPS, verify the upload, check the stored length against the ticket and cap, and inspect the bytes as a JPEG with bounded dimensions. Treat MIME metadata as a declaration. The local database provider's `verifyUpload` can return false after a successful earlier verification. A retry may continue if `statFile` confirms the expected already-verified file and the file still passes validation. Insert the pending proof once via the unique upload constraint. A same-ticket concurrent loser reads back the existing proof. For after tickets, a different upload that wins the same before proof results in `requestConflict`.
5. Sign downloads with `session.storage.temporaryDownloadUrl` after checking the proof's owner or current worker membership and matching submitter ID. Proposed TTL is two minutes. Flutter requests another URL on expiry. JWTs, raw storage paths, join codes, signed links, and precise GPS values stay out of application logs. Cloud smoke tests must check photo display and access isolation using separate accounts.
6. Retain submitted evidence throughout the demo. Expired tickets with no proof and their files can be cleaned up in a bounded maintenance job. Coordinate cleanup and final submission on the same ticket and use a grace period beyond ticket expiry. Delete the ticket only after the blob has been removed or is confirmed missing. Retain consumed tickets as long as their proof uses the storage reference.

The local database provider and the managed Cloud provider use the same client flow. The installed 4.2.0 Cloud provider uses native Google Cloud Storage when Cloud storage is configured. Validate signed uploads, overwrite prevention, private image display, and expiry on the real Cloud deployment.

## Review and job progress

- New proofs are `pending`. A before proof stays in that stored state and is excluded from the review queue. Only the job owner can change a pending after or standalone proof to `approved` or `rejected`. Store reviewer identity and UTC review time from the server. Trim notes and limit them to 500 characters. A rejection requires a non-empty reason after trimming. An approval note is optional. Normalize blank approval notes to null.
- Use an atomic conditional update on the pending state. An exact repeat by the same owner with the same normalized decision and note returns the saved result. A different review of a decided proof returns `proofAlreadyReviewed`. To resubmit after a rejection, use a fresh capture and upload ticket for the same item.
- Calculate progress across the job from persisted data. An item is complete if at least one after or standalone proof is approved. Count distinct completed checklist items, divide by total checklist items, multiply by 100, and floor to an integer. A zero-item job reports 0%. Before, pending, and rejected proofs and duplicate approvals contribute zero additional progress. Worker proof history is private to the submitting worker and the job owner. Shared progress exposes item completion and checklist counts.
- For contractor summaries, calculate `pendingReviewCount` from all pending after and standalone proofs across the job's checklist items, independently of proof pagination, cursors, and status filters. Worker summaries always return `0` as a placeholder to preserve the shared `int` field without exposing other workers' submission counts.

## Typed errors

Generate a serializable `SiteProofException` with `code SiteProofErrorCode`, `message String`, and `retryAfterSeconds int?`. Branch on the code in Flutter. Treat the message as safe display text. Handle missing or expired login and transport errors through the existing Serverpod client.

| Code | Behavior |
| --- | --- |
| `invalidInput` | Correct invalid fields such as `siteDescription`, page arguments, file declarations, or review notes. A blank rejection reason produces this error. |
| `notFoundOrForbidden` | Covers unauthorized access by signed-in users and missing records. Use the same response for inaccessible and absent IDs. |
| `invalidJoinCode` | Recheck the code with the contractor. |
| `alreadyJobOwner` | Open the job from the contractor dashboard. |
| `rateLimited` | Wait before retrying. Return the configured window in seconds as a safe upper bound. |
| `requestConflict` | A create request ID was reused with changed input, or a different upload has already linked an after proof to this before proof. |
| `uploadExpired` | Request a fresh ticket and recapture if needed. |
| `uploadIncomplete` | Check or retry the transfer while the ticket is valid. |
| `invalidPhoto` | Recapture and export a valid, correctly sized JPEG. |
| `storageUnavailable` | Temporary provider failure. Retry with the same ticket while valid, or renew the download link. |
| `gpsOutsideRadius` | Move within the site radius and recapture. |
| `gpsAccuracyTooLow` | Wait for a more accurate fix and recapture. |
| `gpsTimingInvalid` | Take a fresh photo and GPS reading. Check the device clock if it persists. |
| `proofAlreadyReviewed` | Refresh the review queue and display the recorded decision. |

## Before-and-after evidence

`ProofStage` serializes by name as `before` or `after`. A null stage and null `beforeProofId` denote standalone evidence. A before proof has no `beforeProofId`. An after proof requires the positive ID of a verified, persisted before proof. The before proof ID identifies the pair. Use separate tickets and private objects for the two photos. A worker can save multiple pairs for the same checklist item. Stage and linkage are immutable once assigned to a ticket or proof.

A saved before proof is displayed as **Before photo saved**. Its stored and wire status is `pending`. It cannot be reviewed directly. Review a pair through the after proof.

After rejection, retain the original pair and its rejection reason in history. Start a new pair with a fresh before photo and a fresh after photo. The fresh before photograph must document the actual condition before corrective work begins. Workers must never recreate the original damaged condition. The original before proof remains linked to the rejected after proof. Standalone resubmission still uses a fresh capture and upload ticket.

### History, pagination, and photo access

- Omitted, null, or false `includeBefore` returns only after and standalone proofs. With `includeBefore: true` and no status filter, include before rows as well. When `status` is supplied, return matching after and standalone proofs only, even if `includeBefore` is true.
- The job owner can read the job's proofs. A current worker member can read only their own proofs in the job. Apply authorization and stage and status filters before the descending proof ID cursor and page limit. Keep the existing default of 20 and maximum of 50, and reset the cursor when changing filters.
- Retrieve either image with `getProofPhotoUrl(ProofIdRequest(proofId: id))`. The server rechecks access and the link from that proof to its private object on each call. Each photo has its own two-minute URL. Refresh each expired URL by its proof ID. Keep signed URLs and upload descriptions out of logs and durable frontend state.

### Validation, pairing, and idempotency

#### Ticket preparation and first submission

1. Require login and current worker membership for the requested checklist item's job during both preparation and submission. Resolve worker identity from the authenticated session. Reject other workers' tickets and prevent the job owner from submitting as a worker on their own job.
2. During preparation, validate the stage and ID combination. For an after ticket, resolve the referenced proof and verify that it belongs to the authenticated worker and the same item and job, has stage `before`, and has no submitted after proof. Recheck these conditions on first submission. A ticket reserves an upload object. Only a saved after proof consumes the before proof.
3. Issue a separate five-minute upload ticket per image for a server-selected private path, exact JPEG byte count from 1 to 409,600, and overwrite prevention. Keep the worker-level 20-ticket budget per ten minutes. At first submission, verify the upload, stored byte length, and JPEG decoding and dimension limits using the existing storage checks. Keep the local already-verified-file recovery behavior.
4. Apply the existing GPS, timestamp, and geofence checks independently to each photo. Coordinates must be finite and in range. Horizontal accuracy must be greater than zero and no greater than the smaller of 30 m and the job radius. Require UTC capture and GPS timestamps within five minutes before to 30 seconds after server receipt and within 60 seconds of each other. Accept an unrounded Haversine distance within the configured radius, including the boundary. For after evidence, also require `capturedAt` to be strictly later than the saved before proof's `capturedAt`. The first photo has already passed its own checks and can be paired later while retained. Only the new photo needs a fresh ticket and capture.
5. Persist the before proof as soon as its upload and capture pass validation. Return its proof ID to the worker without waiting for the after upload. Retain the proof and its consumed ticket and file under the existing evidence retention policy. A failed after upload or submission leaves the before proof available if no after proof has been saved.

#### Retries and concurrent requests

- Authorize the caller and check ticket ownership and current membership before replay. If the same ticket already produced a proof, return the saved proof with its current status before rechecking ticket expiry, capture timing, or whether the pair is already filled. The first accepted submission determines the saved capture and pair metadata. The worker retries an ambiguous result with the same ticket and capture payload.
- Two submissions using the same ticket can produce only one proof. Two distinct after tickets for one anchor can produce only one linked after proof. On a relevant unique violation, read by `uploadId` first and return the caller's existing proof when found. If another upload won the before-proof link, return `requestConflict`. This ordering also handles a same-ticket race reported against the pair uniqueness constraint.
- An expired unused ticket requires a fresh ticket and, if needed, a fresh capture. A lost response alone does not require a new ticket. An unused or failed ticket does not create a proof, a completed pair, or a pending review.

#### Typed errors

Reuse `SiteProofException` and the existing `SiteProofErrorCode` values. The evidence-specific mappings below extend the original error table.

| Error | Evidence behavior |
| --- | --- |
| Unauthenticated | Serverpod authentication rejects the call. Use the existing sign-in and session handling. |
| `invalidInput` | Invalid stage and ID combination, non-positive ID, invalid page or file declaration, out-of-range or non-finite coordinates, a same-scope reference to a proof whose stage is not `before`, an attempt to review a before proof, or an invalid review note. |
| `notFoundOrForbidden` | Missing or inaccessible job, item, proof, or ticket. Use the same safe response for foreign worker, job or item references, missing membership, and unauthorized review or photo access. |
| `requestConflict` | The before proof already has an after proof from another upload, including a concurrent winner. Refresh history. Same-ticket replays return the saved result. |
| `rateLimited` | The worker's ticket budget is exhausted. Use `retryAfterSeconds` as in the approved contract. |
| `uploadExpired` / `uploadIncomplete` | The unused ticket expired, or the file is missing or unverified. For an incomplete upload, check or retry the transfer while valid. |
| `invalidPhoto` / `storageUnavailable` | Stored size or JPEG content failed validation, or the private storage provider failed. Preserve the approved retry and recapture behavior. |
| `gpsOutsideRadius` / `gpsAccuracyTooLow` / `gpsTimingInvalid` | The reported fix fails the radius, accuracy, or timing rules. Equal or reversed before and after capture times also return `gpsTimingInvalid`. |
| `proofAlreadyReviewed` | A decided standalone or after proof received a different review. Exact authorized review replays return the recorded decision. |

Pairing verifies record ownership, matching scope, and reported capture ordering. The existing server checks validate reported GPS and image data. Actual work timing and device authenticity remain outside these checks.

## Migration, client generation, and deployment

1. Add the nullable fields and foreign keys in a new Serverpod migration, with a unique index allowing multiple null `Proof.beforeProofId` values. Keep existing indexes and unique `uploadId`. Leave prior migrations intact. Existing proofs and tickets have a null stage and link, so they remain standalone without a backfill. Preserve all IDs, stored decisions, timestamps, and private objects. Existing approved progress and pending review counts remain the same immediately after migration.
2. Regenerate server protocol and test bindings and the Serverpod client from the model definitions. Verify older serialized requests with omitted fields and older clients decoding after and standalone responses. Keep standalone submissions available through omitted stage fields. Rehearse upgrading the current schema and initializing a fresh schema.
3. Apply the additive schema before serving requests that use the new columns. Roll out the stage-aware server, including the list, review, pending count, and progress filters. Keep paired submissions disabled until old server instances have drained and compatibility checks pass.
4. Enable the updated Contractor and Worker frontends after the stage-aware backend is available everywhere. Verify the private Cloud upload and download flows with approved test accounts. After before rows exist, a backend rollback must keep the stage-aware list, review, and count behavior. Keep the additive schema and evidence intact during rollback.

## Frontend integration examples

### Worker

1. **Save before.** Capture with the live camera, get a fresh GPS fix, and compress to JPEG within 400 KiB. Call `prepareUpload(PrepareUploadRequest(checklistItemId: itemId, contentType: 'image/jpeg', byteCount: bytes.length, stage: ProofStage.before))`. Upload with the returned description using the existing uploader. Submit with the ticket ID, GPS fix, and UTC timestamps. Use the returned `ProofView.id` as the anchor and show **Before photo saved** only after submission succeeds.
2. **Resume later.** Call `getJobProofs(GetJobProofsRequest(jobId: jobId, includeBefore: true))` for the worker's own history. Read pages newest first. A saved after proof has a later ID than its anchor, so retain its `beforeProofId` when walking pages to identify anchors already used. After a restart, find open before proofs from history. Refresh from the first page when reconciling a pairing conflict.
3. **Submit after.** Capture a fresh photo and GPS fix. Repeat the upload and submit flow with `stage: ProofStage.after, beforeProofId: savedBefore.id` in `PrepareUploadRequest`. Show the returned after proof as pending. On an ambiguous submission result, retry using the same upload ID and capture payload. For a second independent pair on the item, start with another before capture.

### Contractor

1. **Open the queue.** Call `getJobProofs(GetJobProofsRequest(jobId: jobId, status: ProofStatus.pending))`. Render standalone proofs as single-photo entries. For a paired after proof, show labeled before and after images fetched using `beforeProofId` and the after proof's `id` respectively. Refresh either expired URL separately.
2. **Review the pair.** Pass the after proof's ID to `reviewProof`. Collect a trimmed non-empty reason for rejection, or optionally a note for approval. Refresh the queue, job summary, and checklist after the decision. A job can have additional pending reviews for an already completed item.
3. **Inspect history.** Use unfiltered history with `includeBefore: true` to see before-only submissions when needed. Mark these as saved before photos and omit review actions.

## Regression acceptance criteria

| Area | Acceptance criteria |
| --- | --- |
| Legacy round trip | Existing client can prepare, submit, list, open, and review standalone evidence after the upgrade. New client decodes omitted fields as null. An outstanding legacy ticket remains usable under its original expiry and validation rules. Existing approved, pending, and rejected rows, decisions, and private links are preserved. |
| Before persistence and recovery | Successful before submission immediately returns one durable proof, recoverable from authenticated history after a restart or lost response. A failed or expired after attempt leaves the before proof available. Pairing later than the original ticket lifetime works with a fresh after capture. |
| Pair integrity | Valid after proof links to the correct before anchor. Malformed combinations, missing IDs, cross-worker, cross-job, cross-item, standalone or after anchors, and equal or reversed capture order fail with the specified errors. Multiple independent pairs can be saved for one checklist item. |
| Authorization and privacy | Anonymous callers are denied. Workers need current membership and may only prepare, submit, replay, list, or open their own evidence. The owner can see both photos and review only eligible proofs in their own job. Other accounts cannot use guessed IDs to distinguish absent and inaccessible evidence. No paths, email addresses used as display names, credentials, signed URLs, or precise GPS values are emitted in application logs. |
| Upload and capture | For each stage, verify exact size, JPEG and dimension validation, overwrite prevention, incomplete and expired upload handling, GPS bounds, accuracy, radius boundary, UTC freshness, and capture-to-fix timing. Invalid captures or uploads create no proof. Exercise local POST and Cloud signed PUT, plus independent expiry and refresh for both private downloads. |
| Idempotency and races | Same-ticket replay returns the same proof, including after expiry or a lost response, while membership remains valid. Concurrent submissions for one ticket create only one proof. Different after tickets racing for the same before proof yield one linked row and a typed conflict for the loser. |
| History and pagination | Default and status-filtered queries omit before proofs. Opt-in unfiltered history includes them, with access and stage filters applied before pagination. A worker can identify open anchors across pages and sees only their own proof history. |
| Review | Direct before-proof review fails. An authorized after approval with no note succeeds. Rejection requires a non-empty trimmed reason. Exact review replay is stable and conflicting concurrent reviews allow one decision. Verify a rejected pair stays in history and a fresh before and after can be submitted as a new pair. The fresh before photo documents the actual condition before corrective work. |
| Counts and progress | Before submission changes neither metric. Each pending after or standalone proof contributes one contractor pending review, independent of pagination. Decisions remove the corresponding pending count. Workers receive zero pending count. Several approved pairs or standalone approvals on the same item produce only one completed item. |
| Migration and rollout | Test an upgrade from the current schema and a fresh database setup. Confirm schema is additive, existing totals and storage references survive, and stage-aware readers are active before before rows can be written. Verify both client versions and a stage-aware rollback path. |

## Approvals and remaining verification

| Owner | Decision or remaining verification |
| --- | --- |
| Rohit | Approved per-job roles, fixed checklists, eight-character join codes valid throughout the demo, and retention of submitted evidence throughout the demo. Orphan upload cleanup remains a Phase 2 decision. |
| Sarvani | Approved V2, including fresh evidence of the actual condition before corrective work after rejection. The original contractor approval conditions were satisfied. These cover `siteDescription`, `workerDisplayName`, contractor-only `pendingReviewCount`, and the review, checklist, progress, photo refresh, and typed error behavior specified above. |
| Mani | Approved V2. Pending confirmation on a physical Android device. Verify JPEG compression within 400 KiB, GPS accuracy and timing at the demo site, and Serverpod upload compatibility with the local and Cloud providers. Confirm permission prompts, retry UX, and capture metadata handling. |
| Team | Verify the full demo flow in App Studio and on Serverpod Cloud with distinct contractor, worker, and unauthorized accounts after the evidence RPCs are implemented. |

References: [Serverpod endpoint documentation](https://docs.serverpod.dev/concepts/working-with-endpoints/), [Serverpod 4.x storage API changes](https://docs.serverpod.dev/upgrading/breaking-changes-in-four), [File uploads](https://docs.serverpod.dev/concepts/endpoints-and-apis/file-uploads), [Cloud storage](https://docs.serverpod.dev/cloud/concepts/storage), [Serializable exceptions](https://docs.serverpod.dev/concepts/endpoints-and-apis/error-handling-and-exceptions).
