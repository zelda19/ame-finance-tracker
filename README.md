# Ame Tracker

Flutter Android development version of Bill Tracker. Starts with empty local SQLite storage; add a one-time bill with a title, peso amount and calendar due date, then reopen its details after restarting. Development application ID: `com.ame.tracker.dev` (launcher label: **Bill Tracker Dev**).

Use **fictional records only** until backup/restore verification. Step 3b saves bills, not payments or corrections. Live Home shows saved bills in due-date order, with no fixture totals or due-window filters; those return with real rules in 3c. The accepted phase-2 Home remains an explicit widget-test preview, never a storage seed. Settings, themes and backup are not implemented yet.

Start with the [requirements](docs/01-prd.md) and [phased plan](docs/06-plan.md).
The folder `../projs archive/ame-tracker-kotlin-archive/` holds the original Git history, working changes, tests and UI reference. It is read-only reference, not a backup of records stored on the phone. Flutter starts fresh without importing phone records.

## Local tooling

The tools are already installed but are not on the current PATH. In Bash, use temporary environment variables:

```bash
export JAVA_HOME="$HOME/Applications/android-studio/jbr"
export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$HOME/development/flutter/bin:$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$PATH"
flutter pub get
flutter analyze
flutter test
flutter test integration_test -d <device-id>
flutter build apk --debug
```

After separate approval to install on a test device, use `flutter run -d <device-id>`. Android integration tests also install a development APK; they use unique fictional databases that are retained, not deleted. Rebuild/run the normal app afterward. Do not replace or clear the original Kotlin app.

## Code layout

| File | Holds |
|---|---|
| `lib/main.dart` | `main()` and `MainApp` only |
| `lib/bill.dart` | Bill values, exact peso parsing and real calendar-date validation |
| `lib/bill_store.dart` | Version-1 three-table SQLite creation and bill save/read/close |
| `lib/theme.dart` | Paper-white/ink/blue palette and the app theme |
| `lib/preview_data.dart` | Display-only card values and test-only fictional fixtures |
| `lib/screens/bills_home.dart` | Database loading/error states and saved-bill navigation |
| `lib/screens/add_bill.dart` | Draft, calendar picker, guarded save and bill display formatting |
| `lib/screens/home_preview.dart` | Shared accepted Home layout; fixture filters/summary only in preview mode |
| `lib/screens/bill_details_preview.dart` | Shared read-only details; distinguishes saved bills from fixtures |
| `lib/widgets/bill_card.dart` | Bill card and its navigation |
| `lib/widgets/panel.dart` | Shared rounded panel surface |

`flutter test`: 10 tests (8 accepted-preview widget checks plus 2 money/date rule tests). `flutter test integration_test -d <device-id>`: 5 native Android tests covering save/reopen, invalid writes, visible save flow, retained drafts on write failure and unavailable storage. Separate normal-app force-stop/relaunch evidence is in [the 3b handoff](docs/06-plan.md).
