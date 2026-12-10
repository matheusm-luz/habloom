# 010. Play internal testing

- **Status:** Approved
- **Roadmap:** Phase 1, row 010 ([roadmap](../../product/roadmap.md)); depends on [009](../009-release-android/spec.md)
- **Related ADRs:** [0005](../../adr/0005-no-auth-in-mvp-supabase-later.md), [0007](../../adr/0007-i18n-ptbr-primary-enus-secondary.md)
- **Origin:** split from spec 009 on 2026-12-10 at the product owner's request. The requirements were approved with spec 009 on 2026-11-05; only their home changed.

## Problem / goal

Spec 009 makes Habloom a branded Android app that is ready to be release-signed, but no release build has been made and nobody outside the development machine can install it yet. This spec creates the upload key and checks a release-signed build on devices, then puts it in testers' hands: the privacy policy goes live at a public URL, the app gets its Play Console listing and app content, version 1.0.0 (1) goes to the internal testing track, and a first update (1.0.1 (2)) proves that updates keep the testers' data and that the release guide is enough to ship.

## User stories

- As a user browsing the Play Store in Portuguese or English, I want a clear description and screenshots in my language so that I understand what the app does before installing.
- As a privacy-minded user, I want to read what the app does with my data, from the store and from inside the app, so that I trust a habits tracker with my routine.
- As a tester, I want to install Habloom from the Play Store internal testing track and receive updates automatically so that I can try each new version.
- As the maintainer, I want to ship an update by following only the release guide so that every release is the same.

## Scope

**In:**
- **Upload key and device check:** the maintainer creates the upload keystore, `android/key.properties` and its offline backup; a release-signed bundle is checked and installed on a physical phone and on emulators.
- **Privacy policy** in pt-BR and en-US, published with GitHub Pages from the public repository `matheusm-luz/habloom-site`, naming the contact email and an effective date.
- **Play Console app:** created with default language pt-BR, free; Play App Signing enabled.
- **Play Store listing** in pt-BR (default) and en-US from `store/android/` (spec 009): app name, short and full description, store icon, feature graphic, phone screenshots, category Productivity, contact email.
- **App content:** privacy policy URL, Data safety form, content rating questionnaire, target audience 13+, ads declaration (no ads), app access.
- **Internal testing release:** version 1.0.0 (1) uploaded and installable by the testers list.
- **First update:** version 1.0.1 (2) uploaded by following the release guide only; the guide is fixed for any step it misses.

**Out:**
- App features or visual changes. The only code change is the version bump to `1.0.1+2` and its test.
- Closed, open or production tracks (production also has Play's own testing requirements for new personal accounts).
- iOS / App Store release (Phase 2).
- Signed builds or store uploads from CI; fastlane.
- A marketing website beyond the privacy policy page; a custom domain.

## Rules and behaviour

- The rules of spec 009 apply unchanged: App identity (version policy), Signing and keys, Store listing and privacy (listing copy, Data safety answers, policy content).
- **Inputs from the product owner**, needed before the step that uses them: the upload key with its offline backup and a physical Android phone (T1), the contact email and the policy's effective date (T2), a Google Play developer account (T3), the testers' email list and a clean test device (T4).
- **Outward-facing steps** are confirmed by the product owner just before they happen: creating the public repository and turning on GitHub Pages, creating the Play Console app, each upload and rollout.
- The first upload happens only after specs 000–009 are Done.
- A tester installing from the Play Store sees the onboarding (spec 008) on a fresh install; later uploads arrive as normal updates without losing data.

## UX

No app screens change. The store listing copy and images are the approved ones in spec 009 (UX › Store listing copy, Screenshots) and `store/android/`.

## Acceptance criteria

- [ ] AC1: The privacy policy is public on GitHub Pages in pt-BR and en-US, names the contact email, passes `dart run tool/check_privacy_policy.dart` against the live URLs, and its URL is set in the Play Console and used by About. (Was spec 009 AC13.)
- [ ] AC2: The Play Store listing exists in pt-BR (default) and en-US with the approved name and descriptions, store icon 512 × 512, feature graphic 1024 × 500, at least 4 phone screenshots per language, category Productivity and the contact email. (Was spec 009 AC14, Play Console part.)
- [ ] AC3: The Data safety form declares no data collected or shared; content rating, target audience 13+ and the no-ads declaration are complete (no pending "App content" tasks). (Was spec 009 AC15.)
- [ ] AC4: Given specs 000–009 are Done and the Definition of Done (AGENTS.md §7) passes on the release commit, then version 1.0.0 (1) is uploaded to internal testing. (Was spec 009 AC16.)
- [ ] AC5: Given a tester on the testers list, when they follow the opt-in link, then they install Habloom from the Play Store, see the onboarding on a fresh install, and the app works offline. (Was spec 009 AC17.)
- [ ] AC6: Given an upload with version code 2, when it is published to internal testing, then a tester's app updates and keeps its habits, check-ins and onboarding-done state. (Was spec 009 AC18.)
- [ ] AC7: Following only the release guide produces the AC6 upload; any missing or wrong step is fixed in the guide. (Was spec 009 AC19, upload part.)
- [ ] AC8: Given the release App Bundle built with the upload key, then `keytool -printcert` shows the upload key and `bundletool dump manifest` shows `app.habloom`, version name `1.0.0` and code `1`; installed on a physical phone and on Android 7 and Android 11 emulators, spec 009 AC1–AC4 and AC6–AC8 hold on the device: icon and label "Habloom" under the launcher masks, themed icon on Android 13+, no white flash on cold start, the flower small icon on a reminder, "Versão 1.0.0 (1)" in About, both policy URLs, both font licenses. (Was the device part of spec 009 AC1–AC4, AC6–AC8 and AC11, task T28.)

## Open questions

None. The product owner inputs are listed in Rules and behaviour.

## Changelog

- 2026-12-10: created by splitting the publishing part out of spec 009 (its AC13–AC18 and the upload part of AC19, tasks T25 and T29–T31); approved. The same day the release-signed device check moved here too (009 T28, now AC8 and T1).
