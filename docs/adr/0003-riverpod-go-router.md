# 0003. Riverpod for state/DI and go_router for navigation

- **Status:** Accepted
- **Date:** 2026-10-15

## Context

We need a single, testable way to provide dependencies (DB, repositories, clock) and expose reactive state to screens, plus navigation with a persistent bottom bar (Today · Agenda · Metrics) and deep links (e.g. from notifications to a habit).

## Decision

- **Riverpod** (`flutter_riverpod` + `riverpod_generator` + `riverpod_lint`) for state management and dependency injection. Repositories, `Clock` and the database are providers; tests override them.
- **go_router** with `StatefulShellRoute.indexedStack` for the bottom navigation, keeping each tab's state. Routes are defined in `lib/app/router.dart`.

## Alternatives considered

- **Bloc/Cubit:** solid but more boilerplate; DI needs a separate solution (get_it).
- **Provider / setState:** too limited for derived, cross-feature state.
- **Navigator 2.0 by hand / auto_route:** more code; go_router is the officially maintained option.

## Consequences

- Positive: compile-safe providers, easy overrides in tests, streams from Drift map directly to `StreamProvider`s.
- Negative: code generation; the team must follow provider naming conventions.
- Conventions: providers live in `application/`; name them `<thing>Provider`; notifiers end in `Controller` or `Notifier`.
