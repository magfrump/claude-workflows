Commit: 16882788
Loop closed at 16882788
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** `main...HEAD` (research/sni-proxy-destroyed-task) | **Reviewed:** 2026-12-23 | **Status: ✅ passes review (3 of 3 iterations used)**

Pass 1 (00e30e4f, a loop pass, full branch) ran one fact-check, the security critic and the performance critic. The branch is one research document; A1-A6 and C1-C6 use its line numbers at 00e30e4f.

Pass 2 (33de1912, a full pass) ran three fact-checks, the security critic and the performance critic; A7-A15 and C7-C9 use line numbers at 33de1912. It was not clean, so a third pass followed.

Pass 3 (16882788, a full pass and the last the cap allows) ran three fact-checks, the security critic, the performance critic and a check of the critics' endorsement claims; A16-A21 and C10-C12 use line numbers at 16882788. No 🔴 in any pass. Every pass 3 finding is wording in the research doc, fixed in 0b7e8bbd. That commit had the fix-drift check (0 findings; its three "unverified claim" rows were checked by reading and hold) but no further full review pass. The drafted patch and tests did not change after 16882788.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Line 104 said a grep of the decisions had no matches; it has two, neither relevant | Accuracy | Incorrect (high), doc only | Fact-check 1 | for-author | — | 🟡 Fixed | Fixed in d3354100 |
| A2 | The 15-minute kernel timeout does not cover a path that dies after the end of file is acknowledged | Accuracy | Mostly accurate | Fact-check 2, Security 1, Performance 2 | for-author | — | 🟡 Fixed | Fixed in d3354100: keepalive added to the draft, with a test |
| A3 | The search inventory left out seven transcripts and misnamed a review | Accuracy | Mostly accurate | Fact-check 3 | for-author | — | 🟡 Fixed | Fixed in d3354100 |
| A4 | Only the first 2026-12-15 record says "teardown" | Accuracy | Mostly accurate | Fact-check 4 | for-author | — | 🟡 Fixed | Fixed in d3354100 |
| A5 | No bound on held relays, and exhaustion floods the log; the doc said neither | Security | Medium | Security 1, Performance 2 | for-author | — | 🟡 Fixed | Fixed in d3354100: stated with the measurements; a live upstream that never closes is named as unbounded, with a trigger |
| A6 | A reset does not end both sides while the other side is stalled | Performance | Medium | Performance 1, Security 3 | for-author | — | 🟡 Fixed | Fixed in d3354100: qualified in the table, the short answer and the cost |
| A7 | The drafted keepalive test matched the local port only, so another half-closed socket on that port failed it, 7 to 12 times in 100 on a busy machine (line 298) | Accuracy | Incorrect (high), drafted text only | Pass 2 fact-check r1 | for-author | — | 🟡 Fixed | Fixed in c5cf56f0: matches both ports and the state |
| A8 | "A client that had closed fully loses nothing" (lines 16, 96): it can lose the end of an upload | Accuracy | Incorrect (high), doc only | Pass 2 fact-check r3 (r1 Verified) | for-author | — | 🟡 Fixed | Fixed in c5cf56f0 |
| A9 | The short answer and H4 left out "and no write is stalled" (lines 14, 81) | Accuracy | Mostly accurate | Pass 2 fact-check r1, r2 | for-author | — | 🟡 Fixed | Fixed in c5cf56f0 |
| A10 | Need (b) has a second exception, a side that half-closed before its reset, and row 4 lacked row 3's qualifier (lines 112-120) | Accuracy | Mostly accurate | Pass 2 fact-check r2, r3 | for-author | — | 🟡 Fixed | Fixed in c5cf56f0 |
| A11 | The log growth rate is not a range: zero with no one connecting, climbing while clients wait (line 124) | Accuracy | Mostly accurate | Pass 2 fact-check r1, r3 | for-author | — | 🟡 Fixed | Fixed in c5cf56f0 |
| A12 | A higher recorded rate exists, 10 in at most 281 (line 125) | Accuracy | Mostly accurate | Pass 2 fact-check r2 | for-author | — | 🟡 Fixed | Fixed in c5cf56f0 |
| A13 | The restart that clears an exhausted proxy erases the log that holds the trigger, and ending the clients does not free it (lines 124, 128, 307) | Security | Medium | Pass 2 security 1 | for-author | — | 🟡 Fixed | Fixed in c5cf56f0 |
| A14 | The first keepalive probe came at 600 s, but the connection tracker forgets a half-closed connection after 60 s, so later answers would probably still be lost (lines 112, 126, 169) | Performance | Medium | Pass 2 performance 1 | for-author | — | 🟡 Fixed | Fixed in c5cf56f0: probes every 30 s on both sockets, the limit stated as inferred, a live check named |
| A15 | Two past observations have no kept output (lines 100, 118) | Accuracy | Unverifiable | Pass 2 fact-check r1-r3 | for-author | — | 🟡 Acknowledged | The doc says the first was not kept, and rests nothing on either. Revisit if a later doc draws a conclusion from one of them |
| A16 | The early sign of a pile-up named the wrong sockets: a gone client's leaves `CLOSE_WAIT` after about 70 s while its relay stays held (line 131) | Accuracy | Incorrect (high), doc only | Pass 3 fact-check r2 | for-author | — | 🟡 Fixed | Fixed in 0b7e8bbd: names the upstream sockets in `FIN_WAIT2` |
| A17 | The gate refuses `Host-tool-tested:` alone for this file (line 163) | Accuracy | Incorrect (high), doc only | Pass 3 fact-check r3 | for-author | — | 🟡 Fixed | Fixed in 0b7e8bbd |
| A18 | Lost upload bytes are those not yet delivered, not those unread (line 70) | Accuracy | Mostly accurate | Pass 3 fact-check r1 | for-author | — | 🟡 Fixed | Fixed in 0b7e8bbd |
| A19 | Log growth climbs with time while any client waits, not with the number waiting; and today's code frees dead relays only when new attempts arrive (line 127) | Accuracy | Mostly accurate | Pass 3 fact-check r1, r3 | for-author | — | 🟡 Fixed | Fixed in 0b7e8bbd |
| A20 | The "all 300" count depends on timing (line 311) | Accuracy | Mostly accurate | Pass 3 fact-check r1, r2 | for-author | — | 🟡 Fixed | Fixed in 0b7e8bbd |
| A21 | The next step for piled-up relays needed a guessed limit, though keepalive gives an exact sign (lines 113, 126, 131) | Performance | Medium | Pass 3 performance 1 | for-author | — | 🟡 Fixed | Fixed in 0b7e8bbd: named as the first follow-up, measured but not written |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | At exhaustion a `FAIL` line names the wrong cause | Security 2, Performance 4 | Low | for-author | — | 🟢 Fixed in d3354100 |
| C2 | The `CLOSE_WAIT` watch has no reader | Security 2, Performance 4 | Low | for-author | — | 🟢 Fixed in d3354100 (called a manual check) |
| C3 | The warning rates are not used in the cost argument | Performance 3 | Low | for-author | — | 🟢 Fixed in d3354100 |
| C4 | Memory per relay not stated | Performance 5 | Informational | for-author | — | 🟢 Fixed in d3354100 |
| C5 | One fixed sleep in the drafted tests | Performance 6 | Informational | for-author | — | 🟢 Fixed in d3354100 |
| C6 | `natural.py` leaves a temp directory | Security 4 | Informational | for-author | — | 🟢 Fixed in d3354100 |
| C7 | `setsockopt` outside the `try` logged a traceback when the upstream reset at once | Pass 2 performance 2 | Low | for-author | — | 🟢 Fixed in c5cf56f0 |
| C8 | The accept-failure log is on the main disk and has no limit | Pass 2 performance 3 | Informational | for-author | — | 🟢 Fixed in c5cf56f0 |
| C9 | The label pattern accepts a final newline, so a REJECT line can be split (`cc-sni-proxy.py:58`); it exists today and forges nothing | Pass 2 security 2 | Informational | for-author | — | 🟢 Deferred: outside this brief, named in the hand-off |
| C10 | Keepalive also ends ordinary idle connections after a 15-minute outage | Pass 3 performance 2 | Low | for-author | — | 🟢 Fixed in 0b7e8bbd |
| C11 | That the tracker forgets, and that probes prevent it, is not run (needs root) | Pass 3 fact-check r1-r3 | Unverifiable | for-orchestrator-synthesis | — | 🟢 Acknowledged: tagged as inferred, with a live check for the build |
| C12 | Fixes 5 and 6 have no saved code (line 118) | Pass 3 fact-check r1 | Unverifiable | for-orchestrator-synthesis | — | 🟢 Acknowledged: both are pruned, and r3 rebuilt them with the same results |

---

## ↩️ Considered Overrides

Scan: pre-filter, 98 of 1099 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The state table reproduces, all rows, both modes | ✅ Confirmed | the checker's own extraction of `probe.py`, 20 states in 2 modes | Fact-check, executed | for-orchestrator-synthesis |
| The unmodified proxy drops a half-closed connection with no forced collection | ✅ Confirmed | `natural.py`, 8 runs in pass 3, 652 to 657 connections | Fact-check, executed | for-orchestrator-synthesis |
| The drafted patch applies and its four tests fail and pass as the doc says | ✅ Confirmed | three checkers, own extraction, 21 of 21 on the draft | Pass 3 fact-check, executed | for-orchestrator-synthesis |
| The critics' endorsement claims hold: same admit or refuse result as today on 13 inputs; every exit empties `RELAYS`; service returns once descriptors are free; 300 resets leave nothing behind, apart from the doc's two exceptions; at the limit a `FAIL` line says `Too many open files` | ✅ Confirmed | submitted-claims check at 0b7e8bbd, 6 claims: 5 Verified, 1 Mostly accurate (the exceptions). Not run: the `FAIL` text when descriptors run out at the DNS socket | Pass 3 Stage 2.5, executed | for-orchestrator-synthesis |
---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface: one research document; the draft changes no flag, log line shape or signature | `git diff --stat main...HEAD -- docs/working/` shows only the research document |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | the research doc, 123-125 | A2, A5, C1, C2, C3, C4 | distinct defects: each states its own mechanism and fix; one rewrite of the paragraph covers them |
| 3 | the research doc, 121-131 at 16882788 | A16, A19, A21, C10, C11 | distinct defects in one cost paragraph; none needs a change to the drafted patch |
| 2 | the research doc, 112 and 271 | A6 | the same finding from two critics; one fix |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
