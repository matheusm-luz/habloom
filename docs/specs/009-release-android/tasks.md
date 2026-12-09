# 009. Android release: tasks

- **Plan:** [plan.md](plan.md)

Rules: do tasks in order; each task ends with the quality gate green (`dart format --set-exit-if-changed . && flutter analyze && flutter test`); tick the box only after verifying; one Conventional Commit per task (or a few small ones). Work on branch `spec/009-release-android`.

Order note: the code part follows the usual order: core geometry → domain → data → application → strings → presentation → app wiring. As in specs 007 and 008, the ARB keys (T6) come before the presentation layer, because no widget may use a string literal (AGENTS.md rule 9), and the l10n task after the screens (T13) is the en-US check. Most of this spec is not Dart features. After the app wiring come the Android project (identity, signing, brand assets, launch screen), then store and policy content, then docs. The last part is manual: a device check, the Play Console setup and two uploads. There are no goldens. The brand and screenshot generators (`flutter test tool/brand`, `flutter test tool/store`) write committed binaries, and normal tests check only their structure and sizes (plan › Brand assets).

No schema change: the database stays at v5 and there is no migration task.

Blocking inputs from the product owner: the contact email (T25, T29) and the artwork approval (T20). Code tasks T1–T24 do not wait for them.

## Core and domain (pure Dart, test first)

- [x] T1. `FlowerGeometry` extracted from `_FlowerPainter`
  - Do: write `test/core/widgets/flower_geometry_test.dart` first: 24-unit grid; 5 petals of radius 3.6 whose centres are at distance 5.5 from (12, 12), the first at −90° and 72° apart; centre radius 3; outline 0.8; `outerRadius == 5.5 + 3.6`; the silhouette cut-out width is a named parameter with its default. Implement `lib/core/widgets/flower_geometry.dart` (pure Dart, `dart:math` only) and change `_FlowerPainter` in `lib/core/widgets/flower_icon.dart` to read it. Do not change any pixels.
  - Verify: `flutter test test/core/widgets/flower_geometry_test.dart test/core/widgets/flower_icon_test.dart` passes (the existing `flower_icon_test` stays green unchanged).

- [x] T2. Settings domain: `AppVersion`, `AppInfoSource`, `LinkOpener`, `privacyPolicyUrl` (AC6, AC7, AC13, domain part)
  - Do: write `test/features/settings/domain/privacy_policy_test.dart` first: `privacyPolicyUrl('pt') == Uri.parse('https://matheusm-luz.github.io/habloom-site/privacy/')`; `'en'`, `'es'` and `''` give `…/privacy/en/`. Also `test/features/settings/domain/app_version_test.dart`: value equality, `AppVersion('1.0.0', 1)`. Implement `lib/features/settings/domain/app_version.dart`, `app_info_source.dart`, `link_opener.dart`, `privacy_policy.dart`.
  - Verify: `flutter test test/features/settings/domain/` passes; `rg "package:(flutter|drift|riverpod|flutter_riverpod|package_info_plus|url_launcher)|/data/|/application/|/presentation/" lib/features/settings/domain` finds nothing.

## Data

- [x] T3. `PackageInfoAppInfoSource` (AC6, data part)
  - Do: add `package_info_plus: ^10.2` and `url_launcher: ^6.3` to `pubspec.yaml` and run `flutter pub get`. Write `test/features/settings/data/package_info_app_info_source_test.dart` first: `PackageInfo.setMockInitialValues(version: '1.0.0', buildNumber: '1', …)` → `AppVersion('1.0.0', 1)`. Implement `lib/features/settings/data/package_info_app_info_source.dart`.
  - Verify: `flutter test test/features/settings/data/package_info_app_info_source_test.dart` passes; `flutter build apk --debug` exits 0.

- [x] T4. `UrlLauncherLinkOpener` and the `<queries>` intent (AC7, data part)
  - Do: write `test/features/settings/data/url_launcher_link_opener_test.dart` first with a fake `UrlLauncherPlatform`: success → `true` and the call used `LaunchMode.externalApplication`; platform returns `false` → `false`; `PlatformException` → `false`. Extend `test/android/manifest_test.dart` first: the manifest has a `<queries>` `<intent>` with action `android.intent.action.VIEW` and data scheme `https`. Implement `lib/features/settings/data/url_launcher_link_opener.dart` and add the `<queries>` block to `android/app/src/main/AndroidManifest.xml`.
  - Verify: `flutter test test/features/settings/data/ test/android/manifest_test.dart` passes.

## Application

- [x] T5. Settings providers (AC6, AC7, application part)
  - Do: write `test/features/settings/application/settings_providers_test.dart` first (fake `AppInfoSource` and recording `LinkOpener`): `appVersionProvider` resolves to the fake's `AppVersion` and calls `read()` once even when read twice (keep-alive); `privacyPolicyLauncherProvider.open('pt')` asks the opener for the pt URL, `open('en')` for the en URL, and returns the opener's result (`true` and `false`). Implement `lib/features/settings/application/settings_providers.dart` with `riverpod_generator` (`appInfoSourceProvider`, `appVersionProvider`, `linkOpenerProvider`, `privacyPolicyLauncherProvider`). Run build_runner.
  - Verify: `dart run build_runner build -d` exits 0; `flutter test test/features/settings/application/` passes.

## Strings (before presentation)

- [x] T6. ARB keys (AC9, keys part)
  - Do: extend `test/app/app_localization_test.dart` first: `aboutVersion('1.0.0', 1)` → "Versão 1.0.0 (1)" / "Version 1.0.0 (1)"; `aboutTagline` → "1% melhor a cada dia" / "1% better every day" (the `%` survives ICU); `todaySettingsButton` → "Configurações" / "Settings"; drop the `todayBackupButton` assertions. Add every key from plan › l10n keys to `lib/l10n/app_pt.arb` (with `@key` descriptions; `name` String and `code` int placeholders) and `app_en.arb`. Rename `todayBackupButton` → `todaySettingsButton` and update `today_header.dart`, its test and `router_test.dart` so they still compile (the header keeps opening Backup until T11). Run `flutter gen-l10n`.
  - Verify: `flutter gen-l10n` exits 0; `dart run tool/check_arb_parity.dart` exits 0; `flutter test test/app/ test/tool/ test/features/habits/presentation/widgets/today_header_test.dart` passes.

## App: font licenses

- [x] T7. OFL fonts in the licenses list (AC8, registry part)
  - Do: write `test/app/font_licenses_test.dart` first: after `registerFontLicenses()`, `LicenseRegistry.licenses` has one entry whose `packages` are `['Bricolage Grotesque', 'DM Sans']` and whose paragraphs contain "SIL OPEN FONT LICENSE". Declare `assets/fonts/OFL.txt` under `flutter: assets:` in `pubspec.yaml`, implement `lib/app/font_licenses.dart` (`LicenseEntryWithLineBreaks`, read with `rootBundle.loadString`) and call it from `lib/main.dart`.
  - Verify: `flutter test test/app/font_licenses_test.dart` passes.

## Presentation

- [x] T8. `SettingsRow` (AC9, row part)
  - Do: write `test/features/settings/presentation/widgets/settings_row_test.dart` first: leading stroke icon, title, optional subtitle (absent when null), trailing `LucideIcons.chevronRight` or `LucideIcons.externalLink`; height ≥ 48 dp with and without a subtitle; one merged semantics node with `isButton`, the title (and subtitle) as label, an optional hint; tap calls `onTap`. Implement `lib/features/settings/presentation/widgets/settings_row.dart` (theme tokens only).
  - Verify: `flutter test test/features/settings/presentation/widgets/settings_row_test.dart` passes.

- [x] T9. `SettingsScreen` (AC5, screen part)
  - Do: write `test/features/settings/presentation/settings_screen_test.dart` first (test router with stub `settingsBackup` and `about` routes): app bar "Configurações"; rows in order "Backup e dados" (archive/database stroke icon, subtitle "Exportar e importar seus hábitos", chevron) then "Sobre o Habloom" (info icon, chevron); tapping each pushes `AppRoutes.settingsBackup` / `AppRoutes.about`. Add the route constants `settings`, `settingsBackup`, `about` and `licenses` to `lib/app/router.dart` (no routes yet) and implement `lib/features/settings/presentation/settings_screen.dart`.
  - Verify: `flutter test test/features/settings/presentation/settings_screen_test.dart` passes.

- [x] T10. `AboutScreen` (AC6, AC7, AC8, screen part)
  - Do: write `test/features/settings/presentation/about_screen_test.dart` first (overrides: fake `AppInfoSource`, recording `LinkOpener`): app bar "Sobre o Habloom"; `HabloomLogo`, "1% melhor a cada dia", "Versão 1.0.0 (1)"; while the version loads the line keeps its height with no text; on a source error the version line is hidden and the rows still work; in pt-BR, tapping "Política de privacidade" opens the pt URL, in en-US the en URL; an opener returning `false` shows the snack bar "Não foi possível abrir o link." and nothing else (no navigation); tapping "Licenças de código aberto" pushes `AppRoutes.licenses` (stub route). Implement `lib/features/settings/presentation/about_screen.dart` (scroll view; policy row with `externalLink` and the `aboutPrivacyPolicyHint` semantics hint).
  - Verify: `flutter test test/features/settings/presentation/about_screen_test.dart` passes.

- [x] T11. Routes and the Today entry point (AC5, AC8, routing part)
  - Do: extend `test/app/router_test.dart` first: `/today/settings`, `/today/settings/backup`, `/today/settings/about` and `/today/settings/about/licenses` exist on `rootNavigatorKey` (no bottom bar); `/today/backup` is gone; from Today, push Configurações then Backup: back → Configurações, back → Today; licenses route builds `LicensePage`. Extend `test/features/habits/presentation/widgets/today_header_test.dart` first: the icon's label is "Configurações" and tapping it opens Configurações. Wire the routes in `lib/app/router.dart` (building `SettingsScreen`, `BackupScreen`, `AboutScreen`, `LicensePage`), remove `AppRoutes.backup`, and change `today_header.dart` to push `AppRoutes.settings`. Add an about-flow case to `about_screen_test.dart` that opens the real `LicensePage` and finds "Bricolage Grotesque" and "DM Sans" (AC8).
  - Verify: `flutter test test/app/ test/features/habits/presentation/ test/features/settings/ test/features/backup/` passes; `rg "AppRoutes\.backup|/today/backup" lib test` finds nothing.

- [x] T12. Accessibility (AC9)
  - Do: write `test/features/settings/presentation/settings_accessibility_test.dart` first: Configurações and About at 360 × 640 dp, with text scale 1.0 and `TextScaler.linear(2.0)`: no overflow exception; every row reachable by scrolling; `meetsGuideline(androidTapTargetGuideline)`, `labeledTapTargetGuideline` and `textContrastGuideline` pass; app bar titles are headers; the logo has no extra semantics nodes. Fix widgets if any check fails.
  - Verify: `flutter test test/features/settings/presentation/settings_accessibility_test.dart` passes.

## l10n

- [x] T13. en-US copy (AC9)
  - Do: add en-US smoke tests (device locale `en_US`) to `settings_screen_test.dart` and `about_screen_test.dart`: "Settings", "Backup and data", "Export and import your habits", "About Habloom", "1% better every day", "Version 1.0.0 (1)", "Privacy policy", "Open-source licenses", "Couldn't open the link.". Review the en copy against the plan's table.
  - Verify: `flutter test test/features/settings/` passes; `dart run tool/check_arb_parity.dart` exits 0; `rg "Text\('|Text\(\"" lib/features lib/app lib/core/widgets` finds no string literals; `rg "0x[0-9A-Fa-f]{8}|Color\(0x" lib --glob '!lib/app/theme/app_colors.dart' --glob '!**/domain/**'` finds nothing; `rg "DateTime\.now\(\)" lib --glob '!lib/core/time/**'` finds nothing.

## Android project

- [x] T14. Application id `app.habloom` and version (AC11, identity part)
  - Do: write `test/android/signing_config_test.dart` first (reads `android/app/build.gradle.kts` as text): `namespace = "app.habloom"`, `applicationId = "app.habloom"`, `versionCode = flutter.versionCode`, `versionName = flutter.versionName`. Write `test/app/pubspec_version_test.dart` first: `pubspec.yaml` `version` matches `^\d+\.\d+\.\d+\+\d+$` and is `1.0.0+1`. Change `build.gradle.kts`, move `MainActivity.kt` to `android/app/src/main/kotlin/app/habloom/MainActivity.kt` with `package app.habloom` (method channel name unchanged), and update the path comment in `res/xml/backup_rules.xml`. The iOS bundle id stays as is (Phase 2).
  - Verify: `flutter test test/android/ test/app/pubspec_version_test.dart` passes; `rg "app\.habloom\.habloom" android lib test` finds nothing; `flutter build apk --debug` exits 0 and `flutter run` on an emulator opens the app with working reminders (channel still answers).

- [x] T15. Release signing and the fail-fast check (AC10, AC11, AC12)
  - Do: extend `signing_config_test.dart` first: the release build type has no `signingConfigs.getByName("debug")`; the file reads `key.properties` and creates a `release` signing config; the failure message contains `docs/release/android-release.md`. Extend it with `.gitignore` checks: `key.properties`, `*.jks`, `*.keystore` ignored. Write `test/android/no_secrets_test.dart` first: `git ls-files` (via `Process.run`) lists no `*.jks`, `*.keystore` or `key.properties`, and no tracked file contains `storePassword=` or `keyPassword=` followed by a value. Implement the signing config and the `gradle.taskGraph.whenReady` check in `android/app/build.gradle.kts`; fix `.gitignore` if needed.
  - Verify: `flutter test test/android/` passes; `flutter build apk --debug` exits 0; without `android/key.properties`, `flutter build appbundle --release` fails with "Release signing is not configured: see docs/release/android-release.md" (paste the output).

## Brand assets

- [x] T16. Vector builders (AC1, AC4, builder part)
  - Do: write `test/tool/android_vectors_test.dart` first: the foreground XML is a 108 × 108 dp `<vector>` whose flower outer radius is ≤ 33 dp (about 28) and centred at 54, using only the petal and centre colours given as arguments; the monochrome and notification builders return one `<path>` with `android:fillType="evenOdd"` and a single fill colour (white for `ic_stat_habloom`, 24 × 24 dp), built from the petal arcs, a ring cut-out of `FlowerGeometry`'s gap width and the centre; the launch flower is the foreground on a `primary` circle; the output is deterministic (same input, same string) and every number has a fixed number of decimals. Implement `tool/brand/android_vectors.dart` (pure Dart, depends only on `FlowerGeometry`; colours passed in as ARGB ints from `AppColors`).
  - Verify: `flutter test test/tool/android_vectors_test.dart` passes.

- [x] T17. `loadAppFonts` helper for the generators
  - Do: write `test/helpers/app_fonts_test.dart` first: after `loadAppFonts()`, a `Text` in Bricolage Grotesque has a different width from the same text in the test font `Ahem`/`FlutterTest`, and `LucideIcons` glyphs render with a non-zero width. Implement `test/helpers/app_fonts.dart` (reads `FontManifest.json`, loads every family with `FontLoader`).
  - Verify: `flutter test test/helpers/app_fonts_test.dart` passes.

- [x] T18. Generated vectors, adaptive icon and colours (AC1, AC3, AC4, resource part)
  - Do: write `test/android/brand_vectors_test.dart` first: the committed `res/drawable/ic_launcher_foreground.xml`, `ic_launcher_monochrome.xml`, `launch_flower.xml` and `ic_stat_habloom.xml` equal the `android_vectors.dart` output byte for byte (LF endings). Write `test/android/launcher_icon_test.dart` first: `mipmap-anydpi-v26/ic_launcher.xml` has `<background android:drawable="@color/ic_launcher_background"/>`, `<foreground>` and `<monochrome>` pointing at the two drawables; no `ic_launcher_round` anywhere; manifest `android:label="Habloom"` and `android:icon="@mipmap/ic_launcher"`; `res/values/colors.xml` `habloom_background` == `AppColors.background` and `ic_launcher_background` == `AppColors.primary`. Create `tool/brand/brand_assets_test.dart` (vector part: writes the four XMLs), run `flutter test tool/brand`, and add `ic_launcher.xml` and `colors.xml` by hand. Check `res/raw/keep.xml` still keeps `ic_stat_habloom`.
  - Verify: `flutter test test/android/` passes; `flutter test tool/brand` followed by `git diff --exit-code android/` shows no change (generator is stable).

- [x] T19. Generated PNGs: legacy icon, store icon, feature graphics (AC2, AC14, image part)
  - Do: extend `launcher_icon_test.dart` first: `mipmap-{m,h,xh,xxh,xxxh}dpi/ic_launcher.png` are 48, 72, 96, 144, 192 px squares (read from the PNG IHDR header). Write `test/store/listing_test.dart` (images group) first: `store/android/icon_512.png` is 512 × 512; `store/android/{pt-BR,en-US}/images/feature_graphic.png` are 1024 × 500. Extend `tool/brand/brand_assets_test.dart` to render `FlowerIcon` on `primary` (full-bleed for the legacy mipmaps and the store icon) and the feature graphic (flower, "Habloom" wordmark in Bricolage Grotesque, tagline from the ARB in each locale, theme tokens) through `RepaintBoundary.toImage` with `loadAppFonts()`. Run `flutter test tool/brand` and commit the PNGs.
  - Verify: `flutter test test/android/launcher_icon_test.dart test/store/listing_test.dart` passes; open the PNGs and check them by eye (no clipped petals, no Ahem boxes).

- [ ] T20. Artwork review with the product owner (AC1, AC4, spec rule)
  - Do: install a debug build on an API 34 emulator and show the product owner the launcher icon under circle, squircle and rounded-square masks, the themed icon, the notification small icon at mdpi and xxhdpi, the store icon and both feature graphics. If the ring cut-out disappears at 24 dp, tune the gap width in `FlowerGeometry` (the small icon may use a wider gap than the monochrome layer), regenerate with `flutter test tool/brand` and repeat.
  - Verify: the product owner's approval is recorded in the PR description with screenshots; `flutter test test/android/ test/tool/` passes after any tuning.

## Launch screen

- [x] T21. Branded launch on every Android version (AC3)
  - Do: write `test/android/launch_screen_test.dart` first: `drawable/launch_background.xml` and `drawable-v21/launch_background.xml` are a `layer-list` of `@color/habloom_background` and `@drawable/launch_flower` (160 × 160 dp, `gravity="center"`); `values-v31/styles.xml` `LaunchTheme` sets `android:windowSplashScreenBackground` = `@color/habloom_background`, `android:windowSplashScreenAnimatedIcon` = `@drawable/ic_launcher_foreground` and `android:windowSplashScreenIconBackgroundColor` = `@color/ic_launcher_background`; `NormalTheme` in `values` and `values-v31` uses `@color/habloom_background` as window background; `values-night/styles.xml` does not exist; `build.gradle.kts` has no `core-splashscreen` dependency. Change the resources and delete `values-night/styles.xml`.
  - Verify: `flutter test test/android/launch_screen_test.dart test/app/onboarding_launch_test.dart` passes; `flutter build apk --debug` exits 0.

## Store listing and privacy policy

- [x] T22. Listing text (AC14, text part)
  - Do: extend `test/store/listing_test.dart` first (text group), for `pt-BR` and `en-US`: `title.txt` ≤ 30, `short_description.txt` ≤ 80, `full_description.txt` ≤ 4000 characters (tags included); pt-BR texts equal the spec's approved copy (section titles wrapped in `<b>…</b>`), en-US the plan's translation; none contains a forbidden claim (word list: "conta"/"login" only in negated sentences, "sincroniz", "sync", "nuvem", "cloud", "widget", "iOS", "iPhone"); files are UTF-8 with no trailing whitespace. Create `store/android/{pt-BR,en-US}/{title,short_description,full_description}.txt`.
  - Verify: `flutter test test/store/listing_test.dart` passes.

- [x] T23. Screenshot generator (AC14, screenshot part)
  - Do: extend `listing_test.dart` first: each locale has ≥ 4 (target 6) `images/phone_screenshots/N.png` of 1080 × 1920. Write `tool/store/sample_data.dart` (sample habits and check-ins with no personal data, reusing test helpers) and `tool/store/store_screenshots_test.dart`: pump `HabloomApp` with an in-memory DB, `FakeClock` at a fixed date, forced locale, `loadAppFonts()`, 393 × 698 dp at 2.75×; capture the six spec screens (Today, habit detail, agenda garden, metrics, new habit form with a reminder, onboarding Welcome). Run `flutter test tool/store` and commit the PNGs.
  - Verify: `flutter test test/store/listing_test.dart` passes; open every screenshot: right language, no debug banner, no overflow stripes, no Ahem boxes.

- [x] T24. Privacy policy checker (AC13, tool part)
  - Do: write `test/tool/check_privacy_policy_test.dart` first with HTML fixtures under `test/tool/fixtures/privacy/`: valid pt + en pair passes; wrong `lang` (`pt-BR` / `en`) fails; missing `mailto:`, different `mailto:` on the two pages, or a placeholder (`TODO`, `example.com`, `{{`) fails; missing cross-link between the two languages fails; the checker reports which rule failed. Implement `tool/check_privacy_policy.dart` with the rules in a pure function and the HTTP fetch (status 200, URLs from `privacyPolicyUrl`) in `main` only.
  - Verify: `flutter test test/tool/check_privacy_policy_test.dart` passes.

- [ ] T25. Public policy site `habloom-site` (AC13, publishing part)
  - Do: **blocked on the contact email from the product owner.** Draft `privacy/index.html` (pt-BR), `privacy/en/index.html` (en-US), `index.html` and `.nojekyll`, in plain language matching spec › Store listing and privacy (no data collected or shared, data on the device, Auto Backup follows the Google account settings, JSON export goes only where the user saves it, no ads, no accounts, contact email, effective date). Show the drafts to the maintainer and **ask for confirmation before** creating the public repository `matheusm-luz/habloom-site` and turning on GitHub Pages from `main` / root (outward-facing step).
  - Verify: `dart run tool/check_privacy_policy.dart` exits 0 against the live URLs (paste the output); both URLs open logged out in a private window.

## Docs

- [x] T26. Release guide (AC10, AC19, guide part)
  - Do: write `docs/release/android-release.md`: keystore creation (`keytool -genkeypair`, RSA ≥ 2048, validity ≥ 25 years, alias), `android/key.properties` format, where the upload key and its offline backup live (location only, never a secret), the version bump policy (`pubspec.yaml` `X.Y.Z+N`, code +1 per upload, PATCH/MINOR), when to re-run `flutter test tool/brand` and `tool/store`, pre-release checks (Definition of Done, `dart run tool/check_privacy_policy.dart`, `git ls-files` secret check), `flutter build appbundle --release`, bundle checks (`keytool -printcert -jarfile`, `bundletool dump manifest`), release smoke test (install from the bundle with `bundletool build-apks --connected-device`, fire a reminder to check R8 kept `ic_stat_habloom`), Play Console steps (Play App Signing, internal testing track, testers list, listing, app content with the exact Data safety answers, content rating, target audience 13+, ads: no) and the update check (AC18).
  - Verify: the release-signing failure message's path resolves to this file; every command in it is checked against the repository (paths and flags exist); review against AC19's list.

- [x] T27. Architecture docs and index
  - Do: `docs/architecture/overview.md`: folder tree (`features/settings`, `tool/brand`, `tool/store`, `store/`, the policy in `habloom-site`), platform notes (application id `app.habloom`, release signing and the fail-fast check, launch screen, adaptive icon generated from `FlowerGeometry`). `docs/architecture/tech-stack.md`: `package_info_plus` and `url_launcher` rows. `README.md`: link to the release guide. `docs/specs/README.md`: spec 009 status → In progress. Update `plan.md` where the implementation deviated.
  - Verify: links resolve (open each changed doc); docs describe what the code actually does.

## Manual checks and release (in place of goldens / integration)

- [ ] T28. Device check of a release-signed build (AC1, AC2, AC3, AC4, AC6, AC7, AC8, AC11)
  - Do: create the upload keystore and `key.properties` per the guide (and its offline backup), build `flutter build appbundle --release`, and install it with `bundletool`. Emulators API 24, 26, 30, 31 and 34 plus one physical device: launcher icon and label "Habloom" under the masks, themed icon on API 34 (AC1, AC2); cold start screen recording with no white frame, then onboarding or Today (AC3); a reminder shows the flower small icon (AC4); About shows "Versão 1.0.0 (1)" (AC6); policy opens in the browser in pt-BR and in en-US (AC7); licenses list shows both fonts (AC8). Check the bundle with `keytool -printcert -jarfile` (upload key fingerprint) and `bundletool dump manifest` (`app.habloom`, `1`, `1.0.0`) (AC11).
  - Verify: findings, recordings and command output noted in the PR description; any fix made with tests.

- [ ] T29. Play Console: app, listing and app content (AC13, AC14, AC15)
  - Do: **blocked on T25 and the contact email.** With the maintainer: create the app (default language pt-BR, app, free), store listing in pt-BR and en-US from `store/android/`, category Productivity, contact email, privacy policy URL (pt-BR URL), Data safety (no data collected, no data shared), content rating questionnaire, target audience 13+, ads: no.
  - Verify: Play Console "App content" shows no pending tasks and the listing has no errors (screenshots attached to the verify report).

- [ ] T30. First upload: 1.0.0 (1) to internal testing (AC16, AC17)
  - Do: confirm `docs/specs/README.md` shows 000–008 Done and run the Definition of Done on the release commit. Following the guide step by step, enable Play App Signing, upload the bundle to internal testing, create the testers list and roll out. A tester on a clean device (no debug build) opts in, installs from Play, sees the onboarding, then in airplane mode creates a habit and checks in.
  - Verify: release visible in the Play Console as 1.0.0 (1) on internal testing; tester result noted in the verify report; guide fixed for any deviation.

- [ ] T31. Update upload: 1.0.1 (2) (AC18, AC19)
  - Do: following only the guide, bump `pubspec.yaml` to `1.0.1+2` (update `pubspec_version_test.dart` to accept it), build, check and upload to internal testing. The tester's app updates through Play.
  - Verify: the tester's habits, check-ins and onboarding-done state are kept; any step not in the guide is added to it (AC19).

## Final

- [ ] T32. Final: run `/verify 009`, check all acceptance criteria in spec.md, update docs and statuses.
  - Do: run the full quality gate plus `dart run build_runner build -d && flutter gen-l10n && git diff --exit-code` (generated code up to date), `flutter test tool/brand && git diff --exit-code android/ store/` (vectors stable), `flutter build apk --debug` without `key.properties`, and paste the output. Walk through AC1–AC19 against the tests above and the T20, T28–T31 records. Tick the ACs in spec.md and set spec and index status to Done.
  - Verify: `/verify 009` report with real command outputs; every AC ticked.
