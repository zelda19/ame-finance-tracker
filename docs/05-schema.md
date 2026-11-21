# Schema

Logical model; Flutter starts empty, with no Kotlin import or existing-database replacement:

| Model | Fields and relationships |
|---|---|
| Bill occurrence | ID, title, nullable integer centavos, calendar due date, archive flag; optional monthly series or debt plan |
| Monthly series | First due date, optional inclusive end, fixed amount or variable mode; unique identity month per occurrence independent of editable due date |
| Debt plan | Parent for separately entered finite installments |
| Payment | ID, bill ID, positive integer centavos, calendar payment date, reversed flag |
| Correction history | Retain before/after values with the related change in one transaction |

Derive remaining from unreversed payments, floored at zero; report recorded overpayment separately. Sum without overflow. Parent archive hides children without rewriting their flags (later scope). No remote API or legacy-backup mapping.

## Approved version 1 — 2026-11-21

Ame approved the revised three-table schema and test boundaries in conversation. This version supersedes the earlier two-table draft by retaining stable record IDs, payment reversal state and before/after correction history from the start. Correction/reversal UI and write operations remain step 3d, not part of the 3b–3c batch. Approval is not evidence of an implemented or tested Android database.

The original host SQLite checks covered the superseded two-table draft only. New three-table checks, if run, must be reported separately from Dart/Android evidence.

- Binding: approved `sqflite`; database filename: `ame_tracker.db`, relative to the plugin's app-private default database directory.
- Open with schema version `1`; enable `PRAGMA foreign_keys = ON` in `onConfigure`. Await each creation statement separately in `onCreate`, which already runs in a transaction.
- Start empty. Do not seed the fictional preview records or import anything from the Kotlin app.
- Create the three tables below in version 1. Monthly schedules, installments and archive flags remain later scope.
- Never delete/recreate a database after an open, migration or read failure. Report the failure without treating unavailable data as an empty list. Unsupported newer versions must fail without destructive downgrade.

### Version-1 SQL

```sql
CREATE TABLE bills (
  id INTEGER PRIMARY KEY,
  title TEXT NOT NULL CHECK (length(trim(title)) > 0),
  amount_centavos INTEGER CHECK (
    amount_centavos IS NULL OR
    (typeof(amount_centavos) = 'integer' AND amount_centavos > 0)
  ),
  due_date TEXT NOT NULL CHECK (
    length(due_date) = 10 AND
    due_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
  )
);

CREATE TABLE payments (
  id INTEGER PRIMARY KEY,
  bill_id INTEGER NOT NULL REFERENCES bills(id) ON DELETE RESTRICT,
  amount_centavos INTEGER NOT NULL CHECK (
    typeof(amount_centavos) = 'integer' AND amount_centavos > 0
  ),
  paid_date TEXT NOT NULL CHECK (
    length(paid_date) = 10 AND
    paid_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
  ),
  reversed INTEGER NOT NULL DEFAULT 0 CHECK (reversed IN (0, 1))
);

CREATE TABLE record_changes (
  id INTEGER PRIMARY KEY,
  bill_id INTEGER NOT NULL REFERENCES bills(id) ON DELETE RESTRICT,
  payment_id INTEGER REFERENCES payments(id) ON DELETE RESTRICT,
  action TEXT NOT NULL CHECK (
    action IN ('edit_bill', 'edit_payment', 'reverse_payment', 'restore_payment')
  ),
  before_json TEXT NOT NULL,
  after_json TEXT NOT NULL,
  recorded_at TEXT NOT NULL,
  CHECK (
    (action = 'edit_bill' AND payment_id IS NULL) OR
    (action <> 'edit_bill' AND payment_id IS NOT NULL)
  )
);

CREATE INDEX bills_due ON bills(due_date, id);
CREATE INDEX payments_history ON payments(bill_id, paid_date, id);
CREATE INDEX changes_history ON record_changes(bill_id, id);
```

### Correction-history contract (implementation in step 3d)

- Keep bill/payment IDs unchanged on edit/reversal/restore. Never physically delete a saved record or history entry.
- Validate the action and that any referenced payment belongs to `bill_id` inside the same transaction that updates the target and inserts its history. Individual foreign keys alone do not enforce payment ownership.
- Bill snapshots contain title, nullable `amount_centavos` and `due_date`; payment snapshots contain `bill_id`, `amount_centavos`, `paid_date` and `reversed`. Encode centavos and IDs as decimal strings in JSON, dates as calendar strings, and unknown amounts as JSON null. This avoids losing integer precision in future backup readers.
- Read the persisted before state, validate the new state, update it and append before/after snapshots in one transaction. A rejected or failed operation commits neither change nor history. A repeated reversal/restore of the already-current state is a no-op, not duplicate history.
- `recorded_at` is a UTC ISO-8601 audit timestamp, unlike due/payment dates which are timezone-independent calendar dates. Order history by its ID, not an assumed monotonic wall clock. Validate snapshot shape and timestamp in Dart; do not require SQLite JSON extensions.

### Validation and derived values

- IDs are generated on insertion. Titles are trimmed and rejected if blank by Dart before saving; SQL is a second check.
- Individual money values must fit positive signed 64-bit integer centavos (`1` through `9223372036854775807`). Parse peso text exactly, with at most two decimal places and no commas; reject overflow rather than rounding or using floating-point money.
- `NULL` is reserved for an unknown amount, never zero. Phase-3 one-time bill creation requires a known positive amount. New payments require a known bill amount; validate that and insert the payment in the same transaction.
- Dates are real calendar dates stored as `YYYY-MM-DD` for years 0001–9999, not UTC timestamps. SQL checks only the text shape; Dart must also reject impossible dates. Due dates may be past or future; payment dates must be no later than phone-local today, checked at save time.
- Store entered bill amounts and payment records, not cached remaining balances or status labels. Use arbitrary-precision Dart totals so many individually valid payments cannot overflow. For known amounts: remaining is `max(amount - paid, 0)` and recorded overpayment is `max(paid - amount, 0)`. Overpayments stay on their own bill; do not apply an SQL constraint rejecting them, because the later approved Kotlin rules supersede the early rejection rule.
- Order bills by due date then ID; payment history by payment date descending then ID descending. An overdue balance retains its original due date. Next seven days includes today plus six days; monthly remaining uses the due-date calendar month and excludes unknown amounts, counting those separately.
- Use parameterized values. A failed save must roll back and retain the draft; do not report success until the write commits. No permanent delete or record archive is planned in the first release. Create the history table now; implement corrections/reversals and their atomic history writes in step 3d.

### Required implementation verification

Test exact centavo parsing and overflow, real dates and due windows, unknown amounts, partial payments and overpayment isolation in Dart. Then test the native database on Android with fictional records: create a ₱850 bill, record ₱300, reopen after process restart, and observe ₱550 remaining with the payment history retained. Also verify failed writes do not partially apply. Host SQLite checks or widget mocks alone are not proof of `sqflite` persistence.

## Step 3b implementation evidence — 2026-11-21

`BillStore` now creates this version-1 schema with foreign keys enabled, starts empty and exposes bill insertion/read/list/close. A single transaction inserts and reads the committed bill; title/money/calendar validation precedes the write. Open/read errors propagate to a visible error state; no delete/recreate recovery or downgrade handler was added. `Bill` preserves nullable saved amounts, while new one-time bill input requires a known positive value.

Two host rule tests verify exact parsing through the signed-64-bit limit, overflow rejection, trimmed/nonblank titles and real calendar dates (including leap years and years 0001/9999). Five Android integration tests verify save/close/reopen returns one stable-ID ₱850 bill with its date, invalid input leaves reopened storage empty, the visible save flow, duplicate-tap protection, a closed-database write failure retaining the draft without records, and unavailable storage remaining an error. These checks use the public storage and visible-screen seams, not raw SQL side-channel assertions.

A separate normal-app phone check saved one fictional ₱850 bill due 2026-11-22, force-stopped the process, confirmed it absent, launched a different PID, and observed one matching Home card and reopened details. No storage was cleared; unique test databases and the one normal-app fictional bill remain. Payment writes/balances, due windows, aggregate overflow, correction/reversal history and backup are not verified by 3b.
