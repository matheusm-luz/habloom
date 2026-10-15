# 0002. Local-first storage with Drift (SQLite)

- **Status:** Accepted
- **Date:** 2026-10-15

## Context

A habit tracker must work instantly and offline. The MVP has no backend. Metrics need range queries and aggregations over check-ins. Cloud sync may come later.

## Decision

Store all data locally in **SQLite via Drift**.

- Drift gives type-safe queries, reactive `watch()` streams for the UI, versioned migrations with schema tests, and an in-memory DB for tests.
- Every table uses sync-ready columns: `id` (UUIDv7 text), `created_at`, `updated_at`, `deleted_at` (soft delete).
- The DB file is covered by Android Auto Backup.

## Alternatives considered

- **Isar / Hive / ObjectBox (NoSQL):** fast, but weaker for relational queries and aggregations. Isar's maintenance has been uncertain.
- **sqflite (raw SQL):** no type safety, no reactive queries, migrations by hand.
- **Firebase Firestore offline:** pulls in a backend and account model too early, and adds vendor lock-in.

## Consequences

- Positive: reliable, queryable, testable; the SQL model maps to Postgres (Supabase) in Phase 2.
- Negative: needs code generation (`build_runner`); migrations must be disciplined.
- Follow-ups: migration test setup in spec 000/001.
