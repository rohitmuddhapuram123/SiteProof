# SiteProof evidence API handoff

Use the existing authenticated `Client` from `siteproof_client`. Each method below is under `client.evidence`.

| Method | Request | Response |
| --- | --- | --- |
| `prepareUpload` | `PrepareUploadRequest(checklistItemId, contentType, byteCount)` | `Future<UploadTicket>` |
| `submitProof` | `SubmitProofRequest(uploadId, latitude, longitude, accuracyMeters, capturedAt, locationReadAt)` | `Future<ProofView>` |
| `getJobProofs` | `GetJobProofsRequest(jobId, status?, page?)` | `Future<ProofPage>` |
| `getProofPhotoUrl` | `ProofIdRequest(proofId)` | `Future<ProofPhotoUrl>` |
| `reviewProof` | `ReviewProofRequest(proofId, decision, note?)` | `Future<ProofView>` |

- `UploadTicket` contains `uploadId UuidValue`, `uploadDescription String`, and `expiresAt DateTime`.
- `ProofView` contains proof, job, and item IDs as `int`, `workerUserId UuidValue`, `workerDisplayName String`, latitude, longitude, accuracy and calculated distance as `double`, capture, location, receipt and optional review timestamps as `DateTime`, `status ProofStatus`, and `reviewNote String?`. The server uses the worker's profile nickname or name, with a `Worker` fallback.
- `ProofPage` contains `items List<ProofView>` and `nextBeforeId int?`. `PageRequest` accepts `beforeId int?` and `limit int?`. `ProofPhotoUrl` contains `url Uri` and `expiresAt DateTime`.

## Mani · capture and submit

Capture a live photo, strip unnecessary metadata, and export a JPEG with 1–409,600 bytes and at most 4,096 pixels per side. Report finite latitude and longitude in decimal degrees and positive horizontal accuracy in meters. The accuracy limit is the smaller of 30 m and the job radius. Send both timestamps as UTC `DateTime` values, using `.toUtc()` on the original capture and fix times. The server accepts readings up to 5 minutes old, up to 30 seconds in the future, and within 60 seconds of each other. Submit promptly after upload.

```dart
import 'dart:typed_data';
import 'package:siteproof_client/siteproof_client.dart';

// jpeg is the compressed Uint8List captured for this checklist item.
final ticket = await client.evidence.prepareUpload(
  PrepareUploadRequest(
    checklistItemId: itemId,
    contentType: 'image/jpeg',
    byteCount: jpeg.lengthInBytes,
  ),
);
final submission = SubmitProofRequest(
  uploadId: ticket.uploadId,
  latitude: latitude,
  longitude: longitude,
  accuracyMeters: horizontalAccuracyMeters,
  capturedAt: captureTime.toUtc(),
  locationReadAt: gpsFixTime.toUtc(),
);
await FileUploader(ticket.uploadDescription)
    .uploadByteData(ByteData.sublistView(jpeg));
// Finalize even if FileUploader returns false. Storage may have accepted the bytes.
final proof = await client.evidence.submitProof(submission);
```

The authenticated RPC issues an opaque five-minute upload grant for one worker, item, and exact byte length. Keep the description in memory for the current attempt. Use the provider URL and method supplied by `FileUploader` with the raw JPEG bytes as the body. The local database provider uses binary `POST`, its query grant, `Content-Type: application/octet-stream` by default, and the exact `Content-Length`. Native Cloud GCS uses signed `PUT` with the exact headers in the description, including `Content-Type: image/jpeg`, signed length constraints, and the create-only precondition. Authentication for the direct request is the upload grant, so keep the session JWT on the generated RPC calls. Do not send multipart for these two providers. [Serverpod file uploads](https://docs.serverpod.dev/concepts/endpoints-and-apis/file-uploads)

If the transfer returns `false` or its response is lost, try `submitProof` with the same request. On `uploadIncomplete`, start a new `FileUploader` with the same description and bytes while the ticket remains valid, then retry submission. A lost submit response can be retried with the same ticket and no second upload, even after expiry when a proof was already saved. An unused expired ticket or a rejected JPEG requires a new capture or JPEG export and a new ticket.

## Sarvani · list, display, and review

List with `GetJobProofsRequest(jobId: jobId, status: ProofStatus.pending, page: PageRequest(limit: 20))`. The server filters by job, caller and requested status before sorting by descending proof ID. Continue with `PageRequest(limit: 20, beforeId: page.nextBeforeId)` when the cursor is present. Reset the cursor on filter changes or refresh. The default limit is 20 and the maximum is 50. Contractors see proofs for their own jobs. Workers see their own proof rows.

```dart
final photo = await client.evidence.getProofPhotoUrl(
  ProofIdRequest(proofId: proofId),
);
// Give photo.url.toString() to the image loader.
final reviewed = await client.evidence.reviewProof(
  ReviewProofRequest(
    proofId: proofId,
    decision: ReviewDecision.reject,
    note: 'Please retake the photo facing the gate.',
  ),
);
final updated = await client.job.getJobDetails(JobIdRequest(jobId: jobId));
```

The photo URL authorizes a raw `GET` for two minutes. Keep it out of persistent app state and logs. Call `getProofPhotoUrl` again with the same ID when the URL expires or an expired-link load fails. Every refresh checks access. [Serverpod Cloud private storage](https://docs.serverpod.dev/cloud/concepts/storage)

Review actions apply to pending proofs. Reject with a non-blank reason after trimming. An approval note is optional, and notes have a 500-character limit. An exact retry with the same decision and normalized note returns the saved decision. On `proofAlreadyReviewed`, refresh the list and display the saved result. Refresh job details to update the contractor's job-wide pending count and distinct completed checklist items. Workers receive a zero pending count.

## Typed errors

Catch `SiteProofException` and branch on `code`. Handle expired or missing login and network errors through the existing Serverpod client.

| Code | App action |
| --- | --- |
| `invalidInput` | Correct the request fields, JPEG size, cursor, or review note. |
| `notFoundOrForbidden` | Return from the unavailable job, proof, or ticket. |
| `rateLimited` | Wait for `retryAfterSeconds` before requesting another ticket. |
| `uploadIncomplete` | Retry the same bytes with the current ticket if valid. |
| `uploadExpired` | Request a fresh ticket and recapture when needed. |
| `invalidPhoto` | Export or capture a valid JPEG and use a fresh ticket. |
| `storageUnavailable` | Retry later with the same valid ticket or request a fresh photo URL. |
| `gpsAccuracyTooLow` | Wait for a more accurate fix. |
| `gpsOutsideRadius` | Move inside the job radius and recapture. |
| `gpsTimingInvalid` | Recapture and obtain a fresh GPS reading. Check the device clock if it persists. |
| `proofAlreadyReviewed` | Refresh and display the existing review. |

## Verification

The local integration suite exercises direct HTTP upload and download through Serverpod database storage, URL expiry and renewal, GPS thresholds, authorization, pagination, concurrency, and Phase 1 progress. Physical Android camera, compression, location permissions and fix quality, and managed Cloud upload/download still need end-to-end smoke tests with separate contractor and worker accounts. Cloud deployment requires separate approval.
