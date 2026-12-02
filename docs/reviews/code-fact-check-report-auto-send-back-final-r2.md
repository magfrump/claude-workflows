Commit: 20624360
# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-01-auto-send-back-skips-cap-gate`)
**Scope:** branch diff `git diff main...HEAD` on `fix/auto-send-back-skips-cap-gate` (merge base 47cabb98), final confirming pass, full branch; harvested claims plus the brief's six focus areas (send-back block, its references, counter-carry clause, bats cases, research doc, commit messages and rubric records)
**Checked:** 2026-12-01
**Commit:** 20624360
**Replication:** k=3 (this report is replicate r2)
**Total claims checked:** 34
**Summary:** 28 verified, 5 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination log (`docs/reviews/hallucination-patterns.md`) read first; no claim below matches a logged pattern (all five logged entries are measured values quoted from artifact sets; the one count claim checked here, `Size: 108`, recomputes exactly).

Execution provenance. All probes ran in `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/fc3r2/run.QZmL/` (call it `$P`) with git 2.39.5, timestamps in `$P/*ts.txt` (2026-12-01 UTC). Captured outputs:
- `$P/bats.out`: `cd <worktree> && timeout 300 bats test/skills/review-fix-discipline.bats`, exit 0, 7/7 ok.
- `$P/probe.out`: `timeout 120 bash ./probe.sh` (cwd `$P`), exit 0; extracts the block from `workflows/review-fix-loop.md` with the bats case's own awk and runs it in 25 hermetic scratch repos (`$P/probe.sh`; git env vars unset, global/system config off). Scenario labels Sn below refer to that file's lines in order (the "RUBRIC unset" line is printed as `S22 RUBRIC unset rc=1`; the next lines are numbered S22–S24 by the script, meaning scenarios 23–25 here).
- `$P/mut.out`: `timeout 600 bash mut.sh <worktree>` (cwd `$P`), exit 0; copies the bats file, `hermetic-git.bash` and a mutated `workflows/review-fix-loop.md` into `$P/mut-<name>/` and runs `bats -f 'exits 0 only'`; per-mutant output in `$P/mut-<name>.out`.
- `$P/gitdir.out`: the run case under `GIT_DIR=$P/gd/.git`, exit 0; `$P/gd` kept one commit and `refs/heads/master`.
- `$P/confine.out`: `scripts/confine-tests.sh --probe` (cwd worktree), exit 3.
- `$P/lint.out`: `scripts/hermeticity-lint --root .` (cwd worktree), exit 0.

---

## Claim 1: Rubric 🟡 rows A1–A9 "Fixed in the iteration-1 fix commit" / "Fixed in the iteration-2 fix commit"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:21-30`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each A-row's named remedy is present at HEAD and behaves as the row says in the scratch runs; does not establish that the remedies are the only possible ones or the rubric's header Status line, which this final pass rewrites.

A1: the block filters conflicted paths, `printf '%s\n' "$out" | tail -n +2 | grep -qv -e '^docs/' -e '^$' && exit 1` (`workflows/review-fix-loop.md:43`); docs-only conflict exits 0 and code/modify-delete conflicts exit 1 (`$P/probe.out` S5, S12, S13). A2: `"$(git merge-base HEAD refs/heads/main)"` (`:42`); gap fix without merging after main moved code exits 0 (S2). A3: `REVIEWED=$(grep '^Loop closed at ' "$RUBRIC" | cut -d' ' -f4)` and `git merge-base --is-ancestor "$REVIEWED" HEAD || exit 1` (`:38`, `:41`). A4: `writes \`Cap-exempt: <REVIEWED sha>\`` (`:47`). A5: the paragraph names `scripts/build-loop.sh --check` (`:32`). A6: `git rev-parse -q --verify MERGE_HEAD >/dev/null && exit 1` and the `git status --porcelain` line (`:36-37`); S6, S8 exit 1. A7: `case $REVIEWED in ''|*[!0-9a-f]*) exit 1 ;; esac` and the `$STAMP^{commit}` comparison (`:39-40`); S15, S16 exit 1. A8: `pin_hermetic_git` is called in the run case (`test/skills/review-fix-discipline.bats:131`). A9: see Claim 3.

**Evidence:** `workflows/review-fix-loop.md:32-47`, `test/skills/review-fix-discipline.bats:125-188`, `$P/probe.out`

---

## Claim 2: Rubric 🟢 row statuses (C13–C21 "Fixed in the iteration-2 fix commit"; C4, C8, C9, C11, C12 "🟢 Open")

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:38-58`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each fixed row's remedy is in HEAD and each open row's defect is still present; does not establish the severity tiering of the rows.

Fixed rows: C13 `scripts/build-loop.sh --check` (`workflows/review-fix-loop.md:32`); C14 the comment now reads `# An empty commit with HEAD's tree that no branch holds: same code, not an ancestor.` (`test/skills/review-fix-discipline.bats:182`); C15 `: "${RUBRIC:?set RUBRIC to the loop rubric path}"` (`workflows/review-fix-loop.md:35`); C16 `before any further pass, unless the send-back exemption below applies.` (`:30`); C17 the block uses `grep` and `cut` (`:38`); C18 `Cap-exempt: <REVIEWED sha>` with no suffix (`:47`); C19 `local blk repo rub rc side` and `rub="$repo/docs/reviews/rubric.md"` (bats `:126`, `:132`); C20 `on && /^#/ { exit }` (bats `:119`); C21 named in research doc Residual risk (`docs/working/research-...:75`). Open rows still hold: C4 `refs/heads/main` is literal (`workflows/review-fix-loop.md:42`); C8, C11, C12 are in the unchanged commit messages (Claims 28a, 28b, 29a); C9 merge-tree `--write-tree` still writes objects (paraphrased — no quote available because the claim is about git's object-writing behavior, not a repo snippet).

**Evidence:** `workflows/review-fix-loop.md:30-47`, `test/skills/review-fix-discipline.bats:116-188`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:70-76`

---

## Claim 3: Confirmed Good row 1, "The send-back block exits non-zero for a code edit, a code or modify/delete conflict, a pending merge or edit, a ref-named, mismatched, non-ancestor or missing `Loop closed at` sha, and an unset `RUBRIC`" … "(twelve outcomes; each guard line's removal fails it)"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:71`
**Type:** Behavioral / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every listed non-zero outcome and the mutant claim for the six guard lines the research doc names plus the merge-base line; does not establish that removing the `${RUBRIC:?}` line fails the run case (it does not).

Every listed case exits non-zero in `$P/probe.out` (S6–S8, S12, S13, S15–S17, S19, S22 "RUBRIC unset rc=1") and the run case has twelve checks (two `-eq 0`, nine `-ne 0`, one `RUBRIC= bash "$blk" ... && fail`, bats `:149-186`). Mutants in `$P/mut.out`: removing the MERGE_HEAD, status, sha-case, Commit-match, ancestor or path-filter line, or replacing the merge base with `refs/heads/main`, each fails the case (`not ok 1`). But "each guard line" overreaches: `no-rubric-guard rc=0 ok 1` — with `: "${RUBRIC:?...}"` deleted the case still passes, because `RUBRIC=` makes `grep '^Loop closed at ' ""` fail, `REVIEWED` is empty and `case $REVIEWED in ''|...) exit 1` stops it. Precise version: "each of the six named guard lines' removal, or a `refs/heads/main` merge base, fails it; the unset-`RUBRIC` outcome holds with or without the `${RUBRIC:?}` line."

**Evidence:** `test/skills/review-fix-discipline.bats:149-186`, `workflows/review-fix-loop.md:35-43`, `$P/mut.out`, `$P/mut-no-rubric-guard.out`, `$P/probe.out`

---

## Claim 4: Confirmed Good row 2, "The run case cannot reach an inherited `GIT_DIR` repository"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:72`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `GIT_DIR` (and the other `git rev-parse --local-env-vars` names) for the run case; does not establish behavior for the string-pin cases, which run no git.

`pin_hermetic_git` runs `unset $(git rev-parse --local-env-vars)` (`test/hooks/hermetic-git.bash:39`) and the run case calls it before `git init` (`test/skills/review-fix-discipline.bats:131-133`). Run with `GIT_DIR=$P/gd/.git`, the case passed and `$P/gd` stayed at one commit on `refs/heads/master` (`$P/gitdir.out`, "gd unchanged").

**Evidence:** `test/hooks/hermetic-git.bash:34-42`, `test/skills/review-fix-discipline.bats:129-133`, `$P/gitdir.out`

---

## Claim 5: "Failure-pattern grep: `rg -n \"counter|cap gate|cap-gate|send-back|carr\" docs/failure-patterns.md` — no entry about a review-loop counter or a send-back; the hits (`guard-misses-subject`, `delimiter-handling`, FP-139) are unrelated."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the grep's output at the branch's copy of `docs/failure-patterns.md`; does not establish main's newer copy (main moved to 70cf29cb).

Re-running the grep in the worktree prints exactly three lines: `61:| 17 | \`guard-misses-subject\` ...`, `76:| 4 | \`delimiter-handling\` ...`, `281:- **FP-139** ... symptom:base-egress-carried-telemetry-hosts...` (`docs/failure-patterns.md:61,76,281`); none concerns a loop counter or send-back.

**Evidence:** `docs/failure-patterns.md:61`, `docs/failure-patterns.md:76`, `docs/failure-patterns.md:281`

---

## Claim 6: "Failure-pattern skip: the fix(...) commits correct this branch's own unmerged rule inside its review loop; no defect reached the default branch"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the two `fix(` commits on the branch; does not judge whether an FP entry would be useful.

`git log --oneline main..HEAD --grep='^fix'` lists `20624360 fix(review-fix-loop): send-back block runs on the committed tip only (A6-A9)` and `2e41610f fix(review-fix-loop): make the send-back check a tested block (A1-A5)`; both change the block 91cea010 introduced on this branch (paraphrased — no quote available because the claim is about commit ancestry, checked with `git log`/`git show --stat`).

**Evidence:** `workflows/review-fix-loop.md:32-47`, commits 91cea010, 2e41610f, 20624360

---

## Claim 7: "`workflows/pr-prep.md` step 3e links to § Hard cap and does not restate the counter rule, so it needs no link (criterion 4)."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:12`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers step 3e; does not establish that no other pr-prep step mentions the cap.

`**e. Exit or repeat (hard cap: 3 iterations).** ... are owned by [review-fix-loop.md § Hard cap](review-fix-loop.md#hard-cap-3-iterations). Do not begin a fourth iteration without that gate's written decision.` (`workflows/pr-prep.md:277`) — no counter-carry sentence.

**Evidence:** `workflows/pr-prep.md:277`

---

## Claim 8: Research "What I read": dev-cycle step 7 auto send-back; "The gap remedies edit `docs/` …"; code-review Step 1 / rubric.md: "a clean final pass adds `Loop closed at <reviewed HEAD sha>`"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:13-15`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the four loop-fixable gap kinds step 7 lists and Step 1's marker rule; does not establish that a renumbering never touches `scripts/` (the doc itself flags that case as failing the check).

Step 7: `A loop-fixable gap is one with no owner remedy and no failed read: a missing \`Failure-pattern grep:\` line, fix(...) commits with no new entry and no \`Failure-pattern skip:\` line, a research doc not (as a regular file) in the tip, or a duplicate FP number the merge caused` (`skills/dev-cycle/SKILL.md:812-816`) — all `docs/` files. Step 1: `when it is clean, it adds \`Loop closed at <reviewed HEAD sha>\` under the rubric's \`Commit:\` line` (`skills/code-review/SKILL.md:127-128`).

**Evidence:** `skills/dev-cycle/SKILL.md:807-826`, `skills/code-review/SKILL.md:110-129`, `skills/code-review/references/rubric.md:20-27`

---

## Claim 9: "`docs/working/research-2026-12-01-review-fix-discipline.md` 'For the dev cycle', last bullet: the counter carry reaches auto send-backs and can make an away-mode loop file an owner question."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the cited bullet; nothing beyond it.

`- **The counter carry reaches auto send-backs.** A branch that used three iterations and is sent back after a merge of main now meets the cap gate before its next pass, and in an away-mode loop that gate can file an owner question` (`docs/working/research-2026-12-01-review-fix-discipline.md`, last bullet of "For the dev cycle").

**Evidence:** `docs/working/research-2026-12-01-review-fix-discipline.md` (section "For the dev cycle")

---

## Claim 10: "`docs/constraints.md`: H2 (fail closed), S3 (one source per rule), S4 (mechanical steps in tested scripts), S8 (small)."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the four glosses; does not establish that the change satisfies each constraint.

`H2: A gate or boundary fails closed and loudly` (`docs/constraints.md:6`); `S3: ... one source of truth per rule or grammar, never restated` (`:17`); `S4: Put mechanical steps in tested scripts rather than prose` (`:18`); `S8: Keep units small and dependency-free` (`:22`).

**Evidence:** `docs/constraints.md:6`, `docs/constraints.md:17-18`, `docs/constraints.md:22`

---

## Claim 11: Candidate 1, "Needs git 2.38+; the sandbox has 2.39.5."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:22`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the installed version and that the block's merge-tree flags work on it; the 2.38 floor rests on git's release history, not re-checked against an older git here.

`git --version` printed `git version 2.39.5`, and `git merge-tree --write-tree --name-only --no-messages` ran in every probe scenario (`$P/probe.out`). That `--write-tree` mode first shipped in git 2.38 (paraphrased — no quote available because it is a fact about git's release history, not code in this repo).

**Evidence:** `workflows/review-fix-loop.md:42`, `$P/probe.out`

---

## Claim 12: Review iteration 1 account (A1 "Probed: a modify/delete conflict the loop kept would pass a check that read only the tree (exit 0), so the path filter … is the guard"; "candidate 1 became a four-line block"; A3's parenthetical)

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:47-52`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the modify/delete probe and the block's shape at 2e41610f; does not re-verify every iteration-1 probe.

With the path-filter line removed, the run case fails at `fail "a modify/delete conflict kept by the loop exited 0"` (`$P/mut.out`, `no-pathfilter`), so without it modify/delete exits 0. `git show 2e41610f:workflows/review-fix-loop.md` holds a four-line block beginning `REVIEWED=$(sed -n 's/^Loop closed at //p' "$RUBRIC"); git merge-base --is-ancestor "$REVIEWED" HEAD || exit 1`.

**Evidence:** `$P/mut.out`, `$P/mut-no-pathfilter.out`, commit 2e41610f `workflows/review-fix-loop.md:34-39`

---

## Claim 13: "Mutants checked after iteration 2: deleting any one guard line of the block (merge in progress, pending edits, a non-sha, the `Commit:` match, the ancestor check, the path filter), or using `refs/heads/main` for the merge base, fails the run case."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers exactly the six named lines and the merge-base substitution; does not cover the unnamed `${RUBRIC:?}` line (see Claim 3).

`$P/mut.out`: `control rc=0 ok 1`; `no-mergehead`, `no-status`, `no-sha-case`, `no-stamp-match`, `no-ancestor`, `no-pathfilter`, `main-not-mergebase` all `rc=1 not ok 1`, each failing at the matching message (e.g. `fail "a staged code resolution before the merge commit exited 0"` for no-mergehead).

**Evidence:** `$P/mut.out`, `$P/mut.sh`

---

## Claim 14: "The block reads the rubric with `grep` and `cut`, not `sed -n`, which the sandbox allowlist no longer carries"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:60`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the block; does not cover the bats case, which still uses `sed -n` at `:161` (test code, not the loop's command).

`REVIEWED=$(grep '^Loop closed at ' "$RUBRIC" | cut -d' ' -f4)` (`workflows/review-fix-loop.md:38`); `deny-prefix: sed -n` (`guides/sandbox-tool-map.md:76`).

**Evidence:** `workflows/review-fix-loop.md:38`, `guides/sandbox-tool-map.md:35`, `guides/sandbox-tool-map.md:76`

---

## Claim 15: Review iteration 2 (A6 guards; A7 "Iteration 1's note that this slip 'predates this change' was wrong … The block now requires a hex sha that resolves to the same commit as the rubric's `Commit:` line"; A8 "run with `GIT_DIR` at a scratch repo, that repo kept its one commit and its HEAD")

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:64-66`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers each account against HEAD and 2e41610f; does not establish A7's "left" remainder by execution (Claim 17).

Iteration 1 did say `A wrong sha written into the rubric itself is not caught; that slip already narrows the next review's range, so it predates this change.` (`git show 2e41610f:docs/working/research-...md:34`). A6/A7 guards behave as stated (S6, S8, S15, S16 exit 1; S21 full-sha vs short-sha same commit exits 0). A8 replicated in `$P/gitdir.out`.

**Evidence:** `workflows/review-fix-loop.md:36-40`, commit 2e41610f research doc `:34`, `$P/probe.out`, `$P/gitdir.out`

---

## Claim 16: "`RUBRIC` unset stops the block (`${RUBRIC:?}`)"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers unset and empty `RUBRIC`; does not establish a distinct exit code (it is 1, same as the other refusals).

`: "${RUBRIC:?set RUBRIC to the loop rubric path}"` (`workflows/review-fix-loop.md:35`); `env -u RUBRIC bash block.sh` gave `rc=1` (`$P/probe.out`, "S22 RUBRIC unset rc=1").

**Evidence:** `workflows/review-fix-loop.md:35`, `$P/probe.out`

---

## Claim 17: Residual risks ("A later sha written into both the `Commit:` and `Loop closed at` lines passes"; "nothing recomputes it")

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:72-76`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two checkable residuals; does not quantify the semantic-merge risk in the first bullet.

A sha naming a post-review commit in both lines passes the sha, match and ancestor checks (`:39-41`), and merging it with the base reproduces its own code tree so `git diff --quiet ... HEAD` (`:44`) exits 0 (paraphrased — no quote available because this follows from composing four block lines; not separately executed). `rg -n "Cap-exempt" scripts/` returns nothing (paraphrased — no quote available because the claim is an absence of matches).

**Evidence:** `workflows/review-fix-loop.md:38-44`, `scripts/build-loop.sh`

---

## Claim 18: "`bats test/skills/review-fix-discipline.bats`: 7/7 pass" and "`scripts/confine-tests.sh --probe`: exit 3, first line 'confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.'"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:80-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the touched suite and the confinement probe at HEAD in this sandbox; does not establish the full repo suite or the health check.

`$P/bats.out`: `1..7`, seven `ok`, `exit 0`. `$P/confine.out`: first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`, `exit 3`. Hermeticity lint: `exit 0` (`$P/lint.out`).

**Evidence:** `$P/bats.out`, `$P/confine.out`, `$P/lint.out`

---

## Claim 19: Run-case fail messages (each names what its step set up)

**Location:** `test/skills/review-fix-discipline.bats:146-185`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the eleven `fail` messages before the `RUBRIC=` line; that line's message is Claim 20.

Each setup matches its message: main edits `m.txt`, feat commits a docs edit (`:147-149`, "docs-only gap fix without a merge"); a `docs/x.md` conflict resolved `--ours` and committed (`:151-155`); `printf 'z\n' >> m.txt` uncommitted then committed (`:157-160`); `stamp HEAD HEAD` (`:162-163`); `stamp "$(git rev-parse --short main)" "$reviewed"` (`:165-166`); a staged `a.txt` resolution before commit, then committed (`:168-173`); `git rm -q k.txt` on main, kept by the loop (`:175-178`); `printf 'Commit: x\n'` (`:180-181`); `git commit-tree -p HEAD` side commit (`:183-185`). The mutant run (`$P/mut.out`) shows each guard's failure lands on its own message.

**Evidence:** `test/skills/review-fix-discipline.bats:125-188`, `$P/mut.out`

---

## Claim 20: `RUBRIC= bash "$blk" >/dev/null 2>&1 && fail "the block ran with RUBRIC unset"`

**Location:** `test/skills/review-fix-discipline.bats:186`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what the assertion sets up and what it can detect; does not affect any other outcome of the case.

The step sets `RUBRIC` to the empty string, not unset; `${RUBRIC:?}` treats both alike, so the outcome holds. But the assertion does not test the `${RUBRIC:?}` guard: with that line deleted the case still passes (`$P/mut.out`, `no-rubric-guard rc=0 ok 1`), because an empty path makes the `grep` fail and `case $REVIEWED in ''|...) exit 1` (`workflows/review-fix-loop.md:39`) refuses. Precise reading: "the block ran with RUBRIC empty", pinned by the empty-`REVIEWED` guard as much as by `:?`.

**Evidence:** `test/skills/review-fix-discipline.bats:186`, `workflows/review-fix-loop.md:35-39`, `$P/mut-no-rubric-guard.out`

---

## Claim 21: "An inherited GIT_DIR or global config would send the fixture's commits elsewhere." (comment above `pin_hermetic_git`)

**Location:** `test/skills/review-fix-discipline.bats:130`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `GIT_DIR`; global config is covered by `GIT_CONFIG_GLOBAL=/dev/null` in the helper but was not separately probed.

`unset $(git rev-parse --local-env-vars)` and `export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 ...` (`test/hooks/hermetic-git.bash:39-40`); the pinned run left an inherited `GIT_DIR` repo untouched (`$P/gitdir.out`).

**Evidence:** `test/hooks/hermetic-git.bash:34-42`, `$P/gitdir.out`

---

## Claim 22: The string pins in "an auto send-back with an unchanged code diff skips the cap decision" match the workflow text

**Location:** `test/skills/review-fix-discipline.bats:103-114`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the four `grep -qF` strings against the flattened file; does not establish that the pins would catch a reworded rule.

`ok 5 an auto send-back with an unchanged code diff skips the cap decision` (`$P/bats.out`); each pinned string appears verbatim at `workflows/review-fix-loop.md:30`, `:32`, `:47`.

**Evidence:** `test/skills/review-fix-discipline.bats:103-114`, `workflows/review-fix-loop.md:30-47`, `$P/bats.out`

---

## Claim 23: "The bash block under the send-back paragraph (up to the next heading), run as the loop runs it."

**Location:** `test/skills/review-fix-discipline.bats:116-123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers extraction of the 10-line block from the current file; "as the loop runs it" holds for `bash "$blk"` with `RUBRIC` set in a repo checkout, not for any other invocation.

`on && /^#/ { exit }` and `inb && /^\`\`\`$/ { exit }` (`:119-121`); the same awk produced a 10-line file in `$P/probe.out` (first line `10`), and the case runs it as `RUBRIC="$rub" bash "$blk"` (`:144`).

**Evidence:** `test/skills/review-fix-discipline.bats:116-123`, `test/skills/review-fix-discipline.bats:144`, `$P/probe.out`

---

## Claim 24: Counter-carry clause "… writes the cap decision before any further pass, unless the send-back exemption below applies." is consistent with § Iteration 4 cap-exceeded decision gate

**Location:** `workflows/review-fix-loop.md:30`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counter-carry rule and the § Iteration 4 trigger; does not resolve the ordering residue that the loop commits the merge (a code resolution included) before the block tells it whether a cap decision is due.

§ Iteration 4 triggers on `When iteration 3 ends without an exit condition met, the loop is paused at the cap. **No further fix work, re-review, or test run may proceed**` (`:88`). A sent-back branch exited iteration 3 cleanly, so that trigger does not fire; the cap decision reaches it only through the counter-carry rule (`:30`), whose obligation is "before any further pass", and the exemption removes only that obligation for the merge-or-gap pass. No sentence in § Iteration 4 contradicts the exemption.

**Evidence:** `workflows/review-fix-loop.md:24-47`, `workflows/review-fix-loop.md:86-89`

---

## Claim 25: Send-back paragraph references: `[auto send-back](../skills/dev-cycle/SKILL.md#7-collect)`, "a failure-pattern gap that `scripts/build-loop.sh --check` named", `[code-review Step 1](../skills/code-review/SKILL.md#step-1-determine-scope)`, "proceeds to Phase 2 of pr-prep"

**Location:** `workflows/review-fix-loop.md:32`, `workflows/review-fix-loop.md:47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that each target exists under that anchor/name and says what the paragraph relies on; does not render the links.

`### 7. Collect` (`skills/dev-cycle/SKILL.md:790`) holds `**Auto send-back** (no owner entry)` (`:807`). `--check` mode calls `check_line` (`scripts/build-loop.sh:2913-2919`), which prints `refuse $a: $br conflicts with the default branch` (`:1689`) and `refuse $a: ${#FP_GAPS[@]} failure-pattern gaps on $br` (`:1715`). `### Step 1: Determine scope` (`skills/code-review/SKILL.md:95`) defines the loop's rubric. Exit condition 1 reads `Proceed to Phase 2 of pr-prep.` (`workflows/review-fix-loop.md:65`); `### Phase 2: Packaging` (`workflows/pr-prep.md:297`).

**Evidence:** `skills/dev-cycle/SKILL.md:790-807`, `scripts/build-loop.sh:1689`, `scripts/build-loop.sh:1715`, `scripts/build-loop.sh:2913-2928`, `skills/code-review/SKILL.md:95-129`, `workflows/pr-prep.md:297`

---

## Claim 26a: "It exits 0 when, outside `docs/`, the committed tip is the reviewed tip plus what the default branch brought in and every conflict lay under `docs/`." (with the block comments `# the committed tip only:` / `# no merge or code edit pending`)

**Location:** `workflows/review-fix-loop.md:47`, `workflows/review-fix-loop.md:36-37`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the condition as sufficient for exit 0 in all exempt-shaped scratch scenarios and names three extra refusals; does not establish rename/copy-conflict edge cases or behavior with `main` not named `main`.

Exempt cases exit 0: realistic rubric with 8-char `Commit:` and `Loop closed at` lines and header lines (S1), docs gap fix after main moved code without a merge (S2), clean merge of main (S3), main moving again after that merge (S4), docs-only conflict resolved and committed (S5), untracked file under `docs/` (S10), a `Loop closed at` line with a trailing parenthetical (S20), full-sha vs short-sha lines (S21), run from a subdirectory (scenario 23) — all in `$P/probe.out`. As an "exactly when" it is loose: the block also exits 1 with no code change (a) for any untracked file outside `docs/` — S9 `untracked file outside docs/ (no code change)` got 1, because `git status --porcelain -- ':(top)' ':(top,exclude)docs/'` (`:37`) lists untracked files, so "code edit pending" includes stray non-code files; (b) when the rubric holds two `Loop closed at` lines (S18), since the multi-line `REVIEWED` matches `*[!0-9a-f]*` (`:39`); (c) when the rubric's `Commit:` and `Loop closed at` shas differ. All three fail closed. On (b)/(c): scanning the 53 closed rubrics in `docs/reviews/`, 48 have equal shas, 4 differ (e.g. `code-review-rubric-2026-10-04-feat-build-loop-u0a.md`: `Commit: 497c8cb5`, `Loop closed at ac96cf12`) and 1 has two identical `Loop closed at` lines (`code-review-rubric-2026-10-15-q096-exit-scan-insteadof-target.md`) (paraphrased — no quote available because the figures come from a loop over 53 files, run inline in this session). Precise version: "exits 0 only when …; it also refuses an untracked file outside `docs/` and a rubric whose two marker lines do not name one commit once."

**Evidence:** `workflows/review-fix-loop.md:35-47`, `$P/probe.out`, `$P/probe.sh`, `docs/reviews/code-review-rubric-2026-10-04-feat-build-loop-u0a.md:1-2`, `docs/reviews/code-review-rubric-2026-10-15-q096-exit-scan-insteadof-target.md:1-3`

---

## Claim 26b: Every other case exits non-zero ("Any other exit, a missing `Loop closed at` line's included, means the cap decision comes first"; `# a sha, never a ref such as HEAD`)

**Location:** `workflows/review-fix-loop.md:39`, `workflows/review-fix-loop.md:47`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the 14 refusal scenarios run (pending merge, committed/uncommitted code edit, reverted reviewed code, code conflict, modify/delete, `merge -s ours`, HEAD-named lines, mismatched `Commit:`, missing line, duplicate line, non-ancestor, code file moved under `docs/`, new code file, unset `RUBRIC`); does not establish refusal for every conceivable input.

`$P/probe.out` S6–S9, S11–S19, scenarios 22, 24, 25: every one `ok ... want=1 got=1` (or `rc=1`). The case guard `case $REVIEWED in ''|*[!0-9a-f]*) exit 1 ;; esac` (`:39`) refused `HEAD` (S15).

**Evidence:** `workflows/review-fix-loop.md:35-45`, `$P/probe.out`

---

## Claim 27: Commit 20624360 body ("The block refuses a pending merge or code edit, a Loop closed at value that is not a sha matching the rubric Commit: line, and an unset RUBRIC; it reads the rubric with grep and cut. The run case now pins git with pin_hermetic_git and checks twelve outcomes … The previous commit body said 89 code lines; step 1a counted 81 then." / "Size: 108 code lines against main")

**Location:** commit `20624360` message body
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers each sentence and both counts with pr-prep step 1a's command; does not cover the Notes line's scope judgment.

Step 1a's command `git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' | awk '{ n += $1 + $2 } END { print n+0 }'` (`workflows/pr-prep.md:91`) gives `20624360 108` and `2e41610f 81` (numstat: `89 0 test/skills/review-fix-discipline.bats`, `18 1 workflows/review-fix-loop.md`). Behaviors per Claims 1, 16, 19.

**Evidence:** `workflows/pr-prep.md:88-92`, `workflows/review-fix-loop.md:35-44`, `test/skills/review-fix-discipline.bats:125-188`

---

## Claim 28a: Commit 2e41610f "Size: 89 code lines against main"

**Location:** commit `2e41610f` message body
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the count with step 1a's command at 2e41610f; already a tracked open record row (C11) and corrected in 20624360's body.

Step 1a's command (`workflows/pr-prep.md:91`) at 2e41610f prints `81`, not 89.

**Evidence:** `workflows/pr-prep.md:91`, rubric C11 (`docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:48`)

---

## Claim 28b: Commit 2e41610f "The one-line merge-tree command … failed a gap fix that did not merge main"

**Location:** commit `2e41610f` message body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers 91cea010's command; same as open rubric row C12.

The 91cea010 command was `git diff --quiet "$(git merge-tree --write-tree refs/heads/main REVIEWED)" HEAD -- ...` (commit 91cea010 `workflows/review-fix-loop.md:32`); it fails a no-merge gap fix only once main moved code (the `main-not-mergebase` mutant fails the case at `fail "docs-only gap fix without a merge: exit $rc, want 0"`, a scenario where main moved `m.txt`, `$P/mut.out`). Needs "once main moved code".

**Evidence:** commit 91cea010 `workflows/review-fix-loop.md:32`, `$P/mut.out`

---

## Claim 28c: Commit 2e41610f "The block reads REVIEWED from the rubric, requires it to be an ancestor of HEAD, merges it with the main commit HEAD holds, and lets only conflicts under docs/ through. The bats case runs the block."

**Location:** commit `2e41610f` message body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the block as it stood at 2e41610f; superseded in part by 20624360.

`REVIEWED=$(sed -n 's/^Loop closed at //p' "$RUBRIC"); git merge-base --is-ancestor "$REVIEWED" HEAD || exit 1`, `out=$(git merge-tree --write-tree --name-only --no-messages "$(git merge-base HEAD refs/heads/main)" "$REVIEWED")`, `printf '%s\n' "$out" | sed 1d | grep -qv -e '^docs/' -e '^$' && exit 1` (commit 2e41610f, `workflows/review-fix-loop.md` block).

**Evidence:** commit 2e41610f `workflows/review-fix-loop.md:34-39`

---

## Claim 29a: Commit 91cea010 "is not a counted iteration when a merge-tree diff outside docs/ against the last reviewed tip exits 0"

**Location:** commit `91cea010` message body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the commit message against its own command; open rubric row C8.

The diff was against `REVIEWED` merged with `refs/heads/main` (commit 91cea010 `workflows/review-fix-loop.md:32`, quoted in Claim 28b), not against the reviewed tip itself.

**Evidence:** commit 91cea010 `workflows/review-fix-loop.md:32`

---

## Claim 29b: Commit 91cea010 "Pinned in review-fix-discipline.bats."; commits 8e19e840 "Iteration 1 of 3 … No red; 5 amber." and 8283fe95 "Iteration 2 of 3, --loop-pass, fact-check k=1, range 91cea010..2e41610f. No red; 4 amber (A6-A9)."

**Location:** commit messages `91cea010`, `8e19e840`, `8283fe95`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the commit stats and the rubric rows they count; does not re-run passes 1 and 2.

`git show 91cea010 --stat` lists `test/skills/review-fix-discipline.bats | 11 +++++`. The rubric holds A1–A5 (pass 1) and A6–A9 (pass 2), no 🔴 (`No red findings.`), and its scope reads `pass 2 \`91cea010..2e41610f\` (\`--loop-pass\`, k=1)` (`docs/reviews/code-review-rubric-...md:5`, `:13`, `:21-30`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:5-30`

---

## Claim 30: Research "Pins: two cases … one that runs the block (twelve outcomes, under the repo's `pin_hermetic_git` helper)"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the count and the helper call; mutant part is Claim 13.

Two new `@test` blocks (bats `:103`, `:125`); twelve outcome checks (`:149-186`, counted in Claim 3); `pin_hermetic_git` at `:131`; both pass (`$P/bats.out`, ok 5 and ok 6).

**Evidence:** `test/skills/review-fix-discipline.bats:103-188`, `$P/bats.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 28a** (commit `2e41610f` body): `Size: 89` — step 1a's count was 81. Already open as rubric C11 and corrected in 20624360's body; record finding on an unmerged message.

### Stale
- None.

### Mostly Accurate
- **Claim 3** (`docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:71`): "each guard line's removal fails it" — true for the six named lines and the merge-base line; deleting `${RUBRIC:?}` does not fail the run case.
- **Claim 20** (`test/skills/review-fix-discipline.bats:186`): the case sets `RUBRIC` empty, not unset, and the empty-`REVIEWED` guard catches it with or without `${RUBRIC:?}`.
- **Claim 26a** (`workflows/review-fix-loop.md:47`, `:37`): the "exits 0 when" condition is also refused for an untracked file outside `docs/` and for a rubric whose marker lines do not name one commit once (5 of 53 closed rubrics in `docs/reviews/`); all fail closed (cap decision), none passes wrongly.
- **Claim 28b** (commit `2e41610f`): "failed a gap fix that did not merge main" needs "once main moved code" (rubric C12).
- **Claim 29a** (commit `91cea010`): diff was against `REVIEWED` merged with main, not the reviewed tip (rubric C8).

### Unverifiable
- None.

---

## Goal-Alignment Note

- **Success criterion (restated verbatim):** "a report saved to docs/reviews/code-fact-check-report-auto-send-back-final-r2.md in the worktree, structured per the code-fact-check skill, with a `Commit: 20624360` line at the top."
- **Answered:** All six focus areas of the brief. The 10-line block was extracted from the workflow file and executed in 25 scratch scenarios (both exempt cases, a realistic short-sha rubric, 14 refusals) plus 9 mutants of the run case; the bats suite passes 7/7; the references, counter-carry consistency, research doc lines, commit messages (Size lines recomputed with step 1a's command) and rubric statuses were checked. No claim is refuted in a way that lets the block pass wrongly; every deviation found fails closed.
- **Out of scope:** Hostile-author cases (S1); agent report files under `docs/reviews/`; quality or design of the exemption.
- **Escalate:** Nothing blocking. Worth the orchestrator's synthesis: Claim 26a's two fail-closed refusals (an untracked file outside `docs/`; real rubrics whose `Commit:` and `Loop closed at` lines differ, 5 of 53 historic closed rubrics) would send an otherwise-qualifying send-back to the cap decision; and the rubric's Confirmed Good "each guard line" wording (Claim 3).
- **Questions/Decisions:** None.
