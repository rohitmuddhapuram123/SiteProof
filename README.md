# SiteProof

SiteProof is a mobile-first construction and maintenance verification app for the Yugmora hackathon. A contractor creates a job with a site location, a GPS radius, and a checklist. A worker joins with a job code, takes a live photo, and submits it with their location. The server checks the report against the job radius. The contractor reviews the evidence and approves or rejects the submission.

## Stack and layout

Use Flutter **3.50.3**, Dart, Serverpod **4.2.0**, PostgreSQL, Riverpod, the Serverpod-generated API client, and Serverpod File Storage. Use GitHub for pull requests and Serverpod Cloud for deployment through App Studio.

| Package | Responsibility |
| --- | --- |
| `siteproof_server` | Built-in Serverpod authentication, RPC endpoints, access checks, GPS verification, PostgreSQL models and migrations, and evidence storage |
| `siteproof_client` | Generated Dart client and protocol types consumed by Flutter |
| `siteproof_flutter` | Contractor and worker screens, Riverpod state, and Android camera, location and upload integration |

The Flutter app uses the generated client for RPC calls. PostgreSQL stores job, membership, checklist, evidence and review records. File Storage holds the photo files. The backend checks record ownership and job membership on each request and verifies the location and upload before accepting a submission.

## Local development

Open the cloned repository in **Serverpod App Studio**. Use its preview, logs, restart controls, and migration controls as described in [AGENTS.md](AGENTS.md). The development and test configurations use embedded PostgreSQL. Keep Serverpod's local `siteproof_server/config/passwords.yaml` private. For an existing checkout, keep the existing credentials and database data.

For the optional Docker Compose setup, copy [the example](siteproof_server/.env.example) to `siteproof_server/.env` and supply local values for development and test PostgreSQL and Redis. Use credentials that match any existing databases and the corresponding Serverpod configuration. The example contains empty values so Compose requires each credential to be supplied explicitly. App Studio's embedded PostgreSQL setup does not use this Compose file.

## Working together

| Branch | Owner | Work |
| --- | --- | --- |
| `main` | Rohit | Stable integration via pull requests |
| `feature/backend` | Rohit | Serverpod models, migrations, API contracts, client generation, location verification, integration and deployment |
| `feature/contractor` | Sarvani | Dashboard, job and checklist setup, evidence gallery and review |
| `feature/worker` | Mani | Job joining, live camera, GPS, compression, upload and physical Android testing |

Each teammate works in a separate checkout and Codex session. Coordinate shared Flutter routing, authentication wiring, dependencies and Riverpod providers before editing them. Open pull requests to `main` and preserve teammate commits. Keep credentials, private signing keys, machine settings, local databases, and real evidence photos out of Git.

See [TASKS.md](TASKS.md) for the 12-hour schedule and [API_CONTRACT.md](API_CONTRACT.md) for the draft RPC contract. The demo is complete when an Android device submits a real photo and GPS reading to Serverpod Cloud and the contractor reviews it.
