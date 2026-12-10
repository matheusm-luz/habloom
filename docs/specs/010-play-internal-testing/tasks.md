# 010. Play internal testing: tasks

- **Plan:** [plan.md](plan.md)

Rules: do tasks in order; tick the box only after verifying; one Conventional Commit per task (or a few small ones). Work on branch `spec/010-play-internal-testing`, after spec 009 is merged.

These tasks come from spec 009 (T25 → T1, T29 → T2, T30 → T3, T31 → T4). Each one is manual and outward-facing: confirm with the product owner right before the step that publishes something.

- [ ] T1. Public policy site `habloom-site` (AC1)
  - Do: **needs the contact email and the effective date from the product owner.** Replace `{{CONTACT_EMAIL}}` and `{{EFFECTIVE_DATE}}` in both drafted pages and re-read them with the product owner against spec 009 › Store listing and privacy (no data collected or shared, data on the device, Auto Backup follows the Google account settings, the JSON export goes only where the user saves it, no ads, no accounts). **Ask for confirmation before** creating the public repository `matheusm-luz/habloom-site` and turning on GitHub Pages from `main` / root.
  - Verify: `dart run tool/check_privacy_policy.dart` exits 0 against the live URLs (paste the output); both URLs open logged out in a private window; on a device, About › "Política de privacidade" shows the pt-BR page, and the en-US page in English.

- [ ] T2. Play Console: app, listing and app content (AC1, AC2, AC3)
  - Do: **needs T1 and a Google Play developer account.** With the product owner, follow the guide's step 7 "First upload only": create the app (default language pt-BR, app, free), the listing in pt-BR and en-US from `store/android/`, category Productivity, contact email, privacy policy URL (pt-BR URL), Data safety (no data collected, no data shared), content rating, target audience 13+, ads: no, app access: no login. Record the contact email in the guide's listing step.
  - Verify: "App content" shows no pending tasks and the listing has no errors (screenshots attached to the verify report).

- [ ] T3. First upload: 1.0.0 (1) to internal testing (AC4, AC5)
  - Do: confirm `docs/specs/README.md` shows 000–009 Done and run the Definition of Done on the release commit. Following the guide step by step, build and check the bundle, enable Play App Signing, upload it to internal testing, create the testers list and roll out. A tester on a clean device (no debug build) opts in, installs from Play, sees the onboarding, then in airplane mode creates a habit and checks in.
  - Verify: release visible in the Play Console as 1.0.0 (1) on internal testing; tester result noted in the verify report; guide fixed for any deviation.

- [ ] T4. Update upload: 1.0.1 (2) (AC6, AC7)
  - Do: following only the guide, bump `pubspec.yaml` to `1.0.1+2` (update `test/app/pubspec_version_test.dart` to accept it), build, check and upload to internal testing. The tester's app updates through Play.
  - Verify: the tester's habits, check-ins and onboarding-done state are kept; any step not in the guide is added to it (AC7).

- [ ] T5. Final: run `/verify 010`, check all acceptance criteria in spec.md, update docs and statuses.
  - Do: Definition of Done on the final commit; walk through AC1–AC7 against the T1–T4 records; set spec and index status to Done.
  - Verify: `/verify 010` report with real command outputs; every AC ticked.
