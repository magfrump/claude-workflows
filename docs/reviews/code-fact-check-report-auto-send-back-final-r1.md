Commit: 20624360

# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-01-auto-send-back-skips-cap-gate`)
**Scope:** full branch `git diff main...HEAD` on `fix/auto-send-back-skips-cap-gate` (final confirming pass, replicate r1): `workflows/review-fix-loop.md`, `test/skills/review-fix-discipline.bats`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md`, the loop's rubric `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md` (as a record), and the five commit messages in `git log main..HEAD`. Other agent reports under `docs/reviews/` are out of scope.
**Checked:** 2026-12-01 (probes ran 2026-12-02T06:37Z to 06:41Z UTC)
**Commit:** 20624360
**Replication:** k=3
**Total claims checked:** 32
**Summary:** 27 verified, 4 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Execution provenance. All executed claims ran in the sandbox with git 2.39.5, bats, and the scratch directory `S=/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/fc3r1`. The brief allows no writes in the worktree except this report, so captured output lives in `$S`, not in `docs/reviews/execution-logs/`:

| Run | Command | cwd | Exit | UTC | Output |
|---|---|---|---|---|---|
| E1 | `timeout 300 bats test/skills/review-fix-discipline.bats` | worktree | 0 | 06:37:04 | `$S/bats.txt` |
| E2 | `timeout 120 bash probe.sh` (extracts the block with the test's own awk, then runs 21 scenarios in a scratch repo) | `$S` | 0 | 06:39:11 | `$S/probe-out.txt`; script `$S/probe.sh` |
| E3 | `timeout 500 bash mutants.sh` (mirror tree, one guard line deleted per mutant, `bats -f 'send-back block'`) | `$S` | 0 | 06:39:31 | `$S/mutants-out.txt`, per-mutant `$S/mut.AF4wtQ/M*/out.txt`; script `$S/mutants.sh` |
| E4 | `GIT_DIR=$T/victim/.git timeout 200 bats -f 'send-back block' test/skills/review-fix-discipline.bats` | worktree | 0 | 06:39:52 | `$S/gitdir.*/out.txt` (victim before/after printed to the console: same HEAD `01baee32…`, same branch `refs/heads/only`, 1 commit) |
| E5 | `timeout 60 scripts/confine-tests.sh --probe`; `timeout 120 scripts/hermeticity-lint --root .` | worktree | 3; 0 | 06:39:56 | `$S/confine.txt`; `$S/lint.txt` |
| E6 | 91cea010's one-line command in a scratch repo (docs edit, code edit, conflicting tip) | `$S/orig.*/r` | 0 | ~06:40 | `$S/orig.*/out.txt` |
| E7 | `git diff --numstat main...<c> -- ':(top)' ':(top,exclude)docs/' \| awk …` for 91cea010, 2e41610f, 20624360 | worktree | 0 | ~06:38 | console: 13, 81, 108 |
| E8 | `RUBRIC= bash ./block.sh` | `$S/probe.*` | 1 | ~06:41 | console: `./block.sh: line 1: RUBRIC: set RUBRIC to the loop rubric path` |

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 32 lines) was read first. The closest logged patterns are miscounted test tallies in commit messages (lines 28, 30); the "7/7 pass" and "twelve outcomes" claims were checked against them and do not match those patterns (both counts hold).

---

## Claim 1: Rubric Status cells: A1–A9 and C1–C3, C5–C7, C13–C21 "Fixed in the iteration-1/2 fix commit (…)"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:20-49`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each named remedy is present at 20624360 in the file the row cites; does not establish that the remedies are sufficient (claims 24, 25 and the critics cover that).
**Legibility-target:** for-orchestrator-synthesis

Each fix is in the tree. A1 (path filter): `workflows/review-fix-loop.md:43` `printf '%s\n' "$out" | tail -n +2 | grep -qv -e '^docs/' -e '^$' && exit 1`. A2 (merge base): `:42` `"$(git merge-base HEAD refs/heads/main)" "$REVIEWED"`. A3 (rubric-read, ancestor): `:38` `REVIEWED=$(grep '^Loop closed at ' "$RUBRIC" | cut -d' ' -f4)` and `:41` `git merge-base --is-ancestor "$REVIEWED" HEAD || exit 1`. A4/C18: `:47` `writes \`Cap-exempt: <REVIEWED sha>\` in the body of its next commit`. A5/C13: `:32` `a failure-pattern gap that \`scripts/build-loop.sh --check\` named`. A6: `:36-37` (MERGE_HEAD and `git status --porcelain` guards). A7: `:39-40` (hex-only `case`, `Commit:` match). A8/C19: `test/skills/review-fix-discipline.bats:131` `pin_hermetic_git` and `:132` `rub="$repo/docs/reviews/rubric.md"`. A9: the Confirmed Good rows now name "The send-back block exits non-zero for …" (rubric `:76`). C1: `:32` `([auto send-back](../skills/dev-cycle/SKILL.md#7-collect))`. C5: `:32` `RUBRIC\` set to the loop's rubric ([code-review Step 1](…))`. C7: research doc `:32` `S4 (mechanical steps in tested scripts)`. C14: bats `:182` `# An empty commit with HEAD's tree that no branch holds`. C15: `:35` `: "${RUBRIC:?…}"`. C16: `:30` `unless the send-back exemption below applies.` C17: `:38` uses `grep`/`cut`. C20: bats `:118` `on && /^#/ { exit }`. C6, C21: research doc Residual risk `:73`, `:75`.

**Evidence:** `workflows/review-fix-loop.md:30-47`, `test/skills/review-fix-discipline.bats:116-188`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:32,70-76`

---

## Claim 2: Confirmed Good row 1: "The send-back block exits non-zero for a code edit, … and an unset `RUBRIC`" — "(twelve outcomes; each guard line's removal fails it)"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:76`
**Type:** Behavioral / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the twelve outcomes and the deletion of each of the seven guards/forms the research doc enumerates; does not hold for the `${RUBRIC:?}` line, whose deletion the run case does not detect.
**Legibility-target:** for-author

The twelve outcomes hold (E1 pass; E2 reproduces each shape). The mutant run E3 shows six guard deletions and the merge-base swap each fail the run case, but deleting line 35 does not: `$S/mutants-out.txt` reads `M35-rubric-unset-guard rc=0 ok 1 the send-back block exits 0 only for an unchanged code diff`. With the guard gone and `RUBRIC` empty, `grep '^Loop closed at ' ""` fails, `REVIEWED` is empty, and `:39` `case $REVIEWED in ''|*[!0-9a-f]*) exit 1 ;; esac` still exits 1 (paraphrased — no quote available because this is the inferred mechanism of a mutant's exit, not a line in the file). Precise version: "each guard line's removal but the `RUBRIC` check's fails it; an unset `RUBRIC` still exits non-zero through the sha check."

**Evidence:** `workflows/review-fix-loop.md:35,38-39`, `test/skills/review-fix-discipline.bats:186`; `$S/mutants-out.txt`, `$S/mut.AF4wtQ/M35-rubric-unset-guard/out.txt` (E3)

---

## Claim 3: Confirmed Good row 2: "The run case cannot reach an inherited `GIT_DIR` repository"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:77`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `GIT_DIR` inherited from the caller's environment; does not establish isolation from other `GIT_*` variables beyond what `git rev-parse --local-env-vars` lists.
**Legibility-target:** for-orchestrator-synthesis

E4 ran the run case with `GIT_DIR` pointing at a one-commit victim repo: bats `ok 1`, and the victim printed `before: 01baee32… refs/heads/only 1` / `after: 01baee32… refs/heads/only 1`. The helper unsets the variables: `test/hooks/hermetic-git.bash` `unset $(git rev-parse --local-env-vars)`, called at `test/skills/review-fix-discipline.bats:131` before the first git command at `:133` `git init -q -b main "$repo"`.

**Evidence:** `test/hooks/hermetic-git.bash:35-42`, `test/skills/review-fix-discipline.bats:129-133`; `$S/gitdir.*/out.txt` (E4)

---

## Claim 4: Open rows C4, C8, C9, C11, C12 still describe the branch

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:56,60,61,63,64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the facts behind each open row still hold at 20624360; does not judge whether they should stay open.
**Legibility-target:** for-orchestrator-synthesis

C4: `workflows/review-fix-loop.md:42` still hardcodes `refs/heads/main`. C8, C11, C12 concern unmerged commit messages that were not rewritten (claims 27, 28a, 28b). C9: `git merge-tree --write-tree` is still used at `:42`.

**Evidence:** `workflows/review-fix-loop.md:42`; `git log main..HEAD`

---

## Claim 5: "Failure-pattern grep: `rg -n "counter|cap gate|cap-gate|send-back|carr" docs/failure-patterns.md` — no entry about a review-loop counter or a send-back; the hits (`guard-misses-subject`, `delimiter-handling`, FP-139) are unrelated."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hit list of that exact command on the worktree; does not establish no related entry exists under other words.
**Legibility-target:** for-orchestrator-synthesis

The command (cwd worktree, exit 0, ~06:38Z, console) returned exactly three lines: `61:| 17 | \`guard-misses-subject\` | the check was real but keyed on something the subject did not carry |`, `76:| 4 | \`delimiter-handling\` | …carried two meanings |`, `281:- **FP-139** 2026-09-03 symptom:base-egress-carried-telemetry-hosts…`. None is about a review counter or send-back.

**Evidence:** `docs/failure-patterns.md:61,76,281`

---

## Claim 6: "Failure-pattern skip: the fix(...) commits correct this branch's own unmerged rule inside its review loop; no defect reached the default branch"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two `fix(...)` commits on the branch; does not judge whether an FP entry would be useful anyway.
**Legibility-target:** for-orchestrator-synthesis

`git log --oneline main..HEAD --grep='^fix'` lists `20624360 fix(review-fix-loop): send-back block runs on the committed tip only (A6-A9)` and `2e41610f fix(review-fix-loop): make the send-back check a tested block (A1-A5)`; both change only the paragraph 91cea010 added on this branch (paraphrased — no quote available because the claim is about the commits' diffs as a whole, checked with `git diff main...HEAD --stat`).

**Evidence:** `git log main..HEAD`; `workflows/review-fix-loop.md:30-47`

---

## Claim 7: "What I read" bullets (counter rule wording, pr-prep step 3e links without restating, dev-cycle step 7, the fix-discipline research doc's last "For the dev cycle" bullet, code-review Step 1, constraints H2/S3/S4/S8)

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:10-17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cited text's presence and gist; does not establish the gap-remedy taxonomy beyond the four loop-fixable gaps dev-cycle step 7 lists.
**Legibility-target:** for-orchestrator-synthesis

Counter rule: `workflows/review-fix-loop.md:30` "a pass after merging the default branch continues the branch's count" and "writes the [cap decision](…) before any further pass". pr-prep 3e: `workflows/pr-prep.md:277` "…are owned by [review-fix-loop.md § Hard cap](review-fix-loop.md#hard-cap-3-iterations)" with no counter-carry text. Dev-cycle: `skills/dev-cycle/SKILL.md:807-810` "A ready branch refused below for a conflict with the default branch (`conflicts with the default branch`), or for failure-pattern gaps … every one of which the loop can fix, goes straight back to its loop". Discipline doc `:56` "**The counter carry reaches auto send-backs.** … in an away-mode loop that gate can file an owner question". Step 1: `skills/code-review/SKILL.md` "it adds `Loop closed at <reviewed HEAD sha>` under the rubric's `Commit:` line". Constraints: `docs/constraints.md:6` H2 "fails closed", `:17` S3 "one source of truth per rule", `:18` S4 "Put mechanical steps in tested scripts", `:22` S8 "Keep units small".

**Evidence:** `workflows/review-fix-loop.md:30`, `workflows/pr-prep.md:277`, `skills/dev-cycle/SKILL.md:807-821`, `docs/working/research-2026-12-01-review-fix-discipline.md:56`, `skills/code-review/SKILL.md:95-129`, `docs/constraints.md:6,17,18,22`

---

## Claim 8: Candidate 1 probe: "clean merge plus a `docs/` edit exits 0; a code edit exits 1; a reviewed tip that conflicts with main exits 128"; "Needs git 2.38+; the sandbox has 2.39.5"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:23,28`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 91cea010's one-line command on git 2.39.5; the 2.38 minimum for `merge-tree --write-tree` rests on the git release history, not on a run with an older git.
**Legibility-target:** for-orchestrator-synthesis

E6 printed `docs edit, clean exit=0`, `code edit exit=1`, `reviewed tip conflicts with main exit=128` for the command at 91cea010 (`git diff --quiet "$(git merge-tree --write-tree refs/heads/main REVIEWED)" HEAD -- ':(top)' ':(top,exclude)docs/'`). `git --version` printed `git version 2.39.5`.

**Evidence:** `git show 91cea010:workflows/review-fix-loop.md` line 32; `$S/orig.*/out.txt` (E6)

---

## Claim 9: Review iteration 1 account (A1–A5), including "Probed: a modify/delete conflict the loop kept would pass a check that read only the tree (exit 0), so the path filter … is the guard"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:27-32`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each A-item's remedy at HEAD and the modify/delete probe; does not re-establish the pass-1 findings themselves (other agents' reports are out of scope).
**Legibility-target:** for-orchestrator-synthesis

Remedies are in the block (claim 1). E3's path-filter mutant failed at the modify/delete step: `$S/mut.AF4wtQ/M43-path-filter/out.txt` shows `fail "a modify/delete conflict kept by the loop exited 0"' failed`, so without `:43` that case exits 0. The scope-out of `scripts/build-loop.sh` matches the brief at 47cabb98: "`scripts/build-loop.sh` and other gate code: no gate change is needed."

**Evidence:** `workflows/review-fix-loop.md:36-44`; `git show 47cabb98:docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md`; `$S/mut.AF4wtQ/M43-path-filter/out.txt` (E3)

---

## Claim 10: "Pins: two cases … (twelve outcomes, under the repo's `pin_hermetic_git` helper). Mutants checked after iteration 2: deleting any one guard line of the block (merge in progress, pending edits, a non-sha, the `Commit:` match, the ancestor check, the path filter), or using `refs/heads/main` for the merge base, fails the run case."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exactly the six listed guards plus the merge-base form; the list leaves out the `${RUBRIC:?}` line, whose deletion survives (claim 2), so the claim is accurate as enumerated.
**Legibility-target:** for-orchestrator-synthesis

E3: control `M0-control rc=0`; `M36-merge-head rc=1`, `M37-status rc=1`, `M39-case-sha rc=1`, `M40-commit-match rc=1`, `M41-ancestor rc=1`, `M43-path-filter rc=1`, `M42-main-not-mergebase rc=1` (that mutant's line 42 read `out=$(git merge-tree --write-tree --name-only --no-messages refs/heads/main "$REVIEWED")`). Twelve outcomes: the run case has eleven `check;` assertions plus the `RUBRIC=` line (`test/skills/review-fix-discipline.bats:149-186`).

**Evidence:** `test/skills/review-fix-discipline.bats:125-188`; `$S/mutants-out.txt` (E3)

---

## Claim 11: "The block reads the rubric with `grep` and `cut`, not `sed -n`, which the sandbox allowlist no longer carries (`guides/sandbox-tool-map.md`)."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:40`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the block and the guide; the run case itself still uses `sed -n` at bats `:161`, which the claim does not mention and which runs under bats, not the loop.
**Legibility-target:** for-orchestrator-synthesis

`workflows/review-fix-loop.md:38` uses `grep … | cut -d' ' -f4`; `guides/sandbox-tool-map.md:35` "`sed` removed from allowlist (scripting surface)" and `:76` `deny-prefix: sed -n`.

**Evidence:** `workflows/review-fix-loop.md:38`, `guides/sandbox-tool-map.md:35,76`

---

## Claim 12: Review iteration 2 account (A6, A8, A9, "Also") including "Checked: run with `GIT_DIR` at a scratch repo, that repo kept its one commit and its HEAD"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:44,46-48`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated change at HEAD and the GIT_DIR check (re-run as E4); does not cover A7 (claim 13).
**Legibility-target:** for-orchestrator-synthesis

A6: `:36` `git rev-parse -q --verify MERGE_HEAD >/dev/null && exit 1` and `:37` the `git status --porcelain` check; paragraph `:47` "The loop runs it after committing the merge or the fix, then runs its tests (a code fix after a failed test means the cap decision)". A8: E4 (claim 3). "Also": `RUBRIC` unset stops the block (E8 printed `RUBRIC: set RUBRIC to the loop rubric path`, exit 1); `:30` points at the exemption; `:47` record line; `:32` names `scripts/build-loop.sh --check`.

**Evidence:** `workflows/review-fix-loop.md:30-47`; E4, E8

---

## Claim 13: A7: "The block now requires a hex sha that resolves to the same commit as the rubric's `Commit:` line; the final clean pass writes both from the HEAD it reviewed (code-review Step 1). Left: a later sha written into both lines"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:45`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the block's check and Step 1's instruction; does not establish that every historical rubric obeys it (one, `code-review-rubric-2026-10-13-feat-build-loop-u4b1.md`, has `Commit: c67ffd62` / `Loop closed at 6c22e5d3`, which the block refuses, so that drift fails closed).
**Legibility-target:** for-orchestrator-synthesis

`workflows/review-fix-loop.md:39-40` `case $REVIEWED in ''|*[!0-9a-f]*) exit 1 ;; esac` and `[ "$(git rev-parse -q --verify "$REVIEWED^{commit}")" = "$(git rev-parse -q --verify "$STAMP^{commit}")" ] || exit 1`. Step 1: "when it is clean, it adds `Loop closed at <reviewed HEAD sha>` under the rubric's `Commit:` line. Each pass rewrites the rubric's `Commit:` line to the HEAD it reviewed" (`skills/code-review/SKILL.md:126-129`). E2 with a realistic rubric (`Commit:` and `Loop closed at` both short shas, a `Fact-check runs:` line and the heading below) exited 0 on the unchanged tip; mismatched lines, uppercase hex, backticks, two `Loop closed at` lines and CRLF each exited 1. The "later sha in both" remainder follows from the ancestor check accepting any ancestor (paraphrased — no quote available because it is an inference from `:41` and `:44`, not a separate run).

**Evidence:** `workflows/review-fix-loop.md:38-41`, `skills/code-review/SKILL.md:126-129`, `skills/code-review/references/rubric.md:20-26`; `$S/probe-out.txt` (E2)

---

## Claim 14: Residual risk bullets (semantic break with tests and gate still running; post-cap `docs/` bounded by "the merge gate's self-merge path floor"; checkout config needs a hostile author; self-administered `Cap-exempt:`; later sha in both lines)

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:72-76`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that each named mechanism exists; does not establish that the self-merge floor walk (`srules`) applies to this brief's `Policy: review` route, which is the brief's own policy, not the general case the bullet describes.
**Legibility-target:** for-orchestrator-synthesis

Dev-cycle runs `--check BRIEF --expect TIP` on a ready branch (`skills/dev-cycle/SKILL.md` step 7, "- **ready**, review: `--check BRIEF --expect TIP`"). The floor exists: `scripts/build-loop.sh:1498` "a self-merge brief's floor walk (srules)". No script recomputes `Cap-exempt:` (`rg -n 'Cap-exempt' scripts/` returns nothing; paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `skills/dev-cycle/SKILL.md:862`, `scripts/build-loop.sh:1409,1484,1498`

---

## Claim 15: "`bats test/skills/review-fix-discipline.bats`: 7/7 pass"; "`scripts/confine-tests.sh --probe`: exit 3, first line 'confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.'"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:80-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the suite at 20624360 and the probe in this sandbox; does not cover `scripts/run-tests.sh` (the brief's named fallback) or the health check, which the doc does not claim to have run.
**Legibility-target:** for-orchestrator-synthesis

E1: `1..7` and seven `ok` lines, exit 0. E5: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`; hermeticity lint exit 0, `159 test file(s) checked, no unstubbed network spawns.`

**Evidence:** `$S/bats.txt` (E1), `$S/confine.txt`, `$S/lint.txt` (E5)

---

## Claim 16: "Not edited here (the one-decision-entries branch owns the skill)."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's out-of-scope line and the branch's existence; does not establish what that branch changes.
**Legibility-target:** for-orchestrator-synthesis

The brief at 47cabb98: "`skills/dev-cycle/SKILL.md`: the In flight one-decision-entries branch changes it." `git branch -a` lists `feat/dev-cycle-one-decision-entries`. `git diff --stat main...HEAD` lists no `skills/` file.

**Evidence:** `git show 47cabb98:docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md`

---

## Claim 17: The text-pin case's four strings and fail messages ("has no send-back exemption", "does not point at the send-back exemption", "does not record the exempt pass in a Cap-exempt line", "does not send every other send-back to the cap decision")

**Location:** `test/skills/review-fix-discipline.bats:103-114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each pinned string occurs in the flattened workflow and that each message names what its string pins; does not establish the pins cover the block (the run case does that).
**Legibility-target:** for-orchestrator-synthesis

E1 `ok 5 an auto send-back with an unchanged code diff skips the cap decision`. The strings are at `workflows/review-fix-loop.md:32` "A send-back with an unchanged code diff needs no cap decision.", `:30` "before any further pass, unless the send-back exemption below applies.", `:47` "writes `Cap-exempt: <REVIEWED sha>` in the body of its next commit" and "Any other exit, a missing `Loop closed at` line's included, means the cap decision comes first."

**Evidence:** `workflows/review-fix-loop.md:30,32,47`; `$S/bats.txt` (E1)

---

## Claim 18: "# The bash block under the send-back paragraph (up to the next heading), run as the loop runs it."

**Location:** `test/skills/review-fix-discipline.bats:116-123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers extraction of the 10-line block from the current file; "run as the loop runs it" means `bash` with `RUBRIC` set, as the paragraph says, not the loop's actual environment.
**Legibility-target:** for-orchestrator-synthesis

The awk stops at a heading (`on && /^#/ { exit }`) or the closing fence (`inb && /^```$/ { exit }`); E2's copy of it printed `block lines: 10`, matching `workflows/review-fix-loop.md:35-44`. `check()` runs `RUBRIC="$rub" bash "$blk"` (bats `:144`), matching `:32` "run with `bash` and `RUBRIC` set".

**Evidence:** `test/skills/review-fix-discipline.bats:117-123,144`; `$S/probe-out.txt` (E2)

---

## Claim 19a: Run-case fail messages for the eleven `check` assertions match what each step sets up

**Location:** `test/skills/review-fix-discipline.bats:146-185`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the eleven `check;` assertions; each mutant failed at the message for its own scenario; the `RUBRIC=` assertion is claim 19b.
**Legibility-target:** for-orchestrator-synthesis

E3's failing mutants each stopped on the matching message: MERGE_HEAD guard → `a staged code resolution before the merge commit exited 0`; status guard → `an uncommitted code edit exited 0`; `case` → `a Loop closed at line naming HEAD exited 0`; `Commit:` match → `a Commit: line naming another commit than Loop closed at exited 0`; ancestor → `a REVIEWED that is not an ancestor of HEAD exited 0`; path filter → `a modify/delete conflict kept by the loop exited 0`; merge-base swap → `docs-only gap fix without a merge: exit 1, want 0`. The two exempt steps (gap fix after main moved code, `:147-149`; docs-only conflict, `:151-155`) and the code-edit, code-conflict and missing-line steps also match their setup lines as read (paraphrased — no quote available because the matching spans 40 lines of fixture steps; each was traced and E2 reproduced the same shapes with its own fixture).

**Evidence:** `test/skills/review-fix-discipline.bats:146-185`; `$S/mut.AF4wtQ/M*/out.txt` (E3), `$S/probe-out.txt` (E2)

---

## Claim 19b: `RUBRIC= bash "$blk" … && fail "the block ran with RUBRIC unset"`

**Location:** `test/skills/review-fix-discipline.bats:186`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the assertion detects; the block does stop on line 35 today (E8), but the assertion passes with that line deleted, so it pins a non-zero exit, not the guard.
**Legibility-target:** for-author

E8: `RUBRIC= bash ./block.sh` → `RUBRIC: set RUBRIC to the loop rubric path`, exit 1. E3: `M35-rubric-unset-guard rc=0 ok 1` — the case passes with `:35` removed, because `:39`'s `case` exits 1 on the empty `REVIEWED`. The message would never fire for a block that "ran" past line 35; precise version: "the block exited 0 with RUBRIC unset".

**Evidence:** `workflows/review-fix-loop.md:35,39`, `test/skills/review-fix-discipline.bats:186`; E3, E8

---

## Claim 20: "# An inherited GIT_DIR or global config would send the fixture's commits elsewhere." followed by `pin_hermetic_git`

**Location:** `test/skills/review-fix-discipline.bats:130-131`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GIT_DIR (E4) and the helper's global/system config pins as read; global-config redirection was not separately executed.
**Legibility-target:** for-orchestrator-synthesis

See claim 3 (E4). The helper also sets `export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1` (`test/hooks/hermetic-git.bash:40`). The helper's header says "Load it from a suite in test/hooks/"; this suite loads it as `load ../hooks/hermetic-git` from `test/skills/`, which works (E1 passes).

**Evidence:** `test/hooks/hermetic-git.bash:1-42`, `test/skills/review-fix-discipline.bats:17,130-131`; E1, E4

---

## Claim 21: "# An empty commit with HEAD's tree that no branch holds: same code, not an ancestor."

**Location:** `test/skills/review-fix-discipline.bats:182-185`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture commit and that only the ancestor guard rejects it (E3's ancestor mutant fails here); does not cover other unreachable shas.
**Legibility-target:** for-orchestrator-synthesis

`side=$(git commit-tree -p HEAD -m side "$(git rev-parse 'HEAD^{tree}')")` creates a child of HEAD with HEAD's tree and no ref. E3 `M41-ancestor` failed with `a REVIEWED that is not an ancestor of HEAD exited 0`.

**Evidence:** `test/skills/review-fix-discipline.bats:182-185`; `$S/mut.AF4wtQ/M41-ancestor/out.txt` (E3)

---

## Claim 22: Counter-carry clause "…before any further pass, unless the send-back exemption below applies" is consistent with § Iteration 4 cap-exceeded decision gate

**Location:** `workflows/review-fix-loop.md:30`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the hard-cap section `:24-49` and the gate section `:86-115`; does not establish how `scripts/build-loop.sh`'s loop prompt (`:2257`, "re-run pr-prep's review-fix loop") counts the pass, since no script reads the counter.
**Legibility-target:** for-orchestrator-synthesis

The gate governs iteration 4: `:88` "When iteration 3 ends without an exit condition met, the loop is paused at the cap. **No further fix work, re-review, or test run may proceed** until a written decision is recorded". The exemption makes the pass "not a counted iteration" (`:32`), so it is not iteration 4 and its test run does not conflict with `:88`; a failed test that needs a code fix sends it back to the gate (`:47` "a code fix after a failed test means the cap decision"). Nothing in `:86-115` mentions send-backs, so the clause adds no contradiction (paraphrased — no quote available because the claim covers absence of conflicting text across the section).

**Evidence:** `workflows/review-fix-loop.md:24-49,86-115`

---

## Claim 23: Paragraph references: "[auto send-back](../skills/dev-cycle/SKILL.md#7-collect)", "a conflict with the default branch or a failure-pattern gap that `scripts/build-loop.sh --check` named", "[code-review Step 1](../skills/code-review/SKILL.md#step-1-determine-scope)", "proceeds to Phase 2 of pr-prep"

**Location:** `workflows/review-fix-loop.md:32,47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the targets' existence and wording; anchors were derived from headings by GitHub's slug rule, not rendered.
**Legibility-target:** for-orchestrator-synthesis

`skills/dev-cycle/SKILL.md:790` `### 7. Collect` (slug `7-collect`); its `:807` "**Auto send-back** (no owner entry)". `skills/code-review/SKILL.md:95` `### Step 1: Determine scope`. `scripts/build-loop.sh:1689` `echo "refuse $a: $br conflicts with the default branch"` and `:1715` `fv="refuse $a: ${#FP_GAPS[@]} failure-pattern gaps on $br (gap lines follow)"`, both from `--check` (usage `:14` `scripts/build-loop.sh --check BRIEF... [--expect SHA]`). `workflows/pr-prep.md:297` `### Phase 2: Packaging`, the same exit wording as `review-fix-loop.md:65` "Proceed to Phase 2 of pr-prep".

**Evidence:** `skills/dev-cycle/SKILL.md:790,807`, `skills/code-review/SKILL.md:95`, `scripts/build-loop.sh:14,1689,1715`, `workflows/pr-prep.md:297`

---

## Claim 24: "It exits 0 when, outside `docs/`, the committed tip is the reviewed tip plus what the default branch brought in and every conflict lay under `docs/`."

**Location:** `workflows/review-fix-loop.md:47` (block `:35-44`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exempt shapes run: no change, docs-only gap fix without a merge after main moved code, clean merge of main, main moving again after the merge, docs-only conflict, untracked file under `docs/`, a run from a subdirectory and from a linked worktree, and a `Loop closed at` line with trailing text; does not establish exit 0 when the default branch is not `refs/heads/main` (exit 128, rubric C4), and an untracked file outside `docs/` makes it exit 1 though the committed tip qualifies (fail-closed, consistent with "the committed tip only" and `:37`'s "no … code edit pending").
**Legibility-target:** for-orchestrator-synthesis

E2 (`$S/probe-out.txt`): `ok rc=0 … realistic rubric, short shas both lines, no change since review`; `ok rc=0 … docs-only gap fix, no merge, main moved code`; `ok rc=0 … clean merge of main that moved code`; `ok rc=0 … main moved again after the merge (not merged)`; `ok rc=0 … docs-only conflict resolved, committed`; `ok rc=0 … untracked file under docs`; `info rc=0 :: run from subdirectory src/`; `info rc=0 :: run inside a linked worktree on the same tip`; `ok rc=0 … Loop closed at <sha> with trailing text`. Edge: `ok rc=1 … untracked file outside docs (fail-closed)`; `ok rc=128 … no refs/heads/main (fail-closed) :: fatal: Not a valid object name refs/heads/main`. The run case's two exempt steps also pass (E1).

**Evidence:** `workflows/review-fix-loop.md:35-44,47`; `$S/probe-out.txt`, `$S/probe.sh` (E2)

---

## Claim 25: "Any other exit, a missing `Loop closed at` line's included, means the cap decision comes first" — every non-exempt shape exits non-zero

**Location:** `workflows/review-fix-loop.md:47` (block `:35-44`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shapes run in E1/E2/E3 (pending merge, uncommitted or committed code edit, code-editing gap fix, evil merge pending and committed, code conflict resolved to ours or theirs, modify/delete, `HEAD`/uppercase/backticked/duplicated/CRLF `Loop closed at`, mismatched `Commit:`, missing line, missing rubric file, non-ancestor, unset `RUBRIC`); does not cover hostile-author shapes (S1) or rename conflicts across the `docs/` boundary.
**Legibility-target:** for-orchestrator-synthesis

E2: `ok rc=1 … gap fix that edits code`; `ok rc=1 … evil merge pending (MERGE_HEAD)`; `ok rc=1 … evil merge committed`; `ok rc=1 … code conflict resolved to theirs`; `ok rc=1 … Commit: stamp differs from Loop closed at`; `info rc=1 :: missing rubric file`; the rubric-format refusals in claim 13. E1 passes the run case's nine non-exempt assertions plus `RUBRIC=`; E8 exit 1.

**Evidence:** `workflows/review-fix-loop.md:35-44`; `$S/probe-out.txt` (E2), `$S/bats.txt` (E1), E8

---

## Claim 26: "The loop runs it after committing the merge or the fix, then runs its tests …, writes `Cap-exempt: <REVIEWED sha>` in the body of its next commit, and proceeds to Phase 2 of pr-prep."

**Location:** `workflows/review-fix-loop.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency of the ordering with the block's guards (`:36-37` refuse a pending merge or edit, so "after committing" is required for exit 0); does not establish that any script checks for the `Cap-exempt:` line (none does; research Residual risk names it).
**Legibility-target:** for-orchestrator-synthesis

`:36` `git rev-parse -q --verify MERGE_HEAD >/dev/null && exit 1   # the committed tip only:` and `:37` `# no merge or code edit pending`. A run before committing exits 1 (E2 `evil merge pending (MERGE_HEAD)`; run case `:171`).

**Evidence:** `workflows/review-fix-loop.md:36-37,47`; E2

---

## Claim 27: 91cea010 body: "is not a counted iteration when a merge-tree diff outside docs/ against the last reviewed tip exits 0"

**Location:** commit `91cea010` message body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit message against the command it added; already tracked as rubric C8 (open); an unmerged-commit record.
**Legibility-target:** for-author

That commit's command diffs HEAD against `REVIEWED` merged with main, not against `REVIEWED`: `git diff --quiet "$(git merge-tree --write-tree refs/heads/main REVIEWED)" HEAD -- ':(top)' ':(top,exclude)docs/'` (`git show 91cea010:workflows/review-fix-loop.md` line 32).

**Evidence:** `git show 91cea010:workflows/review-fix-loop.md` line 32

---

## Claim 28a: 2e41610f body: "Size: 89 code lines against main"

**Location:** commit `2e41610f` message body
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pr-prep step 1a's count at 2e41610f; already tracked as rubric C11 (open) and corrected in 20624360's body.
**Legibility-target:** for-author

E7 ran step 1a's command (`workflows/pr-prep.md:91` `git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' | awk '{ n += $1 + $2 } END { print n+0 }'`) with `main...2e41610f`: 81.

**Evidence:** `workflows/pr-prep.md:88-92`; E7 (console)

---

## Claim 28b: 2e41610f body: "The one-line merge-tree command … failed a gap fix that did not merge main"

**Location:** commit `2e41610f` message body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the missing qualifier; already tracked as rubric C12 (open).
**Legibility-target:** for-author

The failure needs main to have moved code since the review (merging `REVIEWED` with current `refs/heads/main`, per 91cea010 line 32 quoted in claim 27); precise version: "failed a gap fix that did not merge main once main moved code".

**Evidence:** `git show 91cea010:workflows/review-fix-loop.md` line 32

---

## Claim 29: 20624360 body: block guards, "checks twelve outcomes", "The previous commit body said 89 code lines; step 1a counted 81 then.", "Size: 108 code lines against main"

**Location:** commit `20624360` message body
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated fact at 20624360; "against main" uses the three-dot base (47cabb98), not main's current tip 70cf29cb.
**Legibility-target:** for-orchestrator-synthesis

E7: `91cea010 13`, `2e41610f 81`, `20624360 108`. Guards: `workflows/review-fix-loop.md:35-40`. Twelve outcomes: claim 10.

**Evidence:** `workflows/review-fix-loop.md:35-44`; E7 (console)

---

## Claim 30: Review commits: 8e19e840 "Iteration 1 of 3, --loop-pass, fact-check k=1. No red; 5 amber." and 8283fe95 "Iteration 2 of 3, --loop-pass, fact-check k=1, range 91cea010..2e41610f. No red; 4 amber (A6-A9)."

**Location:** commits `8e19e840`, `8283fe95` message bodies
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the rubric record; does not re-verify the passes' findings.
**Legibility-target:** for-orchestrator-synthesis

Rubric `:1-2` `Commit: 2e41610f` / `Fact-check runs: 1, 1`; Scope line "pass 1 full branch `main...91cea010` (`--loop-pass`, fact-check k=1 …); pass 2 `91cea010..2e41610f` (`--loop-pass`, k=1)"; 🔴 "No red findings."; amber rows A1–A5 then A6–A9.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:1-49`

---

## Claims Requiring Attention

### Incorrect
- **Claim 28a** (commit `2e41610f`): `Size: 89` where step 1a counts 81. Already rubric C11 (open) and corrected in 20624360's body; nothing new to fix.

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:76`): "each guard line's removal fails it" does not hold for the `${RUBRIC:?}` line; deleting it still passes the run case.
- **Claim 19b** (`test/skills/review-fix-discipline.bats:186`): the `RUBRIC=` assertion pins a non-zero exit, not the guard; its message "the block ran with RUBRIC unset" would not fire if the guard were removed.
- **Claim 27** (commit `91cea010`): the diff is against `REVIEWED` merged with main (rubric C8, open).
- **Claim 28b** (commit `2e41610f`): needs "once main moved code" (rubric C12, open).

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to docs/reviews/code-fact-check-report-auto-send-back-final-r1.md in the worktree, structured per the code-fact-check skill, with a `Commit: 20624360` line at the top.
- Answered: yes. All six brief areas checked; the block was extracted from the file and run in scratch repos (21 scenarios, a realistic short-sha rubric included), the run case was mutated line by line, and the suite, lint and confinement probe were re-run. No new defect in the block; one new record-level imprecision (claims 2, 19b: the `RUBRIC` guard is not pinned by the run case).
- Out of scope: hostile-author shapes (S1); other agents' reports under `docs/reviews/`; rename conflicts that cross the `docs/` boundary.
- Escalate: claims 2 and 19b to the orchestrator as one 🟢 row (record or test wording; the block's behaviour is right). Claims 27, 28a, 28b are already rubric C8, C11, C12.
- Decisions I made: put a plain `Commit: 20624360` first line (success criterion) above the skill's required `# Code Fact-Check Report` heading, and also the brief's `**Commit:**` header field. Kept execution logs in the scratch directory, because the brief forbids other worktree writes. Rated the untracked-file-outside-`docs/` exit 1 as fail-closed scope, not a finding, since the paragraph's "committed tip only" and the `:37` comment say pending edits refuse.
