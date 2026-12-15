Commit: 35f2a398
Fact-check runs: 1, 3, 3
# Code Review Rubric

**Scope:** feat/git-exec-state-accept-rule, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (full branch; pass 1 `--loop-pass` k=1 at 3797b4fa; pass 2, final confirming, k=3 at 01a51fe6; pass 3, final confirming, k=3 at 35f2a398) | **Reviewed:** 2026-12-10 | **Status: 🔴 DOES NOT PASS** — pass 3 (iteration 3 of 3) was not clean: R2 open, A16 to A19 open. Cap decision: escalate (see the end of this file)

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The baseline is written for an entry still OPEN on main when two answers files read the ID differently: `check_answer`'s row 17 skips before its open test, the case arm lets the skip through, and nothing later reads the Status. Contradicts "only when entry ID is ANSWERED" (lib :197, `scripts/dev-cycle.sh:91`, research rule 1). Executed (fact-check r1 probe 4; reproduced by api-consistency, tech-debt and security). Every line read still had to be ok, so no objection passes. | Behavioural contract | Incorrect (behavioural, executed) | Fact-check (r1); security F3 (Low); api-consistency F1 (Inconsistent); architecture 1 (Coupling); tech-debt TD5 | `scripts/lib/git-exec-state.sh:207-214` | for-author | — | ✅ Fixed (b1ac2e78; tested) |
| R2 | R1's fix is partial: the Status check (`git-exec-state.sh:224-226`) greps every line of the entry, fenced lines and any later Needs line included, and `GES_ADDED_AWK`'s ANSWERED-to-OPEN rewrite (`:144`) has the same breadth; `check_answer` reads only the first unfenced Needs line. Header OPEN, a fenced (or later unfenced) Needs line edited to ANSWERED, `Q-001: seen` added, answers files disagreeing (row 17) -> `baseline written:`. Contradicts research rule 1 (:175), lib :199 and :224, and `dev-cycle-read.sh:1164-1165` ("narrower, so they refuse or decline more"). Every line read still had to read seen, [1] or keep. Fix (not applied: cap): emit the first unfenced Needs line as its own record from `GES_ENTRY_AWK`, read the Status and apply the rewrite only there, add the fenced and second-Needs cases to the bats file. | Behavioural contract | Incorrect (behavioural, executed) | Fact-check r1, r2, r3; security final2 F1 (P1, P2); architecture final2 1 (Coupling); api-consistency final2 F2; tech-debt TD5 | `scripts/lib/git-exec-state.sh:144,224-226` | for-author | — | ↪️ Carried (docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md: Fixed in 66fbc237) |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | A fault in `ges_files` reads as "no objection": `l="$(ges_files "$1")" && rc=0 \|\| rc=$?` refuses only on 2 and declines only on 0, so a runtime abort (exit 1) or a kill (128+N) goes on to the write. `scripts/lib/git-exec-state.sh:224-226` | Security (fail closed) | Medium | security F1 (probe: rc=1 unbound variable, rc=137 kill -9) | for-author | — | ✅ Fixed (e898d91d) | ges_files prints "none"; any other output or exit refuses |
| A2 | An answers-file answer cannot land a baseline: the cycle closes a file-answered entry with `Q-NNN: [N] (from PATH:LINE)`, which `ges_ok` rejects, so an owner who accepted in a file gets `declined:` and the entry returns. `git-exec-state.sh:115-116`, `skills/dev-cycle/SKILL.md:447` | API consistency | Inconsistent | api-consistency F1 (probed end to end) | for-author | — | ✅ Fixed (e898d91d) | the `(from PATH:LINE)` close reads ok; its file line is read by ges_files; tested |
| A3 | Objections on another entry carrying the same hash are not read: after a decline on Q-A, a new fyi entry Q-B with the same hash line (the skill's "explain" route) accepts on `seen` without reading Q-A. `git-exec-state.sh:200-235`, `SKILL.md:447` | Security (approval) | Medium (Low confidence) | security F2 (traced, not run) | for-author | — | 🟡 Acknowledged | Residual in research section 8. Revisit trigger: a 7c baseline written while an earlier entry for the same hash holds an objection |
| A4 | `[1]` accepts whatever option 1 means: nothing ties `[1]` to "accept" if a cycle files the entry with an options table; the research doc's residuals do not say so. `git-exec-state.sh:115-116` | Security (approval) | Medium (Low confidence) | security F3 | for-author | — | 🟡 Acknowledged | Residual in research section 8 (Q-434 [2] chose the words). Revisit trigger: a 7c entry filed with an options table |
| A5 | The research doc says the failure-pattern grep "matched 26 lines"; the command prints 33. `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:7` | Docs | Incorrect | fact-check (executed) | for-author | — | ✅ Fixed (e898d91d) | 33 |
| A6 | Commit 3797b4fa says "Tests: every A19 example"; the bats loop has 5 of the 12 in-entry A19 shapes (the other 7 decline when run). `test/scripts/git-exec-state.bats:127-128` | Docs / tests | Incorrect | fact-check (executed); tech-debt TD1 | for-author | — | ✅ Fixed (e898d91d) | all twelve shapes tested; the commit message cannot be edited (history) |
| A7 | `GES_ENTRY_AWK` copies `ANSWER_AWK`'s heading rule but not its refusal of the entry's heading inside a fence ("quoted"), and neither copy is on the reader lib's change-together list; at a filing commit only the copy runs. `git-exec-state.sh:120-131`, `scripts/lib/dev-cycle-read.sh:1158-1162` | Architecture (coupling) | Coupling | architecture 1; tech-debt TD2 | for-author | — | ✅ Fixed (e898d91d) | quoted refusal added and tested at the filing commit; copy named in the reader lib |
| A8 | `ges_baseline` branches on the wording of `check_answer`'s conflict rows 17 to 19; the table there does not name this consumer and only row 19 is tested. `git-exec-state.sh:202-209` | Architecture (coupling) | Coupling | architecture 2; tech-debt TD5 | for-author | — | ✅ Fixed (e898d91d) | row table names ges_baseline; row 17 tested |
| A10 | An edit to the entry's heading line is never compared with the filed copy: `GES_ENTRY_AWK` skips the heading (`next`), so `### Q-001 · x — NO, revert this` with `Q-001: seen` writes the baseline (probe). `git-exec-state.sh:130` | Security (approval) | Medium | security final F1 | for-author | — | ✅ Fixed (b1ac2e78) | the heading is an L record; tested |
| A11 | Text naming the ID outside its entry in the questions files (a `##` note below the entry, a line in another entry) is not read; the general form of A3. `git-exec-state.sh:131` | Security (approval) | Medium | security final F2 (probes) | for-author | — | 🟡 Acknowledged | Residual in research section 8: the owner never edits the questions files. Revisit trigger: a cycle records an owner answer outside its entry |
| A12 | The "quoted" copy is narrower than `ANSWER_AWK`'s rule (only this ID's heading in a fence); at a filing commit a fenced `### Q-002` heading is read where `--check-answer` refuses the file (r3 E3: baseline written). Comments call it a copy. `git-exec-state.sh:122,129`, `dev-cycle-read.sh:1163-1164` | Architecture / docs | Mostly accurate; Minor | fact-check r1, r2, r3; architecture final 2; tech-debt TD2 | for-author | — | ✅ Fixed (b1ac2e78) | ANSWER_AWK's quoted rule; tested at a filing commit |
| A13 | No skill step closes a 7c entry its owner answered in an answers file: step 7 closes file answers only for `Applied:` items, so a file `[1]` (now accepted by the grammar) never lands, and a file `seen` stays open unreported. `skills/dev-cycle/SKILL.md:447` | API consistency | Minor | api-consistency final F2 | for-author | — | ✅ Fixed (b1ac2e78) | skill 7c line routes a file [1] and names a file seen |
| A14 | "merges are not listed, and add no line of their own" fails for a hand-edited conflict resolution (fails closed: refuses, or counts from an older filing). `git-exec-state.sh:172` | Docs | Mostly accurate | fact-check r1, r2 | for-author | — | ✅ Fixed (b1ac2e78) | comment reworded |
| A15 | `ges_ok` names both the awk line test (`git-exec-state.sh:116`) and `dev-cycle.sh`'s lib loader (`:235`). | API consistency | Informational | api-consistency final F3 | for-author | — | ✅ Fixed (b1ac2e78) | renamed reads_ok |
| A16 | The skill's 7c file-answer route (`skills/dev-cycle/SKILL.md:447`) closes any file answer `--check-answer` reads as keep (`Q-001: 1`, `keep.`, `Keep - fine`: step 7's option rule), but `GES_FILE_AWK` re-reads the file line with `reads_ok` (exact words only), so the cycle lands the close and the next baseline declines with "revert or explain" although the owner accepted (probe). Fix: route only a file line passing `reads_ok`; leave the rest open and name it. | API consistency | Inconsistent | api-consistency final2 F1; fact-check r1, r2, r3 (noted in scope) | for-author | — | ↪️ Carried (docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md: Fixed in 66fbc237) | — |
| A17 | The 7c entry tells the owner to accept with `seen`, which stays open forever in an answers file (reads `unrecognized`). Fix: the entry says `seen` in session, `[1]` or `keep` in a file. `SKILL.md:447` | API consistency | Minor | api-consistency final2 F3 | for-author | — | ↪️ Carried (docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md: Fixed in 66fbc237) | — |
| A18 | An answers-file objection naming the ID without its hyphen (`Q001: [2]`, `Q 001: [2]`) is not read (`git-exec-state.sh:119-120`); `check_answer` reads it unrecognized too. Fix: an optional hyphen in the match (declines more), or a residual beside A11. | Security (approval) | Medium (confidence Low) | security final2 F2 (P5) | for-author | — | ↪️ Carried (docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md: Fixed in 66fbc237) | — |
| A19 | `research-2026-12-07-git-exec-state-c2.md:215` points at the 12-09 doc's review record, a placeholder until this pass's record (filled in the cap commit). Also: the quoted rule is ANSWER_AWK's plus ID's bare heading (comments say "ANSWER_AWK's rule"); "conflict rows skip" is true of row 17 only. | Docs | Incorrect (doc) / Mostly accurate | fact-check r1, r2, r3 | for-author | — | ↪️ Carried (docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md: Fixed in 66fbc237) | — |
| A9 | Doc and comment claims that overstate or misstate the code: Unicode hyphen folding covers only listed code points (`Q<U+00AD>001: [2]` in an answers file is not read, baseline written); "one hash line" (identical copies accepted); `git log -S` counts substrings and skips merges, so the comment's "changes how many lines hold ### ID" and the filing search can miss a count-neutral filing; a CRLF file is read, not refused (research :199); size is 697, not 694; pre-mortem "tested: the A19 examples"; `GES_ENTRY_AWK` "nothing when FILE holds no entry"; `GES_ADDED_AWK` "a line" means non-blank; SKILL.md:447 omits answers-file continuation lines; the step-9 rider holds only west of UTC. | Docs | Mostly accurate | fact-check (executed); security F4, F6; api-consistency F6, F7; architecture 3; tech-debt TD3 | for-author | — | ✅ Fixed (e898d91d) | folding widened (soft hyphen tested), -G, comments, residuals, skill, rider |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The accept rule is stricter than `--check-answer` (`Q-NNN: 1`, `seen.`, `[1] keep` decline). | api-consistency F2 | Minor | for-author | — | 🟢 Open |
| C2 | `--git-exec-baseline` exits 0 on every outcome where `--merge --approved` exits 2 on refusal; "(one answer line, exit 0)" is not exact. | api-consistency F3 | Minor | for-author | — | 🟢 Open |
| C3 | The record template has no slot for the `Git exec state hash:` line SKILL.md:448 puts below `Main at:`. | api-consistency F4 | Minor | for-author | — | 🟢 Open |
| C4 | Output words `baseline written:` / `declined:` differ from the repo's verb-first success and `refuse NOUN:` shapes. | api-consistency F5 | Minor | for-author | — | 🟢 Open |
| C5 | Adding the scan files to GATE_CODE also changes the self-merge floor and `--approved` headings; copies in sync. | api-consistency F8 | Info | for-orchestrator-synthesis | — | 🟢 Open |
| C6 | `ges_filed`'s history walk grows with history (0.065 s at 2026-11-06, 0.27 s now); limit to commits since `Opened:` when it matters. Revisit trigger: the baseline mode over 2 s. | performance 1 | Low | for-author | override-log 2026-10-05 feat/build-loop-u0b (check_brief's `git log -G` forward note): same class, inherited as Consider | 🟢 Open |
| C7 | `answers_index`'s cache is lost in `check_answer`'s `$(...)`, so answers files are read three times (about 0.19 s). | performance 2 | Info | for-author | — | 🟢 Open |
| C8 | `ges_entry` re-implements the file read for older commits (no directory or duplicate-name checks); `ges_files` puts the ID in program text, not `-v`; a commit parameter on `main_entry`/`main_file` is the follow-up. | architecture 4 | Minor | for-author | — | 🟢 Open |
| C9 | The Status normalisation is a third parse of the Needs line (end of line only; `ANSWER_AWK` reads any field). | architecture 5 | Minor | for-author | — | 🟢 Open |
| C10 | Dense one-line awk in shell strings (20 lines over 150 characters); reflow at the next change to the rule. | tech-debt TD4 | Medium | for-author | — | 🟢 Open |
| C11 | `GES_PERL`'s worktree layout test and `scan_std_worktrees` differ (carried from C2). | tech-debt TD7 | Medium | for-author | — | 🟢 Open |
| C12 | Tag mode through `cc-exit-scan.sh`'s parallel arrays (file at 1,415 lines). | tech-debt TD8 | Low | for-author | — | 🟢 Open |
| C14 | `git log -G` costs about 1.9x `-S` (0.51 s over 656 commits; end to end 0.82 to 1.24 s). Revisit trigger as C6. | performance final 1 | Low | for-author | override-log 2026-10-05 (as C6) | 🟢 Open |
| C15 | A `(from docs/human-author/answers-...:N)` ending is stripped without checking the cited line exists (false provenance only; the rest must read ok). | security final F4; fact-check r2 | Info | for-author | — | 🟢 Open |
| C16 | Tests pin line numbers, row wording and awk text (fail loudly when changed). | tech-debt final TD1 | Low | for-author | — | 🟢 Open |
| C17 | The close-line strip `answers-[^)]*` accepts any text in the parentheses (crafted text only: S1, hostile author, out of scope) and declines a file name holding `)`. | security final2 F3; api-consistency final2 I5 | Info | for-author | — | 🟢 Open |
| C18 | The lib holds five partial copies of `ANSWER_AWK`'s grammar; extract shared awk fragments as `OPTION_AWK` is (follow-up: touches a gated reader, S8 size). 22 of 249 lines exceed 150 characters. | architecture final2 forward note; tech-debt TD3, TD4 | Low | for-author | — | 🟢 Open |
| C13 | Commit messages and other entries are not read for objections (stated design). Security F5. | security F5 | Info | for-orchestrator-synthesis | — | 🟢 Open |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/build-loop-u0b` / 2026-10-05 | check_brief's `git log -G` walk grows with history (`dev-cycle-read.sh:247`) | Consider (forward note) | cold path | Inherited for C6 at the same tier. |
| `integrate/q076` / 2026-09-27 | exit-scan embedded-repo walk, scan cost, commondir read (`cc-exit-scan.sh`) | Consider | — | Not re-flagged: the scan is carried over unchanged from 82c52102. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The copy from 82c52102 is exact | ✅ Confirmed | c0072034: 57 paths match 82c52102's blobs; the six main-changed paths replay with `git merge-file` byte-identical (executed) | fact-check | for-orchestrator-synthesis |
| `dev-cycle-read.sh` differs from main only in GATE_CODE and its comment | ✅ Confirmed | `git diff refs/heads/main -- scripts/lib/dev-cycle-read.sh` (executed) | fact-check | for-orchestrator-synthesis |
| The scan's launcher mode output is unchanged | ✅ Confirmed | main's and the branch's `cc-exit-scan.sh` without `tags` on one repo: byte-identical (executed) | fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/lib/git-exec-state.sh:110-131` | A7 (architecture 1, TD2), A9 (fact-check hyphen folding) | distinct defects: a heading-rule copy and an ID-folding gap |
| 2 | `scripts/lib/git-exec-state.sh:164-178` (`ges_filed`) | A9 (fact-check `-S`), architecture 3, C6 (performance 1) | distinct defects: search semantics versus cost |
| 3 | `scripts/lib/git-exec-state.sh:200-235` (`ges_baseline`) | A1, A3, A8 | distinct defects: a fault path, a cross-entry route, a message coupling |
| 4 | `skills/dev-cycle/SKILL.md:447` | A2, A3, A9 (continuation lines) | distinct defects |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.

---

## Iteration 4: cap decision

Decision: **escalate**. Iteration 3 (the second final confirming pass, k=3 at 35f2a398) ended with R2 and A16 to A19 open. The unit has no separable parts (one accept rule, one lib), so the autonomous default is `escalate`, not `split` (`workflows/review-fix-loop.md`, Iteration 4). No fix, re-review or test run follows this decision.

## Iterations (3 completed)
1. Pass 1 (`--loop-pass`, k=1 at 3797b4fa): 0 red, 9 amber; fixed in e898d91d (A3, A4 acknowledged).
2. Pass 2 (final confirming, k=3 at 01a51fe6): R1 (row 17 let an OPEN entry through), A10 to A15; fixed in b1ac2e78 (A11 acknowledged).
3. Pass 3 (final confirming, k=3 at 35f2a398): R2 (R1's fix partial), A16 to A19.

## Remaining Must Fix
- R2: the Status read covers every Needs-shaped line of the entry, not the first unfenced one.

## Remaining Must Address
- A16: the 7c file-answer route closes keep-shaped file lines that the baseline then declines.
- A17: the 7c entry's `seen` instruction fails in an answers file.
- A18: a hyphenless ID in an answers file is not read.
- A19: comment wording (the quoted rule, row 17 only).

## Convergence diagnosis (one sentence)
Each pass finds one more place where the lib's partial copies of the reader lib's entry grammar (heading, entry end, quoted, Status twice) differ in breadth from `ANSWER_AWK`, so fixes converge per copy rather than at the source.

## Recommended action (ship-with-issues / split-PR / pause for redesign)
Grant one more iteration (bound 4) for the local fix the architecture and tech-debt critics name: a Status record from `GES_ENTRY_AWK`'s first unfenced Needs line used by both the check and the rewrite, plus A16 to A19; keep the shared-fragment extraction (C18) as a follow-up.

