BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "action_logs" (
    "id" bigserial PRIMARY KEY,
    "roomId" bigint NOT NULL,
    "participantId" bigint NOT NULL,
    "participantName" text NOT NULL,
    "role" text NOT NULL,
    "attackEventId" bigint NOT NULL,
    "actionName" text NOT NULL,
    "success" boolean NOT NULL,
    "message" text NOT NULL,
    "timestamp" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "action_logs_room_id_idx" ON "action_logs" USING btree ("roomId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "attack_events" (
    "id" bigserial PRIMARY KEY,
    "roomId" bigint NOT NULL,
    "waveNumber" bigint NOT NULL,
    "targetNode" text NOT NULL,
    "attackType" text NOT NULL,
    "title" text NOT NULL,
    "description" text NOT NULL,
    "requiredRole" text NOT NULL,
    "actionLabel" text NOT NULL,
    "dependencyEventId" bigint,
    "severity" bigint NOT NULL,
    "status" text NOT NULL DEFAULT 'active'::text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "resolvedAt" timestamp without time zone
);

-- Indexes
CREATE INDEX "attack_events_room_id_idx" ON "attack_events" USING btree ("roomId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "participants" (
    "id" bigserial PRIMARY KEY,
    "roomId" bigint NOT NULL,
    "nickname" text NOT NULL,
    "role" text NOT NULL,
    "sessionToken" text NOT NULL,
    "actionsTaken" bigint NOT NULL DEFAULT 0,
    "joinedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "participants_room_id_idx" ON "participants" USING btree ("roomId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "rooms" (
    "id" bigserial PRIMARY KEY,
    "code" text NOT NULL,
    "hostToken" text NOT NULL,
    "status" text NOT NULL DEFAULT 'waiting'::text,
    "currentWave" bigint NOT NULL DEFAULT 0,
    "systemHealth" bigint NOT NULL DEFAULT 100,
    "containmentScore" bigint NOT NULL DEFAULT 0,
    "outcome" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "rooms__code__unique_idx" ON "rooms" USING btree ("code");


--
-- MIGRATION VERSION FOR breach_room
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('breach_room', '20261230073347684', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261230073347684', "timestamp" = now();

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
