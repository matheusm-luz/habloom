# 0007. App UI in pt-BR (primary) and en-US (secondary); project internals in English

- **Status:** Accepted
- **Date:** 2026-10-15

## Context

The first audience is Brazilian. The app may expand to other markets, and the codebase may later be opened to other contributors.

## Decision

- **App UI:** localized with `flutter gen-l10n` and ARB files.
  - `lib/l10n/app_pt.arb` is the **template** (primary, pt-BR). `lib/l10n/app_en.arb` is the en-US translation.
  - Supported locales: `pt_BR`, `en_US`. The fallback locale for unsupported device languages is **pt-BR**.
  - No hardcoded user-facing strings in widgets. Plurals and dates use ICU/`intl` (e.g. "1 dia" / "3 dias").
  - Play Store listing in pt-BR and en-US.
- **Internals:** all code, identifiers, comments, docs, specs, ADRs and commit messages are in **English**.

## Alternatives considered

- **pt-BR only:** simpler, but retrofitting i18n later is costly.
- **English as template locale:** the usual default, but the primary copy is written in Portuguese, so pt-BR is the source of truth.

## Consequences

- Positive: correct Portuguese copy from the start; English is ready for expansion.
- Negative: every string change touches two files; CI should check that keys match (spec 000).
