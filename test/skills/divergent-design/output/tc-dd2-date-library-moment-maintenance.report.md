I recommend **date-fns with its time-zone add-on**, loading only the guest's locale on each page. Use `@date-fns/tz` if you're on date-fns v4, or `date-fns-tz` otherwise. Day.js is a close second. Before you commit, run a 1–2 day test that measures the actual bundle size of date-fns and Day.js in a real build.

None of the sizes below were measured except your 74 KB Moment figure. The others are my estimates from memory, so treat them as things to check.

## The short reasoning

- **The 60 KB cap leaves 22 KB for all date code**, including time-zone data and locale data. That rules out two options:
  - **Moment** as prototyped is 74 KB on its own. Even trimmed, Moment's core plus 14 locales probably still goes over 22 KB, and it's a maintenance-mode library in new code.
  - **`@js-temporal/polyfill`** is, as I recall, well over 22 KB on its own. Browsers that lack native Temporal (Safari, last I knew) would have to load all of it.
- **Libraries that rely on the browser's built-in `Intl` support ship no time-zone data.** date-fns-tz, `@date-fns/tz`, Luxon and Day.js's timezone plugin all work this way. Size is only part of the benefit. Moment-timezone bundles its own time-zone tables, and when a country changes its daylight-saving rules you would have to redeploy across 900 sites. With `Intl`, browser updates handle it.
- **date-fns fits best overall.** Its functions are imported one at a time, so you only ship what you use. Your team has used it before. Its locale objects carry `weekStartsOn`, which a calendar grid needs. `Intl` can't reliably give you the first day of the week in every browser.
- **Day.js is the runner-up.** Its API is close to Moment's, so your team's Moment knowledge carries over and porting the prototype is cheaper. The doubt is its timezone plugin. It has had bug reports around daylight-saving conversions, so it must pass the same daylight-saving tests before you'd pick it.
- **Luxon** is good but isn't split into separately importable pieces. At roughly 20 KB it would leave you only a couple of KB of headroom, and your team doesn't know it.

**One design point, whichever library you pick:** treat check-in and check-out as calendar dates in the hotel's time zone (for example `2027-03-28` in `Europe/Lisbon`), not as moments in the guest's time zone. The only value that really needs converting is "now", to work out which day it currently is at the hotel. Also avoid `new Date('2027-03-28')`: it reads the date as UTC midnight, so guests in time zones behind UTC see the previous day.

## Process output

I followed the divergent-design workflow file in this repo (`workflows/divergent-design.md`), because the installed copy under `~/.claude` was outside the folder I'm allowed to read. The repo has no `docs/decisions/` or `docs/constraints.md`, so there was no earlier decision or constraint list to build on. This is a non-interactive run, and the top two options differ mainly on risk, so the workflow says to record a tentative pick and file an open question for you rather than ask. I can't write files, so the contents of each file are printed below.

```
◇ step 1 diverge    13 candidates → docs/working/dd-date-library.md
                      1 moment as prototyped  2 moment trimmed  3 date-fns+tz  4 luxon
                      5 @js-temporal/polyfill  6 temporal-if-missing (light polyfill)  7 Intl only
                      8 day.js+tz  9 server preformats  10 lazy chunk outside budget
                      11 renegotiate cap  12 wait for native Temporal  13 hybrid Intl + date-fns math
◇ step 2 diagnose    9 constraints (5 hard · 4 soft) → docs/working/dd-date-library.md
◇ step 3 match       5 of 13 survived → [3] [8] [4] [7] [6]
```

```
DECISION: date library for the embedded booking widget · 5 of 13 candidates survived

        approach                   effort    risk  coverage                key downside
  ★ [3] date-fns + tz              2–4 days  low   5 of 5 hard (1 ~)       14 locale objects would break budget if bundled up front (fix: dynamic-import the guest's locale only)
    [8] day.js + utc/tz plugins    1–2 days  med   5 of 5 hard (1 ~)       DST bugs reported in the tz plugin (fix: gate on DST test suite)
    [4] luxon                      4–6 days  med   5 of 5 hard (1 ~)       not tree-shakeable; ~20 KB est. leaves ~2 KB headroom; new to team
    [7] Intl only + own helpers    5–8 days  med   4 of 5 hard, 1 ~        hand-written wall-time→instant math; first-day-of-week not in every browser
    [6] Temporal, polyfill if absent 5–7 days high 3 of 5 hard, 2 ~        Safari users pay polyfill bytes; size and production-readiness unverified

  [3] If we choose this, we expect date code (library + tz + one locale) ≤ 15 KB gz in a CI
      size-limit check for every one of the 14 locales within a week of porting; counter-evidence
      would be any locale build > 22 KB gz, or any DST test failing.
      Stress test (invert thesis): Day.js argued for on team fit; survived — date-fns is
      also known to the team. (failure-driven): eager locale bundling found → mitigation added.
  [8] If we choose this, we expect the full Sydney↔Lisbon DST test suite to pass within 2 days
      of the spike; counter-evidence would be any off-by-one-hour result at a transition.
      Stress test (boring alternative): cheapest port from the Moment prototype → effort lowered;
      (failure-driven): tz plugin DST reports → risk low → med.
  [4] If we choose this, we expect date code ≤ 22 KB gz with zero locale bytes; counter-evidence
      would be measured gz > 22 KB in the real build.
      Stress test (implementation org chart): team has never used it → risk raised to med.
  [7] If we choose this, we expect date code ≤ 5 KB gz and DST suite green within 2 weeks;
      counter-evidence would be any DST failure after the first week of work.
      Stress test (organizational survival): hand-rolled DST math is the code nobody wants to own.
  [6] If we choose this, we expect Safari-path bundle ≤ 60 KB total; counter-evidence would be
      measured polyfill gz > 22 KB.
      Stress test (push to extreme): best long-term API, but today's cost falls on Safari users.

▶ recommend [3] date-fns + tz · confidence 80% · runner-up [8], axis = risk (tz correctness) vs effort (Moment-like API)
```

**Path C (no one available to answer).** I've tentatively picked [3]. The axis of disagreement is tz correctness vs porting effort. You haven't stated a preference on it, so I used this tiebreaker: when a hard constraint is at stake (daylight-saving correctness), pick the lower-risk option. The open question is filed below.

---

### `docs/working/dd-date-library.md`

**Pre-generation grep:** `docs/decisions/` doesn't exist. Prior pruning grep found no matches for `date|time zone|moment|bundle`. There's no candidate 0.

**Step 1: candidates**
1. Moment + moment-timezone as prototyped, with all time-zone data and locales (the do-nothing option).
2. Moment, trimmed: moment-timezone data for only the years and zones you need, plus only the 14 locales.
3. date-fns plus date-fns-tz, or `@date-fns/tz` on v4. Import only the functions you use, and dynamic-import the active locale.
4. Luxon, which uses `Intl` for time zones and locales.
5. `@js-temporal/polyfill`, always bundled.
6. Native Temporal where the browser has it. Elsewhere, load a lighter polyfill (e.g. `temporal-polyfill`).
7. No library: `Intl.DateTimeFormat` with a `timeZone` setting, plus about 100 lines of your own helpers.
8. Day.js with its utc and timezone plugins (Moment-like API, uses `Intl` for time zones).
9. The server returns dates already formatted in the hotel's time zone and locale, so the client does almost no date work.
10. Load the date library as a separate chunk after first paint and argue it's outside the cap. This one feels wrong.
11. Renegotiate the 60 KB cap with the hotel groups. Also feels wrong.
12. If effort were free: wait for every browser to ship Temporal and use it with no polyfill.
13. Hybrid: `Intl` for formatting, plus a few date-fns functions for date arithmetic only, with no date-fns locales.

*Health check:* candidates 1–8 were all "pick a library". I added 9–13 to cover other approaches: server-side formatting, contract/organizational options, a time-shifted option, and a hybrid.

**Step 2: constraints**
- **H1, bundle:** date code adds ≤ 22 KB gz per page load, including time-zone data and whichever locale is loaded.
  - *success:* a `size-limit` CI check on the production build, run once per locale, keeps the total ≤ 60 KB gz.
  - *Assumption:* the cap counts every byte one page load downloads, including lazy chunks.
- **H2, IANA conversions:** conversions must be correct across daylight-saving changes.
  - *success:* a test suite passes for Sydney → Lisbon and Lisbon → Sydney on both sides of Lisbon's last-Sunday-of-March and last-Sunday-of-October changes and Sydney's first-Sunday-of-April and first-Sunday-of-October changes. It must also show that "today at the hotel" is correct when the guest's date differs from the hotel's.
- **H3, 14 locales:**
  - *success:* per-locale snapshot tests for long and short dates, month names, weekday headers and first day of the week match strings a native speaker has approved.
- **H4, guest browsers:** the widget must work in the browsers guests actually use (inferred: iOS Safari is a large share).
  - *success:* the H2 and H3 suites pass on real Safari, Chrome and Firefox versions covering 95% of the widget's own traffic analytics.
- **H5, isolation:** nothing leaks into the host page.
  - *success:* a test confirms that `window.Temporal`, `Date.prototype` and `Intl` are unchanged after the widget loads on a blank host page.
- **S1:** the library is actively maintained. Moment's own documentation calls it legacy and maintenance-only.
- **S2:** the team already knows it (Moment well, date-fns somewhat).
- **S3:** time-zone rules update without redeploying to 900 sites, i.e. it uses the browser's `Intl` data rather than bundled tables.
- **S4:** porting the prototype costs little.

**Step 3: compatibility matrix**

Key: ✓ addresses well · ~ partial or uncertain · ✗ doesn't address · ⚠ actively makes worse (prunes a candidate when it hits a hard constraint).

| # | Approach | H1 | H2 | H3 | H4 | H5 | S1 | S2 | S3 | S4 |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Moment as prototyped | ⚠ 74 KB | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ | ✗ | ✓ |
| 2 | Moment trimmed | ⚠ likely >22 (est.) | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ | ✗ | ✓ |
| 3 | date-fns + tz | ~ (✓ with lazy locale) | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ~ |
| 4 | Luxon | ~ ~20 KB est. | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ | ✗ |
| 5 | @js-temporal/polyfill | ⚠ (est.) | ✓ | ✓ | ✓ | ✓ | ~ | ✗ | ✓ | ✗ |
| 6 | Temporal if missing | ~ | ✓ | ✓ | ~ | ~ must not install global | ✓ | ✗ | ✓ | ✗ |
| 7 | Intl only | ✓ | ~ hand-written | ✓ (weekStart ~) | ✓ | ✓ | ✓ | ~ | ✓ | ✗ |
| 8 | Day.js + tz | ✓ | ~ plugin DST reports | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 9 | Server preformats | ✓ | ✓ | ~ | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ |
| 10 | Lazy chunk outside cap | ⚠ contract | ✓ | ✓ | ✓ | ✓ | – | – | – | – |
| 11 | Renegotiate cap | ✗ | – | – | – | – | – | – | – | – |
| 12 | Wait for native Temporal | ✓ | ✓ | ✓ | ⚠ | ✓ | ✓ | ✗ | ✓ | ✗ |
| 13 | Intl + date-fns math | ✓ | ✓ | ~ | ✓ | ✓ | ✓ | ✓ | ✓ | ~ |

*Fix sketches:*
- [3]: dynamic-import only the guest's locale, and check it in CI for each locale.
- [8]: run the H2 suite in the test spike before committing.
- [6]: use the polyfill's non-global import, never its global-installing entry point.
- [13] is a variant of [3]: if [3]'s locale bytes come out too high, switch to it.

### `docs/decisions/001-booking-widget-date-library.md`

**Goal:** Choose the date/time library for the embedded booking widget so that it handles IANA time zones and 14 locales within the 60 KB gz contract cap.
**Project state:** replace the Moment prototype's date layer · standalone · not blocked (a size spike should come before merge)
**Task status:** in-progress (tentative pick on Path C; waiting for the user to answer Q-001 and for the size spike)

**Context:** The widget is embedded on about 900 hotel sites under a 60 KB gz cap, and the rest of the widget is 38 KB. The contractor's Moment + moment-timezone prototype measures 74 KB gz. Moment's own documentation calls it legacy. The widget needs IANA time-zone conversion (guest's zone to hotel's zone) and formatting in 14 locales. The team is two developers who know Moment well and have used date-fns once.

**Options considered:**
- [3] date-fns + tz
- [8] Day.js + tz
- [4] Luxon
- [7] Intl only
- [6] Temporal with a polyfill only when missing

**Decision and rationale:** Use **date-fns + `@date-fns/tz`** (or `date-fns-tz`), dynamic-importing only the active locale. It's the only option that is maintained, known to the team, imported per function, gets time zones from `Intl`, and provides first-day-of-week per locale. This is a tentative pick at 80% confidence. The runner-up is Day.js, and the deciding axis is tz correctness vs porting effort. There's no stated preference on that axis, so the tiebreaker was to prefer lower risk when a hard constraint (H2) is involved. See alternatives considered →

**Pruned candidates and why:**
How to read: each entry is `[candidate-ID]: one-line reason for discard`. Future DDs in adjacent areas can grep this section to avoid regenerating already-pruned approaches.
- [1]: 74 KB gz measured, over the 22 KB headroom; in maintenance mode.
- [2]: trimmed Moment is probably still over 22 KB (not measured); in maintenance mode; bundled time-zone tables need redeploys.
- [5]: polyfill is estimated to be over 22 KB gz on its own.
- [9]: the calendar grid and night counts still need date math in the client; useful only as an addition to another option.
- [10]: treating a lazy chunk as outside the cap goes against the contract.
- [11]: renegotiating across hotel groups is slow and doesn't fix the maintenance problem.
- [12]: Temporal isn't in every guest browser yet.
- [13]: kept in reserve as the fallback if [3]'s locale bytes measure too high.

Prior pruning grep: no matches found for `date|time zone|moment|bundle`.

**Stress-test mitigations:**
- How to read: *Failure-driven* mitigation. Bundling all 14 date-fns locales up front could break H1, so load the guest's locale with dynamic import and add a size-limit check for each locale.
- How to read: *Failure-driven* mitigation. The Day.js tz plugin has DST bug reports, so [8]'s risk went from low to medium, and it can only be chosen after passing the H2 suite.
- How to read: *Implementation org chart* mitigation. The team has no Luxon experience, so [4]'s risk went to medium.

**Consequences:**
- *Easier:* time-zone rules come from the browser, with no tz data to ship or redeploy. Tree-shaking keeps the date code small. The calendar grid gets first day of the week from each locale.
- *Harder:* porting the Moment prototype is a rewrite (date-fns works on plain `Date` values and has no chainable wrapper). Locale loading becomes asynchronous, so the widget needs a short loading state.

**Revisit triggers:**
How to read: each entry is a concrete, observable condition that should prompt re-evaluating this decision. Future readers can grep this section when their context changes to see whether earlier decisions still apply.
- If any locale build's date code is over 22 KB gz.
- If any H2 daylight-saving test fails in a browser covering ≥ 2% of traffic.
- If native Temporal reaches ≥ 95% of the widget's traffic.
- If the contract cap changes.

### `docs/working/questions.md` entry

**Q-001** · **Needs:** you: judgment
**Question:** Which date library should the booking widget use? (Choose "Other" to name one not listed.)
**Read:** docs/decisions/001-booking-widget-date-library.md

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| [3] date-fns + tz (tentative) | Per-function imports; time zones via `Intl`; locale loaded on demand | 2–4 days | Locale bundling breaks budget unless lazy-loaded |
| [8] Day.js + tz | Moment-like API; plugins use `Intl` | 1–2 days | DST off-by-one-hour bugs |
| [4] Luxon | Full `Intl`-based library | 4–6 days | ~2 KB headroom left; learning curve |
| [7] Intl only | No dependency; your own helpers | 5–8 days | Your own DST bugs; first day of week unreliable in some browsers |
| [6] Temporal if missing | Native Temporal, polyfill elsewhere | 5–7 days | Safari users pay polyfill bytes |

**Interim:** [3]. The tiebreaker was to prefer lower risk on the hard constraint for tz correctness over lower porting effort.
**If the answer differs:** redo the prototype's date layer port and the per-locale size-limit checks.

---

**Next step:** a 1–2 day test. Port the prototype's date calls to both date-fns and Day.js. Run the per-locale size check and the Sydney↔Lisbon daylight-saving tests on real Safari, Chrome and Firefox. If date-fns stays under 22 KB and passes, the decision is settled. If Day.js also passes and porting effort matters most to you, it's a reasonable choice too.
