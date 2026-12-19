# SiteProof API contract

**Approved MVP contract.** Backend Phase 1 implements the five job RPCs below against Serverpod 4.2.0. The evidence schema and DTOs are generated in Phase 1. The evidence RPCs are scheduled for Phase 2, with Android compression, GPS accuracy, and upload compatibility pending Mani's confirmation. Flutter uses the existing authenticated `Client`. PostgreSQL holds application records, and Serverpod private file storage holds photo bytes.

## Database schema

Each timestamp is UTC. Application table IDs are server-generated PostgreSQL-backed `int` values unless specified. Authentication references use `UuidValue` and refer to the existing Serverpod `AuthUser`. Define table models and response types in `.spy.yaml` files. Keep persistence fields such as storage paths out of client response types.

| Entity | Fields | Relationships and constraints |
| --- | --- | --- |
| Job | `id int`, `contractorUserId UuidValue`, `createRequestId UuidValue`, `title String`, `siteDescription String`, `latitude double`, `longitude double`, `radiusMeters int`, `joinCode String`, `createdAt DateTime` | One owner, many checklist items and worker memberships. Unique `joinCode` and unique `(contractorUserId, createRequestId)`. Index owned jobs by owner and ID. |
| ChecklistItem | `id int`, `jobId int`, `title String`, `position int` | FK to Job. Unique `(jobId, position)`. Positions start at 0. |
| JobMembership | `id int`, `jobId int`, `workerUserId UuidValue`, `joinedAt DateTime` | FK to Job. Unique `(jobId, workerUserId)`. Index by worker and job for the worker dashboard. |
| ProofUpload | `id UuidValue`, `checklistItemId int`, `workerUserId UuidValue`, `storagePath String`, `contentType String`, `expectedBytes int`, `createdAt DateTime`, `expiresAt DateTime` | Server-generated random UUID. FK to ChecklistItem. Unique storage path. Index expiry. A ticket can have zero or one Proof. |
| Proof | `id int`, `uploadId UuidValue`, `checklistItemId int`, `workerUserId UuidValue`, `latitude double`, `longitude double`, `accuracyMeters double`, `capturedAt DateTime`, `locationReadAt DateTime`, `receivedAt DateTime`, `distanceMeters double`, `status ProofStatus`, `reviewedByUserId UuidValue?`, `reviewedAt DateTime?`, `reviewNote String?` | FK to ProofUpload and ChecklistItem. Unique `uploadId`. Copy the item and worker from the ticket on insertion. Index `(checklistItemId, status)` and worker submissions. The associated ticket retains the private storage reference. |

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
| Review a proof | Pending proofs in this job | Denied | Denied |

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
| `PrepareUploadRequest` | `checklistItemId int`, `contentType String`, `byteCount int` |
| `SubmitProofRequest` | `uploadId UuidValue`, `latitude double`, `longitude double`, `accuracyMeters double`, `capturedAt DateTime`, `locationReadAt DateTime` |
| `GetJobProofsRequest` | `jobId int`, `status ProofStatus?`, `page PageRequest?` |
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
| `ProofView` | `id int`, `jobId int`, `checklistItemId int`, `workerUserId UuidValue`, `workerDisplayName String`, `latitude double`, `longitude double`, `accuracyMeters double`, `capturedAt DateTime`, `locationReadAt DateTime`, `receivedAt DateTime`, `distanceMeters double`, `status ProofStatus`, `reviewedAt DateTime?`, `reviewNote String?` |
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
4. `submitProof` rechecks access and ticket ownership. If a proof already exists for this ticket, return it before checking expiry or GPS again. For a fresh submission, require an unexpired ticket and valid GPS, verify the upload, check the stored length against the ticket and cap, and inspect the bytes as a JPEG with bounded dimensions. Treat MIME metadata as a declaration. The local database provider's `verifyUpload` can return false after a successful earlier verification. A retry may continue if `statFile` confirms the expected already-verified file and the file still passes validation. Insert the pending proof once via the unique upload constraint. A concurrent loser reads back the existing proof.
5. Sign downloads with `session.storage.temporaryDownloadUrl` after checking the proof's owner or current worker membership and matching submitter ID. Proposed TTL is two minutes. Flutter requests another URL on expiry. JWTs, raw storage paths, join codes, signed links, and precise GPS values stay out of application logs. Cloud smoke tests must check photo display and access isolation using separate accounts.
6. Retain submitted evidence throughout the demo. Expired tickets with no proof and their files can be cleaned up in a bounded maintenance job. Coordinate cleanup and final submission on the same ticket and use a grace period beyond ticket expiry. Delete the ticket only after the blob has been removed or is confirmed missing. Retain consumed tickets as long as their proof uses the storage reference.

The local database provider and the managed Cloud provider use the same client flow. The installed 4.2.0 Cloud provider uses native Google Cloud Storage when Cloud storage is configured. Validate signed uploads, overwrite prevention, private image display, and expiry on the real Cloud deployment.

## Review and job progress

- New proofs are `pending`. Only the job owner can change a pending proof to `approved` or `rejected`. Store reviewer identity and UTC review time from the server. Trim notes and limit them to 500 characters. A rejection requires a non-empty reason after trimming. An approval note is optional. Normalize blank approval notes to null.
- Use an atomic conditional update on the pending state. An exact repeat by the same owner with the same normalized decision and note returns the saved result. A different review of a decided proof returns `proofAlreadyReviewed`. To resubmit after a rejection, use a fresh capture and upload ticket for the same item.
- Calculate progress across the job from persisted data. An item is complete if at least one of its proofs is approved. Count distinct completed checklist items, divide by total checklist items, multiply by 100, and floor to an integer. A zero-item job reports 0%. Pending, rejected, and duplicate approvals contribute zero additional progress. Worker proof history is private to the submitting worker and the job owner. Shared progress exposes item completion and checklist counts.
- For contractor summaries, calculate `pendingReviewCount` from all pending proofs across the job's checklist items, independently of proof pagination, cursors, and status filters. Worker summaries always return `0` as a placeholder to preserve the shared `int` field without exposing other workers' submission counts.

## Typed errors

Generate a serializable `SiteProofException` with `code SiteProofErrorCode`, `message String`, and `retryAfterSeconds int?`. Branch on the code in Flutter. Treat the message as safe display text. Handle missing or expired login and transport errors through the existing Serverpod client.

| Code | Behavior |
| --- | --- |
| `invalidInput` | Correct invalid fields such as `siteDescription`, page arguments, file declarations, or review notes. A blank rejection reason produces this error. |
| `notFoundOrForbidden` | Covers unauthorized access by signed-in users and missing records. Use the same response for inaccessible and absent IDs. |
| `invalidJoinCode` | Recheck the code with the contractor. |
| `alreadyJobOwner` | Open the job from the contractor dashboard. |
| `rateLimited` | Wait before retrying. Return the configured window in seconds as a safe upper bound. |
| `requestConflict` | A create request ID was reused with changed input. |
| `uploadExpired` | Request a fresh ticket and recapture if needed. |
| `uploadIncomplete` | Check or retry the transfer while the ticket is valid. |
| `invalidPhoto` | Recapture and export a valid, correctly sized JPEG. |
| `storageUnavailable` | Temporary provider failure. Retry with the same ticket while valid, or renew the download link. |
| `gpsOutsideRadius` | Move within the site radius and recapture. |
| `gpsAccuracyTooLow` | Wait for a more accurate fix and recapture. |
| `gpsTimingInvalid` | Take a fresh photo and GPS reading. Check the device clock if it persists. |
| `proofAlreadyReviewed` | Refresh the review queue and display the recorded decision. |

## Approvals and remaining verification

| Owner | Decision or remaining verification |
| --- | --- |
| Rohit | Approved per-job roles, fixed checklists, eight-character join codes valid throughout the demo, and retention of submitted evidence throughout the demo. Orphan upload cleanup remains a Phase 2 decision. |
| Sarvani | Contractor approval conditions were satisfied in the contract. These cover `siteDescription`, `workerDisplayName`, contractor-only `pendingReviewCount`, and the review, checklist, progress, photo refresh, and typed error behavior specified above. |
| Mani | Pending confirmation on a physical Android device. Verify JPEG compression within 400 KiB, GPS accuracy and timing at the demo site, and Serverpod upload compatibility with the local and Cloud providers. Confirm permission prompts, retry UX, and capture metadata handling. |
| Team | Verify the full demo flow in App Studio and on Serverpod Cloud with distinct contractor, worker, and unauthorized accounts after the evidence RPCs are implemented. |

References: [Serverpod endpoint documentation](https://docs.serverpod.dev/concepts/working-with-endpoints/), [Serverpod 4.x storage API changes](https://docs.serverpod.dev/upgrading/breaking-changes-in-four), [File uploads](https://docs.serverpod.dev/concepts/endpoints-and-apis/file-uploads), [Cloud storage](https://docs.serverpod.dev/cloud/concepts/storage), [Serializable exceptions](https://docs.serverpod.dev/concepts/endpoints-and-apis/error-handling-and-exceptions).
