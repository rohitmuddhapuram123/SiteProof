# SiteProof Phase 2 production smoke test

**Target** `siteproof` · `fb84c3ebce2e038789fe58001801be513d446ab6` · [Production API](https://siteproof.api.serverpod.space/)

Use separate accounts and one labeled test job with a **50 m radius** and **two checklist items**. Use only non-sensitive sample photos. For failures, record the test number, UTC time, app build, device, endpoint, and HTTP status or typed error when available. Keep passwords, tokens, OTPs, join codes, signed URLs, photo contents, and precise GPS coordinates out of reports and screenshots.

| # | Test and owner | Exact action | Expected result | If it fails, record |
|---|---|---|---|---|
| 1 | OTP · Sarvani and Mani | Sign in separately with your own email. Request and enter the OTP in the app. | Both sessions sign in and can load their own job list. | Which role failed, whether delivery or verification failed, and time waited. |
| 2 | Create job · Sarvani | Create the labeled job with a site description, known test point, 50 m radius, and two items. | The job appears in the contractor list with an eight-character join code, **0 pending**, and **0% progress**. | Job ID if returned, missing field, or unexpected count. |
| 3 | Join job · Mani | Enter the code Sarvani shares privately. Repeat the join once. | Both calls open the same job with one membership. Worker details omit the join code. | Join or repeat-join step, job ID, and error code. |
| 4 | Retrieve checklist · Sarvani and Mani | Reopen the job and load its checklist in each account. | Both see the same two items in creation order, initially incomplete. | Item count, order, or completion mismatch. |
| 5 | Compress JPEG · Mani | Capture a live sample photo, strip unnecessary metadata, and inspect the exported file size. | Valid `image/jpeg`, **≤409,600 bytes** and **≤4,096 pixels per side**. | Byte count, dimensions, MIME type, and whether capture or export failed. |
| 6 | GPS and geofence · Mani | On Android, capture with a fresh fix well inside the radius, then repeat well outside it. Submit promptly with UTC capture and fix times within 60 seconds of each other. | An accurate inside fix can submit. An accurate outside fix returns `gpsOutsideRadius` and creates no proof. For this job, accuracy worse than 30 m is rejected. | Inside/outside, accuracy in meters, timestamp ages, capture-to-fix gap, and typed error. |
| 7 | Private upload · Mani | Request a ticket for the selected item and exact JPEG size. Use `FileUploader` within five minutes. Check the method and provider using sanitized diagnostics. | Managed GCS uses a signed `PUT` with the raw JPEG and returns HTTP `200` or `204`. | Provider label, HTTP method/status, byte count, and ticket age. |
| 8 | Submit proof · Mani | Submit the uploaded ticket with its capture and GPS data. Retry the same submission once. Create two more valid proofs so item A has two and item B has one. | The retry returns the same proof ID. The three distinct proofs start `pending`. | Proof ID, returned state, retry result, or typed error. |
| 9 | View photo · Sarvani and Mani | Sarvani opens a proof from her review queue. Mani opens his own proof from history. | Both can view the sample photo through a temporary private download. | Role, proof ID, and whether URL issuance or image loading failed. |
| 10 | Expire and refresh · Sarvani | Keep one link in test-client memory. After `expiresAt` (about two minutes), try an uncached fetch, then request a fresh link for the same proof. | The expired fetch is denied and the fresh link loads the image. | Elapsed time and HTTP status for each fetch. |
| 11 | Review proofs · Sarvani | Approve both item A proofs, leaving one approval note blank. Try rejecting item B with a blank reason, then reject it with a short reason. | Both approvals succeed. Blank rejection returns `invalidInput`; rejection with a reason succeeds. | Proof ID, action, returned state, and error code. |
| 12 | Pending counts · Sarvani and Mani | Refresh job details before and after each successful review. | Sarvani sees **3 → 2 → 1 → 0**. Mani sees **0** throughout. | Role, review step, and expected versus actual count. |
| 13 | Approved progress · Sarvani and Mani | Refresh the checklist after each review. | The first approval moves progress to **1/2, 50%**. The second approval on item A and the rejection on item B leave it at **50%**. | Approved-item count, total-item count, percentage, and item states. |
| 14 | Privacy and access · Sarvani and Mani | Before joining in step 3, Mani tries opening the job by ID. After submitting, he tries reviewing his proof. In a signed-out session, request that proof’s photo URL. Check the displayed worker name. | Nonmember access and worker review return `notFoundOrForbidden`. The signed-out request returns HTTP `401`. The display shows a profile name or `Worker` and excludes email. | Role, attempted action, HTTP status or typed error, and whether private data appeared. |
| 15 | Cloud logs · Rohit | Review the `siteproof` Cloud logs for the UTC test window. Sarvani and Mani supply the times of any failed attempts. | No unexpected storage, authentication, or server errors. Compare intentional denials with the checks above. | UTC timestamp, deployment ID, endpoint, severity, and a sanitized error summary. |

If private evidence becomes accessible without authorization, or the upload uses an unexpected provider or method, stop the smoke test and report the sanitized result.

## Results tracking

Use `PASS`, `FAIL`, `BLOCKED`, or `NOT RUN`. Update a row after executing its checklist steps. Leave secrets, private photo contents, and signed links out of both results columns.

| Test # | Responsible person | Status | Actual result | Sanitized failure details |
|---|---|---|---|---|
| 1 | Sarvani and Mani | NOT RUN | — | — |
| 2 | Sarvani | NOT RUN | — | — |
| 3 | Mani | NOT RUN | — | — |
| 4 | Sarvani and Mani | NOT RUN | — | — |
| 5 | Mani | NOT RUN | — | — |
| 6 | Mani | NOT RUN | — | — |
| 7 | Mani | NOT RUN | — | — |
| 8 | Mani | NOT RUN | — | — |
| 9 | Sarvani and Mani | NOT RUN | — | — |
| 10 | Sarvani | NOT RUN | — | — |
| 11 | Sarvani | NOT RUN | — | — |
| 12 | Sarvani and Mani | NOT RUN | — | — |
| 13 | Sarvani and Mani | NOT RUN | — | — |
| 14 | Sarvani and Mani | NOT RUN | — | — |
| 15 | Rohit | NOT RUN | — | — |

[API contract](API_CONTRACT.md) · [Frontend handoff](EVIDENCE_FRONTEND_HANDOFF.md)
