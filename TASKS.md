# SiteProof implementation schedule

This 12-hour schedule starts when the team can clone the shared baseline. Develop in parallel and integrate through pull requests.

| Window | Rohit · backend and integration | Sarvani · contractor | Mani · worker |
| --- | --- | --- | --- |
| Hour 0–1 | Confirm draft RPCs, ownership rules, types and migration plan | Agree on shared routes and dashboard flow | Confirm Android device readiness, camera and location permission flow |
| Hour 1–4 | Create models, migrations, and authenticated job and checklist operations. Generate client. | Develop dashboard and job and checklist forms | Develop join-by-code UI and validate live camera and GPS capture on Android |
| Hour 4–7 | Implement membership, file upload verification, GPS radius checks and review operations | Connect forms to the generated client and build the evidence gallery | Compress a captured photo, upload it, and submit location and evidence through the client |
| Hour 7–9 | Integrate pull requests, verify permission and state checks, and prepare Cloud settings | Connect evidence list and approve/reject actions | Exercise accepted and out-of-radius submissions, plus permission and upload failures |
| Hour 9–11 | Publish through App Studio and verify Cloud storage and PostgreSQL | Create and review a demo job against Cloud | Install and run the Android build against the Cloud URL and submit live evidence |
| Hour 11–12 | Fix integration defects and rehearse the demo | Rehearse contractor flow and record expected review result | Rehearse physical Android camera, GPS and upload flow |

## Contractor · Phase 1

- [x] Build the contractor dashboard, job form with an editable checklist, job details with a copyable code, evidence gallery, and approve/reject workflow.
- [x] Add feature-level Riverpod state and an in-memory demo repository. Approval updates checklist progress. GPS results are marked as simulated, and evidence photos are placeholders.
- [x] Add the **Contractor demo** action to the existing Serverpod App Studio preview. The dashboard, forms, and reviews share the same demo data during an app session.
- [ ] Connect the repository to Rohit's generated Serverpod client once the contract is approved. Confirm how the backend will store the site description, which the draft create request does not include.
- [ ] Verify authenticated job access, live evidence and server GPS checks with Mani's Android flow against Serverpod Cloud.

## Demo acceptance

- A contractor signs in and creates a job with coordinates, a radius in meters, and a checklist.
- A worker signs in, joins with the job code, takes a live photo, and submits it using the phone's GPS reading.
- The server accepts an in-radius submission and rejects an out-of-radius submission with a clear reason.
- The contractor can view the photo and approve or reject the evidence. A different contractor cannot access it.
- Both roles complete the flow against the deployed Serverpod Cloud backend. Capture the in-radius and out-of-radius test results in the integration pull request.
