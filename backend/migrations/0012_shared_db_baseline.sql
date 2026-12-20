-- Baseline on the shared feedme2-db (Dec 2026).
--
-- The original feedme moved off its own D1 database (feedme) into
-- feedme2-db, which it shares with feedme2, wyrd, moviecheck and howler,
-- to stay under the free plan's 10-database limit. Every feedme table
-- there carries the feedme1_ prefix (feedme2 already owns cats, devices,
-- login_qr_tokens and pending_pairings), and wrangler now tracks feedme's
-- migrations in feedme1_d1_migrations (wrangler.toml migrations_table).
--
-- This file recreates the schema that migrations/legacy/schema.sql plus
-- 0001-0011 built in the feedme database, renamed. Those files were applied
-- by hand or by a tolerant loop in CI; they stay in migrations/legacy/ for
-- history only (wrangler reads just the top level of migrations/).
--
-- The data was copied once by scripts/legacy-db-import.mjs in the deploy
-- job, which records the copy in feedme1_legacy_import.

CREATE TABLE feedme1_events (
  id    INTEGER PRIMARY KEY AUTOINCREMENT,
  hid   TEXT NOT NULL,
  ts    INTEGER NOT NULL,
  type  TEXT NOT NULL,
  by    TEXT NOT NULL,
  note  TEXT,
  cat   TEXT NOT NULL DEFAULT 'primary',
  event_id TEXT
);

CREATE TABLE feedme1_households (
  hid        TEXT PRIMARY KEY,
  pin_salt   TEXT NOT NULL,
  pin_hash   TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  name       TEXT NOT NULL DEFAULT '',
  updated_at INTEGER NOT NULL DEFAULT 0,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  sync_interval_sec INTEGER NOT NULL DEFAULT 14400
);

CREATE TABLE feedme1_devices (
  device_id  TEXT PRIMARY KEY,
  home_hid   TEXT NOT NULL,
  joined_at  INTEGER NOT NULL,
  created_at INTEGER NOT NULL DEFAULT 0,
  updated_at INTEGER NOT NULL DEFAULT 0,
  is_deleted INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE feedme1_cats (
  hid                  TEXT NOT NULL,
  slot_id              INTEGER NOT NULL,
  name                 TEXT NOT NULL,
  color                INTEGER NOT NULL DEFAULT 0,
  slug                 TEXT NOT NULL DEFAULT 'C2',
  default_portion_g    INTEGER NOT NULL DEFAULT 40,
  hungry_threshold_sec INTEGER NOT NULL DEFAULT 18000,
  deleted_at           INTEGER,
  created_at           INTEGER NOT NULL DEFAULT 1735689600,
  updated_at           INTEGER NOT NULL DEFAULT 1735689600,
  is_deleted           INTEGER NOT NULL DEFAULT 0,
  schedule_hours       TEXT NOT NULL DEFAULT '[7,12,18,21]',
  uuid                 TEXT,
  PRIMARY KEY (hid, slot_id)
);

CREATE TABLE feedme1_users (
  hid        TEXT NOT NULL,
  slot_id    INTEGER NOT NULL,
  name       TEXT NOT NULL,
  color      INTEGER NOT NULL DEFAULT 0,
  deleted_at INTEGER,
  created_at INTEGER NOT NULL DEFAULT 1735689600,
  updated_at INTEGER NOT NULL DEFAULT 1735689600,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  uuid       TEXT,
  PRIMARY KEY (hid, slot_id)
);

CREATE TABLE feedme1_pending_pairings (
  device_id     TEXT PRIMARY KEY,
  requested_at  INTEGER NOT NULL,
  expires_at    INTEGER NOT NULL,
  home_hid      TEXT,
  confirmed_at  INTEGER,
  device_token  TEXT,
  cancelled_at  INTEGER
);

CREATE TABLE feedme1_pairings (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  device_id     TEXT NOT NULL,
  home_hid      TEXT NOT NULL,
  created_at    INTEGER NOT NULL,
  updated_at    INTEGER NOT NULL,
  is_deleted    INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE feedme1_sync_logs (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  home_hid        TEXT NOT NULL,
  device_id       TEXT NOT NULL,
  ts              INTEGER NOT NULL,
  result          TEXT NOT NULL,
  error_message   TEXT,
  entities_in     INTEGER NOT NULL DEFAULT 0,
  entities_out    INTEGER NOT NULL DEFAULT 0,
  conflicts       INTEGER NOT NULL DEFAULT 0,
  duration_ms     INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE feedme1_login_qr_tokens (
  token       TEXT PRIMARY KEY,
  device_id   TEXT NOT NULL,
  home_hid    TEXT NOT NULL,
  created_at  INTEGER NOT NULL,
  expires_at  INTEGER NOT NULL,
  consumed_at INTEGER
);

CREATE TABLE feedme1_auth_logs (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  home_hid      TEXT,
  ts            INTEGER NOT NULL,
  kind          TEXT NOT NULL,
  identifier    TEXT,
  result        TEXT NOT NULL,
  error_message TEXT,
  duration_ms   INTEGER NOT NULL DEFAULT 0
);

CREATE UNIQUE INDEX feedme1_idx_event_id   ON feedme1_events(event_id);

CREATE INDEX feedme1_idx_hid_cat_ts ON feedme1_events(hid, cat, ts DESC);

CREATE INDEX feedme1_idx_hid_ts     ON feedme1_events(hid, ts DESC);

CREATE INDEX feedme1_idx_devices_home_hid ON feedme1_devices(home_hid);

CREATE UNIQUE INDEX feedme1_idx_cats_uuid ON feedme1_cats(uuid);

CREATE UNIQUE INDEX feedme1_idx_users_uuid ON feedme1_users(uuid);

CREATE INDEX feedme1_idx_pairings_device ON feedme1_pairings(device_id);

CREATE INDEX feedme1_idx_pairings_home   ON feedme1_pairings(home_hid);

CREATE INDEX feedme1_idx_sync_logs_home_ts ON feedme1_sync_logs(home_hid, ts DESC);

CREATE INDEX feedme1_idx_login_qr_device  ON feedme1_login_qr_tokens(device_id);

CREATE INDEX feedme1_idx_login_qr_expires ON feedme1_login_qr_tokens(expires_at);

CREATE INDEX feedme1_idx_auth_logs_home_ts ON feedme1_auth_logs(home_hid, ts DESC);

CREATE INDEX feedme1_idx_auth_logs_ts      ON feedme1_auth_logs(ts DESC);

-- One row once the data from the feedme database has been copied in: the
-- import step skips when it finds it, so redeploys never copy twice.
CREATE TABLE feedme1_legacy_import (
  source      TEXT    PRIMARY KEY,
  imported_at INTEGER NOT NULL,
  row_counts  TEXT    NOT NULL
);
