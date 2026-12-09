# 009. Android release: plan

- **Spec:** [spec.md](spec.md)
- **Status:** Approved

## Approach

Six independent tracks, ending in a manual release run:

1. **App identity.** `applicationId` and `namespace` become `app.habloom`; `MainActivity.kt` moves to `kotlin/app/habloom/`. The method channel name (`app.habloom/notifications`) does not change. `pubspec.yaml` already says `version: 1.0.0+1`, which Flutter maps to `versionName` / `versionCode`; the release guide owns the bump policy.
2. **Brand assets, generated from one geometry.** The flower's numbers (24-unit grid, 5 petals of radius 3.6 at distance 5.5, centre 3, outline 0.8) move from `_FlowerPainter` into a pure-Dart `FlowerGeometry` (`lib/core/widgets/flower_geometry.dart`). Everything else is generated from it, so the icon can never drift from the in-app logo:
   - **Android vector drawables** (pure Dart string builders in `tool/brand/android_vectors.dart`): adaptive-icon foreground (the coloured flower, its outer radius about 28 dp of the 108 dp canvas, inside the 33 dp safe radius), monochrome layer and notification small icon (the same single-colour silhouette: the scalloped outline of the 5 petals, a cut-out ring, then the filled centre, drawn with `fillType="evenOdd"`), and the launch-screen flower. A normal unit test regenerates them and compares the result with the committed XML, so editing the geometry without regenerating fails CI.
   - **PNGs** (legacy `mipmap-*/ic_launcher.png` at 48/72/96/144/192 px, store icon 512 × 512, feature graphic 1024 × 500 per language): rendered by Flutter itself (`FlowerIcon` on `primary`, the wordmark in Bricolage Grotesque) through `RepaintBoundary.toImage` in a generator script run on demand with `flutter test tool/brand`. It sits outside `test/`, so `flutter test` and CI never rewrite binaries, and font antialiasing differences between Windows and Linux cannot break CI. Normal tests check the committed PNGs' sizes (read from the PNG header) instead.
   - Adaptive icon: `mipmap-anydpi-v26/ic_launcher.xml` with `<background android:drawable="@color/ic_launcher_background"/>` (= `primary`), `<foreground>` and `<monochrome>`. API 24–25 fall back to the PNG mipmaps. No `ic_launcher_round`: the manifest does not declare it and adaptive icons cover API 26+.
3. **Launch screen with no white flash.** `res/values/colors.xml` holds `habloom_background` (`#FBF7F0`) and `ic_launcher_background` (`#2E7D50`); a unit test checks that they equal `AppColors.background` / `AppColors.primary`, which stays the only Dart file with hex literals (Android resources are not widgets; rule 10 still holds).
   - API 24–30: `drawable/launch_background.xml` (and `drawable-v21`) becomes a `layer-list` of `@color/habloom_background` plus the launch flower drawable, 160 × 160 dp, `gravity="center"`. It is the adaptive icon foreground on a green circle, so the logo looks the same before and after Android 12.
   - API 31+: new `values-v31/styles.xml` sets `android:windowSplashScreenBackground` = `@color/habloom_background`, `android:windowSplashScreenAnimatedIcon` = `@drawable/ic_launcher_foreground` and `android:windowSplashScreenIconBackgroundColor` = `@color/ic_launcher_background`. These are framework attributes, so `androidx.core:core-splashscreen` is not needed.
   - `NormalTheme` (shown behind Flutter until its first frame) uses `@color/habloom_background` instead of `?android:colorBackground` (white): this is the white flash. `values-night/styles.xml` is deleted, because the app has no dark mode (spec Out) and a black launch would flash too. `LaunchScreen` (`/start`) already paints `scaffoldBackgroundColor`, so the hand-over to onboarding or Today is seamless. No delay is added: Flutter removes the splash on its first frame.
4. **Configurações and About** (new feature `lib/features/settings/`, the *screen*; `core/settings/` is still the key/value store). The Today header's settings icon pushes `/today/settings` instead of `/today/backup`. Backup moves under Settings (`/today/settings/backup`), so back from Backup returns to Configurações and back from Configurações returns to Today. About reads the installed version through `package_info_plus` and opens the privacy policy through `url_launcher`, both behind domain interfaces so widget tests fake them. "Licenças de código aberto" opens Flutter's `LicensePage`. The two OFL fonts are added to the license list with `LicenseRegistry.addLicense`, from `assets/fonts/OFL.txt`, which becomes a declared asset.
5. **Signing.** `android/app/build.gradle.kts` reads `android/key.properties` (git-ignored) when it exists and creates a `release` signing config from it. The release build type no longer falls back to the debug key. When `key.properties` is missing, a `gradle.taskGraph.whenReady` check fails any `*Release` task (`assembleRelease`, `bundleRelease`) with `Release signing is not configured: see docs/release/android-release.md`. Debug builds, `flutter test` and CI's `flutter build apk --debug` never reach a release task, so they keep working. Play App Signing is chosen in the Play Console at the first upload.
6. **Store, policy and release docs** (content, not code):
   - `store/android/<locale>/` (`pt-BR`, `en-US`): `title.txt`, `short_description.txt`, `full_description.txt` (Play's `<b>` markup for the section titles), `images/feature_graphic.png`, `images/phone_screenshots/1…6.png`, and `store/android/icon_512.png`. It uses the fastlane `supply` layout, so uploads can be automated later without moving files, but fastlane is not added (uploads stay manual, spec Out). A unit test checks the Play limits.
   - Screenshots: a generator script (`flutter test tool/store`) pumps the real `HabloomApp` with an in-memory database seeded with sample habits and check-ins, a `FakeClock` pinned to a fixed date, the locale forced to pt-BR or en-US and the real fonts loaded. It writes 1080 × 1920 px PNGs (393 × 698 dp at 2.75×, 9:16, inside Play's 2:1 limit) for the six spec screens. `debugShowCheckedModeBanner` is already `false`; the sample data has no personal data.
   - Privacy policy: this repository is private, so the policy lives in a separate **public** repository, `matheusm-luz/habloom-site` (decided with the product owner on 2026-11-05). It holds static HTML only: `privacy/index.html` (pt-BR), `privacy/en/index.html` (en-US), `index.html` (a link to the policy) and `.nojekyll`. GitHub Pages serves it from `main` / root, so no workflow is needed. URLs: `https://matheusm-luz.github.io/habloom-site/privacy/` and `…/privacy/en/`. That repository is the only source of the policy text; this repository only keeps the URLs (`privacy_policy.dart`) and the release guide's checks. The contact email goes in when the product owner supplies it; the tasks block publishing on it.
   - Release guide: `docs/release/android-release.md`, covering keystore creation (`keytool`, RSA 2048 or more, 25+ years validity), `key.properties` format, the key location and its offline backup (where, never the secret), the version bump, `flutter build appbundle --release`, verifying the bundle, Play Console steps (Play App Signing, internal testing, testers list, app content, Data safety answers), and the update check for AC18.

Android 11+ package visibility: `AndroidManifest.xml` adds a `<queries>` intent for `ACTION_VIEW` + `https`, as `url_launcher` documents. Even with that, a `false` result or a `PlatformException` from `launchUrl` counts as "no app can open it".

## Data model changes

None. No schema change, no new `app_settings` key, no export format change. The application id change makes a debug-signed install a different app (spec "App identity"): its database is not carried over, and testers move data with the spec 007 JSON export/import.

## Files

| Layer | File | Change |
|---|---|---|
| core | `lib/core/widgets/flower_geometry.dart` | new: pure-Dart flower constants and petal centres (24-unit grid) |
| core | `lib/core/widgets/flower_icon.dart` | modify: `_FlowerPainter` reads `FlowerGeometry` (same pixels; `flower_icon_test` guards it) |
| domain | `lib/features/settings/domain/app_version.dart` | new: `AppVersion(name, code)` value object |
| domain | `lib/features/settings/domain/app_info_source.dart` | new: `abstract interface class AppInfoSource { Future<AppVersion> read(); }` |
| domain | `lib/features/settings/domain/link_opener.dart` | new: `abstract interface class LinkOpener { Future<bool> open(Uri url); }` |
| domain | `lib/features/settings/domain/privacy_policy.dart` | new: `privacyPolicyUrl(String languageCode)`: `pt` → pt-BR URL, anything else → en-US URL |
| data | `lib/features/settings/data/package_info_app_info_source.dart` | new: `PackageInfo.fromPlatform()` → `AppVersion(version, int.parse(buildNumber))` |
| data | `lib/features/settings/data/url_launcher_link_opener.dart` | new: `launchUrl(url, mode: LaunchMode.externalApplication)`; `false` or `PlatformException` → `false` |
| application | `lib/features/settings/application/settings_providers.dart` | new: `appInfoSourceProvider`, `appVersionProvider`, `linkOpenerProvider`, `PrivacyPolicyLauncher` (see below) |
| presentation | `lib/features/settings/presentation/settings_screen.dart` | new: Configurações: two `SettingsRow`s |
| presentation | `lib/features/settings/presentation/about_screen.dart` | new: logo, tagline, version, policy and licenses rows, error snack bar; scrolls |
| presentation | `lib/features/settings/presentation/widgets/settings_row.dart` | new: leading stroke icon, title, optional subtitle, trailing chevron or external-link icon, ≥ 48 dp, one semantics node (button) |
| presentation | `lib/features/habits/presentation/widgets/today_header.dart` | modify: pushes `AppRoutes.settings`, label `todaySettingsButton` |
| app | `lib/app/router.dart` | modify: `AppRoutes.settings` `/today/settings`, `settingsBackup` `/today/settings/backup`, `about` `/today/settings/about`, `licenses` `/today/settings/about/licenses` (all on `rootNavigatorKey`); `AppRoutes.backup` and the `/today/backup` route are removed |
| app | `lib/app/font_licenses.dart` | new: `registerFontLicenses()`: one `LicenseEntryWithLineBreaks(['Bricolage Grotesque', 'DM Sans'], OFL.txt)` |
| app | `lib/main.dart` | modify: calls `registerFontLicenses()` |
| l10n | `lib/l10n/app_pt.arb`, `app_en.arb` | new keys (below); `todayBackupButton` removed |
| assets | `pubspec.yaml` | modify: `assets: [assets/fonts/OFL.txt]`; dependencies `package_info_plus`, `url_launcher` |
| android | `android/app/build.gradle.kts` | modify: `namespace`/`applicationId` `app.habloom`; release signing from `key.properties`; fail-fast check |
| android | `android/app/src/main/kotlin/app/habloom/MainActivity.kt` | move from `app/habloom/habloom/`, `package app.habloom` |
| android | `android/app/src/main/AndroidManifest.xml` | modify: `<queries>` VIEW https; label stays `Habloom`, icon `@mipmap/ic_launcher` |
| android | `res/mipmap-anydpi-v26/ic_launcher.xml` | new: adaptive icon (background, foreground, monochrome) |
| android | `res/drawable/ic_launcher_foreground.xml`, `ic_launcher_monochrome.xml`, `launch_flower.xml` | new, generated |
| android | `res/drawable/ic_stat_habloom.xml` | regenerated: the monochrome silhouette (AC4) |
| android | `res/mipmap-{m,h,xh,xxh,xxxh}dpi/ic_launcher.png` | regenerated: full-bleed legacy icon |
| android | `res/values/colors.xml` | new: `habloom_background`, `ic_launcher_background` |
| android | `res/values/styles.xml`, `res/values-v31/styles.xml` (new), `res/drawable*/launch_background.xml` | modify: branded launch, `NormalTheme` on `habloom_background` |
| android | `res/values-night/styles.xml` | delete |
| android | `res/raw/keep.xml` | modify if needed so R8 keeps `ic_stat_habloom` (unchanged name) |
| tool | `tool/brand/android_vectors.dart` | new: pure builders for the vector XMLs (silhouette arcs computed from `FlowerGeometry`) |
| tool | `tool/brand/brand_assets_test.dart` | new: generator (`flutter test tool/brand`), writes the vector XMLs, legacy mipmaps, store icon, feature graphics |
| tool | `tool/store/store_screenshots_test.dart` | new: generator (`flutter test tool/store`), writes 6 screenshots × 2 locales |
| tool | `tool/store/sample_data.dart` | new: sample habits and check-ins for the screenshots (uses test helpers) |
| test helpers | `test/helpers/app_fonts.dart` | new: `loadAppFonts()` reads `FontManifest.json` and loads every family (app fonts, Lucide, Material icons) with `FontLoader`, for the generators |
| store | `store/android/{pt-BR,en-US}/…`, `store/android/icon_512.png` | new: listing text and graphics |
| site (other repo) | `matheusm-luz/habloom-site`: `privacy/index.html`, `privacy/en/index.html`, `index.html`, `.nojekyll` | new public repository, GitHub Pages from `main` / root |
| tool | `tool/check_privacy_policy.dart` | new: fetches both policy URLs and checks HTTP 200, `lang`, the `mailto:` contact (same on both) and no placeholder; run by the release guide before the listing goes live, not by CI (no network in tests) |
| docs | `docs/release/android-release.md` | new: release guide |
| docs | `docs/architecture/overview.md` | modify: folder tree (`features/settings`, `tool/brand`, `tool/store`, `store/`; the policy's home in `habloom-site`), platform notes (application id, signing, launch screen, adaptive icon) |
| docs | `docs/architecture/tech-stack.md` | modify: `package_info_plus`, `url_launcher` rows |
| docs | `docs/specs/007-backup/…` | none: spec 009 owns the new entry point (spec 007's screen does not change) |
| docs | `README.md` | modify: link to the release guide |

`settings/presentation` imports no other feature's presentation: it only pushes route constants from `app/router.dart`, as `TodayHeader` does today. `app/router.dart` builds `BackupScreen`, `SettingsScreen`, `AboutScreen` and `LicensePage`.

### l10n keys

| Key | pt-BR | en-US |
|---|---|---|
| `todaySettingsButton` (replaces `todayBackupButton`) | Configurações | Settings |
| `settingsTitle` | Configurações | Settings |
| `settingsBackupRow` | Backup e dados | Backup and data |
| `settingsBackupSubtitle` | Exportar e importar seus hábitos | Export and import your habits |
| `settingsAboutRow` | Sobre o Habloom | About Habloom |
| `aboutTitle` | Sobre o Habloom | About Habloom |
| `aboutTagline` | 1% melhor a cada dia | 1% better every day |
| `aboutVersion(name, code)` | Versão {name} ({code}) | Version {name} ({code}) |
| `aboutPrivacyPolicy` | Política de privacidade | Privacy policy |
| `aboutPrivacyPolicyHint` (semantics hint) | Abre no navegador | Opens in the browser |
| `aboutLicenses` | Licenças de código aberto | Open-source licenses |
| `aboutLinkError` | Não foi possível abrir o link. | Couldn't open the link. |

`aboutTagline` repeats `onboardingWelcomeTitle`'s text, but is a separate key: the two can diverge. `LicensePage`'s own strings come from `GlobalMaterialLocalizations` (pt and en). The launcher label is the manifest literal `Habloom` in every locale (spec rule), not an ARB string.

### Store listing copy (en-US translation)

- **Name:** "Habloom: daily habits" (21 chars). pt-BR: "Habloom: hábitos diários" (24).
- **Short description:** "Grow 1% every day: habits, streaks and a garden that blooms." (60). pt-BR is 67.
- **Full description:**

  > Small actions, repeated every day, become big changes. Habloom helps you build habits and follow every day, with no account and no fuss.
  >
  > **Check off your habits in seconds**
  > Open the app, tap the habits you did today and watch your day's progress grow.
  >
  > **A streak that forgives**
  > Every day you complete grows your streak. One bad day doesn't erase it all: the shield covers a few misses and gets stronger at 21 and 66 days in a row.
  >
  > **Your month becomes a garden**
  > In the agenda, each day blooms as you complete your habits: soil, sprout, leaves and flower.
  >
  > **Honest metrics**
  > Completion rate by week, month and year, your best streak and the days you miss most.
  >
  > **Reminders on your schedule**
  > Get a nudge only on the habit's days, at the time you choose.
  >
  > **Your data stays with you**
  > No login and no ads. Everything stays on your phone, and you can export and import a backup whenever you want.

The `.txt` files use `<b>…</b>` for the section titles (Play's markup); the length test counts the text as Play does, tags included.

## Providers and state

| Provider | Type | Exposes |
|---|---|---|
| `appInfoSourceProvider` | `Provider<AppInfoSource>` (keep-alive) | `PackageInfoAppInfoSource`; overridden in tests |
| `appVersionProvider` | `FutureProvider<AppVersion>` (keep-alive) | the installed version name and code, read once |
| `linkOpenerProvider` | `Provider<LinkOpener>` (keep-alive) | `UrlLauncherLinkOpener`; overridden in tests |
| `privacyPolicyLauncherProvider` | `Provider<PrivacyPolicyLauncher>` | `Future<bool> open(String languageCode)` = `linkOpener.open(privacyPolicyUrl(languageCode))` |

`AboutScreen` watches `appVersionProvider`. While it loads, the version line keeps its height and stays empty. On error (never expected on Android), the version line is hidden and the rest of About still works. On tap, the screen reads `privacyPolicyLauncherProvider` with `AppLocalizations.localeName` and shows `aboutLinkError` in a snack bar when it returns `false`. Every provider is written with `riverpod_generator`, like the rest of the app.

## New dependencies

| Package | Why | Alternatives |
|---|---|---|
| `package_info_plus` (^10.2) | AC6 needs the *installed* version name and code. Flutter does not give them to Dart. It is the Flutter Community standard, has no permissions and works on iOS in Phase 2. | A `getVersion` method on the existing `app.habloom/notifications` channel: no dependency, but it mixes concerns and needs an iOS twin later. A `--dart-define` at build time can drift from what is installed. |
| `url_launcher` (^6.3) | AC7 opens the policy in the browser and needs a reliable "could not open" result. Official flutter.dev package. | A custom `ACTION_VIEW` intent over a method channel: more native code, plus an iOS twin later. |

Dev-only, from the SDK, nothing to fetch: none needed (the generators use `flutter_test`). `flutter_launcher_icons` is not used: it cannot generate a monochrome layer from code, and the vector drawables generated from `FlowerGeometry` are sharper and smaller than PNG foregrounds.

## Test plan

| AC | Test type | Test file / check |
|---|---|---|
| AC1 | unit (resource structure) + manual | `test/android/launcher_icon_test.dart`: `mipmap-anydpi-v26/ic_launcher.xml` has background `@color/ic_launcher_background`, foreground and monochrome drawables; the foreground flower's outer radius is ≤ 33 dp of 108; manifest `android:label="Habloom"`, `android:icon="@mipmap/ic_launcher"`. `test/android/brand_vectors_test.dart`: committed vectors == `tool/brand/android_vectors.dart` output. Manual (release guide checklist, emulator API 34): circle, squircle and rounded-square masks; themed icons on. |
| AC2 | unit + manual | `launcher_icon_test.dart`: every `mipmap-*dpi/ic_launcher.png` exists with the right size (48…192 px, from the PNG header). Manual: emulator API 24 (legacy) and API 26/30 (adaptive). |
| AC3 | unit + manual | `test/android/launch_screen_test.dart`: `launch_background.xml` (both folders) layers `@color/habloom_background` and the centred flower; `values-v31/styles.xml` sets the three splash attributes; `NormalTheme` uses `@color/habloom_background`; no `values-night/styles.xml`; `colors.xml` values == `AppColors.background` / `AppColors.primary`. Existing `test/app/onboarding_launch_test.dart` covers `/start` → onboarding or Today. Manual: cold start, API 24/30 and 31/34, screen recording shows no white frame. |
| AC4 | unit + manual | `brand_vectors_test.dart`: `ic_stat_habloom.xml` == generated silhouette (white on transparent, one `fillType="evenOdd"` path). Existing `manifest_test.dart` (file shipped) and `local_notifications_scheduler_test.dart` (small icon name). Manual: reminder on device. |
| AC5 | widget | `test/features/settings/presentation/settings_screen_test.dart` (two rows, order, icons, subtitle; tap Backup opens `BackupScreen`). `test/app/router_test.dart`: `/today/settings`, `/today/settings/backup`, `/today/settings/about` and licenses on the root navigator; back from Configurações returns to Today; back from Backup returns to Configurações. `test/features/habits/presentation/widgets/today_header_test.dart`: tapping the icon opens Configurações; label "Configurações". |
| AC6 | unit + widget + manual | `test/features/settings/application/settings_providers_test.dart` (`appVersionProvider` from a fake source); `test/features/settings/data/package_info_app_info_source_test.dart` (`PackageInfo.setMockInitialValues` → `AppVersion('1.0.0', 1)`); `about_screen_test.dart`: logo (`HabloomLogo`), "1% melhor a cada dia", "Versão 1.0.0 (1)". Manual: installed build shows the `pubspec.yaml` version. |
| AC7 | unit + widget | `test/features/settings/domain/privacy_policy_test.dart` (`pt` → `/privacy/`, `en` and others → `/privacy/en/`); `test/features/settings/data/url_launcher_link_opener_test.dart` (fake `UrlLauncherPlatform`: success → true, `false` → false, `PlatformException` → false); `about_screen_test.dart`: pt-BR tap opens the pt URL, en-US the en URL (fake `LinkOpener` records the `Uri`); a failing opener shows "Não foi possível abrir o link." and nothing else. |
| AC8 | widget + unit | `about_screen_test.dart`: tapping "Licenças de código aberto" opens `LicensePage`; `test/app/font_licenses_test.dart`: after `registerFontLicenses()`, `LicenseRegistry.licenses` has an entry with packages "Bricolage Grotesque" and "DM Sans" whose text contains "SIL OPEN FONT LICENSE". |
| AC9 | unit + widget | ARB parity: existing `test/tool/check_arb_parity_test.dart` + CI step; `test/app/app_localization_test.dart` (en-US smoke for the new keys); `test/features/settings/presentation/settings_accessibility_test.dart`: Configurações and About at 360 × 640 dp with `TextScaler.linear(2.0)` (the project's largest, as in `backup_accessibility_test`), no overflow exceptions, everything reachable by scrolling, `androidTapTargetGuideline`, `labeledTapTargetGuideline` and `textContrastGuideline` pass. |
| AC10 | unit + CI + manual | `test/android/signing_config_test.dart`: `build.gradle.kts` has no `getByName("debug")` in the release build type, reads `key.properties`, and its failure message names `docs/release/android-release.md`; `.gitignore` keeps `key.properties`, `*.jks`, `*.keystore`. CI (no key) keeps passing `flutter test` and `flutter build apk --debug`. Manual (guide checklist): without `key.properties`, `flutter build appbundle --release` fails with the message. |
| AC11 | unit + manual | `signing_config_test.dart`: `applicationId = "app.habloom"`, `versionCode = flutter.versionCode`, `versionName = flutter.versionName`; `test/app/pubspec_version_test.dart`: `pubspec.yaml` `version` matches `MAJOR.MINOR.PATCH+CODE` and is `1.0.0+1` at release. Manual: `keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab` shows the upload key fingerprint; `bundletool dump manifest` shows `package="app.habloom"`, `versionCode=1`, `versionName=1.0.0`. |
| AC12 | unit + manual | `test/android/no_secrets_test.dart`: `git ls-files` (via `Process.run`) lists no `*.jks`, `*.keystore` or `key.properties`, and no tracked file contains `storePassword=` or `keyPassword=` with a value. Release guide checklist repeats it. |
| AC13 | unit + script + manual | `privacy_policy_test.dart` pins both URLs to `https://matheusm-luz.github.io/habloom-site/privacy/` and `…/privacy/en/`. `test/tool/check_privacy_policy_test.dart` tests the checker's HTML rules on fixture pages (right `lang`, same `mailto:` on both, placeholder rejected, cross-links). `dart run tool/check_privacy_policy.dart` against the live URLs passes (release guide step). Manual: both URLs open logged out in a private window; Play Console privacy policy URL set to the pt-BR URL. |
| AC14 | unit + manual | `test/store/listing_test.dart`: for both locales, `title.txt` ≤ 30, `short_description.txt` ≤ 80, `full_description.txt` ≤ 4000 characters; pt-BR text == the spec's approved copy; no claims of accounts, sync, widgets or iOS (word list); `icon_512.png` 512 × 512, `feature_graphic.png` 1024 × 500, ≥ 4 phone screenshots of 1080 × 1920 per locale. Manual: Play Console listing filled, Productivity, contact email. |
| AC15 | manual | Release guide checklist with the exact Data safety answers (no data collected, no data shared), content rating questionnaire, target audience 13+, ads: no. Play Console "App content" shows no pending tasks (screenshot attached to the verify report). |
| AC16 | manual | `/verify 009` runs the Definition of Done on the release commit; `docs/specs/README.md` shows 000–008 Done; the guide's release steps upload 1.0.0 (1) to internal testing. |
| AC17 | manual | Tester on a clean device (no debug build): opt-in link → install from Play → onboarding shows → airplane mode → create a habit and check in. |
| AC18 | manual | Bump to `1.0.1+2` per the guide, upload to internal testing; tester's app updates through Play; habits, check-ins and the onboarding-done state are kept. |
| AC19 | review + manual | `docs/release/android-release.md` reviewed against the checklist (version bump, build, signing, upload, key location, backup); the AC18 upload is done by following it step by step, and any deviation is fixed in the guide. |

Generators (`flutter test tool/brand`, `flutter test tool/store`) are not part of `flutter test`. Their outputs are checked by the unit tests above, and the release guide says when to re-run them (geometry, colour, copy or screen changes).

## Deviations found during implementation

- **Test-only dev dependencies.** `url_launcher_link_opener_test.dart` fakes `UrlLauncherPlatform`, so `url_launcher_platform_interface` and `plugin_platform_interface` (both already transitive through `url_launcher`) are declared as dev dependencies; `depend_on_referenced_packages` requires it.
- **`appVersionProvider` never retries.** Riverpod 3 retries a failed provider, which would put About's version line back into "loading" instead of hiding it. The provider uses `retry: noRetry`.
- **`SettingsRow` takes a `SettingsRowKind`** (`screen` → chevron, `external` → external-link icon) instead of a trailing icon.
- **`tool/brand/brand_vectors.dart`** lists the four generated drawables (name → XML), shared by the generator and `test/android/brand_vectors_test.dart`. `.gitattributes` pins them to LF so the byte-for-byte check holds on any checkout.
- **Generators turn real shadows on.** `flutter_test` draws elevation as a solid outline (`debugDisableShadows`); the screenshot generator switches it off for its captures and restores it before each test ends.
- **The onboarding screenshot uses an empty database**: with habits stored, the launch rules (spec 008) skip the onboarding.
- **Metrics chart bug (spec 005) fixed.** Generating the Metrics screenshot showed the "Desempenho geral" area closing back to the first point (a triangle) and covering the 50% label. The area is now one subpath down to the baseline and the guide labels are painted over it (`metrics_chart_painter.dart`, with tests).
- **Icon outline, for the artwork review (T20).** As planned, the vector foreground uses only the petal and centre colours; the PNGs (legacy mipmaps, store icon, feature graphics) are rendered from `FlowerIcon`, which also draws the `flameDeep` outline. The product owner decides in T20 whether the foreground gets the outline too.

## Risks and mitigations

- **Policy in a second repository.** It can drift from the app's real behaviour, and CI here cannot see it. Mitigation: the release guide runs `tool/check_privacy_policy.dart` and re-reads the policy against the Data safety answers before every upload that changes data handling. Creating the public repository is an outward-facing step the maintainer confirms in its task.
- **Contact email not supplied yet.** The policy and listing tasks block on it; `check_privacy_policy.dart` fails while a placeholder remains, so nothing is published without it.
- **Application id is final.** A typo cannot be fixed after the first upload. `signing_config_test` pins `app.habloom`, and the guide re-checks it with `bundletool` before the upload.
- **Losing the upload key.** Play App Signing makes it recoverable (key reset through Play support), and the guide requires an offline backup of the keystore and passwords before the first upload.
- **Silhouette legibility at 24 dp.** The ring cut-out can vanish at mdpi. The cut-out width is a `FlowerGeometry` parameter tuned during the product owner's artwork review. The small icon may use a wider gap than the launcher monochrome layer.
- **Splash differences across OEMs.** Some Android 12 launchers crop the splash icon differently; the flower stays inside the 2/3 safe circle. Checked manually on API 31 and 34 emulators and one physical device.
- **Generator output differs between machines.** The PNGs are generated once by the maintainer and committed; tests only check their sizes, never pixels, so CI is not platform-sensitive.
- **Play's new-account testing rules.** These only affect production (spec Out); internal testing has no minimum tester count or duration.
- **R8 stripping resources.** Resources referenced only from Dart by name (`ic_stat_habloom`) must stay in `keep.xml`; the release-build smoke test in the guide fires a reminder before the upload.
