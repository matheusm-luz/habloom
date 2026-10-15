# 0005. No authentication in the MVP; Supabase for accounts and sync later

- **Status:** Accepted
- **Date:** 2026-10-15

## Context

Login adds onboarding friction, backend cost, privacy obligations (LGPD) and development time. The core value (track habits daily) works fully offline. Users still need a way not to lose data when they change phones.

## Decision

- **MVP: no accounts, no backend.** Data lives on the device.
- Backup through **Android Auto Backup** (DB file to the user's Google account) plus **manual JSON export/import**.
- The data model is sync-ready from day one (UUIDv7 ids, `updated_at`, soft deletes; see [ADR 0002](0002-local-first-drift.md)).
- **Phase 2:** optional accounts with **Supabase** (Postgres + Auth with Google and Apple sign-in) and two-way sync, last-write-wins by `updated_at`. The app keeps working without an account.

## Alternatives considered

- **Login required from the start:** high friction for a habits app; not needed for the MVP.
- **Optional login in the MVP:** delays launch; the value is unproven yet.
- **Firebase (Auth + Firestore):** good option, but a NoSQL model that differs from the local SQL schema, with more lock-in. Revisit in the Phase 2 ADR if needed.

## Consequences

- Positive: faster MVP, zero infra cost, strong privacy story.
- Negative: no cross-device sync in MVP; Auto Backup is best-effort.
- Follow-up: a Phase 2 ADR to confirm the provider and the sync protocol.
