# TRD

| Decision | Why | Alternative not chosen |
|---|---|---|
| Flutter/Dart on Android | Ame is more familiar with Flutter; preserve the existing user experience | Continue implementing in Compose |
| Development application ID `com.ame.tracker.dev` | Allow side-by-side testing without replacing the installed `com.ame.billtracker` app | Reuse the Kotlin app ID during development |
| Local persistence and offline operation | Bills and payments must survive restart without a server | Cloud storage |
| `sqflite` for Android SQLite (`2.4.6` resolved) | Ame approved adding the binding for phase 3; use Android's SQLite with transactions and schema versions | An ORM or a second database engine |

Keep balance and calendar rules in testable Dart functions independent of widgets. Use Material widgets and built-in state for the initial UI. Flutter 3.50.1's standard scaffold uses `material_ui` for Material widgets, plus `flutter_test` and `flutter_lints` for development; Ame approved downloading standard scaffold dependencies. `sqflite` and the revised version-1 schema in `05-schema.md` are approved for the phase-3 implementation batch. Approval is not Android persistence verification. Reminder plugin: TBD before its phase. Kotlin transfer is out of scope because Flutter starts fresh. APK installation requires separate approval.

Binding reference: [sqflite documentation](https://pub.dev/packages/sqflite). Android uses the platform plugin; ordinary `flutter test` cannot verify native database persistence. No desktop/FFI test binding or ORM is approved or added.

## Approved first-release implementation boundaries

Keep `com.ame.tracker.dev` and the existing dependency setup. No scaffold restart, ORM or state-management framework is planned. Deliver one working slice at a time: save/reopen a bill, record a payment, then correct/reverse it. Agree public test boundaries before writing tests: pure money/date rules, storage operations through a reopened SQLite database, and user-visible screen actions. Widget mocks and host SQLite checks cannot establish Android persistence.

Corrections/history are first-release requirements; version 1 includes reversal state and history storage, while their UI/operations follow in step 3d. Ame approved Flutter's SDK `integration_test` dependency and development-app installation/fictional record/restart checks for 3b. Native tests use unique fictional databases on Android, retained without clearing storage. No FFI binding or ORM was added. Any further dependency requires approval. UI must follow the system light/dark theme (implementation in 3e); backend/cloud infrastructure is not applicable.
