BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "siteproof_proof" ALTER COLUMN "latitude" DROP NOT NULL;
ALTER TABLE "siteproof_proof" ALTER COLUMN "longitude" DROP NOT NULL;
ALTER TABLE "siteproof_proof" ALTER COLUMN "accuracyMeters" DROP NOT NULL;
ALTER TABLE "siteproof_proof" ALTER COLUMN "locationReadAt" DROP NOT NULL;
ALTER TABLE "siteproof_proof" ALTER COLUMN "distanceMeters" DROP NOT NULL;

--
-- MIGRATION VERSION FOR siteproof
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('siteproof', '20261220012214438-optional_worker_location', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261220012214438-optional_worker_location', "timestamp" = now();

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
