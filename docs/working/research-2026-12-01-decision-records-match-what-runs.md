# Research: decision records match what runs (decision 031's k=1 pairing, and the Android probe's state)

- **Goal**: bring decision 031, decision-log row 76 and decision 039 in line with what the repo does today, with no behaviour change.
- **Project state**: branch `docs/decision-records-match-what-runs`, dispatched at 47cabb98 · brief `docs/working/briefs/2026-12-01-decision-records-match-what-runs.md` · not blocked.
- **Task status**: done. Three review passes ran; the loop ended at its cap with exit condition 1 met (see "Tests and review").

Failure-pattern grep: stale, pending, 2-clean, decision 031, record in `docs/failure-patterns.md`; nearest is FP-091 (a stale pricing note, cause unverified-claim), no entry about a decision record outliving what runs. No fix(...) commits on this branch.

## What was read (AC1), all at 47cabb98

- `docs/decisions/031-review-loop-tier-and-factcheck-policy.md` in full. Amendments are "**Amended in part (noted DATE)**" bullets at the top (2026-09-28, 2026-10-25), plus one dated parenthetical under the fourth trigger.
- `docs/decisions/log.md` rows 63, 76, 90. In-row amendments use "**Amended DATE (Q-NNN):**" (rows on lines 76, 83, 85, 89 of the file; line 96 has the same form unbolded). Last row is 90, so the new row is 91.
- `docs/decisions/039-pin-resolver-to-phase-a.md`: no prior amendment; its state is the "Project state" bullet.
- `docs/working/research-2026-12-01-review-loop-cap-research.md`, finding 5: "Ten runs were followed by a review pass. Each time, that pass found F rows in the checked range that the check had not reported"; "That trigger has fired again on these loops."
- `workflows/review-fix-loop.md`: no "2-clean" or "consecutive clean" anywhere; exit condition 1 needs no clean pass. `skills/code-review/SKILL.md:454` says k=1's parity holds "provided more than one clean pass is required, which the exit rule does not." `git diff 9a268937^1 9a268937 -- skills/code-review/SKILL.md` shows the removal of "(which requires **2 consecutive clean passes** before merge)" and "with the 2-consecutive-clean rule".
- Q-397 (`docs/working/questions-archive.md`): answered `[1]`, option label "amend to what runs"; its "If it's wrong" cell is quoted in row 91.
- The egress loop's research `docs/working/research-2026-11-26-egress-android-review-fix-loop.md` (present per `git ls-tree`), merged at b0570f92; its "For the dev cycle" item 2 names row 76 and 039's line 4, and gives the security critic's wording "pin in effect; rotation not observed".
- Q-255 in the archive (answered "passed"; its "Done so far" line gives the 2026-11-07 four-403 result), `docs/working/history-terminal-entries-2026-11-18.md:7` (a one-line record of the 2026-11-07 result) and `:14-15` (the probe command), `docs/human-author/answers-11-20-26.txt` (tracked; committed 7df4654d: "0 rejected addresses", "79 plugins-artifacts.gradle.org 200", `FAIL sni=dl.google.com` count 0, 40 host-record lines, BUILD SUCCESSFUL), and `devcontainer-config/egress/android.txt` as merged (the limits of the 2026-11-07 test).

The sources agree on both probe records (AC3), so both were corrected. The untracked `docs/human-author/answers-11-7-26.txt` is not cited.

## Design choices (none had 3+ viable options)

- 031: one top "Amended in part (noted 2026-12-01)" bullet, the record's own amendment form; the rationale is not touched.
- Row 76: a "**Amended 2026-12-01 (Q-255):**" note appended to the Context cell, after the "queued" sentence it corrects, so the old text stays visible.
- 039: the same dated note appended to the Project state bullet, keeping the old clause visible, as the brief asks for a dated note and not a silent edit.
- Row 91 names neither remedy of trigger 4 as chosen: Q-397 [1] asked to record that it fired, not to answer it.

## The changed lines, verbatim

Each added line of `git diff 47cabb98 -- docs/decisions`, as it stands at the branch tip:

```
+- **Amended in part (noted 2026-12-01)**: k=1 on loop passes is now paired with the final pass's three fact-check runs, not with 2-clean, which no instruction requires; T4 fired again (decision log #91, Q-397 [1]).
+- **Project state**: merged at 9fa8bbd0 · released (Q-214, recorded 2026-10-28) · live result not on record, tracked in Q-255 (`herald-egress-fix-unconfirmed`). **Amended 2026-12-01 (Q-255, answered passed):** herald's check of 2026-11-20 found the pin in effect: 0 rejected addresses, 0 `FAIL sni=dl.google.com`, 40 `host-record` lines, and `:app:assembleDebug --refresh-dependencies` finished BUILD SUCCESSFUL (`docs/human-author/answers-11-20-26.txt`, committed 7df4654d). The probe resolved through the pinned resolver, so it shows connects going to admitted addresses; it cannot show whether the upstream pool rotated in that window (pin in effect; rotation not observed).
+| 76 | 2026-10-20 | **The `android` profile lists `plugins-artifacts.gradle.org`, and its wrapper comment says the zip comes from GitHub releases.** The plugin portal 303-redirects artifact downloads to `plugins-artifacts.gradle.org`, and exact-name SNI kills that hop. `services.gradle.org` now redirects the wrapper zip to GitHub releases (admitted by `base`), so `downloads.gradle.org` is not added. | Verified by herald on 2026-10-17 (kotlin-gradle-plugin 2.0.21 POM; gradle-8.9-bin.zip). Herald builds only because `mavenCentral()` precedes the portal. The fronting probe for the new name is queued with the release (`egress-pin-resolver-release`). Rotation is fixed separately (decision 039). **Amended 2026-12-01 (Q-255):** the fronting probe ran on the host on 2026-11-07: SNI `plugins-artifacts.gradle.org` with Host `www.google.com`, `www.python.org`, `www.cloudflare.com` and `github.com` got 403 Forbidden each time. That is a refusal for those four Hosts, not for every tenant of the name's front end: the test had no direct comparison and tried no Host shown to be served by that front end (the limits are in `devcontainer-config/egress/android.txt`, reworded by the review-fix loop merged at b0570f92; the probe command and a one-line record of the result are in `docs/working/history-terminal-entries-2026-11-18.md`). A probe with a direct comparison is the open watch Q-393 (`docs/working/watching.md`). In herald's check of 2026-11-20 the name answered 200 to all 79 HEAD probes of its root path (`docs/human-author/answers-11-20-26.txt`). |
+| 91 | 2026-12-01 | **Decision 031's k=1 (one fact-check run on each `--loop-pass` pass) stays, paired with the three fact-check runs of a loop's final confirming pass (row 63), not with two consecutive clean passes ("2-clean"), which no instruction requires.** This amends 031's rationale "2-clean is what makes k=1 safe" to what runs: the review-fix loop's exit conditions (`workflows/review-fix-loop.md`) never adopted 2-clean, and the fix-discipline change (merged 9a268937, Q-395) removed the code-review skill's last clean-pass count. Decision 031's fourth revisit trigger (the fix-drift lite check misses a fix-introduced defect that a full pass then catches) fired again: in all ten fix-drift runs that a review pass followed, that pass found fix-introduced rows the check had not reported (finding 5 of `docs/working/research-2026-12-01-review-loop-cap-research.md`). | Owner, answering Q-397 with [1], "amend to what runs"; its options [2] (restore 2-clean) and [3] (revisit 031 in full) were not chosen. Risk accepted with that option, in its own words: "a defect one fact-check run misses on a middle pass is caught only if the final pass's three runs see it". Nothing that runs changes. This row records that trigger 4 fired; it picks neither of the trigger's remedies ("widen it or accept the full-pass cost"), and the research found no evidence that widening would catch these rows. 031's rationale is left as written, a record of what was decided then. | [031](031-review-loop-tier-and-factcheck-policy.md), log 63, log 90; Q-397 in `docs/working/questions-archive.md` |
```

## Tests and review

The review artifacts (fact-check reports, critic reviews) stay in the session scratchpad: the brief allows no change outside `docs/decisions/` and this doc (AC4), so `docs/reviews/` is not written. This section is the rubric of record.

Override-log scan (by pattern; the log is 450 KB): the two rows of 2026-11-26 for `fix/egress-android-review-fix-loop` on row 76 and on decision 039's state line (lines 88 and 89 at 47cabb98) deferred the row 76 and decision 039 corrections this branch makes (the second also deferred the `init-firewall.sh` RESIDUAL comment, which this branch leaves alone); the 2026-09-28 `review/q085` row on log row 61 (line 161) records "Log rows record the state when they were written", which is why every correction here is a dated amendment, not a rewrite.

### Pass 1: `/code-review --loop-pass` at 400fe8e5 (full branch, first pass)

Fact-check runs: 1. Critics: security (the new lines record egress probe results); performance and api-consistency skipped (copy-only docs, no public surface: no code, flag, schema or export in the diff).

- Fact-check: 30 claims, 28 Verified, 2 Mostly accurate, 0 Incorrect.
- Security: 3 Informational, nothing at Low or above.
- Status: 0 red, 2 amber (A1 fixed, A2 accepted-immutable), 3 green (C1, C2 fixed; C3 acknowledged).

| ID | Tier | Finding | Status |
|---|---|---|---|
| A1 | 🟡 | Fact-check 28: this doc's "review below" pointed at a placeholder | Fixed (this section) |
| C1 | 🟢 | Security 1: row 76's amendment did not name the open follow-up probe, so it could read as closing the fronting question | Fixed: names watch Q-393 |
| C2 | 🟢 | Security 2: row 76 cited first the history file whose line says "so the name does not front" | Fixed: `android.txt` cited for the limits, the history file only for the command and a one-line record of the result ("raw result" until pass 2, B1) |
| C3 | 🟢 | Security 3: row 76's original "Rotation is fixed separately (decision 039)" now sits beside a passing result | Acknowledged: original 2026-10-20 text, left as a record of then; 039, which the sentence points to, now carries "pin in effect; rotation not observed" |
| A2 | 🟡 | Fact-check 30: commit 400fe8e5's Notes say placement follows each record's prior art; 039 had none of its own (it borrows log.md's in-row form) | Accepted-immutable: a merged-to-branch commit message; this doc's design-choice note states it correctly |

Fix-drift check over 400fe8e5..0299e77b (`lite-review.py --mode fix-drift`): 3 Low unverified claims (its output was not saved), each checked here. Q-393 is an OPEN watch in `docs/working/watching.md` at 47cabb98 (holds). The history file holds the probe command (lines 14-15) and a one-line record of the result (line 7), not the raw result (partly wrong; fixed in pass 2, B1). "Rows 88 and 89" and "row 161" of the override log were file line numbers, not row numbers (wrong; reworded in the next commit).

### Pass 2: `/code-review` (final confirming pass, no `--loop-pass`) at 60506407 (full branch)

Fact-check runs: 3 (merged most-severe-wins). Critics: security; performance and api-consistency skipped, for the same reason as in pass 1. Not clean, so a third and final pass follows.

- Fact-check: r1 41 claims, r2 44, r3 51; most-severe-wins gives 1 Incorrect (r1 and r3; r2 did not raise it), 5 Mostly accurate clusters, 1 Unverifiable. No decision-record number, commit, Q-ID or quote was wrong.
- Security: 2 Informational. Its recheck of pass 1: C1 holds, C2's reorder holds (the "raw result" label was the gap left), and C3's acknowledgment is sound.

| ID | Tier | Finding | Status |
|---|---|---|---|
| B1 | 🟡 | Row 76 called the history file's line 7 (an agent's one-line summary) the "raw result" (fact-check, all three; security 1) | Fixed: "a one-line record of the result" |
| B2 | 🟡 | "For the dev cycle" said the enforcement-file comments "still call the Android probe pending"; they do not (Incorrect on a doc, 🟡 under tier policy T; security 2 asked for the real gap and Q-393's limit) | Fixed: the bullet names the RESIDUAL comment's unqualified 403 and drops lean.txt from the Android item |
| B3 | 🟡 | This doc's history-file citation said `:15` for the probe command and called line 7 the result | Fixed: `:14-15`, "a one-line record" |
| B4 | 🟡 | The pass-1 fix-drift paragraph said "(holds)" of the "raw result" item | Fixed: "partly wrong; fixed in pass 2, B1" |
| B5 | 🟡 | The amended-row list missed log line 96 (unbolded "Amended") | Fixed |
| B6 | 🟡 | "Nothing outside `docs/decisions/` changed" left out this doc | Fixed |
| B7 | 🟡 | The fix-drift run's "3 Low unverified claims" has no saved output (Unverifiable) | Fixed: the paragraph says its output was not saved |
| B8 | 🟡 | Commit 400fe8e5's Notes on prior art (pass 1's A2, raised again) | Accepted-immutable, as in pass 1 |

Fix-drift check over 60506407..431f2fa4 (output, whole, kept in the session scratchpad): 1 Low unverified claim, that line 96 of the log is bolded. Checked: line 96 is row 73, whose "Amended 2026-10-25 (Q-213 [1]):" is unbolded; the bolded amendment the check saw is row 76's, on line 99 (holds as written).


### Pass 3: `/code-review` (final confirming pass, no `--loop-pass`) at 8c97176e (full branch; iteration 3 of 3)

Fact-check runs: 3 (merged most-severe-wins). Critics: security; performance and api-consistency skipped as before.

- Fact-check: r1 36 claims, r2 48, r3 41; 0 Incorrect, 0 Stale. Every number, commit, Q-ID and quote in the four decision-record lines matched its source in all three runs.
- Security: 1 Informational; pass 2's fixes hold; no record gives grounds to widen egress or skip Q-393.
- Status: 0 red, 3 amber (D1 fixed, D2 accepted-immutable, D3 acknowledged), 1 green (D4 fixed). Exit condition 1 of `workflows/review-fix-loop.md` (no red; every amber fixed or acknowledged) is met. The fix commit after this pass (D1, D4: two sentences of this doc, no decision record) has had no review pass.

| ID | Tier | Finding | Status |
|---|---|---|---|
| D1 | 🟡 | "deferred exactly the row 76 and decision 039 corrections": the second override-log row also deferred the RESIDUAL comment (r2 only) | Fixed |
| D2 | 🟡 | Commit 400fe8e5's Notes on prior art (A2, B8 again) | Accepted-immutable |
| D3 | 🟡 | The pass-1 fix-drift count has no saved output (Unverifiable; B7) | Acknowledged: the doc says the output was not saved; its three items were each checked |
| D4 | 🟢 | Security 1: "For the dev cycle" implied Q-393 would correct the RESIDUAL comment if the name fronts; Q-393 names only `android.txt` and the guide | Fixed: the bullet says the comment has no tracker in either outcome |

Fix-drift check over 8c97176e..0414aa22: 2 Low unverified claims, both checked and holding. B7 is defined in the pass-2 table above. Q-393's close line in `docs/working/watching.md` names `android.txt` and `guides/cc-isolated-usage.md` only.

### Tests (brief AC6)

- `scripts/confine-tests.sh --probe`: exit 3, first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." No suite ran confined, so the fallback applies: the health check's bats run plus the hermeticity lint.
- `scripts/health-check.sh` at 8c97176e: "All checks passed." (exit 0). Later commits change only this doc. An earlier run at 60506407 failed one case, `test/scripts/board.bats` "a symlink in the git directory refuses the write". It passed twice when run alone and passed in the next full run. That points to load from concurrent runs; this branch changes no script or test.
- `scripts/hermeticity-lint --root .`: exit 0.

## For the dev cycle

- Nothing outside `docs/decisions/` and this doc changed. The brief's out-of-scope line calls the enforcement-file comments "pending"; they do not say that. Their real gap: `devcontainer-config/init-firewall.sh`'s RESIDUAL comment (near line 1251) says "The Maven Central, Gradle and release.lean-lang.org front ends refused (403)", from the 2026-09-23 test, with no limit and no 2026-11-07 result, and a reader could take it to cover `plugins-artifacts.gradle.org`. Watch Q-393's correction, filed only if the name fronts, names `android.txt` and the guide, not this comment, so the RESIDUAL wording has no tracker in either outcome; adding it to Q-393's close line is the cycle's call. `devcontainer-config/egress/lean.txt`'s "refused (403)" is about lean names, not the Android probe. Editing either needs a `Live-verified:` trailer and its own review brief.
- Trigger 4 of decision 031 is recorded as fired but unanswered (row 91); choosing between "widen" and "accept the full-pass cost" is open.
