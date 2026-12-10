# Android release guide

How to build, sign and upload Habloom to Google Play (written in spec [009](../specs/009-release-android/spec.md), first run end to end in spec [010](../specs/010-play-internal-testing/spec.md)). Follow it step by step for every upload; if a step is wrong or missing, fix this guide in the same pull request.

- **Application id:** `app.habloom`. It is final after the first upload: never change it.
- **Signing:** Play App Signing. We hold only the **upload key**; Google holds the app signing key.
- **Track:** internal testing until a later spec opens production.

## 1. Upload key (once)

Create the keystore **outside the repository**:

```bash
keytool -genkeypair -v \
  -keystore ~/.habloom/upload-keystore.jks \
  -storetype JKS \
  -keyalg RSA -keysize 2048 \
  -validity 10000 \
  -alias upload
```

- RSA 2048 or more, validity 25 years or more (`10000` days is about 27 years).
- Use a strong, different password for the store and for the key.

Then create `android/key.properties` (git-ignored; `test/android/no_secrets_test.dart` fails if it is ever tracked):

```properties
storeFile=<absolute path to upload-keystore.jks>
storePassword=<store password>
keyAlias=upload
keyPassword=<key password>
```

`storeFile` is resolved from `android/app/`, so an absolute path is the safest. On Windows use forward slashes (`C:/Users/<you>/.habloom/upload-keystore.jks`).

### Where the key lives

Record **locations only** here, never a password or the file itself.

- Keystore: _to be recorded by the maintainer when the key is created (spec 010, T1)._
- Offline backup of the keystore **and** both passwords: _to be recorded by the maintainer (for example a password manager entry plus an encrypted USB drive kept off the development machine)._

Make the offline backup **before** the first upload. If the upload key is lost, Play App Signing allows a key reset through Play Console support, but releases stop until it is done.

### What happens without the key

`android/app/build.gradle.kts` reads `android/key.properties`. Without it, any release task (`flutter build appbundle --release`, `flutter build apk --release`, `flutter run --release`) stops before building with:

```text
Release signing is not configured: see docs/release/android-release.md
```

Debug builds, `flutter test` and CI (`flutter build apk --debug`) do not need the key.

## 2. Version

`pubspec.yaml` holds `version: X.Y.Z+N`. Flutter maps `X.Y.Z` to `versionName` (shown in About as "Versão X.Y.Z (N)") and `N` to `versionCode`.

- `N` goes up by 1 for **every** upload, including uploads Play rejects or that never leave internal testing. Play refuses a code it has seen.
- `X.Y.Z`: PATCH for fixes (`1.0.0` → `1.0.1`), MINOR for new features (`1.0.1` → `1.1.0`). MAJOR is not planned for now.
- Update `test/app/pubspec_version_test.dart` to the new value in the same commit.

The first release is `1.0.0+1`; the first update is `1.0.1+2`.

## 3. Regenerate assets when they changed

Generated binaries are committed; the generators never run in CI.

| Run | When |
|---|---|
| `flutter test tool/brand` | `FlowerGeometry`, the theme colours (`AppColors`), the app name or `aboutTagline` changed. Writes the vector drawables, the legacy `mipmap-*/ic_launcher.png`, `store/android/icon_512.png` and both feature graphics. |
| `flutter test tool/store` | A screen in the store screenshots (Today, habit detail, Agenda, Metrics, new habit form, onboarding Welcome) or its copy changed. Writes `store/android/<locale>/images/phone_screenshots/1…6.png`. |

Open every image afterwards: right language, no clipped petals, no square "tofu" glyphs, no overflow stripes. Then run `flutter test test/android test/store` and commit.

## 4. Pre-release checks

On the release commit, on a clean working tree:

```bash
flutter pub get
dart run build_runner build -d
flutter gen-l10n
git status --porcelain                  # must print nothing
dart format --set-exit-if-changed .
flutter analyze
dart analyze
flutter test
dart run tool/check_arb_parity.dart
dart run tool/check_privacy_policy.dart # needs the network; both pages must pass
git ls-files | grep -Ei '\.(jks|keystore)$|key\.properties$'   # must print nothing
```

All of them must pass. This is the Definition of Done in [AGENTS.md](../../AGENTS.md) §7 plus the release-only checks. Before an upload that changes how data is handled, re-read the policy (in the `matheusm-luz/habloom-site` repository) against the Data safety answers in step 7.

## 5. Build and check the bundle

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`.

Check it was signed with the upload key (compare the SHA-256 with the one `keytool -list -v -keystore <keystore>` prints):

```bash
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
```

Check the identity and version with [bundletool](https://github.com/google/bundletool/releases):

```bash
java -jar bundletool.jar dump manifest \
  --bundle build/app/outputs/bundle/release/app-release.aab
```

It must show `package="app.habloom"`, `android:versionCode` = `N` and `android:versionName` = `X.Y.Z`.

## 6. Release smoke test

Install exactly what goes to Play on a device or emulator (uninstall any debug build of `app.habloom` first):

```bash
java -jar bundletool.jar build-apks \
  --bundle build/app/outputs/bundle/release/app-release.aab \
  --output build/app-release.apks \
  --ks <keystore> --ks-key-alias upload \
  --connected-device
java -jar bundletool.jar install-apks --apks build/app-release.apks
```

Then check:

- [ ] Launcher icon and label "Habloom"; themed icon on Android 13+.
- [ ] Cold start shows the branded launch screen with no white frame, then the onboarding (fresh install) or Today.
- [ ] Create a habit with a reminder a minute ahead and wait for it: the notification shows the flower small icon. This proves R8 kept `ic_stat_habloom` (`res/raw/keep.xml`).
- [ ] Configurações › Sobre o Habloom shows "Versão X.Y.Z (N)"; "Política de privacidade" opens the browser; "Licenças de código aberto" lists Bricolage Grotesque and DM Sans.

## 7. Play Console

### First upload only

1. **Create app:** default language Português (Brasil) – pt-BR; App; Free.
2. **App signing:** accept Play App Signing when the first bundle is uploaded. Keep the upload certificate shown there for reference.
3. **Store listing**, pt-BR (default) and en-US, from `store/android/`:
   - App name: `<locale>/title.txt`; short description: `short_description.txt`; full description: `full_description.txt`.
   - App icon: `icon_512.png`; feature graphic: `<locale>/images/feature_graphic.png`; phone screenshots: `<locale>/images/phone_screenshots/1…6.png`, in order.
   - Category: **Productivity**. Contact email: _the product owner's contact email (same as in the privacy policy)_.
4. **Privacy policy URL:** `https://matheusm-luz.github.io/habloom-site/privacy/` (the page links to the en-US version).
5. **App content:**
   - **Data safety:** Does the app collect or share any of the required user data types? **No.** (Everything stays on the device. Android Auto Backup follows the user's Google account settings and is not collection by the developer. The JSON export goes only where the user saves it.) Result: "No data collected", "No data shared".
   - **Ads:** No, the app does not contain ads.
   - **Content rating:** fill in the questionnaire (category: Utility / Productivity; no violence, sexuality, language, controlled substances, gambling, user interaction or sharing of location).
   - **Target audience:** 13 and over. Not designed for children.
   - **App access:** all functionality is available without special access (no login).
   - **Government apps / financial features / health:** not applicable.
6. "App content" must show no pending tasks, and the listing no errors.
7. **Testers:** Testing › Internal testing › Testers: create the email list (for example "Habloom testers") and copy the opt-in link.

### Every upload

1. Testing › Internal testing › **Create new release**.
2. Upload `app-release.aab`. Play must show version `N (X.Y.Z)`.
3. Release name: `X.Y.Z (N)`. Release notes in pt-BR and en-US (one or two lines, what changed).
4. **Review release** › **Start rollout to Internal testing**.

## 8. After the upload

### First release (1.0.0 (1))

A tester on a clean device (no debug build of Habloom installed):

- [ ] Opens the opt-in link, accepts, installs from Play.
- [ ] Sees the onboarding on first launch.
- [ ] In airplane mode, creates a habit and checks it in.

### Update check (every later release)

On a tester device that already has the previous release with some data:

- [ ] Before updating, note a few habits, their check-ins and that the onboarding is done.
- [ ] Update through the Play Store (not by sideloading).
- [ ] After the update: the same habits and check-ins are there, the onboarding does not show again, and About shows the new version.

Write the result in the release's verify notes. If any step of this guide was missing or wrong, fix the guide.
