# 010. Play internal testing: plan

- **Spec:** [spec.md](spec.md)
- **Status:** Approved

## Approach

Almost no code: this spec runs the release guide ([docs/release/android-release.md](../../release/android-release.md)) for the first time, end to end. The design was made in spec 009 ([plan › Approach](../009-release-android/plan.md#approach), track 6) and does not change:

1. **Upload key and release-signed device check.** The maintainer creates the upload key and `android/key.properties` (guide step 1) and its offline backup. The release bundle is built and checked (guide step 5) and installed with `bundletool` (guide step 6) on a physical phone and on API 24 and API 30 emulators, then the guide's smoke-test checklist runs. This is the first release build of the app: R8 shrinking and the upload signature are seen here for the first time, before anything is published. Any fix gets a test, on this spec's branch.
2. **Policy site.** The drafts (`privacy/index.html` pt-BR, `privacy/en/index.html` en-US, `index.html`, `style.css`, `.nojekyll`) were written during spec 009 and keep two placeholders, `{{CONTACT_EMAIL}}` and `{{EFFECTIVE_DATE}}`. Fill them, review the text with the product owner, then create the public repository `matheusm-luz/habloom-site` and serve it with GitHub Pages from `main` / root. URLs: `https://matheusm-luz.github.io/habloom-site/privacy/` and `…/privacy/en/` (already in `privacy_policy.dart`). `tool/check_privacy_policy.dart` is the gate: it fails while a placeholder remains.
3. **Play Console.** Guide step 7, "First upload only": create the app, the listing from `store/android/`, app content with the exact Data safety answers, the testers list.
4. **First upload, 1.0.0 (1).** Guide steps 4–7 on the release commit (the merge of spec 009 on `main`), with the upload key created in T1.
5. **First update, 1.0.1 (2).** Bump `pubspec.yaml` to `1.0.1+2` and `test/app/pubspec_version_test.dart` in one commit, then follow the guide only. Any gap found goes into the guide in the same pull request.

## Data model changes

None.

## Files

| Layer | File | Change |
|---|---|---|
| policy site | `habloom-site` repository: `privacy/index.html`, `privacy/en/index.html`, `index.html`, `style.css`, `.nojekyll` | new public repository (outside this one) |
| app | `pubspec.yaml` | modify: `version: 1.0.1+2` (T4) |
| test | `test/app/pubspec_version_test.dart` | modify: expect `1.0.1+2` (T4) |
| docs | `docs/release/android-release.md` | modify: key location and backup records (T1), contact email in the listing step, any step found missing |
| docs | `docs/specs/README.md`, `docs/product/roadmap.md`, `README.md` | modify: statuses |

## Providers and state

None.

## New dependencies

None. `bundletool` is a download used by the guide, not a project dependency.

## Test plan

| AC | Test type | Test file / check |
|---|---|---|
| AC1 | script + manual | `dart run tool/check_privacy_policy.dart` against the live URLs exits 0 (output pasted in the verify report). `test/features/settings/domain/privacy_policy_test.dart` already pins the URLs. Manual: both URLs open logged out in a private window; Play Console privacy policy URL set to the pt-BR URL. |
| AC2 | unit + manual | `test/store/listing_test.dart` (spec 009) keeps the files within Play limits. Manual: Play Console listing in both languages has no errors; Productivity; contact email. |
| AC3 | manual | Data safety answers exactly as the guide's step 7; "App content" shows no pending tasks (screenshot in the verify report). |
| AC4 | manual | Definition of Done on the release commit; `docs/specs/README.md` shows 000–009 Done; the Play Console shows 1.0.0 (1) on internal testing. |
| AC5 | manual | Tester on a clean device: opt-in link → install from Play → onboarding → airplane mode → create a habit and check in. |
| AC6 | unit + manual | `pubspec_version_test.dart` expects `1.0.1+2`. Manual: tester's app updates through Play; habits, check-ins and onboarding-done state kept. |
| AC7 | review + manual | The 1.0.1 (2) upload is done by following the guide step by step; every deviation is fixed in the guide. |
| AC8 | manual | Guide steps 5–6: `keytool -printcert -jarfile` and `bundletool dump manifest` output pasted; on the phone and the API 24 / API 30 emulators: launcher masks and themed icon, cold-start screen recording with no white frame, reminder with the flower small icon, About version, policy URLs (pt-BR and en-US), font licenses. The automated part stays in spec 009's tests. |

## Risks and mitigations

- **Policy in a second repository.** It can drift from the app's real behaviour, and CI here cannot see it. Mitigation: the guide runs `tool/check_privacy_policy.dart` and re-reads the policy against the Data safety answers before every upload that changes data handling.
- **Public repository and Pages.** GitHub Pages on a free account needs a public repository; the site holds only static HTML and CSS, with no secrets. Created only after the product owner confirms.
- **Application id is final.** A typo cannot be fixed after the first upload. The guide re-checks `app.habloom` with `bundletool dump manifest` before the upload.
- **Losing the upload key.** Play App Signing makes it recoverable through Play support, and the guide requires the offline backup (T1) before the first upload.
- **Release-only bugs.** R8 can strip code or resources used only by name (for example `ic_stat_habloom`, kept by `res/raw/keep.xml`). T1 fires a reminder on a release build before anything is uploaded.
- **Play's new-account testing rules.** They only affect production (spec Out); internal testing has no minimum tester count or duration.
- **Developer account verification.** Google's identity verification can take days. The account is created early, while the other steps wait.
