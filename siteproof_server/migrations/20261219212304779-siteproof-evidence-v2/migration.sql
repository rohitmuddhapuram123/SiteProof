BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "siteproof_proof" ADD COLUMN "stage" text;
ALTER TABLE "siteproof_proof" ADD COLUMN "beforeProofId" bigint;
CREATE UNIQUE INDEX "siteproof_proof_before_uidx" ON "siteproof_proof" USING btree ("beforeProofId");
--
-- ACTION ALTER TABLE
--
ALTER TABLE "siteproof_proof_upload" ADD COLUMN "stage" text;
ALTER TABLE "siteproof_proof_upload" ADD COLUMN "beforeProofId" bigint;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "siteproof_proof"
    ADD CONSTRAINT "siteproof_proof_fk_4"
    FOREIGN KEY("beforeProofId")
    REFERENCES "siteproof_proof"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "siteproof_proof_upload"
    ADD CONSTRAINT "siteproof_proof_upload_fk_2"
    FOREIGN KEY("beforeProofId")
    REFERENCES "siteproof_proof"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- MIGRATION VERSION FOR siteproof
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('siteproof', '20261219212304779-siteproof-evidence-v2', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219212304779-siteproof-evidence-v2', "timestamp" = now();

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
