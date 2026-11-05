# 009. Android release

- **Status:** Approved
- **Roadmap:** Phase 1, row 009 ([roadmap](../../product/roadmap.md)); depends on all MVP specs (000–008)
- **Related ADRs:** [0001](../../adr/0001-flutter-dart.md), [0002](../../adr/0002-local-first-drift.md), [0005](../../adr/0005-no-auth-in-mvp-supabase-later.md), [0007](../../adr/0007-i18n-ptbr-primary-enus-secondary.md)

## Problem / goal

The MVP features are built, but Habloom only runs as a debug-signed build with the default Flutter launcher icon and splash. Nobody outside the development machine can install it, and the first impression (home screen icon, launch screen, store page) does not match the warm, growing-garden identity. This spec turns the app into a real Android product: final icon and launch screen, a stable app identity, a signed release, an in-app About with the privacy policy and licenses, a Play Store listing in pt-BR and en-US, and a first release on the Play Console internal testing track so real testers can install and update it.

## User stories

- As a user, I want a recognisable Habloom icon on my home screen (including Android themed icons) so that I find the app quickly.
- As a user, I want the app to open on a launch screen that matches its look so that it feels finished and not broken.
- As a user browsing the Play Store in Portuguese or English, I want a clear description and screenshots in my language so that I understand what the app does before installing.
- As a privacy-minded user, I want to read what the app does with my data, from the store and from inside the app, so that I trust a habits tracker with my routine.
- As a user, I want to see which version I have so that I can report problems precisely.
- As a tester, I want to install Habloom from the Play Store internal testing track and receive updates automatically so that I can try each new version.
- As the maintainer, I want a documented, repeatable way to build, sign and upload a release so that every release is the same and the signing key is never lost or leaked.

## Scope

**In:**
- **App identity:** application id `app.habloom`, launcher label "Habloom", version name / version code policy.
- **Launcher icon:** final app icon derived from the logo flower (`FlowerIcon`) on the `primary` green, as an Android adaptive icon (foreground + background), a monochrome layer for Android 13+ themed icons, a legacy icon, and the 512 × 512 store icon.
- **Notification icon:** the small notification icon (spec 006) matches the final flower silhouette.
- **Launch screen:** branded launch screen on all supported Android versions (Android 12+ system splash and the legacy launch background), with no white flash before the first frame.
- **Settings screen:** the settings icon in the Today header opens a new "Configurações" screen listing "Backup e dados" (spec 007, unchanged) and "Sobre o Habloom".
- **About screen:** logo, version, link to the privacy policy, open-source licenses (including the bundled OFL fonts).
- **Signed release build:** release builds signed with an upload key held only by the maintainer, built locally; Play App Signing enabled; build output is an Android App Bundle.
- **Play Store listing** in pt-BR (default) and en-US: app name, short description, full description, store icon, feature graphic, phone screenshots, category Productivity, contact email.
- **Play Console app content:** privacy policy URL, Data safety form, content rating questionnaire, target audience 13+, ads declaration (no ads).
- **Privacy policy** page in pt-BR and en-US, published with GitHub Pages from this repository.
- **Internal testing release:** version `1.0.0` uploaded to the internal testing track and installable by the testers list.
- **Release guide** in the docs: how to bump the version, build, sign, upload, and where the upload key and its backup live.

**Out:**
- Closed, open or production track rollout (follows after internal testing feedback; production also has Play's own testing requirements for new personal accounts).
- iOS / App Store release (Phase 2).
- Analytics, crash reporting, in-app review prompts, in-app updates (Phase 2, ADR needed).
- A marketing website beyond the privacy policy page; a custom domain.
- Dark mode or a new visual identity (the logo stays the provisional flower + "Habloom" wordmark, refined into an icon).
- Other settings (language, theme, first weekday, notification preferences) on the new Settings screen.
- Tablet / Chromebook / Wear OS screenshots and layouts; promotional video.
- Trademark registration (INPI/USPTO).
- Signed builds or store uploads from CI: CI keeps building and testing without the release key.

## Rules and behaviour

### App identity

- The application id is `app.habloom`, final from the first upload (Play never allows changing it).
- The launcher label is "Habloom" in every locale.
- Version name follows `MAJOR.MINOR.PATCH`; the first upload is `1.0.0` with version code `1`. Every later upload to any track increases the version code by 1 (never reused) and bumps the version name: PATCH for fixes, MINOR for new features.
- Earlier debug builds are not upgraded: a debug-signed build with the old id is a different app. Testers uninstall it and can move their data with the JSON export/import of spec 007.

### Icon

- Adaptive icon: the logo flower (`logoPetal` petals, `logoCenter` centre) on a solid `primary` background, inside the safe zone (central 66 dp of 108 dp) so no launcher mask cuts it.
- Monochrome layer: a single-colour silhouette of the same flower, used by Android 13+ themed icons.
- Legacy icon for Android 7.x (minSdk 24, no adaptive icons): the same design, full-bleed.
- Store icon 512 × 512: same design.
- Only design-system colours; no text, emoji or detail that disappears at 48 dp.
- The artwork is reviewed and approved by the product owner before the first upload.

### Launch screen

- Shows the icon centred on the app `background` colour (warm light), so the hand-over to the first app frame (onboarding or Today, spec 008) is seamless.
- No text on the launch screen.
- No artificial delay: it stays only until the app draws its first frame.

### Settings and About

- The settings icon in the Today header opens **Configurações** instead of opening Backup directly. This replaces the entry point of spec 007; the Backup screen itself does not change.
- Configurações lists, in order: "Backup e dados" (opens the spec 007 screen), "Sobre o Habloom" (opens About). Back returns to Today.
- About shows the logo, the tagline, the installed version as "Versão 1.0.0 (1)" (version name and version code), "Política de privacidade" and "Licenças de código aberto".
- "Política de privacidade" opens the policy in the browser, in pt-BR when the app is in Portuguese and in en-US otherwise. If no app can open the link, a message says so and nothing else happens.
- "Licenças de código aberto" opens the standard licenses list, which includes the bundled fonts (Bricolage Grotesque, DM Sans, OFL) besides the package licenses.
- About works offline except the policy link.

### Signing and keys

- The upload key and its passwords never enter the repository (`key.properties`, `*.jks`, `*.keystore` stay git-ignored).
- The upload key has an offline backup in a location the maintainer controls; the release guide records where (never the secret).
- Play App Signing holds the app signing key; losing the upload key is recoverable through Play support.
- A release build without the signing configuration fails with a clear message instead of silently signing with the debug key.
- Debug builds, tests and CI keep working without the release key.

### Store listing and privacy

- pt-BR is the default listing language; en-US is a translation (ADR 0007).
- Category: Productivity. Target audience: 13 and over. No ads.
- Listing text respects Play limits: app name ≤ 30 characters, short description ≤ 80, full description ≤ 4000.
- Listing copy only claims what the MVP does: no accounts, no cloud sync, no widgets, no iOS.
- Screenshots come from the real app with sample data, in the matching language, with no debug banner and no personal data.
- Data safety: no data collected and no data shared by the developer; data stays on the device; Android Auto Backup follows the user's Google account settings; the JSON export goes only where the user saves it.
- The privacy policy says the same in plain language, names the contact email, and is reachable at a public URL without login. The contact email is supplied by the product owner before the listing and the policy are published.

### Internal testing

- The first upload is a release-signed App Bundle on the internal testing track, available to a testers list managed in the Play Console.
- The first upload happens only after all MVP specs (000–008) are Done.
- A tester installing from the Play Store sees the onboarding (spec 008) on a fresh install; later uploads arrive as normal updates without losing data.

## UX

No artboard for the icon, Settings, About or store assets exists yet in the design canvas ([Habloom](https://claude.ai/code/artifact/faa0ab3b-44d5-4976-a6bc-3e4805f1ab79)); they follow [design-system.md](../../design/design-system.md) (stroke icons, no emoji, list rows ≥ 48 dp).

### Configurações

- App bar title: "Configurações"
- Row: database/archive stroke icon, "Backup e dados", subtitle "Exportar e importar seus hábitos", chevron.
- Row: info stroke icon, "Sobre o Habloom", chevron.

### Sobre o Habloom

- App bar title: "Sobre o Habloom"
- Logo (flower + "Habloom" wordmark), tagline "1% melhor a cada dia".
- "Versão 1.0.0 (1)"
- Row: "Política de privacidade", external-link stroke icon.
- Row: "Licenças de código aberto", chevron.
- Error message when the link cannot open: "Não foi possível abrir o link."
- Small screens (360 × 640 dp) and the largest font scale: content scrolls, no overflow.

### Store listing copy (pt-BR, approved)

- **Nome:** "Habloom: hábitos diários"
- **Descrição curta:** "Cresça 1% a cada dia: hábitos, sequências e um jardim que floresce."
- **Descrição completa:**

  > Pequenas ações, repetidas todos os dias, viram grandes mudanças. O Habloom ajuda você a criar hábitos e acompanhar cada dia, sem conta e sem complicação.
  >
  > **Marque seus hábitos em segundos**
  > Abra o app, toque nos hábitos que você cumpriu hoje e veja seu progresso do dia crescer.
  >
  > **Uma sequência que perdoa**
  > Cada dia cumprido aumenta sua sequência. Um dia ruim não apaga tudo: o escudo segura algumas faltas e fica mais forte com 21 e 66 dias seguidos.
  >
  > **Seu mês vira um jardim**
  > Na agenda, cada dia floresce conforme você cumpre seus hábitos: terra, broto, folhas e flor.
  >
  > **Métricas honestas**
  > Taxa de conclusão por semana, mês e ano, recorde de sequência e os dias em que você mais falha.
  >
  > **Lembretes no seu horário**
  > Receba um aviso só nos dias do hábito, no horário que você escolher.
  >
  > **Seus dados ficam com você**
  > Sem login e sem anúncios. Tudo fica no seu celular, e você pode exportar e importar um backup quando quiser.

- en-US translation in plan.md.

### Screenshots (phone, both languages)

1. Today with a few habits, progress ring and streaks.
2. Habit detail with streak, record and shield.
3. Agenda garden for a month with mixed levels.
4. Metrics with the overall chart.
5. New habit form with a reminder.
6. Onboarding Welcome step.

### Launcher and launch screen states

- Launcher: correct under circle, squircle and rounded-square masks; themed icon on Android 13+ when enabled.
- Launch screen: icon centred on `background`, on Android 7–11 and 12+.

## Acceptance criteria

- [ ] AC1: Given a release build on Android 13+, then the launcher shows the final flower-on-green icon under any mask with the label "Habloom", and with themed icons on, the monochrome flower shows.
- [ ] AC2: Given a release build on Android 7–11 (API 24–30), then the launcher shows the same icon (adaptive on 8+, legacy on 7.x) and the label "Habloom".
- [ ] AC3: Given a cold start on Android 12+ and on Android 11 or below, then the launch screen shows the icon on the `background` colour with no white flash, followed by onboarding or Today.
- [ ] AC4: Given a reminder notification (spec 006), then its small icon is the final flower silhouette.
- [ ] AC5: Given the Today screen, when the user taps the settings icon, then Configurações shows "Backup e dados" and "Sobre o Habloom"; "Backup e dados" opens the spec 007 Backup screen; back returns to Today.
- [ ] AC6: Given About, then it shows the logo, "1% melhor a cada dia" and "Versão X.Y.Z (N)" matching the installed version name and code.
- [ ] AC7: Given About in pt-BR, when the user taps "Política de privacidade", then the pt-BR policy opens in the browser; in English, the en-US policy opens; when no app can open it, "Não foi possível abrir o link." shows.
- [ ] AC8: Given About, when the user taps "Licenças de código aberto", then the licenses list opens and includes Bricolage Grotesque and DM Sans (OFL).
- [ ] AC9: All new strings exist in pt-BR and en-US; at 360 × 640 dp and the largest font scale, Configurações and About render without overflow; all targets ≥ 48 dp.
- [ ] AC10: Given the repository without the signing configuration, when a debug build, `flutter test` or CI runs, then it succeeds; when a release build runs, then it fails with a message pointing to the release guide.
- [ ] AC11: Given the signing configuration, when the release App Bundle is built, then it is signed with the upload key, has application id `app.habloom`, version name `1.0.0` and version code `1` (from `pubspec.yaml`).
- [ ] AC12: The repository contains no keystore, `key.properties` or passwords (checked with `git ls-files`).
- [ ] AC13: The privacy policy is public on GitHub Pages in pt-BR and en-US, names the contact email, and its URL is set in the Play Console and used by About.
- [ ] AC14: The Play Store listing exists in pt-BR (default) and en-US with the approved name and descriptions within Play limits, store icon 512 × 512, feature graphic 1024 × 500, at least 4 phone screenshots per language, category Productivity and the contact email.
- [ ] AC15: The Data safety form declares no data collected or shared; content rating, target audience 13+ and the no-ads declaration are complete (no pending "App content" tasks).
- [ ] AC16: Given all MVP specs 000–008 are Done and the Definition of Done (AGENTS.md §7) passes on the release commit, then version 1.0.0 (1) is uploaded to internal testing.
- [ ] AC17: Given a tester on the testers list, when they follow the opt-in link, then they install Habloom from the Play Store, see the onboarding on a fresh install, and the app works offline.
- [ ] AC18: Given an upload with version code 2, when it is published to internal testing, then a tester's app updates and keeps its habits, check-ins and onboarding-done state.
- [ ] AC19: The release guide documents the version bump, build, signing, upload, key location and key backup, and following it produces the AC18 upload.

## Open questions

None. Resolved on 2026-11-05:

- OQ1: Application id `app.habloom`.
- OQ2: Icon derived from the existing `FlowerIcon`, flower on `primary` green; reviewed by the product owner.
- OQ3: Launch screen on the app `background` colour.
- OQ4: Privacy policy on GitHub Pages of this repository; the contact email is supplied by the product owner before publishing (not needed to start implementation).
- OQ5: First version `1.0.0` with version code `1`; version code +1 per upload.
- OQ6: Category Productivity; target audience 13+.
- OQ7: Signed builds only on the maintainer's machine; no signing in CI.
- OQ8: Name "Habloom" confirmed; pt-BR listing copy approved as written.
- OQ9: In-app About in this spec, reached through a new Configurações screen opened by the Today settings icon.
- OQ10: Spec 004 must be Done before the first internal upload.

## Changelog

- 2026-11-05: created; open questions OQ1–OQ10 resolved with the product owner; approved.
