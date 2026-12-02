Commit: 20624360

# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-01-auto-send-back-skips-cap-gate`)
**Scope:** full branch `git diff main...HEAD` (merge base 47cabb98, HEAD 20624360), final confirming pass, replicate 3: `workflows/review-fix-loop.md`, `test/skills/review-fix-discipline.bats`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md`, the loop rubric `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md` (as a record), and the commit messages of `git log main..HEAD`. Other `docs/reviews/` agent reports are out of scope (shared block).
**Commit:** 20624360
**Replication:** k=3 (this file is replicate 3)
**Checked:** 2026-12-01 (executions at 2026-12-02T06:37Z–06:41Z UTC)
**Total claims checked:** 33
**Summary:** 24 verified, 7 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 32 lines) read first; no claim below matches a logged pattern.

Execution logs live in the scratch directory `$S` = `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/fc3r3` (the brief forbids writing in the worktree beyond this file). Every probe ran in a fresh `mktemp -d` under `$S`, with `unset $(git rev-parse --local-env-vars)`, `GIT_CONFIG_GLOBAL=/dev/null`, `GIT_CONFIG_NOSYSTEM=1` and empty `XDG_CONFIG_HOME`/`GIT_TEMPLATE_DIR`, all under `timeout`; none is still running. The block under test was extracted from `workflows/review-fix-loop.md` with the bats suite's own `sendback_block` awk program, to `$S/probe.dmN5/block.sh` (10 lines, identical to `workflows/review-fix-loop.md:35-44`).

Scenario table from `$S/probe.dmN5/probe.sh` (cwd `$S/probe.dmN5`, `timeout 300 bash probe.sh $S/probe.dmN5`, exit 0, 2026-12-02T06:38:18Z, output `$S/probe.dmN5/probe-out.txt`) and `probe2.sh` (06:38:53Z, exit 0, `$S/probe.dmN5/probe2-out.txt`). Each fixture: `main` with `src/` code and `docs/`; `feat` edits code and docs; the final pass's rubric (`Commit: <short sha>`, `Loop closed at <full sha>`) is committed on top, as code-review Step 1 writes it.

| # | Scenario | rc |
|---|---|---|
| S0 | tip = reviewed tip + rubric commit | 0 |
| S1 | clean merge of main that changed the same code file elsewhere | 0 |
| S2 | docs gap fix, no merge, main moved code | 0 |
| S3 | docs-only conflict, resolved and committed | 0 |
| S4 | main merged, then main moved again (not merged) | 0 |
| S5 | committed code edit | 1 |
| S6 | code edit then `git revert` (net-zero tree) | 0 |
| S7 / S8 | code conflict: staged with MERGE_HEAD / committed | 1 / 1 |
| S9 | docs conflict staged, merge not committed | 1 |
| S10 / S11 | untracked file outside `docs/` / under `docs/` | 1 / 0 |
| S12 / S13 | unstaged code edit / new committed code file | 1 / 1 |
| S14 | modify/delete conflict kept by the loop | 1 |
| S15 | both rubric lines short shas | 0 |
| S16 / S17 | `Loop closed at` in upper-case hex / CRLF rubric | 1 / 1 |
| S18 / S19 / S20 | no `Commit:` / nonexistent Loop sha / both | 1 / 1 / 1 |
| S21 / S22 | two `Loop closed at` lines / double space | 1 / 1 |
| S24 / S25 | relative `RUBRIC` from top / from `src/` | 0 / 0 |
| S26 / S27 | `RUBRIC=` empty / unset (stderr names `RUBRIC`) | 1 / 1 |
| S28 | default branch named `trunk`, no `refs/heads/main` | 128 |

---

## Claim 1: "Status: ✅ PASSES REVIEW — … (all amber rows fixed by the iteration-2 fix commit; the final confirming pass rewrites this line)"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:5`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which fix commit closed each amber row; does not establish that the rubric gate reads every amber row (Claim 3).

Every amber row is fixed, but not all by the iteration-2 commit: A1–A5 say `Fixed in the iteration-1 fix commit` (`…rubric…md:21-25`), and only A6–A9 say `Fixed in the iteration-2 fix commit` (`:27-30`). Precise: "all amber rows fixed (A1–A5 by the iteration-1 fix commit, A6–A9 by the iteration-2 one)".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:5`, `:21-30`

---

## Claim 2: A6–A9 "Fixed in the iteration-2 fix commit (MERGE_HEAD and pending-change guards / hex sha matching the `Commit:` line; research doc corrected / `pin_hermetic_git` / …)"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:27-30`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each named remedy is in 20624360 and behaves as described; does not establish that the rows are readable by the rubric gate (Claim 3).

A6: `git rev-parse -q --verify MERGE_HEAD >/dev/null && exit 1` and the `git status --porcelain -- ':(top)' ':(top,exclude)docs/'` guard (`workflows/review-fix-loop.md:36-37`); S7, S9, S10, S12 exit 1. A7: `case $REVIEWED in ''|*[!0-9a-f]*) exit 1 ;; esac` and the `Commit:` match (`:39-40`); S16–S22 exit 1, and the research doc's A7 line now says "Iteration 1's note that this slip "predates this change" was wrong" (`docs/working/research-…md:49`). A8: `pin_hermetic_git` (`test/skills/review-fix-discipline.bats:101`), checked in Claim 20a. A9: the Confirmed Good rows now describe the block and run case (`…rubric…md:71-72`).

Command/cwd/exit/time: as in the scenario table above.

**Evidence:** `workflows/review-fix-loop.md:36-40`, `test/skills/review-fix-discipline.bats:101`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:49`, `$S/probe.dmN5/probe-out.txt`

---

## Claim 3: Rows A6–A9 are rows of the "🟡 Must Address" table (with its Status column)

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:26-30`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers how the rubric gate's own parser (`scripts/lib/rubric-check.sh` `rubric_parse`) and Markdown read lines 26–30; does not establish what the final confirming pass will write over this file.

Line 26 is blank, so A6–A9 start a second table under the amber heading. The parser resets its header on any non-table line — `if ($l !~ /^\s*\|/) { $hdr = undef; next; }` (`scripts/lib/rubric-check.sh:160`) — then takes the A6 row as that table's header, finds no `status` cell, and reports `push @bad, "$n\ta " . … . " table has no Status column" if $six < 0;` (`:170`). Executed: `timeout 30 bash -c 'source "$1/scripts/lib/rubric-check.sh" && rubric_parse "$1/docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md"' _ <worktree>`, cwd `$S`, exit 0, 2026-12-02T06:40:19Z. It prints rows for A1–A5 only, then `bad	27	a amber table has no Status column`. In rendered Markdown too, lines 27–30 have no header or delimiter row and so are not a table. Fix: delete the blank line 26. The rubric check is advisory (`scripts/lib/rubric-check.sh:2-6`, "never change a verdict or an exit code"), so this is a record finding.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:26-30`, `scripts/lib/rubric-check.sh:2-6`, `scripts/lib/rubric-check.sh:156-171`, `$S/rubric-parse.txt`

---

## Claim 4: C13–C21 statuses "Fixed in the iteration-2 fix commit (…)"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:50-58`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each named change being present at 20624360; does not establish that the 🟢 table parses (the parser skips green rows) or that C4, C8, C9, C11, C12 (still open) need no action.

C13: `` `scripts/build-loop.sh --check` named `` (`workflows/review-fix-loop.md:32`). C14: `# An empty commit with HEAD's tree that no branch holds: same code, not an ancestor.` (`test/skills/review-fix-discipline.bats:152`). C15: `: "${RUBRIC:?set RUBRIC to the loop rubric path}"` (`workflows/review-fix-loop.md:35`). C16: `before any further pass, unless the send-back exemption below applies.` (`:30`). C17: `REVIEWED=$(grep '^Loop closed at ' "$RUBRIC" | cut -d' ' -f4)` (`:38`). C18: `` writes `Cap-exempt: <REVIEWED sha>` `` (`:47`). C19: `repo="$BATS_TEST_TMPDIR/r"; rub="$repo/docs/reviews/rubric.md"` and `check() { rc=0; RUBRIC="$rub" bash "$blk" …` (`test/skills/review-fix-discipline.bats:102`, `:114`). C20: `on && /^#/ { exit }` (`:89`). C21: the research doc's Residual risk bullet "The loop runs the block itself and writes `Cap-exempt:` itself; nothing recomputes it" (`docs/working/research-…md:59`).

**Evidence:** `workflows/review-fix-loop.md:30-47`, `test/skills/review-fix-discipline.bats:89`, `:102`, `:114`, `:152`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:59`

---

## Claim 5: Confirmed Good: "The send-back block exits non-zero for a code edit, a code or modify/delete conflict, a pending merge or edit, a ref-named, mismatched, non-ancestor or missing `Loop closed at` sha, and an unset `RUBRIC` … (twelve outcomes; each guard line's removal fails it)"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the block's exits and the run case's sensitivity to removing each of block lines 35–43; does not establish behavior under a non-`main` default branch (S28, exit 128, fail-closed).

The exits hold (scenario table; bats 7/7). The run case has twelve checks, counted at `test/skills/review-fix-discipline.bats:117-156`. Mutants (cwd `$S/mut.azU6`, each a scratch copy of the files the suite reads, `timeout 120 bats -f 'send-back block' test/skills/review-fix-discipline.bats`, 2026-12-02T06:38:37Z, `$S/mut.azU6/mutants.txt`): deleting line 36, 37, 39, 40, 41 or 43, or merging with `refs/heads/main` on line 42, each fails the case (rc 1). Deleting line 35, `: "${RUBRIC:?…}"`, **passes** it (rc 0, `$S/mut.azU6/mutant35.txt`, 06:38:53Z): with `RUBRIC=` the `grep` on an empty path finds nothing and line 39 exits 1 anyway. So "each guard line's removal fails it" holds for the six guards and the merge base, not for the `RUBRIC` guard. The `RUBRIC` outcome holds with or without line 35.

**Evidence:** `workflows/review-fix-loop.md:35-44`, `test/skills/review-fix-discipline.bats:117-156`, `$S/mut.azU6/mutants.txt`, `$S/mut.azU6/mutant35.txt`

---

## Claim 6: Confirmed Good: "The run case cannot reach an inherited `GIT_DIR` repository"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:72`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `GIT_DIR` and `GIT_WORK_TREE` inherited by the whole suite run; does not establish behavior under other unpinned inputs (`GIT_EXTERNAL_DIFF`, which `test/hooks/hermetic-git.bash` says it leaves set).

Executed: in `$S/gitdir.yUIT`, a one-commit repo `victim` on branch `keep`, then `cd <worktree> && GIT_DIR=$S/gitdir.yUIT/victim/.git GIT_WORK_TREE=$S/gitdir.yUIT/victim timeout 300 bats test/skills/review-fix-discipline.bats`, exit 0, 2026-12-02T06:39:16Z. Before and after, the victim showed the same HEAD `630f2fea…`, 1 ref, 1 commit, and HEAD `refs/heads/keep`. The mechanism is `unset $(git rev-parse --local-env-vars)` (`test/hooks/hermetic-git.bash`, in `pin_hermetic_git`), whose list includes `GIT_DIR GIT_WORK_TREE … GIT_INDEX_FILE` (printed by the same run).

**Evidence:** `test/hooks/hermetic-git.bash:35-42`, `test/skills/review-fix-discipline.bats:101`, `$S/gitdir.yUIT/bats-gitdir.txt`

---

## Claim 7: "Failure-pattern grep: `rg -n "counter|cap gate|cap-gate|send-back|carr" docs/failure-patterns.md` — no entry about a review-loop counter or a send-back; the hits (`guard-misses-subject`, `delimiter-handling`, FP-139) are unrelated."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the hit list of that exact command on the worktree's library; does not establish that no differently worded entry is relevant.

The command, run in the worktree (exit 0, 2026-12-02T06:39Z), prints exactly three hits: `| 17 | \`guard-misses-subject\` |` (`docs/failure-patterns.md:61`), `| 4 | \`delimiter-handling\` |` (`:76`) and `- **FP-139** … symptom:base-egress-carried-telemetry-hosts…` (`:281`). None is about a review counter or a send-back.

**Evidence:** `docs/failure-patterns.md:61`, `:76`, `:281`

---

## Claim 8: "Failure-pattern skip: the fix(...) commits correct this branch's own unmerged rule inside its review loop; no defect reached the default branch"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two fix commits' targets; does not judge whether an FP entry would still be useful.

The fix commits are `2e41610f fix(review-fix-loop): make the send-back check a tested block (A1-A5)` and `20624360 fix(review-fix-loop): send-back block runs on the committed tip only (A6-A9)` (`git log main..HEAD`). Both change only the block, its tests and the docs this branch added in 91cea010. None of that is on main: `git diff --stat main...HEAD` lists the block's file as changed only by this branch.

**Evidence:** `git log main..HEAD` (commits 2e41610f, 20624360), `workflows/review-fix-loop.md:32-47`

---

## Claim 9: "What I read" bullets (§ Hard cap counter rule; pr-prep 3e "links to § Hard cap and does not restate the counter rule"; dev-cycle step 7; the fix-discipline research's last "For the dev cycle" bullet; code-review Step 1's `Loop closed at`; constraints H2, S3, S4, S8)

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:11-16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each quoted or glossed source text; does not establish the brief's criterion numbering beyond criterion 4.

§ Hard cap: "a pass after merging the default branch continues the branch's count" and "writes the [cap decision] … before any further pass" (`workflows/review-fix-loop.md:30`). pr-prep 3e: "…the iteration-4 `escalate | split | abandon` gate and the escalation template are owned by [review-fix-loop.md § Hard cap](review-fix-loop.md#hard-cap-3-iterations)" with no counter sentence (`workflows/pr-prep.md:277`). Dev-cycle: "A ready branch refused below for a conflict with the default branch … or for failure-pattern gaps … every one of which the loop can fix, goes straight back to its loop" (`skills/dev-cycle/SKILL.md:807-811`). Fix-discipline research: "**The counter carry reaches auto send-backs.** … in an away-mode loop that gate can file an owner question" (`docs/working/research-2026-12-01-review-fix-discipline.md:56`). Code-review: "when it is clean, it adds `Loop closed at <reviewed HEAD sha>` under the rubric's `Commit:` line" (`skills/code-review/SKILL.md:127-128`). Constraints: "H2: A gate or boundary fails closed and loudly" (`docs/constraints.md:6`), "S3: … one source of truth per rule" (`:17`), "S4: Put mechanical steps in tested scripts" (`:18`), "S8: Keep units small" (`:22`).

**Evidence:** `workflows/review-fix-loop.md:30`, `workflows/pr-prep.md:277`, `skills/dev-cycle/SKILL.md:807-818`, `docs/working/research-2026-12-01-review-fix-discipline.md:56`, `skills/code-review/SKILL.md:121-129`, `docs/constraints.md:6-22`

---

## Claim 10: Candidate 1: "a conflict makes merge-tree print more than a tree id … `git diff` exits 128 … Needs git 2.38+; the sandbox has 2.39.5 … Probed …: clean merge plus a `docs/` edit exits 0; a code edit exits 1; a reviewed tip that conflicts with main exits 128."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:22`, `:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the original one-line command's three outcomes on git 2.39.5; does not establish the 2.38 minimum (taken from git's release history, not run).

`git --version` prints `git version 2.39.5`. The one-liner `git diff --quiet "$(git merge-tree --write-tree refs/heads/main "$REV")" HEAD -- ':(top)' ':(top,exclude)docs/'`, run in a scratch repo (`timeout 60 bash c1.sh $S/cand1.mLfR`, cwd `$S/cand1.mLfR`, exit 0, 2026-12-02T06:40:47Z), printed: `clean merge + docs edit rc=0`, `code edit rc=1`, `reviewed tip conflicts with main rc=128`.

**Evidence:** `$S/cand1.mLfR/c1.sh`, `$S/cand1.mLfR/c1-out.txt`

---

## Claim 11: Iteration 1 accounts A1–A3 (conflicted paths via `--name-only --no-messages`; "a modify/delete conflict the loop kept would pass a check that read only the tree (exit 0), so the path filter … is the guard"; merge base of HEAD and main; `REVIEWED` read from the rubric and required to be an ancestor)

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:31-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the block's current lines for each account and the modify/delete mutant; does not establish the exact pre-fix behavior at 91cea010 beyond Claim 10.

The block has `out=$(git merge-tree --write-tree --name-only --no-messages "$(git merge-base HEAD refs/heads/main)" "$REVIEWED")` and `printf '%s\n' "$out" | tail -n +2 | grep -qv -e '^docs/' -e '^$' && exit 1` (`workflows/review-fix-loop.md:42-43`), plus `git merge-base --is-ancestor "$REVIEWED" HEAD || exit 1` (`:41`). With line 43 deleted, the run case fails at `# a modify/delete conflict kept by the loop exited 0` (mutant 43, `$S/mut.azU6/mutants.txt`): the tree-only check passes that case, as stated. S2 (gap fix, main moved code, rc 0) confirms the merge-base choice, and the `mbmain` mutant fails `docs-only gap fix without a merge: exit 1, want 0`.

**Evidence:** `workflows/review-fix-loop.md:41-43`, `$S/mut.azU6/mutants.txt`, `$S/probe.dmN5/probe-out.txt`

---

## Claim 12: "Mutants checked after iteration 2: deleting any one guard line of the block (merge in progress, pending edits, a non-sha, the `Commit:` match, the ancestor check, the path filter), or using `refs/heads/main` for the merge base, fails the run case."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers exactly the six listed guards and the merge-base mutant; does not cover the `${RUBRIC:?}` line, which the sentence does not list and whose removal the run case does not catch (Claim 5).

Mutant run as in Claim 5 (`$S/mut.azU6/mutants.txt`): `mutant none: bats rc=0`; mutants 36, 37, 39, 40, 41, 43 and `mbmain` each `bats rc=1`, failing respectively at `a staged code resolution before the merge commit exited 0`, `an uncommitted code edit exited 0`, `a Loop closed at line naming HEAD exited 0`, `a Commit: line naming another commit than Loop closed at exited 0`, `a REVIEWED that is not an ancestor of HEAD exited 0`, `a modify/delete conflict kept by the loop exited 0`, and `docs-only gap fix without a merge: exit 1, want 0`.

**Evidence:** `workflows/review-fix-loop.md:35-44`, `$S/mut.azU6/mutants.txt`

---

## Claim 13: Iteration 2 accounts A6, A8 and "Also: `RUBRIC` unset stops the block (`${RUBRIC:?}`) …; the record line is `Cap-exempt: <REVIEWED sha>`; the gate is named `scripts/build-loop.sh --check`"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:48`, `:50`, `:52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the block's current behavior for each named case; does not establish that the bats case isolates the `${RUBRIC:?}` line (it does not, Claim 5).

A6: a pending merge and an uncommitted code edit exit 1 (S7, S9, S12). The paragraph says to run "after committing the merge or the fix" and "(a code fix after a failed test means the cap decision)" (`workflows/review-fix-loop.md:47`). A8: Claim 6. `RUBRIC` unset or empty: rc 1, with stderr `RUBRIC: set RUBRIC to the loop rubric path` (S26, S27, `$S/probe.dmN5/probe2-out.txt`). Record line and gate name: `` `Cap-exempt: <REVIEWED sha>` `` and `` `scripts/build-loop.sh --check` `` (`:47`, `:32`).

**Evidence:** `workflows/review-fix-loop.md:32-47`, `$S/probe.dmN5/probe-out.txt`, `$S/probe.dmN5/probe2-out.txt`, `$S/gitdir.yUIT/bats-gitdir.txt`

---

## Claim 14: A7: "the line forces full-branch scope whatever its sha, and nothing read the sha before this block, so the exposure is new … the final clean pass writes both from the HEAD it reviewed … Left: a later sha written into both lines, which needs two matching slips."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:49`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers repo-tracked readers of `Loop closed at` outside review/working docs and archive; does not establish what untracked tooling reads.

Code-review Step 1: "If that file carries a `Loop closed at <sha>` line under its `Commit:` line, the previous loop has ended and this pass starts a new one: use full-branch scope" (`skills/code-review/SKILL.md:121-123`). The rule reads only the line's presence, never its sha. `rg -l -i 'loop closed at'` outside `docs/reviews`, `docs/working` and `archive` finds only `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `docs/decisions/log.md`, `workflows/review-fix-loop.md` and the bats file; no script parses it (paraphrased — no quote available because the claim covers absence of code: no hits under `scripts/` or `hooks/`). "Each pass rewrites the rubric's `Commit:` line to the HEAD it reviewed" (`skills/code-review/SKILL.md:128-129`) supports "writes both from the HEAD it reviewed". The remainder is so by construction: when both lines name HEAD's own sha, line 41's ancestor check passes (HEAD is its own ancestor) and the merge-tree gives HEAD's code.

**Evidence:** `skills/code-review/SKILL.md:121-129`, `workflows/review-fix-loop.md:38-44`

---

## Claim 15: Residual risks (semantic break after a clean merge; post-cap `docs/` content gets no critic read; plain `git` under checkout config needs a hostile author; self-reported `Cap-exempt:`; later sha in both lines)

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:56-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each stated mechanism exists in the code read; does not establish how strong the "self-merge path floor" bound is (only that the gate has one).

The block ignores everything under `docs/` (`':(top,exclude)docs/'`, `workflows/review-fix-loop.md:37`, `:44`) and runs plain `git` (`:36-44`). Nothing recomputes `Cap-exempt:`: no hits for it in `scripts/`. The gate has a self-merge floor: "the self-merge floor reads" (`scripts/build-loop.sh:375`). A new tip is gated again: dev-cycle says only "A tip already sent back is never gated again" (`skills/dev-cycle/SKILL.md:815-816`).

**Evidence:** `workflows/review-fix-loop.md:36-47`, `scripts/build-loop.sh:375`, `skills/dev-cycle/SKILL.md:815-816`

---

## Claim 16: "`bats test/skills/review-fix-discipline.bats`: 7/7 pass" and "`scripts/confine-tests.sh --probe`: exit 3, first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.""

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:64-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this suite and the probe at 20624360 in this sandbox; does not establish the health check or full-suite results.

`timeout 300 bats test/skills/review-fix-discipline.bats`, cwd the worktree, exit 0, 2026-12-02T06:37:41Z: `1..7`, `ok 1` … `ok 7`. `timeout 60 scripts/confine-tests.sh --probe`, cwd the worktree, exit 3, 2026-12-02T06:39:45Z, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** `$S/run.cW8B/bats.txt`, `$S/confine-probe.txt`

---

## Claim 17: "Not edited here (the one-decision-entries branch owns the skill)."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:69`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the brief's out-of-scope line and the branch's existence; does not establish that branch's current content.

The brief says "`skills/dev-cycle/SKILL.md`: the In flight one-decision-entries branch changes it." (`git show 47cabb98:docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md`, Out of scope). `git branch -a` lists `feat/dev-cycle-one-decision-entries`, and `git diff --stat main...HEAD` does not touch the skill.

**Evidence:** `47cabb98:docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md` (Out of scope), `git branch -a`

---

## Claim 18: Test 5's string pins match the workflow's sentences

**Location:** `test/skills/review-fix-discipline.bats:73-84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four pinned strings being present in the flattened file; does not establish that they pin the block's content (test 6 does).

The pins quote `A send-back with an unchanged code diff needs no cap decision.`, `before any further pass, unless the send-back exemption below applies.`, ``writes `Cap-exempt: <REVIEWED sha>` in the body of its next commit`` and ``Any other exit, a missing `Loop closed at` line's included, means the cap decision comes first.``, all of which appear in `workflows/review-fix-loop.md:30`, `:32`, `:47`. Each `fail` message names the sentence it checks. Test 5 passed (`ok 5`, `$S/run.cW8B/bats.txt`).

**Evidence:** `test/skills/review-fix-discipline.bats:73-84`, `workflows/review-fix-loop.md:30-47`, `$S/run.cW8B/bats.txt`

---

## Claim 19: "# The bash block under the send-back paragraph (up to the next heading), run as the loop runs it."

**Location:** `test/skills/review-fix-discipline.bats:86-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers extraction of today's block; does not establish that a future block containing a line starting with `#` would be extracted whole (the `on && /^#/ { exit }` rule also applies inside the fence).

Running the same awk program on the workflow gave 10 lines, byte-identical to `workflows/review-fix-loop.md:35-44` (`wc -l` 10, `$S/probe.dmN5/block.sh`). The case runs it as `RUBRIC="$rub" bash "$blk"` (`:114`), which is how the paragraph says to run it: "run with `bash` and `RUBRIC` set to the loop's rubric" (`workflows/review-fix-loop.md:32`).

**Evidence:** `test/skills/review-fix-discipline.bats:86-93`, `:114`, `$S/probe.dmN5/block.sh`

---

## Claim 20a: `pin_hermetic_git` keeps an inherited `GIT_DIR` out of the fixture

**Location:** `test/skills/review-fix-discipline.bats:100-101`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** As Claim 6; does not establish anything for `GIT_EXTERNAL_DIFF`, which the helper deliberately leaves set.

See Claim 6 (`$S/gitdir.yUIT/bats-gitdir.txt`: suite exit 0, victim repo unchanged). The call comes after `sendback_block > "$blk"` (awk only) and before the first `git init` (`:103`).

**Evidence:** `test/skills/review-fix-discipline.bats:98-103`, `test/hooks/hermetic-git.bash:35-42`, `$S/gitdir.yUIT/bats-gitdir.txt`

---

## Claim 20b: "# An inherited GIT_DIR or global config would send the fixture's commits elsewhere."

**Location:** `test/skills/review-fix-discipline.bats:100`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the comment's two named inputs; does not establish any global-config setting that actually redirects commits.

The `GIT_DIR` half holds (Claim 6). A global config does not redirect where commits go: the helper's own header says it "can name a hooks path or a signing setting, and both apply to the fixture's commits" (`test/hooks/hermetic-git.bash` header). Precise: "…would send the fixture's commits elsewhere or shape them".

**Evidence:** `test/hooks/hermetic-git.bash:17-18`, `test/skills/review-fix-discipline.bats:100`

---

## Claim 21: Run-case step comments and fail messages (`docs-only gap fix without a merge`, `docs-only conflict`, `an uncommitted code edit`, `a code edit after review`, `a Loop closed at line naming HEAD`, `a Commit: line naming another commit than Loop closed at`, `a staged code resolution before the merge commit`, `a code conflict resolved by the loop`, `a modify/delete conflict kept by the loop`, `a rubric with no Loop closed at line`, `a REVIEWED that is not an ancestor of HEAD`, and the comments at :116, :120, :126, :152)

**Location:** `test/skills/review-fix-discipline.bats:116-155`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each step sets up what its message names and that the named guard is what catches it; does not cover the `RUBRIC` step (Claim 22).

Read step by step. The gap step moves `m.txt` on main and commits only `docs/x.md` on feat. The docs-conflict step appends to `docs/x.md` on both sides and resolves `--ours`. `stamp HEAD HEAD` names a ref, and the step is caught by line 39 (mutant 39). `stamp "$(git rev-parse --short main)" "$reviewed"` gives mismatched lines, caught by line 40. The `a.txt` conflict is staged under MERGE_HEAD (mutant 36), then committed. `git rm -q k.txt` on main against feat's `k.txt` edit gives modify/delete (mutant 43). `printf 'Commit: x\n'` drops the Loop line. `git commit-tree -p HEAD … "$(git rev-parse 'HEAD^{tree}')"` makes an empty child of HEAD that no ref holds (mutant 41). Mutant evidence: `$S/mut.azU6/mutants.txt`.

**Evidence:** `test/skills/review-fix-discipline.bats:116-155`, `$S/mut.azU6/mutants.txt`

---

## Claim 22: `fail "the block ran with RUBRIC unset"`

**Location:** `test/skills/review-fix-discipline.bats:156`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what the step sets and what it can detect; does not establish a defect in the block, which stops for both unset and empty `RUBRIC` (S26, S27).

The step runs `RUBRIC= bash "$blk"`, which sets `RUBRIC` to empty rather than unsetting it. `${RUBRIC:?}` treats both the same way, so the message is imprecise but not misleading about the outcome. The assertion also cannot tell whether line 35 is there: mutant 35 passes the case (rc 0, `$S/mut.azU6/mutant35.txt`), because the empty path makes `grep` fail and line 39 exits 1 anyway. Precise: "the block ran with RUBRIC empty". To pin line 35, the step would need to check stderr or the exit code from `:?`.

**Evidence:** `test/skills/review-fix-discipline.bats:156`, `workflows/review-fix-loop.md:35`, `:38-39`, `$S/mut.azU6/mutant35.txt`, `$S/probe.dmN5/probe2-out.txt`

---

## Claim 23: "…writes the cap decision before any further pass, unless the send-back exemption below applies." (consistency with § Iteration 4: cap-exceeded decision gate)

**Location:** `workflows/review-fix-loop.md:30`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the clause against § Hard cap's opener and § Iteration 4 (`:26`, `:86-114`); does not establish the order in which a loop that fails the block handles its already-made merge commit.

There is no contradiction. § Iteration 4 governs "When iteration 3 ends without an exit condition met … **No further fix work, re-review, or test run may proceed**" (`:88`), while a sent-back branch has already exited, and the opener's "iteration 4 cannot begin until …" (`:26`) does not catch a pass that "is not a counted iteration" (`:32`). One imprecision remains. The clause asks for the cap decision "before any further pass" unless the exemption applies, but the exemption can only be known by running the block "after committing the merge or the fix" (`:47`). So a send-back that fails the block has already done the merge or fix before its cap decision. Line 47's "the cap decision comes first" then means "before tests and Phase 2", and neither paragraph says whether that commit stands.

**Evidence:** `workflows/review-fix-loop.md:26`, `:30`, `:32`, `:47`, `:86-106`

---

## Claim 24: Paragraph references: "[auto send-back](../skills/dev-cycle/SKILL.md#7-collect)", "a conflict with the default branch or a failure-pattern gap that `scripts/build-loop.sh --check` named", "[code-review Step 1](../skills/code-review/SKILL.md#step-1-determine-scope)", "proceeds to Phase 2 of pr-prep", and that the final clean pass writes `Commit:` and `Loop closed at` from the same reviewed HEAD

**Location:** `workflows/review-fix-loop.md:32`, `:47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each target exists and says what the paragraph relies on; does not establish that the loop prompt in `scripts/build-loop.sh:2257`, which tells a loop to "re-run pr-prep's review-fix loop" after a conflict, mentions the exemption (it does not, and it does not contradict it).

Anchors: `### 7. Collect` (`skills/dev-cycle/SKILL.md:790`), with "**Auto send-back** (no owner entry)" at `:807`; `### Step 1: Determine scope` (`skills/code-review/SKILL.md:95`); `### Phase 2: Packaging` (`workflows/pr-prep.md:297`). `--check` prints the refusals: `echo "refuse $a: $br conflicts with the default branch"` (`scripts/build-loop.sh:1689`), and its usage text documents `"K failure-pattern gaps on BRANCH (gap lines follow)"` with `gap BRIEF: WHY` lines (`:387-389`). Same-HEAD stamps: "it adds `Loop closed at <reviewed HEAD sha>` under the rubric's `Commit:` line. Each pass rewrites the rubric's `Commit:` line to the HEAD it reviewed" (`skills/code-review/SKILL.md:127-129`). `references/rubric.md:21-25` agrees ("The file's first line is `Commit: <reviewed HEAD short SHA>`"). S0/S15 show a short `Commit:` sha and a full Loop sha resolve equal.

**Evidence:** `skills/dev-cycle/SKILL.md:790`, `:807-818`, `skills/code-review/SKILL.md:95`, `:121-129`, `skills/code-review/references/rubric.md:21-25`, `workflows/pr-prep.md:297`, `scripts/build-loop.sh:387-389`, `:1689`, `:2257`

---

## Claim 25: Block comments "# the committed tip only:" / "# no merge or code edit pending" and "# a sha, never a ref such as HEAD"

**Location:** `workflows/review-fix-loop.md:36-39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers pending merges, staged, unstaged and untracked changes outside `docs/`, and non-hex `Loop closed at` values; does not establish rejection of a ref whose name is all lower-case hex (such a name would pass line 39 and be resolved as a ref).

`git rev-parse -q --verify MERGE_HEAD >/dev/null && exit 1` stops S7 and S9. `[ -z "$(git status --porcelain -- ':(top)' ':(top,exclude)docs/')" ] || exit 1` stops S10 (untracked), S12 (unstaged) and S7. It counts any untracked file outside `docs/` as pending, which fails closed. `case $REVIEWED in ''|*[!0-9a-f]*) exit 1 ;; esac` rejects `HEAD` (bats), upper-case hex (S16) and a CRLF value (S17).

**Evidence:** `workflows/review-fix-loop.md:36-39`, `$S/probe.dmN5/probe-out.txt`

---

## Claim 26: "It exits 0 when, outside `docs/`, the committed tip is the reviewed tip plus what the default branch brought in and every conflict lay under `docs/`." … "Any other exit, a missing `Loop closed at` line's included, means the cap decision comes first."

**Location:** `workflows/review-fix-loop.md:44-47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 28 executed scenarios plus the 12-outcome bats case, read at tree level: the check compares trees, so a code edit later reverted to the reviewed content exits 0 (S6). It does not establish behavior when the default branch is not `refs/heads/main` (S28: exit 128, fail-closed), or textual-vs-semantic merge safety (named in the research doc's residual risk).

Exempt cases exit 0: tip equal to reviewed plus rubric (S0), a clean merge of main that touched the same code file (S1), a docs gap fix without merging after main moved code (S2), a docs-only conflict (S3), main moving again after the merge (S4), short shas in both lines (S15), and a relative `RUBRIC` from the top and from `src/` (S24, S25). Every other case is non-zero: a code edit committed, unstaged or untracked (S5, S10, S12, S13); a code conflict staged or committed (S7, S8); modify/delete (S14); a pending docs merge (S9); a missing, mismatched, duplicated, malformed or nonexistent rubric sha (S16–S22); an empty or unset `RUBRIC` (S26, S27). Line 44 is `git diff --quiet "$(printf '%s\n' "$out" | head -n 1)" HEAD -- ':(top)' ':(top,exclude)docs/'`, the tree id against HEAD outside `docs/`.

**Evidence:** `workflows/review-fix-loop.md:35-47`, `$S/probe.dmN5/probe.sh`, `$S/probe.dmN5/probe-out.txt`, `$S/probe.dmN5/probe2-out.txt`, `$S/run.cW8B/bats.txt`

---

## Claim 27: "The loop runs it after committing the merge or the fix, then runs its tests (a code fix after a failed test means the cap decision), writes `Cap-exempt: <REVIEWED sha>` in the body of its next commit, and proceeds to Phase 2 of pr-prep."

**Location:** `workflows/review-fix-loop.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the internal consistency of the procedure with the block (it must run on a committed tip; S7/S9 show it refuses otherwise) and that Phase 2 exists; does not establish that any loop or gate enforces the procedure (self-reported, research doc residual risk 4).

The block refuses pending work (Claim 25), so "after committing" is required for an exit 0. Phase 2 is `### Phase 2: Packaging` (`workflows/pr-prep.md:297`). Nothing in `scripts/` reads `Cap-exempt:` (paraphrased — no quote available because the claim covers absence of code: no grep hits).

**Evidence:** `workflows/review-fix-loop.md:36-37`, `:47`, `workflows/pr-prep.md:297`

---

## Claim 28: Commit 20624360 body ("The block refuses a pending merge or code edit, a Loop closed at value that is not a sha matching the rubric Commit: line, and an unset RUBRIC; it reads the rubric with grep and cut. The run case now pins git with pin_hermetic_git and checks twelve outcomes … The previous commit body said 89 code lines; step 1a counted 81 then. Size: 108 code lines against main")

**Location:** commit `20624360` message body
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each sentence and both counts by pr-prep step 1a's command; does not establish the `Confidence: high` self-assessment.

Step 1a's command is `git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' | awk '{ n += $1 + $2 } END { print n+0 }'` (`workflows/pr-prep.md:91`). Run with BASE=main in the worktree (exit 0, 2026-12-02T06:40Z), it gives `2e41610f 81` and `20624360 108` (`89 0` bats + `18 1` workflow). The behavior sentences match Claims 13, 25 and 26, and the twelve outcomes are counted in Claim 5.

**Evidence:** `workflows/pr-prep.md:91`, `workflows/review-fix-loop.md:35-44`, `test/skills/review-fix-discipline.bats:101`, `:117-156`

---

## Claim 29: Commit 2e41610f "Size: 89 code lines against main"

**Location:** commit `2e41610f` message body
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the count at 2e41610f by step 1a's command; does not establish any other line count in that message.

The same command as Claim 28 gives `2e41610f 81` (`70 0` bats + `11 0` workflow). The rubric already records this as C11 (open), and 20624360's body corrects it. This is a record finding about an unmerged commit message.

**Evidence:** `workflows/pr-prep.md:91`, `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:48`

---

## Claim 30: Commit 2e41610f: "The one-line merge-tree command could never pass a conflict send-back, failed a gap fix that did not merge main, and took a hand-typed REVIEWED."

**Location:** commit `2e41610f` message body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the 91cea010 command's three failure modes; does not re-run the 91cea010 command beyond Claim 10.

The 91cea010 command merged `REVIEWED` with the current `refs/heads/main`. That failed a no-merge gap fix only once main had moved code (the `mbmain` mutant fails exactly the "main moved code" gap case). Precise: "…failed a gap fix that did not merge main once main moved code" (rubric C12, open).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:49`, `$S/mut.azU6/mutants.txt`

---

## Claim 31: Commit 91cea010: "…is not a counted iteration when a merge-tree diff outside docs/ against the last reviewed tip exits 0. Pinned in review-fix-discipline.bats."

**Location:** commit `91cea010` message body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the message against its own commit's command; does not concern the block at HEAD.

The diff was against `REVIEWED` merged with main, not against the reviewed tip itself (rubric C8, open). "Pinned in review-fix-discipline.bats" holds: `git diff --numstat main...91cea010` shows `11 0 test/skills/review-fix-discipline.bats`.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:45`

---

## Claim 32: Review commits 8e19e840 ("Iteration 1 of 3, --loop-pass, fact-check k=1. No red; 5 amber.") and 8283fe95 ("Iteration 2 of 3, --loop-pass, fact-check k=1, range 91cea010..2e41610f. No red; 4 amber (A6-A9).")

**Location:** commit `8e19e840`, commit `8283fe95` message bodies
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts against the rubric; does not establish the agent reports' content (out of scope).

The rubric has "No red findings." (`…rubric…md:13`), A1–A5 (`:21-25`), A6–A9 (`:27-30`), `Fact-check runs: 1, 1` (`:2`) and "pass 2 `91cea010..2e41610f` (`--loop-pass`, k=1)" (`:5`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:2`, `:5`, `:13`, `:21-30`

---

## Claims Requiring Attention

### Incorrect
- **Claim 3** (`docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:26`): a blank line splits the 🟡 table. `rubric_parse` reads A1–A5 only and reports `bad 27 a amber table has no Status column`, so A6–A9's statuses are invisible to the rubric gate. Delete line 26.
- **Claim 29** (commit 2e41610f): `Size: 89` should be 81. Already rubric C11 (open), corrected in 20624360's body. Record finding.

### Mostly Accurate
- **Claim 1** (rubric `:5`): "all amber rows fixed by the iteration-2 fix commit". A1–A5 were fixed by the iteration-1 commit.
- **Claim 5** (rubric `:71`): "each guard line's removal fails it" is false for the `${RUBRIC:?}` line (mutant 35 passes the run case).
- **Claim 20b** (`test/skills/review-fix-discipline.bats:100`): global config shapes the fixture's commits (hooks, signing) rather than sending them elsewhere.
- **Claim 22** (`test/skills/review-fix-discipline.bats:156`): the step empties `RUBRIC` rather than unsetting it, and it cannot detect removal of line 35.
- **Claim 23** (`workflows/review-fix-loop.md:30`, `:47`): the exemption is only known after the merge or fix is committed, so a failing send-back has done that work before its cap decision. The text does not say whether that commit stands.
- **Claim 30** (commit 2e41610f): "failed a gap fix that did not merge main" needs "once main moved code" (rubric C12).
- **Claim 31** (commit 91cea010): the diff was against `REVIEWED` merged with main (rubric C8).

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to docs/reviews/code-fact-check-report-auto-send-back-final-r3.md in the worktree, structured per the code-fact-check skill, with a `Commit: 20624360` line at the top.
- Answered: yes. All six brief areas were checked, and the block was executed in 28 scratch scenarios plus 8 mutants of the bats case.
- Out of scope: the other `docs/reviews/` agent reports (shared block); hostile-author cases (S1); the brief's "one or two sentences" size expectation versus the 10-line block (a scope judgment, not a claim).
- Escalate: Claim 3. The rubric's blank line 26 hides A6–A9 from `scripts/lib/rubric-check.sh`; the final pass's rubric rewrite should not carry it forward. Claim 22/5: the run case does not pin the `${RUBRIC:?}` line.
- Decisions I made: I treated the rubric's table layout as a checkable claim (rows belong to the amber table) because the gate parses it. I verdicted commit-message findings already open in the rubric (C8, C11, C12) again rather than skipping them.
