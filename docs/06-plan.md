# Plan

Work one phase at a time. Check a phase only after its verification passes.

- [x] **1. Review the plan.** Ame approved the original native Kotlin UI for now and starting Flutter fresh without transferring phone records. Local tooling check found no `flutter`, `dart`, `java`, `adb` or `sdkmanager` on PATH; `ANDROID_HOME`, `ANDROID_SDK_ROOT`, `JAVA_HOME` and `FLUTTER_ROOT` were unset. Installations outside PATH remain unverified. No tooling installation is approved.
- [x] **2. Reproduce the UI.** After tooling approval, scaffold Android with a separate development ID. Use fictional records. Verify with `flutter analyze`, widget tests, a debug build and visual comparison including large text. Ask separately before device installation. Accepted Home-only scope and verification are recorded below.
- [x] **2a. Split the preview code before phase 3.** Approved behavior-preserving refactor: keep `main()` and `MainApp` in `lib/main.dart`; extract theme, fictional data, Home, bill details, bill card and shared panel into focused files. Update test imports and README file map. Verify analysis and all 8 widget tests after each move; finish with a debug build and unchanged before/after Home renders. No dependencies, Android configuration changes or phone installation.
- [x] **3a. Align requirements and review storage.** Ame approved the three-table version-1 schema and public test boundaries on 2026-11-21. Requirements reconciled; `sqflite 2.4.6` and `com.ame.tracker.dev` retained. Schema/document checks are recorded below; Android persistence is not yet implemented or verified.
- [x] **3b. Save and reopen one bill.** Deliver empty Home → add a bill → details → reopen the database. Verify a fictional ₱850 bill retains its amount/date and appears once, including after process restart. Invalid input saves nothing and retains the draft. Do not seed user storage with preview fixtures. Verification and limits are recorded in the 3b handoff below.
- [ ] **3c. Record a payment and calculate totals.** Implement exact centavos, calendar dates, local today, due windows and Home totals. Verify ₱850 minus ₱300 leaves ₱550 after restart; test today/+6/+7, prior-month overdue bills, invalid/future payment dates, aggregate overflow and overpayment isolation.
- [ ] **3d. Correct and reverse with history.** Add bill/payment edits and payment reversal/restore, each transactional with readable before/after history. Verify changing ₱300 to ₱350 leaves ₱500, reversing leaves ₱850 and restoring leaves ₱500; forced failure preserves original data without orphan history.
- [ ] **3e. Finish themes and accessibility.** Follow system light/dark mode without redesigning accepted Home. Verify forms, picker, dialogs, history, disabled/error states and system bars at 115%/200% text. Include keyboard, Back, status wording and TalkBack checks; report device evidence separately.
- [ ] **3f. Verify the fictional-data release.** Run analysis, unit/widget tests, debug build and separately approved phone integration checks. Review against both spec and standards. Keep tests, build success and actual phone observations distinct. Resolve blockers before calling this usable.
- [ ] **3g. Verify backup before real records.** Implement Flutter-only export/validated replacement restore with an unencrypted-data warning. Prove full round-trip of bills/payments/reversals/history and unchanged records after failed restore. Independent verification gates real-data use.

Later roadmap, not part of this release: recurring bills, finite installments, record archive/restore, reminders and their acceptance. No Kotlin import or phone-record transfer.

## Agent assignments and handoff rules

One writing agent at a time, one verified step per handoff. Start a fresh session for the next step; inspect current files/status rather than assuming an earlier agent's snapshot is current.

| Step | Owner role | Skills to load | Scope |
|---|---|---|---|
| 3a | Planning/documentation agent | `documentation-and-adrs`, `ponytail`; `domain-modeling` if changing domain terminology | Six docs, schema proposal/review; no app edits |
| 3b | Feature coder | `tdd`, `ponytail` | Approved dependencies, storage, bill screens, entry point and tests |
| 3c | Feature coder | `tdd`, `ponytail` | Rules, payments, Home/details and tests |
| 3d | Feature coder | `tdd`, `ponytail` | Transactional edits/reversals/history and tests |
| 3e | UI agent | `tdd`, `ponytail`; `unslop` only for a focused visual audit | Theme, screens/widgets and tests; preserve accepted design |
| 3f | QA/reviewer | `code-review`; `diagnosing-bugs` only for an unexpected failure | Read-only review and approved verification; return implementation defects to their owner |
| 3g | Backup coder, then independent verifier | Coder: `tdd`, `ponytail`; verifier: `code-review` | Backup, storage, Settings, tests and relevant docs |

All owners read `AGENTS.md`, PRD, this plan and the previous handoff. Read TRD/schema for storage changes and design/appflow for screens. Load `documentation-and-adrs` when recording a shipped behavior/decision. Load `codebase-design` only if interface/test-boundary design needs discussion. Do not install skills or invent new agent frameworks.

Approved TDD boundaries for this batch: pure money/date rules (not UI/storage); storage operations through a reopened database (not phone process lifecycle); and visible screen actions (not native persistence). Android restart checks cover the lifecycle gap. Confirm any new interface boundary before adding tests outside these seams.

Before commit-based review, ask permission to checkpoint the accepted preview locally and record the fixed-point SHA. The repository had no HEAD at the revised-plan inspection. Do not claim `code-review` ran without its required baseline/spec inputs or push automatically. Use the PRD/current step as the spec source; surface any skill prerequisites or instruction conflicts before proceeding.

At handoff report changed/uncommitted files, actual commands, pass/fail counts and first failing lines, evidence paths, remaining checks and the exact next task. Do not mark a step complete on build success alone. Source/doc overwrites, additional dependencies and APK installations need the required approvals. Never clear storage as a test shortcut. Keep fictional data until 3g passes.

## Current action

Owner: next feature coder, step 3c only, in a fresh session; load `tdd` and `ponytail`. Build payments and pure balance/local-calendar rules on the saved-bill slice, restore the accepted Home summary/filters with real calculations, and verify ₱850 minus ₱300 leaves ₱550 after restart. History storage already exists; corrections/reversals UI remains 3d, themes 3e and backup 3g. No real records until backup/restore verification.

Before commit-based review, Git checkpoint approval is still required. SDK `integration_test`, development-app installation and fictional bill/force-stop testing were approved for 3b. Obtain approval for further dependencies or phone mutations outside that scope. Do not clear storage. Historical evidence below is distinguished from current 3b runs.

## Phase 3b handoff — 2026-11-21

Implemented the three-table native database, exact centavo/calendar/title validation, empty saved Home, one-time bill form, committed details and stable-ID rereads. No fixture seeding, payment writes, correction operations, themes or backup. Live Home reuses the accepted layout but explicitly withholds fixture totals/filters until 3c; fixture-mode widget coverage remains separate.

TDD tracer slices were run individually: peso parsing failed on absent `bill.dart`/`parsePesos`, then passed; calendar/title draft failed on absent `Bill`, then passed; native storage failed on absent `bill_store.dart`, then passed on Android; visible flow failed on absent `MainApp.databaseName`/save UI, then passed. Additional regression checks exercised native failure/invalid-input paths without introducing new operations.

Actual commands/results:

```text
Baseline: flutter test → 8 passed; flutter analyze → No issues found
flutter pub get → added SDK integration_test and 7 transitive packages
flutter test → 10 passed
flutter analyze → No issues found
flutter test integration_test -d <device-id> → 5 passed
flutter build apk --debug → built successfully (14.5s)
adb install -r build/app/outputs/flutter-apk/app-debug.apk → Success
adb shell am start -S -W -n com.ame.tracker.dev/com.ame.ame_tracker.MainActivity → Status: ok
adb shell am force-stop com.ame.tracker.dev → PID 10834 absent
adb shell am start -W -n com.ame.tracker.dev/com.ame.ame_tracker.MainActivity → Status: ok; new PID 11806
PASS: restarted Home shows fictional bill exactly once with ₱850.00 and due 2026-11-22; no preview fixtures
PASS: details reopened from the restarted process retain fictional bill, ₱850.00 and due 2026-11-22
```

The first analysis of the implementation found two `curly_braces_in_flow_control_structures` infos in `add_bill.dart`/`bills_home.dart`; both were fixed and analysis rerun cleanly. The first phone XML assertion expected the amount in its own accessibility node and failed `AssertionError: ₱850.00`; splitting merged `content-desc` lines fixed the evidence parser, not the app. The initial phone capture showed System UI; the shade was collapsed before app-only evidence. These are distinct from intended red TDD failures.

Evidence: inspected `empty-home-app.png`, `add-form.png`, `restarted-home.png`, `details-after.png`; parsed `details-before.xml`, `restarted-home.xml`, `details-after.xml` under `/tmp/opencode/ame-3b-20261121/`. This temporary path also holds preliminary captures; only the named app-only captures support acceptance. APK: `build/app/outputs/flutter-apk/app-debug.apk`. Phone identifier redacted before GitHub publication. Isolated test databases and the single normal-app **Fictional restart bill** remain; no records/storage were deleted and the Kotlin app was not modified.

Changed existing files: `lib/main.dart`, `lib/screens/home_preview.dart`, `lib/screens/bill_details_preview.dart`, `lib/widgets/bill_card.dart`, `test/app_test.dart`, `pubspec.yaml`, `pubspec.lock`, `README.md`, docs `02`–`06`. Added: `lib/bill.dart`, `lib/bill_store.dart`, `lib/screens/add_bill.dart`, `lib/screens/bills_home.dart`, `test/bill_test.dart`, `integration_test/storage_test.dart`, `integration_test/bill_flow_test.dart`. All repository files remain untracked/uncommitted; no baseline checkpoint or commit-based review was performed.

Remaining: payment persistence/balances/due windows/overflow/overpayment isolation (3c), transactional corrections/history (3d), system themes and full accessibility checks (3e), independent release verification (3f), backup/restore (3g). Current checks do not prove full native visual parity, 200% form behavior, TalkBack, newer-version/migration failure handling or crash-at-commit behavior. Next exact task: start a fresh 3c coder session, inspect status/docs and implement one payment tracer test at the approved pure-rule/native-storage/visible-action seams. No new planner decision is required.

## Phase 3a handoff — 2026-11-21

Ame approved the focused batch: schema confirmation → local storage/money/date rules → bill creation/payment recording → ₱850 minus ₱300 remains ₱550 after process restart. `05-schema.md` now records the three-table schema, reversal state, future atomic correction-history contract and non-destructive open/error policy. The PRD's remaining first-release requirements are unchanged.

Documentation verification checks the extracted SQL in host SQLite and verifies docs/dependency declarations. This is not Dart validation, native `sqflite` execution or phone restart evidence. No app code, dependencies, phone data or installation changed in this step. The repository still has no baseline commit and all project files remain untracked.

Actual verification output:

```text
PASS: 3-table SQL creation and default reversal state
PASS: 4 invalid writes rejected (foreign key, reversal flag, amount, history target)
PASS: host correction/history transaction and rollback on invalid history
PASS: docs mark schema approved; SQLite dependency unchanged
NOT VERIFIED: Dart rules, Android sqflite, app screens or process restart
```

Kotlin evidence informs test cases but does not verify Flutter. Never clear or replace the installed Kotlin app as a migration shortcut.

## Phase 2 progress

Ame approved scaffolding Android configuration, downloading standard Flutter dependencies and updating project docs. Existing installations were found at `~/development/flutter`, `~/Android/Sdk` and `~/Applications/android-studio/jbr`; no replacement of those installations was needed. `flutter doctor -v` passed Flutter and Android toolchain checks using temporary environment variables; shell configuration was not changed. Web/Linux toolchain warnings are outside this Android phase.

The Android-only app uses `com.ame.tracker.dev` and label **Bill Tracker Dev**. Dependencies resolved and scaffold analysis reported no issues. The original UI reference is now at `../projs archive/ame-tracker-kotlin-archive/`. Ame subsequently approved installing/updating this development package; ADB reported `Success`. No original-app replacement or storage clearing was performed.

Scaffold verification: `flutter test` passed 1 smoke test. The first debug build timed out at 120 seconds; retrying with a 900-second limit succeeded (`assembleDebug`: 166.1s). The build installed required Android CLI, NDK `28.2.13676358` and Android SDK Platform 36 revision 2 into the existing SDK. APK: `build/app/outputs/flutter-apk/app-debug.apk`; `aapt dump badging` confirmed application ID `com.ame.tracker.dev`, version `0.1.0`, min SDK 24 and target SDK 36. This verifies only the placeholder scaffold, not UI parity or device behavior.

Ame approved replacing the placeholder and smoke test with the original-style Home and tests. Home now uses display-only fictional records and a fixed 21 Nov 2026 reference date, with filters, a balance explanation, all-bills navigation and read-only detail/history. Bill/payment editing and persistence remain unimplemented. Analysis reports no issues; all 8 widget tests pass, including long names/amounts at 115% and 200% text and Back navigation. A Home debug build passed in 13.2 seconds; the final rebuild after the Back/empty-state refinement passed in 10.4 seconds at `build/app/outputs/flutter-apk/app-debug.apk`.

A temporary capture harness passed 3 render tests at 100%, 115% and 200% after fixing async image capture. Preview images were inspected; evidence and limitations are in `03-design.md`. These initial checks did not establish device behavior.

## Phase 2 completion — 2026-11-21

Ame accepted the current Home as matching the original closely enough and approved restoring artwork, updating Android configuration/docs, updating the development app and temporarily changing phone text size for checks. Phase 2 covers the native-style Home and read-only navigation, not placeholder reproductions of every future screen. Bill/payment saving, Settings features and later screens remain in phases 3–7.

- Original launcher pixels copied byte-for-byte; recorded SHA-256 matches. Normal/round adaptive icon resources and the API 24–25 fallback XML passed validation; APK listing contains the original artwork and icon resources.
- `flutter analyze`: **No issues found**. `flutter test`: **8 passed**, including filters, navigation/Back, empty state and long names/amounts at 115% and 200% text.
- Final `flutter build apk --debug`: **built successfully in 5.3s**, at `build/app/outputs/flutter-apk/app-debug.apk`. Package identity remains `com.ame.tracker.dev`.
- Approved `adb install -r`: **Success**. `am start -S -W`: **Status: ok**, activity `com.ame.tracker.dev/com.ame.ame_tracker.MainActivity`.
- Phone screenshots at 115% and 200% inspected: readable Home summary, two columns at 115%, one column at 200%, visible balances and written payment states. Evidence: `/tmp/opencode/ame-step2-6cqfm978/`; details in `03-design.md`.
- Phone font scale restored to **1.15**, verified by readback. No records were edited or cleared.

Acceptance uses Ame's Home visual sign-off plus the observed large-text checks, not a claim of pixel-perfect Kotlin parity. Actual launcher masking, API 24–25 rendering, TalkBack and later screens remain unverified. The SQLite binding was still unapproved at this handoff; its subsequent approval is recorded under phase 3 preparation below.

## Phase 2a completion — 2026-11-21

Approved behavior-preserving split of the 550-line `lib/main.dart`. No new dependencies, features or Android configuration changes.

- `lib/main.dart` now holds only `main()` and `MainApp`; theme/palette, `PreviewBill` fixtures, Home, bill details, bill card and the shared panel live in the files listed in `README.md`.
- Only shared widgets became public (`Panel`, `BillCard`, `BillDetailsPreview`); Home-only helpers stayed private in `home_preview.dart`. No compatibility exports or wrappers were added.
- Verified after each of the three moves: `flutter analyze` reported no issues and all **8** widget tests passed.
- Six temporary render captures at 100%, 115% and 200% text (top and scrolled cards) are **byte-identical** to the pre-refactor baseline: `/tmp/opencode/ame-lib-split-before-wVNRWF/` vs `/tmp/opencode/ame-lib-split-after-finXiJ/`.
- At final handoff those temporary directories were no longer available. The earlier comparison command reported all six images identical; the comparison cannot currently be rerun from those artifacts.
- Final debug build passed in **10.2s**: `build/app/outputs/flutter-apk/app-debug.apk`. `lib/main.dart` is now **19 lines**; the README documents all seven Dart source files.
- No phone installation was performed; the installed development app still runs the previous build.

## Phase 3 preparation

Ame approved adding `sqflite`, updating dependency configuration/docs and preparing a physical schema for review. `flutter pub add sqflite` resolved `2.4.6` and its transitive dependencies. Analysis reported no issues and all 8 existing widget tests passed. The app still opens the display-only preview: no database opening/writing, financial rules or save UI has been implemented.

`05-schema.md` now contains a proposed version-1 bills/payments schema, validation rules and migration/error policy. Schema approval is pending; phase 3 remains unchecked. The debug APK with the dependency built successfully in **55.0s** at `build/app/outputs/flutter-apk/app-debug.apk`. No additional test binding, ORM or phone installation is approved by this preparation step.

Draft SQL verification used Python's host SQLite in memory only. It created the two intended tables; stored the fictional ₱850 bill and ₱300 payment; retained a NULL unknown amount; rejected non-positive/fractional amounts, a blank title, malformed date text and an orphan payment; allowed a recorded overpayment without changing another bill; and enforced foreign-key restriction and transactional rollback. These checks do not verify Dart parsing, real calendar validation, Android `sqflite` writes or process-restart persistence. No database implementation or phone data was changed.
