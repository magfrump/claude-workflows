Commit: 5093baa6
Fact-check runs: 1, 2, 3

# Code Review Rubric

**Scope:** `main...HEAD` (research/dev-cycle-skill-split) | **Reviewed:** 2026-12-23 | **Status: 🟡 PASSES WITH NOTES** — 0 red; every amber fixed. Pass 3 was the cap and was not clean, so its fixes have had no review pass of their own and there is no `Loop closed` line. Single-sample review; absence of findings is not an attestation

Pass 1 (130192be, a loop pass over the whole branch: one new design doc) ran one fact-check (34 claims) and the security, performance and tech-debt critics. The agents returned their reports as messages, so this rubric is the record.

Pass 2 (5a906451, the whole branch, no `--loop-pass`) was **not finished**. Two of its three fact-checks reported (35 and 37 claims); the other passed the build loop's 30-minute limit, and no critic was started. It raised A17 to A25. It counts as one of the three passes.

Pass 3 (5093baa6, the whole branch, no `--loop-pass`, the last the cap allows) ran three fact-checks (34, 42 and 36 claims; every count in the doc reproduced in all three) and the same three critics, the first to read the reworked design. It raised A26 to A36 and C9 to C12. The main results: the "wakeup without a reload" was only ever seen on older Claude Code versions; unit 1 does not save tokens in the recent period; and the read-back rule and its test each let a partial read pass. The pick did not change. The loop exits on condition 1 of `workflows/review-fix-loop.md`: no red, every amber fixed. The agents read the doc from the branch instead of getting it inline.

Two security endorsements were routed for a verdict: the gate-code pattern covers the planned files, and the installed references are root-owned. Stage 1 of this pass had already verified both, so no further fact-check ran.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None in any pass.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Unit 1 read back "from the first missing heading", which skips the rest of the section the cut landed in | Accuracy | Incorrect (high), doc only | Fact-check claim 3 | for-author | — | ✅ Fixed | Reads from the last heading present |
| A2 | The reader test was needed in 21 of 121 iterations, not 10, and "the patterns lean towards needed" was false | Accuracy | Incorrect (high), doc only | Fact-check claims 4, 16 | for-author | — | ✅ Fixed | Script corrected, every figure that used it recomputed |
| A3 | A moved range held a core line ("Write the record"), and others split sentences | Accuracy | Incorrect (high), doc only | Fact-check claim 14 | for-author | — | ✅ Fixed | Range is 1183-1297; both picked blocks start and end at a line edge (see A20); the split edges are listed |
| A4 | The step 10 setup pointer dropped "Only after step 9's land is verified" | Accuracy | Incorrect (high), doc only | Fact-check claim 20 | for-author | — | ✅ Fixed | That block stays in the core |
| A5 | Appendix B's median load mixed session starts with reloads, so it could not test unit 3 | Accuracy | Incorrect (high), doc only | Fact-check claims 7, 28 | for-author | — | ✅ Fixed | Session starts left out; the test is replaced |
| A6 | What the cut removes, the 25 of 33, payback, a Window pointer, the core's size, the unnamed test filter, and missing rows in the list of what names the file | Accuracy | Mostly accurate | Fact-check claims 1b, 1c, 5, 21, 23b, 24, 27 | for-author | — | ✅ Fixed | Reworded, recounted or added |
| A7 | A compaction after the last check leaves the later steps on a cut copy; 9 iterations were cut on the way and none read back | Security | Medium | Security 1; Performance 6 | for-author | — | ✅ Fixed | The rule is keyed to any summary, with check points before step 9's land and step 10; B2 and the count cover it |
| A8 | The wholeness check could be satisfied by the rule's own words, a worktree copy or a partial read | Security | Medium | Security 2 | for-author | — | ✅ Fixed | Superseded in part by A33 (the end of the text, not the note); only the image's file counts |
| A9 | The fallback, waking with `/dev-cycle`, does not reach iterations started by a finished loop, and costs more | Security | Medium | Security 3; Performance 5 | for-author | — | ✅ Fixed | The fallback is the hook |
| A10 | Pointers for safety blocks had no safe default, and a test on blocks used 0 times cannot fail | Security | Medium | Security 4; Performance 3 | for-author | — | ✅ Fixed | Two of the three blocks stay in the core; the git-state sentence carries its default; the lack of live evidence is stated |
| A11 | The cost model left out the model response each read causes, which reverses option 5's ranking | Performance | Medium | Performance 1 | for-author | — | ✅ Fixed | Added to the replay, with real response counts and the text put back |
| A12 | Unit 1's test counted dependent starts: 93 iterations, not 34, and it could fail a working rule | Performance | Medium | Performance 2 | for-author | — | ✅ Fixed | Counts compactions: six, about 56 iterations |
| A13 | The later units' tests had too few chances and no stated duration | Performance | Medium | Performance 3; Tech debt 2 | for-author | — | ✅ Fixed | Counted in pointer uses, with duration and power |
| A14 | The 110,000-character limit would trip within days, on unrelated work | Performance | Medium | Performance 4; Tech debt 3 | for-author | — | ✅ Fixed | A warning with an instruction |
| A15 | The put-back helper would print a file with two pointers twice | Tech debt | Medium | Tech debt 1 | for-author | — | ✅ Fixed | One pointer and one block per file, checked |
| A16 | The unit tests had no lasting instrument and no owner | Tech debt | Medium | Tech debt 2 | for-author | — | ✅ Fixed | Appendix B takes a checkout and a start day; the watch to file is written out. It could not answer the tests yet: see A18, A19 |
| A17 | The replay dropped six reloads that fell in the first iteration after a compaction, so "today" was priced too low | Accuracy | Incorrect (high), doc only | Fact-check pass 2 (r1) | for-author | — | ✅ Fixed | Reloads charged; today is 139,800 weighted tokens, and the pick saves 14,300 against it. No other option's row moved in rank |
| A18 | Appendix B crashed when no reload happens, which is the state unit 1 aims for | Accuracy | Incorrect (high), doc only | Fact-check pass 2 (r1) | for-author | — | ✅ Fixed | Empty medians handled; run on a synthetic transcript with none |
| A19 | Appendix B gave totals of reference reads, so it could not answer unit 2's test, and counted any mention as a read | Accuracy | Incorrect (high), doc only | Fact-check pass 2 (r1, r3) | for-author | — | ✅ Fixed | Lists the files read since the last compaction, by iteration; a synthetic Read counts and a grep does not. The test is reworded |
| A20 | The git-state block is two lines inside one paragraph, so it failed B1 as worded and a paragraph-based helper would take core text with it | Accuracy | Incorrect (high), doc only | Fact-check pass 2 (r1, r3) | for-author | — | ✅ Fixed | Line edges in B1, section 4 and the helper |
| A21 | The open branches add about 60 characters to option 5's core, not 4,600 | Accuracy | Incorrect (high), doc only | Fact-check pass 2 (r1, r3) | for-author | — | ✅ Fixed | Rests on pointers, unit 1's rule and growth |
| A22 | "Needed in 0 of 121" for the git-state block reflects a section no released image has | Accuracy | Incorrect (high), doc only | Fact-check pass 2 (r1) | for-author | — | ✅ Fixed | Said beside the table and in unit 2 |
| A23 | Option 5 costs more than unit 1 on one price scale only; its pointer count was against the wrong baseline | Accuracy | Mostly accurate | Fact-check pass 2 (r1, r3) | for-author | — | ✅ Fixed | Both scales given; 3.9 |
| A24 | Which steps the observed cuts lost, the four migrations cases, the mean conversation, four of five pointers, the template's size, three files that mention the skill, "a few" for two | Accuracy | Mostly accurate | Fact-check pass 2 (r1, r3) | for-author | — | ✅ Fixed | Reworded or added |
| A25 | The watch counted the release day's iterations under the old image, and named the wrong output line | Accuracy | Mostly accurate | Fact-check pass 2 (r1, r3) | for-author | — | ✅ Fixed | The day after the release; the line is named by its label |
| A26 | The rule told the orchestrator to put a late read-back on the record's `0.` line, which the gate refuses to change after step 9's land | Accuracy | Incorrect (high), doc only | Fact-check pass 3 (r2); Security 3 | for-author | — | ✅ Fixed | The record field is dropped, see A30 |
| A27 | "Most wakeups do not reload" has not been true since 2026-12-14, and all 61 wakeups that added no copy ran on Claude Code 2.1.332 to 2.1.337 | Accuracy | Stale (high) | Fact-check pass 3 (r1, r3) | for-author | — | ✅ Fixed | Versions and dates stated, listed under "Not known", checked at unit 1's first wakeup, and the cost if it does reload is given |
| A28 | The added-tokens column, the loop text's size, appendix B's checkout, appendix C's cutoff and the open branch's size were loose | Accuracy | Mostly accurate; Stale | Fact-check pass 3 (r1, r2, r3) | for-author | — | ✅ Fixed | Reworded; appendix C takes a cutoff and prints versions |
| A29 | "About 5% less than today" pools two periods; since 2026-12-14 unit 1 costs 6% more, and unit 2 pays back in 50 days, not 40 | Performance | Medium | Performance pass 3, 1 | for-author | — | ✅ Fixed | Both periods given; unit 1 is argued from the missing rules only |
| A30 | The `skill text:` record field had no reader and caused A26 | Tech debt | Medium | Tech debt pass 3, D2 | for-author | — | ✅ Fixed | Field, template edit and registry line dropped. This replaces C8 |
| A31 | Unit 1's test passed on a partial read, which one of today's two prompt read-backs was | Performance | Medium | Performance pass 3, 2 | for-author | — | ✅ Fixed | Appendix B prints the ranges read and the last heading in the cut copy; the test needs the whole rest |
| A32 | The git-state pointer's default did not cover filing the entry, so guessable hashes of git settings could be committed | Security | Medium | Security pass 3, 1 | for-author | — | ✅ Fixed | The default forbids filing and quoting too |
| A33 | "Whole" was inferred from a missing truncation note, and nothing confirmed that a read-back reached the end | Security | Medium | Security pass 3, 2 | for-author | — | ✅ Fixed | The rule looks for the skill's last sentence, described and not quoted. This replaces A8's note test |
| A34 | The 140,000-character warning would be near its limit when unit 2 lands | Tech debt | Medium | Tech debt pass 3, D1 | for-author | — | ✅ Fixed | Unit 2 sets it at landing, size plus 15,000 |
| A35 | Appendix B exits 0 with false counts when the skill's intro or Claude Code's record name changes | Tech debt | Medium | Tech debt pass 3, D3 | for-author | — | ✅ Fixed | It stops with "cannot tell", also when no record is dated late enough; the watch says what then |
| A36 | The doc trailed main: a merged branch was still awaited, step 10 had a new wait, and the size had grown | Accuracy | Stale | Build loop, before pass 3 | for-author | — | ✅ Fixed | Section 6, "Main has moved"; the split was repeated on ecc696df |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The interim advice began at step 7 and was optional | Security 5 | Low | for-author | — | 🟢 Fixed |
| C2 | "Cannot come from different versions" holds on disk only | Security 6 | Informational | for-author | — | 🟢 Fixed |
| C3 | One-hour writes were priced as five-minute ones | Performance 7 | Informational | for-author | — | 🟢 Fixed: a list-scale column, with the 0.05 read price of the model in use |
| C4 | Cache expiry was not mentioned | Performance 8 | Informational | for-orchestrator-synthesis | — | 🟢 Fixed |
| C5 | Units were defined by line numbers that will go stale | Tech debt 4 | Low | for-author | — | 🟢 Fixed: first and last words given |
| C6 | Two references were too small to earn a file | Tech debt 5 | Low | for-author | — | 🟢 Fixed: they stay in the core |
| C7 | The unreadable-reference rule was in no unit | Tech debt 6 | Low | for-author | — | 🟢 Fixed: in unit 2 |
| C8 | The new record field was kept out of the template | Tech debt 7 | Low | for-author | — | 🟢 Fixed, then superseded by A30: the field is dropped |
| C9 | Unit 1's row leaves out the loop skill's text, the rule's own text and a second read-back response | Performance pass 3, 3 | Low | for-author | — | 🟢 Fixed: priced under the table; the rule reads its ranges in one message |
| C10 | The hook was never compared together with unit 2, and the test's odds and baseline were one-sided | Performance pass 3, 4 and 6 | Low; Informational | for-author | — | 🟢 Fixed: 123,000 against 125,500 given, with 53% and 10 of 12 |
| C11 | No script named the iterations that met a moved block's condition, and the watch ran only at a weekly digest | Performance pass 3, 5; Tech debt pass 3, D4 | Low | for-author | — | 🟢 Fixed: appendix A names them; the watch runs at each full cycle |
| C12 | The put-back text hides a safety rule leaving the core, and no check read the pointer's default | Security pass 3, 4 | Low | for-author | — | 🟢 Fixed: checks 4 and 5 in section 4 |

---

## ↩️ Considered Overrides

Three rows of `docs/reviews/override-log.md` touch the subject, all 🟢 and none contradicted: two of `feat/dev-cycle-owner-facing-fixes` (2026-11-25, the skill's size and a rarely used paragraph) and one of `feat/dispatch-before-health-ends` (2026-12-23, growth by 4.5 KB). They leave the splitting to work of its own, which this is.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | the doc, unit 1's rule and test | A26, A30, A31, A33 | distinct defects: A30 already states the shared root of A26; A31 is the test's and A33 the rule's own condition |
| 2 | the doc, unit 1's cost | A27, A29, C9 | distinct defects: an unconfirmed behaviour, a pooled baseline and left-out costs, each with its own fix |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The transcript counts reproduce | ✅ Confirmed | Appendix scripts run from the doc's own text: 121 iterations, 112 matched, 33 cut, 61 of 61 loop wakeups with no copy | Fact-check claims 1a, 2, 11; all three of pass 3 | for-orchestrator-synthesis |
| References ship root-owned | ✅ Confirmed | `devcontainer-config/install.sh:146`, `devcontainer-config/Dockerfile:525-528` | Fact-check claim 25 | for-orchestrator-synthesis |

---

## ⏭️ Skipped Core Critics

| Critic | Reason |
|---|---|
| api-consistency-reviewer | The diff is one research doc: no endpoint, flag, schema or exported name changes. Appendix scripts are one-off |
