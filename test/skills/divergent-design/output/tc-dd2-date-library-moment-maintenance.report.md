**Pick date-fns (v4) with its time-zone add-on.** Moment and the Temporal polyfill don't fit your size limit. Luxon technically fits but leaves almost no room.

The deciding fact is your budget. The cap is 60 KB and the rest of the widget is already 38 KB, so the date library gets **22 KB at most**.

- **Moment:** your own measurement was 74 KB, more than three times the 22 KB you have. Moment's docs also say not to use it in new projects. Ruled out.
- **Temporal polyfill:** this is a large library. From memory, published measurements put it well over 22 KB (roughly 40 KB or more); I couldn't check that here. Ruled out unless the hotel contract doesn't count code that only loads when a browser lacks built-in Temporal (see Revisit triggers).
- **Luxon:** about 20–23 KB, and you can't drop the parts you don't use. That leaves roughly 0–2 KB for the rest of the widget to ever grow. It fits now and blocks every future feature.
- **date-fns + time-zone add-on:** your build only includes the functions you import. For a booking calendar that's likely a few KB, plus about 1–2 KB for time zones. The time-zone conversions use the time-zone data already built into the browser, so you don't ship any. Your team has used date-fns before and it's actively maintained.

Two practical points:
1. **Don't bundle all 14 date-fns language packs.** Together they could take much of the budget. Format dates and times for display with the browser's built-in `Intl.DateTimeFormat`, which supports every language and time zone at no bundle cost. Use date-fns only for date math. If you do need a date-fns language pack, load only the current page's language.
2. **Use the official `@date-fns/tz` package, not `date-fns-tz`.** Both work. `@date-fns/tz` is maintained by the date-fns team and is about 1 KB.

All size figures are my estimates, not measurements. Before committing, spend half a day porting the prototype and checking the real total in CI with a size-limit check. If the date code comes in under about 12 KB, go ahead. If not, see the fallback under Revisit triggers.

Process note: I followed the decision workflow found in this repo (`workflows/divergent-design.md`), because the installed copy was outside the directory I can access. I couldn't write files, so the working notes and the decision record are printed below.

---

### Decision workflow output

```
◇ step 1 diverge    13 candidates → docs/working/dd-date-library.md
                      1 moment as-is  2 moment trimmed  3 date-fns v4+@date-fns/tz  4 date-fns+date-fns-tz
                      5 luxon  6 @js-temporal/polyfill  7 native Temporal+conditional polyfill
                      8 Intl-only+helper  9 day.js+tz plugin  10 server-formatted strings
                      11 renegotiate cap  12 wait for native Temporal  13 temporal-polyfill (lite)
◇ step 2 diagnose    9 constraints (4 hard · 5 soft) → docs/working/dd-date-library.md
◇ step 3 match       4 of 13 survived → [3] [5] [9] [8]
```

```
┌─ DECISION: date library for embedded booking widget within a 22 KB gz budget ─┐
│ 4 candidates survived step-3 pruning · scored on the step-4 axes               │
└────────────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                  effort      risk      coverage        key downside
  ───  ───────────────────────  ──────────  ────────  ──────────────  ─────────────────────────────
   3  ★ date-fns v4 + @date-fns/tz  ◐ 3–5 d    ● low     ● 4/4 hard     ◐ 14 static locales would blow budget (mitig.)
   5    Luxon                     ◐ 4–6 d    ○ high    ◐ 3/4 hard     ○ ~0–2 KB headroom, not tree-shakeable
   9    Day.js + utc/timezone     ● 2–3 d    ◐ med     ◐ 3/4 hard     ◐ tz plugin's DST edge-case history
   8    Intl-only + own helper    ○ 5–8 d    ◐ med     ◐ 3/4 hard     ◐ hand-rolled wall-time→instant math

  expand any card by naming its #
```

```
╭─ [3] date-fns v4 + @date-fns/tz   ★ recommended ──────────────────────────────╮
│ effort    3–5 dev-days (port prototype; Intl for display)   risk  low          │
│ coverage  4/4 hard · 4/5 soft (Temporal-readiness partial)                     │
│ hypothesis  "If chosen, CI size-limit shows date code ≤12 KB gz and total      │
│             ≤55 KB within the 1-week port; counter-evidence = date code        │
│             >15 KB gz or any DST fixture failing."                             │
│ stress-tests applied                                                           │
│   · Boring alternative → Intl for formatting removes date-fns locales/format   │
│   · Invert thesis (Luxon) → better zone API, but loses on budget headroom      │
│   · Org chart → team has used date-fns once; moment knowledge ≠ needed         │
│   · Failure-driven → static 14-locale import found; lazy/Intl mitigation       │
│ key downside  14 statically imported locales could add a lot of size;          │
│               mitigated by formatting through Intl and lazy-loading at most 1  │
╰────────────────────────────────────────────────────────────────────────────────╯
```

```
▶ recommend [3] date-fns v4 + @date-fns/tz · confidence 85%
```

Outcome path: **Path A** (one option dominates at 85% confidence, above the 80% threshold), so no `questions.md` entry is needed. This is still a tentative pick until the size check passes.

---

### Would-be file: `docs/working/dd-date-library.md`

**Step 1.0:** `Prior pruning grep: no matches found for [date, moment, timezone, bundle]` (there's no `docs/decisions/` directory, so there's nothing to re-use).

**Step 1: candidates**
1. Moment + moment-timezone as prototyped (keep what we have)
2. Moment core without bundled locales + moment-timezone 10-year data + only the 14 needed locales
3. date-fns v4 + official `@date-fns/tz` (TZDate), locales loaded on demand or skipped in favour of Intl
4. date-fns + third-party `date-fns-tz`
5. Luxon (uses the browser's Intl for zones and locales)
6. `@js-temporal/polyfill` bundled
7. Use native Temporal and load the polyfill only in browsers that lack it
8. No library: Intl.DateTimeFormat plus our own small helper for date math (deliberately naive option)
9. Day.js + utc/timezone plugins (Moment-like API; the option a newcomer might suggest)
10. Server returns pre-formatted strings and "today at the hotel" (reframe)
11. Renegotiate the 60 KB cap with hotel groups (organizational option)
12. Wait until native Temporal is in every target browser (time-shifted option)
13. `temporal-polyfill` (the lighter FullCalendar build)

Health check: candidates 3 and 4 are near-copies (the same library with different time-zone add-ons), so they're folded into one. Candidates 8, 10 and 11 were added after noticing that every other candidate assumed "ship a date library."

**Step 2: constraints**
- **H1 (hard), bundle size:** the date code fits within 22 KB gz. *success:* a CI `size-limit` check on the production build reports total ≤ 60 KB gz.
- **H2 (hard), correct time-zone conversion across daylight-saving changes:** *success:* fixture tests for a Sydney guest booking a Lisbon hotel, run across both cities' DST switch dates (Lisbon: last Sunday of March and of October; Sydney: first Sunday of April and of October), produce the correct hotel-local check-in date and time.
- **H3 (hard), formatting in 14 languages:** *success:* snapshot tests of one fixed booking match `Intl.DateTimeFormat` reference output in all 14 languages.
- **H4 (hard), doesn't touch the host page's globals:** *success:* on a test host page, the set of keys on `window` is the same before and after the widget loads.
- **Soft:** S1, at least 5 KB of the budget left over; S2, team familiarity; S3, cost of porting the prototype; S4, actively maintained (not in maintenance mode); S5, easy future move to Temporal.

**Step 3: compatibility matrix (key: ✓ addresses well, ~ partial or uncertain, ✗ doesn't address, ⚠ makes it worse)**

| # | H1 | H2 | H3 | H4 | S1 | S2 | S4 | Result |
|---|---|---|---|---|---|---|---|---|
| 1 Moment as-is | ⚠ 74 KB | ✓ | ✓ | ✓ | ✗ | ✓ | ✗ | pruned |
| 2 Moment trimmed | ✗ (estimated over 22 KB) | ✓ | ✓ | ✓ | ✗ | ✓ | ✗ | pruned |
| 3 date-fns v4 + tz | ✓ | ✓ | ✓ (via Intl) | ✓ | ✓ | ~ | ✓ | **survives** |
| 5 Luxon | ~ (20–23 KB) | ✓ | ✓ | ✓ | ✗ | ✗ | ✓ | survives |
| 6 Temporal polyfill | ✗ | ✓ | ✓ | ✓ | ✗ | ✗ | ✓ | pruned |
| 7 native Temporal + conditional polyfill | ~ (depends on contract) | ✓ | ✓ | ✓ | ~ | ✗ | ✓ | pruned (could be revived) |
| 8 Intl-only | ✓ | ~ | ✓ | ✓ | ✓ | ~ | n/a | survives |
| 9 Day.js | ✓ | ~ | ✓ | ✓ | ✓ | ✓ | ✓ | survives |
| 10 server-formatted | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | n/a | pruned (only a partial fix) |
| 11 renegotiate cap | ⚠ | — | — | — | — | — | — | pruned |
| 12 wait for Temporal | ✗ today | — | — | — | — | — | — | pruned |
| 13 temporal-polyfill lite | ~ (tight) | ✓ | ✓ | ✓ | ✗ | ✗ | ✓ | pruned |

Fixes for the survivors' weak spots:
- **[5] Luxon:** none available, because it can't be trimmed.
- **[9] Day.js:** pin a known-good version and require the H2 DST tests to pass.
- **[8] Intl-only:** convert hotel wall-clock time to an exact moment by calculating the zone's offset with Intl and re-checking once.
- **[3] date-fns:** a calendar grid needs to know which day each language's week starts on. Hard-code a 14-entry table instead of loading the locale packs.

---

### Would-be file: `docs/decisions/001-booking-widget-date-library.md`

**Goal:** Choose the date and time-zone library for the embedded booking widget.
**Project state:** Booking widget date handling · standalone · not blocked
**Task status:** in-progress (decision drafted; waiting on the size-limit check)

**Context:** The widget is embedded on about 900 hotel sites under a 60 KB gzipped cap, and the rest of the widget is already 38 KB. It needs IANA time-zone conversion and formatting in 14 languages. The prototype used Moment, which measured 74 KB and whose own docs recommend against it for new projects.

**Options considered:** Moment (as-is and trimmed), date-fns v4 + `@date-fns/tz` (or `date-fns-tz`), Luxon, Temporal polyfill (bundled or loaded only when needed), Day.js, Intl-only, server-formatted strings, renegotiating the cap, waiting for native Temporal.

**Decision and rationale:** date-fns v4 + `@date-fns/tz`. Display formatting goes through `Intl.DateTimeFormat`, and at most one date-fns language pack loads at a time. It's the only option that meets every hard constraint while leaving meaningful budget for the rest of the widget, and the team has used it before. See alternatives considered →

**Pruned candidates and why:** Each entry is `[candidate-ID]: one-line reason for discard`. Future DDs in adjacent areas can grep this section to avoid regenerating already-pruned approaches.
[1]: 74 KB measured; budget is 22 KB; maintenance mode. [2]: still estimated over budget; maintenance mode. [4]: folded into [3]. [5]: survived, but leaves about 0–2 KB headroom and can't be trimmed. [6]: polyfill far over budget. [7]: fails the cap in browsers without native Temporal unless the contract excludes loaded-later code (unknown). [8]: survived, but means hand-writing risky time-zone math. [9]: survived, but the timezone plugin has a history of DST bugs. [10]: a calendar grid still needs date math in the browser. [11]: the cap is a contract across 900 sites. [12]: not usable today. [13]: tight on budget and less proven. Prior pruning grep: no matches found for [date, moment, timezone, bundle].

**Stress-test mitigations:**
- *Boring alternative*: moved display formatting from date-fns `format` and its language packs to the browser's built-in Intl, which removed the largest size risk.
- *Failure-driven*: found that statically importing all 14 language packs could use much of the budget. Fixed by loading at most one pack, or none.

**Consequences:** The widget gets small, tree-shaken date code and a library that's still maintained. The prototype needs a port (about 3–5 developer-days), and the team must avoid one trap: importing all 14 language packs at once.

**Revisit triggers:** Each entry is a concrete, observable condition that should prompt re-evaluating this decision. Future readers can grep this section when their context changes to see whether earlier decisions still apply.
- If the measured date code is over 12 KB gz, fall back to [8] Intl-only.
- If any H2 DST fixture fails.
- If the hotel contract turns out to exclude loaded-later code from the cap, revive [7].
- If native Temporal ships in stable Safari and fewer than 5% of guest browsers lack it, plan a move to native Temporal.
- If the rest of the widget grows past 50 KB gz.
