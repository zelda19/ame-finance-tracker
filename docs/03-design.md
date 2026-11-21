# Design

Match the current native screens, not the historical green browser preview. Ame approved using the original native Kotlin UI for now; redesign can wait. Use archived `HomeScreen.kt` and `ManagementScreens.kt` for component and navigation reference. Ask Ame about any discrepancies; visual comparison with fictional data remains required in phase 2.

Preserve paper white (`#F8F7F4`), ink black (`#050505`), cornflower blue (`#548CFF`) where used, the existing launcher artwork, list order, written payment states and calendar-only date selection. Keep text scalable and touch targets at least 48 logical pixels. Check long bill names, amounts and Archive rows at 115% text and larger. Home is accepted for phase 2; compare later screens when their phases are implemented. This is not a redesign.

## Flutter Home preview evidence

First-release addition approved on 2026-11-21: follow the phone's system light/dark setting. Preserve the accepted light Home; use Material dark roles rather than inversion. Verify forms, calendar, dialogs, history, error/disabled states and system-bar contrast in both themes at 115% and 200% text. Dark mode and these later screens are not yet verified. Use `unslop` only to audit concrete accessibility/layout defects, not to redesign the accepted identity.

The display-only Home follows the native source's circular menu/add controls, greeting, pill filters, blue monthly balance, attention cards and View all bills entry point. Cards use two columns at widths of at least 350 logical pixels and text scales up to 120%; larger text uses one column. All-bills navigation retains paid records and chronological fixture order; Back returns Home. Bill details show fictional read-only history. Unsupported menu actions explicitly report that they are unavailable; no save controls or persistence are implied.

Eight widget tests pass, including empty records, filters, balance explanation, navigation/Back and long names/amounts at 115% and 200% text. A separate temporary render harness captured Home at 100%, 115% and 200% using a local Noto Sans substitute and the Material icon font. Inspected `/tmp/opencode/ame-home-1.15-top.png`, `ame-home-2.0-top.png` and `ame-home-2.0-cards.png`: the summary remains readable and cards switch to one column at 200%. These are Flutter test renders, not phone screenshots or pixel-parity approval against a rendered Kotlin reference.

## Phase 2 acceptance

Ame accepted the current Home layout as matching the original closely enough and approved Home-only phase-2 completion; saving bills/payments and later screens remain in phases 3–7. This is user visual acceptance, not independent pixel-for-pixel comparison with a rendered Kotlin app.

On 2026-11-21 the updated development APK installed successfully and launched on the Samsung SM-A166P (Android 16). Inspected phone captures in `/tmp/opencode/ame-step2-6cqfm978/`: `home-115.png` shows readable summary, two-column cards and explicit payment states; `home-200.png` and `cards-200.png` show a wrapping summary and readable single-column balances/statuses. The phone's font scale was temporarily changed from `1.15` to `2.0` and restored to `1.15`, confirmed by an ADB readback. These captures are local temporary evidence, not durable repository assets.

Restored the original full `ame_logo.png` byte-for-byte from the Kotlin archive, SHA-256 `ee9da0be3f5c6f7aeb8ee605952b2bf2fb90f54e8431f89db57339951ca5349b`. Normal and round icons use the same adaptive resource with a 7dp inset and `#EBEBEB` background; an API 24–25 fallback preserves Flutter's existing minimum SDK. The development label stays **Bill Tracker Dev** to distinguish it from the original app. Resource XML, source hash and APK contents were verified. Actual Samsung launcher masking and the API 24–25 fallback rendering were not visually verified; an app-info capture was refused because Settings was no longer focused.

Settings, forms, calendar selection and Archive rows are deferred to their functional phases. Archive large-text behavior, TalkBack and full native visual parity are not verified by the Home checks.

## Step 3b saved-bill screens

Normal entry now opens saved records, not fixtures. The existing Home header, blue panel, card layout, all-bills navigation and details surfaces are reused. Until 3c implements real totals/due windows, live Home labels its list **Saved bills**, hides fixture-only filters and replaces the fictional monthly amount/progress with an explicit unavailable notice. The accepted preview and its eight tests remain intact.

Add → Bill opens title/amount fields, a calendar-only due-date picker, Save bill and Cancel. Validation/write errors keep the draft visible; saving disables controls/Back and guards duplicate taps. Committed details show **Bill amount**, not an unimplemented calculated remaining balance, and identify payments/corrections as unavailable.

Inspected normal-app phone captures on 2026-11-21: `empty-home-app.png`, `add-form.png`, `restarted-home.png`, `details-after.png` under `/tmp/opencode/ame-3b-20261121/`. These show readable empty Home/form and a saved fictional ₱850 bill due 2026-11-22 after process restart. No phone font setting changed for 3b. This is a focused save/reopen observation, not full visual parity, dark-mode, 200%-form or TalkBack verification.
