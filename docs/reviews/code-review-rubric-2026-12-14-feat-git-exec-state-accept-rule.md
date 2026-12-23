Commit: 486b3096
Fact-check runs: 1, 3, 3, 3
# Code Review Rubric

**Scope:** feat/git-exec-state-accept-rule, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (full branch, final confirming pass of iteration 4, k=3 at 486b3096; iteration 4 granted by the owner's answer [1] to Q-454) | **Reviewed:** 2026-12-14 | **Status: 🔴 DOES NOT PASS** — 1 red item unresolved (R3); iteration 4 of 4 not clean. Cap decision: escalate (see the end of this file)

---

## ⤴️ Carried forward

From `docs/reviews/code-review-rubric-2026-12-10-feat-git-exec-state-accept-rule.md`:

| Prior ID | Tier | Now | Reason |
|---|---|---|---|
| R2 | 🔴 | Fixed | 66fbc237: the Status is read only from the header's S record; the R2 test fails on the old lib (fact-check r1, r2, r3, executed) |
| A16 | 🟡 | Fixed | 66fbc237: the skill closes only `Q-NNN: [1]` / `Q-NNN: keep` file lines; its "would decline" sentence is now A20 |
| A17 | 🟡 | Fixed | 66fbc237: the entry tells the owner `seen` in session, `[1]` or `keep` in a file |
| A18 | 🟡 | Fixed | 66fbc237: hyphenless IDs read in answers files; tested |
| A19 | 🟡 | Fixed | 66fbc237: the quoted-rule and conflict-row comments (fact-check Verified 3/3) |

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R3 | The entry "as filed" is its newest filing, so an objection written before a two-commit move between the questions files (or a wipe-and-restore of one) is part of the filed copy; GES_ADDED_AWK subtracts it and the case arm `"keep $1"\|"done $1"\|"drop $1"\|"unrecognized $1") ;;` ignores check_answer's reading, so a later `Q-001: seen` writes the baseline. Executed: `Q-001: [2]` -> `drop Q-001` / `baseline written:` (fact-check r1 E4, re-run by the orchestrator); a prose objection -> `unrecognized Q-001` / `baseline written:` (security, architecture), so narrowing the arm alone does not close it. Contradicts research :191 ("which declines") and `scripts/dev-cycle.sh:91-92`. Honest-slip route (security: not S1-excluded). Fix (not applied: cap): refuse when more than one commit files the ID (or take the oldest filing), or decline when the filed copy holds an answer line that fails reads_ok; also decline on drop/done; add the probe as a bats case. | Behavioural contract | Incorrect (behavioural, executed); Structural; Medium; Inconsistent | Fact-check r1 (Claim 1); architecture 1 (Structural); security F1 (Medium); api-consistency F1; tech-debt TD9 | `scripts/lib/git-exec-state.sh:180-193,150-158,219`; `docs/working/research-2026-12-07-git-exec-state-c2.md:191` | for-author | — | ✅ Fixed 6c96f1b8, carried to code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md (its Carried forward table) |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A20 | `skills/dev-cycle/SKILL.md:447` says a file `seen` (and every answer but `Q-NNN: [1]`/`Q-NNN: keep`) "would decline"; a file `seen`, `Q-001: Keep`, `Q-001:keep` and a padded `[1]` pass reads_ok and would accept; `seen` stays open only because step 7 never closes `unrecognized`. Fails safe (re-asked). | Docs | Incorrect (high) on a doc only | Fact-check r1, r2, r3 (Claim 2); api-consistency F2; tech-debt TD3 | for-author | — | ✅ Fixed 6c96f1b8, carried to code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md (its Carried forward table) | — |
| A21 | ges_baseline's row 17-19 globs also match a row-20 skip whose recorded line embeds "reads ... but docs/human-author/answers-" text (executed: `baseline written:`); row 18 untested. Contrived text (S1 makes the crafted case out of scope; an honest slip is unlikely). Fix: a row number from check_answer (`ANSWER_ROW`) or tighter globs. `scripts/lib/git-exec-state.sh:221-222` | Architecture (coupling) | Coupling | architecture 2; api-consistency 4 | for-author | — | ✅ Fixed 6c96f1b8, carried to code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md (its Carried forward table) | — |
| A22 | No test holds GES_ENTRY_AWK to ANSWER_AWK: the copy is kept in step by the comment at `scripts/lib/dev-cycle-read.sh:1163-1165` only. Fix: a differential test over one corpus of entry shapes. | Architecture (coupling) | Coupling | architecture 3 | for-author | — | ✅ Fixed 6c96f1b8, carried to code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md (its Carried forward table) | — |
| A24 | The performance critic's endorsement "the widened ges_names pattern stays linear per line" is refuted: the cost grows with the square of the `Q...digits` tokens on one line (mawk: 0.27 s at 60 KB, 4.1 s at 240 KB; a line without tokens 0.002 s), likely `s = substr(...)` copying the rest each pass. Entered at 🟡, not 🔴: the refuted text is a critic's endorsement, not a claim the code or its docs make, and the path is the owner-run one-off `--git-exec-baseline` over the owner's own answers files. `scripts/lib/git-exec-state.sh:121-122` | Performance | Incorrect (submitted claim, executed) | performance-reviewer endorsement, refuted by fact-check (Claim 18) | for-author | — | ✅ Fixed 6c96f1b8, carried to code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md (its Carried forward table) | — |
| A23 | Claims that overstate the code: `scripts/dev-cycle.sh:91-92` "once Q-NNN is ANSWERED seen, [1] or keep" (the rule is over added lines; R3); "any other edit to the header does" / "has no Status field" (`git-exec-state.sh:127-128,148`, research :176): moving the last Status field or blank changes add no line, an earlier Status field stays; research :198 describes iteration 3's rewrite; research :209 "(what this rule accepts)" (any case and blanks accepted; a continuation line declines); commit 66fbc237 "Text beside the Status field declines" (text in the value refuses). None lets objection text through. | Docs | Mostly Accurate | Fact-check r1, r2, r3 (Claims 3 to 7) | for-author | — | ✅ Fixed 6c96f1b8, carried to code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md (its Carried forward table) | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C19 | The 7c route borrows step 7's file-answer close, which step 7 scopes to `Applied:` IDs, and does not restate its image guard; step 9 lists `--file-answered` IDs "for each entry step 7 closed" (fails safe at `--cycle-diff`). `SKILL.md:447,1008,1325` | api-consistency 3 | Minor | for-author | — | 🟢 Open |
| C20 | `--git-exec-baseline` is noun-first where the repo's write modes are verb-first, and checks the ID with `[0-9]` where the repo spells `[0123456789]` (check_answer re-checks). `scripts/dev-cycle.sh:145-146` | api-consistency 5 | Informational | for-author | — | 🟢 Open |
| C21 | GATE_CODE now spans two host tools; each gate-sourced file adds hand-kept copies (skill, release paste's "eleven checks", build-loop header), pinned by tests. | architecture 4 | Minor | for-author | — | 🟢 Open |
| C24 | The scan header's "every git call ... `--file`" (`devcontainer-config/cc-exit-scan.sh:111-112`) is imprecise: the first `_snap_host_config` call (`:637-639`) reads git's default global and system config (pointed at /dev/null by git_harden), and `ges_base` runs `git rev-parse` in the checkout. | security endorsement, fact-check Claim 17a (Mostly accurate, executed) | Info | for-author | — | 🟢 Open |
| C22 | Untested bypass candidates: a zero-padded ID in an answers file (`Q-0001: [2]`) is not read; an answer added only by a merge's conflict resolution; an ID collision combined with R3's shape. | security (untested candidates) | Info | for-author | — | 🟢 Open |
| C23 | Carried Consider items unchanged by 66fbc237: history walk growth (C6, C14; now `:185`), answers files read three times (C7; `:197`, `:217`), dense one-line awk and the heading predicate written two ways (C10, C18; `:134`, `:136`). Re-timed: 0.82 to 1.31 s end to end. | performance; tech-debt TD4 | Low | for-author | override-log 2026-10-05 feat/build-loop-u0b (as C6) | 🟢 Open |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/build-loop-u0b` / 2026-10-05 | check_brief's `git log -G` walk grows with history (`dev-cycle-read.sh:247`) | Consider (forward note) | cold path | Inherited for C23 at the same tier. |
| `integrate/q076` / 2026-09-27 | exit-scan embedded-repo walk, scan cost, commondir read (`cc-exit-scan.sh`) | Consider | — | Not re-flagged: the scan is unchanged by iteration 4. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The header Status (S record) agrees with ANSWER_AWK's answered/open reading | ✅ Confirmed | Executed on 21, 33 and 24 entry shapes (CRLF, blanks, two Status fields, fenced, later and indented Needs lines, entry ends, dup); the one difference is the documented extra `quoted` refusal (merged fact-check Claim 8, Scope: those shapes) | fact-check r1, r2, r3 | for-orchestrator-synthesis |
| The ID reaches awk program text only after the `^Q-[0-9]+$` check | ✅ Confirmed | `scripts/lib/git-exec-state.sh:202` reached only via `scripts/dev-cycle.sh:145-146` then `ges_run ges_baseline`; seven bad arguments under three locales refused with exit 1 (submitted Claim 16, executed; Scope: every path to :202) | security endorsement, verified by fact-check | for-orchestrator-synthesis |
| The 7c snapshot runs nothing the checkout configures | ✅ Confirmed | Every exec-capable config, hook, filter, include and attribute in a probe repo left no marker after `ges_snapshot`, with and without git_harden (submitted Claim 17b, executed; Scope: those reads; does not cover that the scan script is sourced from beside the running scripts/) | security endorsement, verified by fact-check | for-orchestrator-synthesis |
| R2 is fixed: no baseline is written without the header reading ANSWERED | ✅ Confirmed | The only write follows `grep -qx $'S\tANSWERED' <<<"$a"` (`scripts/lib/git-exec-state.sh:233`); the R2 test writes on `66fbc237^`'s lib and refuses at HEAD (merged Claim 9, executed) | fact-check r1, r2, r3 | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved; the three submitted endorsement claims were verdicted (Claims 16, 17a, 17b, 18 in the merged fact-check report).

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied. test-strategy was not auto-selected (the source changes carry test changes).

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/lib/git-exec-state.sh:150-222` | fact-check Claim 1, Claim 3; security F1; architecture 1, 2; api-consistency F1, 4; tech-debt TD9 | distinct defects: R3 (newest filing plus the arm) is stated whole by architecture 1 and security F1; A21 (row globs) is a separate mechanism |
| 2 | `skills/dev-cycle/SKILL.md:447` | fact-check Claim 2, Claim 5; api-consistency F2, 3; tech-debt TD3 | distinct defects: a wrong sentence (A20) and a borrowed close's scope (C19) |
| 3 | `scripts/lib/git-exec-state.sh:122-148` | fact-check Claims 4, 8; architecture 3 | distinct defects: a comment overstatement (A23) and a missing differential test (A22) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.

---

## Iteration 4: cap decision

Decision: **escalate**. Iteration 4 was the bound the owner granted (Q-454 [1], "grant iteration 4"); its final confirming pass (k=3 at 486b3096) ended with R3 and A20 to A24 open. The unit has no separable parts (one accept rule, one lib), so the autonomous default is `escalate`, not `split` (`workflows/review-fix-loop.md`, Iteration 4). No fix, re-review or test run follows this decision.

## Iterations (4 completed)
1. Pass 1 (`--loop-pass`, k=1 at 3797b4fa): 0 red, 9 amber; fixed in e898d91d.
2. Pass 2 (final confirming, k=3 at 01a51fe6): R1, A10 to A15; fixed in b1ac2e78.
3. Pass 3 (final confirming, k=3 at 35f2a398): R2, A16 to A19; fixed in 66fbc237 after Q-454 [1].
4. Pass 4 (final confirming, k=3 at 486b3096): R3, A20 to A24.

## Remaining Must Fix
- R3: the newest-filing choice plus the drop/done/unrecognized arm lets an objection written before a two-commit re-filing be overridden by a later `seen`.

## Remaining Must Address
- A20: the skill's "would decline" sentence (fails safe).
- A21: the row 17-19 globs match row-20 text (contrived).
- A22: no differential test against ANSWER_AWK.
- A23: comment and doc overstatements.
- A24: ges_names is quadratic in ID-shaped tokens per line (one-off owner path).

## Convergence diagnosis (one sentence)
The rule decides in parallel with `check_answer` instead of as a filter on it, so each new concept it adds (this pass: "the entry as filed") is a fresh place to accept more than `check_answer` would; the Status copy itself has now converged.

## Recommended action (ship-with-issues / split-PR / pause for redesign)
Grant one more iteration for a local fix that makes the rule a narrowing of `check_answer`: refuse when more than one commit files the ID (or when the filed copy already holds an answer line), decline on drop/done readings, add the re-filing probes as bats cases, and fix A20 and A23; keep A21 (row number interface, gate code) and A22 (differential test) as follow-ups.
