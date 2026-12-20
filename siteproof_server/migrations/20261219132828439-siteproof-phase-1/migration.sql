BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "siteproof_checklist_item" (
    "id" bigserial PRIMARY KEY,
    "jobId" bigint NOT NULL,
    "title" text NOT NULL,
    "position" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "siteproof_checklist_job_position_uidx" ON "siteproof_checklist_item" USING btree ("jobId", "position");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "siteproof_job" (
    "id" bigserial PRIMARY KEY,
    "contractorUserId" uuid NOT NULL,
    "createRequestId" uuid NOT NULL,
    "title" text NOT NULL,
    "siteDescription" text NOT NULL,
    "latitude" double precision NOT NULL,
    "longitude" double precision NOT NULL,
    "radiusMeters" bigint NOT NULL,
    "joinCode" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "siteproof_job_join_code_uidx" ON "siteproof_job" USING btree ("joinCode");
CREATE UNIQUE INDEX "siteproof_job_create_request_uidx" ON "siteproof_job" USING btree ("contractorUserId", "createRequestId");
CREATE INDEX "siteproof_job_contractor_id_idx" ON "siteproof_job" USING btree ("contractorUserId", "id");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "siteproof_job_membership" (
    "id" bigserial PRIMARY KEY,
    "jobId" bigint NOT NULL,
    "workerUserId" uuid NOT NULL,
    "joinedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "siteproof_membership_job_worker_uidx" ON "siteproof_job_membership" USING btree ("jobId", "workerUserId");
CREATE INDEX "siteproof_membership_worker_job_idx" ON "siteproof_job_membership" USING btree ("workerUserId", "jobId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "siteproof_proof" (
    "id" bigserial PRIMARY KEY,
    "uploadId" uuid NOT NULL,
    "checklistItemId" bigint NOT NULL,
    "workerUserId" uuid NOT NULL,
    "latitude" double precision NOT NULL,
    "longitude" double precision NOT NULL,
    "accuracyMeters" double precision NOT NULL,
    "capturedAt" timestamp without time zone NOT NULL,
    "locationReadAt" timestamp without time zone NOT NULL,
    "receivedAt" timestamp without time zone NOT NULL,
    "distanceMeters" double precision NOT NULL,
    "status" text NOT NULL,
    "reviewedByUserId" uuid,
    "reviewedAt" timestamp without time zone,
    "reviewNote" text
);

-- Indexes
CREATE UNIQUE INDEX "siteproof_proof_upload_uidx" ON "siteproof_proof" USING btree ("uploadId");
CREATE INDEX "siteproof_proof_item_status_idx" ON "siteproof_proof" USING btree ("checklistItemId", "status");
CREATE INDEX "siteproof_proof_worker_item_idx" ON "siteproof_proof" USING btree ("workerUserId", "checklistItemId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "siteproof_proof_upload" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    "checklistItemId" bigint NOT NULL,
    "workerUserId" uuid NOT NULL,
    "storagePath" text NOT NULL,
    "contentType" text NOT NULL,
    "expectedBytes" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "expiresAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "siteproof_upload_storage_path_uidx" ON "siteproof_proof_upload" USING btree ("storagePath");
CREATE INDEX "siteproof_upload_expiry_idx" ON "siteproof_proof_upload" USING btree ("expiresAt");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "siteproof_checklist_item"
    ADD CONSTRAINT "siteproof_checklist_item_fk_0"
    FOREIGN KEY("jobId")
    REFERENCES "siteproof_job"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "siteproof_job"
    ADD CONSTRAINT "siteproof_job_fk_0"
    FOREIGN KEY("contractorUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "siteproof_job_membership"
    ADD CONSTRAINT "siteproof_job_membership_fk_0"
    FOREIGN KEY("jobId")
    REFERENCES "siteproof_job"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "siteproof_job_membership"
    ADD CONSTRAINT "siteproof_job_membership_fk_1"
    FOREIGN KEY("workerUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "siteproof_proof"
    ADD CONSTRAINT "siteproof_proof_fk_0"
    FOREIGN KEY("uploadId")
    REFERENCES "siteproof_proof_upload"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "siteproof_proof"
    ADD CONSTRAINT "siteproof_proof_fk_1"
    FOREIGN KEY("checklistItemId")
    REFERENCES "siteproof_checklist_item"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "siteproof_proof"
    ADD CONSTRAINT "siteproof_proof_fk_2"
    FOREIGN KEY("workerUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "siteproof_proof"
    ADD CONSTRAINT "siteproof_proof_fk_3"
    FOREIGN KEY("reviewedByUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "siteproof_proof_upload"
    ADD CONSTRAINT "siteproof_proof_upload_fk_0"
    FOREIGN KEY("checklistItemId")
    REFERENCES "siteproof_checklist_item"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "siteproof_proof_upload"
    ADD CONSTRAINT "siteproof_proof_upload_fk_1"
    FOREIGN KEY("workerUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR siteproof
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('siteproof', '20261219132828439-siteproof-phase-1', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219132828439-siteproof-phase-1', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
