# PRD

## Problem and users
Ame needs to see what is due and what remains after manual payments. Keep records local, offline and denominated in Philippine pesos.

## MVP and acceptance
- Reproduce the native Home, then support adding a one-time bill, recording a partial or full payment, and reopening its history after restarting the app.
- A fictional ₱850 bill with a ₱300 payment has ₱550 remaining after restart. An overdue balance stays on its original date. Next seven days includes today and the following six days.
- Monthly remaining counts active balances due in that calendar month. Unknown amounts stay visible as pending, are counted separately, and never become zero.
- First release includes bill/payment correction, payment reversal/restore and retained before/after history. Save each correction and its history atomically. Reversed payments do not reduce balances.
- Remaining bottoms out at zero. Report recorded overpayment separately; never offset another bill. Sum integer centavos without overflow and store explicit calendar dates.
- Preserve the accepted Home design and provide light/dark themes following the system. Start with an empty database; fixtures must not become saved user bills.
- Use fictional records until manual backup and replacement restore are verified, including rollback after failed restore.

## Later parity and exclusions
Fixed/variable monthly bills, finite installment schedules, record archive/restore and reminders are later scope, outside this first release. Use `../projs archive/ame-tracker-kotlin-archive/PRODUCT.md` for detailed financial reference; its later approved decisions supersede its early slices. This PRD and the current approved plan own Flutter release scope.
No bank sync, cloud accounts, automatic interest, real money movement or deletion of phone records. Ame confirmed Flutter starts fresh; Kotlin backup import and phone-record transfer are out of scope. Leave existing phone records untouched.
