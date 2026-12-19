# SiteProof API contract

**Draft for team approval.** Names, types, errors and rules in this document are proposals. The generated Serverpod client becomes the implementation contract once the team approves the design.

## Data and access

| Record | Proposed fields |
| --- | --- |
| Job | ID, contractor user ID, title, latitude, longitude, radius in meters, join code and creation time |
| Checklist item | ID, job ID, title and display order |
| Job membership | Job ID, worker user ID and join time. Unique per job and worker. |
| Evidence | ID, checklist item ID, worker user ID, verified storage reference, reported latitude and longitude, accuracy in meters, reported capture time, server receipt time, computed distance, review state, optional reviewer ID and review note |

All methods require a Serverpod-authenticated user. Resolve identity on the server. Contractors can manage only jobs they own. Workers can see and submit evidence for jobs they have joined and can see their own submissions. A join code grants membership in one job. Every evidence read or write checks access through the associated job.

## Proposed operations

| Endpoint method | Request | Response |
| --- | --- | --- |
| `job.create` | Title, coordinates, positive radius in meters, checklist titles | Job details and join code |
| `job.listOwned` | Optional pagination | Jobs owned by the current user |
| `job.listJoined` | Optional pagination | Jobs joined by the current user |
| `job.getDetails` | Job ID | Job and checklist, with join code restricted to the owner |
| `job.updateChecklist` | Job ID and checklist edits | Updated checklist. Preserve items referenced by evidence. |
| `job.join` | Join code | Job and checklist. Repeat joins return the existing membership. |
| `evidence.beginUpload` | Checklist item ID, content type and byte count | Short-lived Serverpod upload description and a server-issued upload ID |
| `evidence.submit` | Upload ID, latitude, longitude, accuracy in meters, capture time in UTC | Pending evidence if storage verification and location checks pass |
| `evidence.listForJob` | Job ID and optional pagination | Evidence metadata visible to the caller and authorized photo access |
| `evidence.review` | Evidence ID, approve or reject decision, optional note | Evidence with its new review state |

## Verification and errors

- Verify that the uploaded file exists at the server-issued path, belongs to the caller and checklist item, and meets photo type and size limits. Require private storage access for evidence photos.
- Validate finite coordinates and their ranges. Compute geodesic distance on the server and accept reported locations on or inside the boundary. Agree on acceptable GPS accuracy, capture age, photo limits, and upload expiry before implementing this contract.
- Store the reported capture time and a server receipt timestamp. A successful radius check establishes proximity based on the reported coordinates. It does not establish that the device or photo metadata is tamper-proof.
- Use `pending`, `approved`, and `rejected` review states. Review moves a pending record once. A successful retry with the same upload ID returns the existing submission.
- Agree on typed failures for invalid input, missing access, invalid join code, unverified upload, out-of-radius location, poor GPS accuracy, and an already-reviewed record. Avoid exposing private job or evidence information in error messages.
