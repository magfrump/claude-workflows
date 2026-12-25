**Pick date-fns plus date-fns-tz, but do the locale formatting with the browser's built-in `Intl.DateTimeFormat`, not date-fns locale files.** Drop the Moment prototype: 38 + 74 = 112 KB, nearly double the 60 KB cap.

You have **22 KB gzipped** left for dates. Only the 38 KB and 74 KB figures are measured. The other sizes are my estimates from memory, so check them with a production build before merging.

```
◇ step 1 diverge    10 candidates → printed below
                      1 Moment (do nothing)  2 date-fns + date-fns-tz + Intl  3 Luxon
                      4 @js-temporal/polyfill  5 Day.js + tz plugin  6 Intl only
                      7 server does conversions  8 raise the cap  9 use host page's library
                      10 native Temporal only
◇ step 2 diagnose    8 constraints (3 hard · 5 soft) → printed below
◇ step 3 match       4 of 10 survived → [2] [5] [6] [3]

DECISION: which date library the widget ships · 4 of 10 candidates survived

      approach                effort     risk  coverage               key downside
★ [2] date-fns + tz + Intl    2–4 days   low   3 of 3 hard            tz helper returns shifted Dates that are easy
                                                                      to misuse (mitigated: one wrapper module)
  [5] Day.js + tz plugin      2–3 days   med   3 of 3 hard            tz plugin has a history of DST bugs
                                                                      (mitigated: DST tests)
  [6] Intl only               3–6 days   med   2 of 3, 1 partial      you write and own the DST arithmetic
  [3] Luxon                   2–4 days   high  2 of 3, 1 uncertain    ~20–24 KB against 22 KB left; barely tree-shakes

Effort is rough developer time and assumes the prototype's date code is small.

[2] If we choose this, we expect the date code to add ≤12 KB gzipped and pass the DST tests in the
    first production build; counter-evidence would be >22 KB added or any DST test failing.
    Stress test (boring alternative): formatting moved to Intl, avoiding 14 locale files.
    Stress test (failure-driven): added the wrapper module.
[5] If we choose this, we expect ≤10 KB added and the DST tests passing in the first production
    build; counter-evidence would be any DST test failing.
    Stress test (org chart): Moment-like API lowers effort. (Failure-driven): risk low → med.
[6] If we choose this, we expect ≤3 KB added and the DST tests passing in the first production
    build; counter-evidence would be any DST failure or the helper code exceeding 200 lines.
    Stress test (boring alternative): strong on size. (Failure-driven): risk low → med.
[3] If we choose this, we expect the full widget to stay ≤60 KB in the first production build;
    counter-evidence would be a build over 60 KB.
    Stress test (push to extreme): leaves no room for future features; risk med → high.

▶ recommend [2] date-fns + date-fns-tz + Intl · confidence 85% · runner-up [5], axis = time-zone correctness vs Moment familiarity
```

You stated no preference on that axis. I used the tiebreaker "correctness first", because a wrong check-in time costs more than learning an API.

**Why the other listed options lose**
- **Moment:** it is over the cap and in maintenance mode. Trimming its zone data probably won't save it, since the core plus the timezone code is already around 22 KB.
- **@js-temporal/polyfill:** the API is the best fit, but I estimate 40+ KB.
- **Luxon:** a good library that would use all your remaining space.

**What to do**
1. Put all date code in one module, so nothing else imports date-fns directly.
2. Keep check-in and check-out dates as `YYYY-MM-DD` strings. Turning them into `Date` objects can shift the day for a Sydney guest.
3. Use `fromZonedTime` for hotel local time → instant, and `Intl.DateTimeFormat(locale, { timeZone: hotelZone })` for display.
4. Fail the CI build if the widget exceeds 60 KB gzipped.
5. In the same build, try `@date-fns/tz`, the first-party helper for date-fns v4. If it is smaller and passes the tests, use it instead of date-fns-tz.

**Check the contract:** does the cap cover lazily loaded files? This pick fits either way.

---

I couldn't write files, so the two documents are below. The installed workflow was unreachable, so I used this repo's copy, which appears to be the claude-workflows one.

### `docs/working/dd-widget-date-library.md`

**Diverge**

Prior pruning grep: no matches found for [date, timezone, bundle, library]; `docs/decisions/` does not exist.

1. Keep the Moment + moment-timezone prototype (do nothing).
2. date-fns + date-fns-tz, with Intl for formatting.
3. Luxon.
4. `@js-temporal/polyfill` (the ideal API if size were free).
5. Day.js with its UTC and timezone plugins.
6. No library: Intl plus a small in-house helper.
7. The booking API returns converted, formatted strings.
8. Renegotiate the 60 KB cap.
9. Use whatever date library the host page has (deliberately naive).
10. Native Temporal only, without a polyfill.

Health check: the listed options were all "ship a library", so 6–10 were added to change where the work happens or the constraint itself.

**Diagnose**

- **H1 (hard):** the widget stays within 60 KB gzipped. `success: CI measures the production widget bundle at ≤60 KB gzipped`
- **H2 (hard):** IANA conversion works in both directions across DST. `success: 15:00 Europe/Lisbon on 2027-03-27 gives 15:00Z and 02:00 on 03-28 in Sydney; 15:00 on 2027-03-28 gives 14:00Z and 01:00 on 03-29 in Sydney`
- **H3 (hard):** formatting works in 14 languages. `success: snapshot tests of the check-in string pass for all 14 locales in each supported browser`
- **S1:** the library is actively developed.
- **S2:** two developers who know Moment well and date-fns somewhat can maintain it.
- **S3:** it has no side effects on the 900 host pages.
- **S4:** it reuses the prototype work.
- **S5:** it leaves room for later widget features.

No `docs/constraints.md` exists.

**Match**

| # | H1 size | H2 zones | H3 locales | S1 active | S2 team | S3 host | S4 reuse | S5 room |
|---|---|---|---|---|---|---|---|---|
| 1 | ⚠ | ✓ | ✓ | ✗ | ✓ | ✓ | ✓ | ⚠ |
| 2 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ |
| 3 | ~ | ✓ | ✓ | ✓ | ~ | ✓ | ✗ | ✗ |
| 4 | ⚠ | ✓ | ✓ | ✓ | ✗ | ✓ | ✗ | ⚠ |
| 5 | ✓ | ✓ | ✓ | ~ | ✓ | ✓ | ~ | ✓ |
| 6 | ✓ | ~ | ✓ | ✓ | ~ | ✓ | ✗ | ✓ |
| 7 | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ✗ | ✓ |
| 8 | ⚠ | ✓ | ✓ | ✗ | ✓ | ✓ | ✓ | ~ |
| 9 | ✓ | ⚠ | ⚠ | ~ | ✗ | ⚠ | ✗ | ✓ |
| 10 | ✓ | ⚠ | ⚠ | ✓ | ✗ | ✓ | ✗ | ✓ |

[7] scores well but is set aside because it needs backend work nobody has offered. It is worth revisiting if the API can return UTC instants plus the hotel's zone.

Fix sketches:
- **[2]** Wrap the shifted-Date helpers in one module.
- **[3]** Measure before committing.
- **[5]** Run the H2 tests against the plugin.
- **[6]** Limit the helper to one tested function.

### `docs/decisions/001-widget-date-library.md`

**Goal**: Choose the date library for the embedded booking widget.
**Project state**: Widget date handling · standalone · not blocked
**Task status**: in-progress (decision drafted; bundle size and DST tests not yet run)

**Context**: The widget has 22 KB gzipped left under a contractual 60 KB cap. It needs IANA zone conversion and formatting in 14 languages. The Moment prototype adds 74 KB.

**Options considered**: Moment, date-fns, Luxon, `@js-temporal/polyfill`, Day.js, Intl only, server-side conversion, raising the cap, the host page's library, and native Temporal.

**Decision and rationale**: Use date-fns + date-fns-tz for date logic and Intl for formatting. It fits the cap with room to spare, avoids hand-written DST code, and the team has used date-fns before. The runner-up is Day.js. The axis is time-zone correctness vs Moment familiarity; no stated preference, picked by tiebreaker rule "correctness first".
See alternatives considered →

**Pruned candidates and why**
Each entry is `[candidate-ID]: one-line reason for discard`. Future DDs in adjacent areas can grep this section to avoid regenerating already-pruned approaches.
[1]: 112 KB total, legacy. [3]: survivor, not chosen; likely at or over the cap. [4]: estimated 40+ KB. [5]: survivor, runner-up; DST bug history. [6]: survivor, not chosen; in-house DST code. [7]: needs unplanned backend work. [8]: needs hotel groups to agree, for a legacy library. [9]: no control over 900 host pages. [10]: fails in browsers without Temporal. Prior pruning grep: no matches found for [date, timezone, bundle, library].

**Stress-test mitigations**
- How to read: *Boring alternative* mitigation — moved formatting from date-fns locales to Intl, reducing [2]'s size risk.
- How to read: *Failure-driven* mitigation — added a wrapper module and DST tests, keeping [2]'s risk low.

**Consequences**
- Easier: staying under the cap, adding languages, and moving to native Temporal later through the wrapper.
- Harder: the prototype's date code must be rewritten, and Intl wording can vary slightly between browsers.

**Revisit triggers**
Each entry is a concrete, observable condition that should prompt re-evaluating this decision. Future readers can grep this section when their context changes to see whether earlier decisions still apply.
If date code adds >22 KB gzipped. If any H2 DST test fails. If any of the 14 locales is missing from Intl in a supported browser. If every supported browser ships native Temporal.
