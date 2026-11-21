# App flow

1. Open Home → inspect remaining this month and upcoming/overdue bills → select a bill → read its remaining balance and history.
2. Add a one-time bill → enter title, peso amount and due date → save → open details. Cancel leaves saved records unchanged.
3. From details, record a payment → enter amount and date → review and confirm → check the updated balance and payment history.
4. From details, edit a bill or payment → validate → save the correction and before/after history together → show the updated balance and readable history. Allow correction regardless of payment status.
5. Reverse a payment → confirm → retain the payment/history but exclude it from balances. Restore a reversed payment → confirm → include it again without duplicating it.
6. Before real-data use: Settings → export backup with an unencrypted-data warning; or select a backup → validate → confirm replacement → restore atomically. Failure leaves the original records intact.
7. Later: enter an unknown amount before accepting a payment; manage recurrence, installments and record archive from their native entry points. Mirror native Back destinations.

Keep empty lists distinct from unavailable data. Invalid amounts and future payment dates get actionable errors without losing the draft. Failed restore must leave existing data untouched.

Implemented through 3b: Home loads local saved bills (initially empty) → Add → Bill → title, positive known peso amount and calendar-only due date → Save bill → committed details. Back from details returns to the refreshed Home. Selecting a saved card rereads its stable ID. Cancel/Back before saving changes no saved records; while saving, controls/Back are blocked. Validation or write failure keeps title/amount/date in the form and shows an error. Open/read failure shows an error, not an empty-state success; no database is cleared or recreated as recovery. Payments and derived Home totals/filters remain 3c.
