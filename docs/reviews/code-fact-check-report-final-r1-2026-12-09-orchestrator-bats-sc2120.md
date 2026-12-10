Commit: 1ef53503

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-orchestrator-bats-sc2120 (branch fix/orchestrator-bats-sc2120)
**Scope:** `git diff refs/heads/main...HEAD` (merge base d818f767 = main tip): test/scripts/build-loop-orchestrator.bats, docs/working/research-2026-12-09-orchestrator-bats-sc2120.md, the brief's Status line, and the messages of 849705e3, e8369b96, 1ef53503 (c323e960 is a plain merge of main). docs/reviews/* from pass 1 read as context only, not verdicted.
**Checked:** 2026-12-10 (UTC; 2026-12-09 local)
**Total claims checked:** 20
**Summary:** 18 verified, 0 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read; no claim matches a logged pattern (no SC2120 or unused-argument entry). Scratch and captured output: `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-orchestrator-bats-sc2120/fc-final-r1/` (abbreviated `$S` below). All commands ran with cwd = the worktree unless noted; timestamps in `$S/ts.txt` (04:35:23Z) and `$S/bats-ts.txt` (04:35:34Z, with exit codes). Every process started ran under `timeout` and had exited before this report was written.

Legibility-target values: `owner` (the merger reading the research doc/commit log), `maintainer` (a later reader of the test file).

---

## Claim 1: "Status: done"

**Location:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:3`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the brief's Status line went open to done in 1ef53503 as the brief's own last acceptance bullet asks; does not establish that every acceptance criterion is met (see Claims 19a/19b).
**Legibility-target:** owner

The diff shows `-Status: open` / `+Status: done` at `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:3`; the brief asks for exactly this: "In the change that merges this work, change this brief's status line from open to done." (`docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:23`). `git show --stat 1ef53503` lists only this file, 1 insertion, 1 deletion.

**Evidence:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:3`, `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:23`

---

## Claim 2: "Reproduction: `shellcheck -x -e SC1091 -s bash -S warning test/scripts/build-loop-orchestrator.bats` (the command gate 6 of `scripts/health-check.sh` runs per file) printed `SC2120 (warning): fa references arguments, but none are ever passed.` at line 1210 and exited 1."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:5`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate-6 command string, its per-file loop over .sh/.bash/.bats files, and the pre-change SC2120 at line 1210 with exit 1 under shellcheck 0.9.0; does not establish behaviour under other shellcheck versions or of the rest of the health check.

`check_shellcheck` (`scripts/health-check.sh:474-536`, read whole) collects `.sh`/`.bash` files, then "Also include .bats files — they're bash", and per file runs:

```bash
# scripts/health-check.sh:529-534 (excerpt; enclosing check_shellcheck continues to :536 — read)
        if shellcheck -x -e SC1091 -s bash -S warning "$f" 2>/dev/null; then
            pass "$relpath"
        else
            fail "$relpath"
            all_ok=false
        fi
```

It is the sixth call in `main()` (`scripts/health-check.sh:1101-1106`). Executed: `git show f67a6b00:test/scripts/build-loop-orchestrator.bats > $S/before-f67.bats` (byte-identical to `refs/heads/main`'s copy, `cmp` silent), then from `test/scripts` `timeout 120 shellcheck -x -e SC1091 -s bash -S warning $S/before-f67.bats` at 2026-12-10T04:35:23Z: exit 1, sole finding `line 1210: fa() { ^-- SC2120 (warning): fa references arguments, but none are ever passed.`

**Evidence:** `scripts/health-check.sh:474-536`, `scripts/health-check.sh:1096-1122`, `$S/sc-before.txt`, `$S/ts.txt`

---

## Claim 3: "The fixture helper `fa`, added by the Q-450 merge 6dbe468b, set `A="docs/human-author/answers-${1:-12-09-26.txt}"`. Its three callers (lines 1223, 1240, 1273) all call bare `fa`."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:9`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers fa's origin in 6dbe468b, its pre-change assignment, and every reference to `fa` as a command in the repo's shell/bats files; does not establish anything about the unrelated awk variable named `fa` in scripts/build-loop.sh.

`git diff d6b805c6 6dbe468b -- test/scripts/build-loop-orchestrator.bats` adds `fa() {` and `A="docs/human-author/answers-${1:-12-09-26.txt}"`. `grep -n '\bfa\b'` on the file returns only 1207 (comment), 1210 (definition) and the three calls: `test/scripts/build-loop-orchestrator.bats:1223` `    fa; close Q-001 "$(FL Q-001 1 2)"; ...`, `:1240` `    fa; G="the one --check-answer's"`, `:1273` `    fa; L="$(FL Q-001 1 2)"`. Outside the file, `rg '\bfa\b'` over test/ and scripts/ shell files hits only `scripts/build-loop.sh:2689-2710` and `:3055`, where `fa` is an awk variable (`fc = 0; fa = 0`) and a temp-file suffix (`"$GATE_TMP/cy.fa"`), not the helper; no other file sources the bats file (the only other mention, `scripts/lib/dev-cycle-read.sh:1161`, is a comment).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1207-1216`, `:1223`, `:1240`, `:1273`, `scripts/build-loop.sh:2689-2710`, `scripts/build-loop.sh:3055`

---

## Claim 4: "The one test that needs another answers-file name (the `a) from b.txt` case at line 1273) calls `fa`, then on main writes a new one-line file `answers-a) from b.txt` and `git rm`s `fa`'s file, then assigns `A` itself"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of operations in the test at :1272-1279 (read whole); does not establish what the gate does with the odd name (the test's assertion, run in Claim 11).

```bash
# test/scripts/build-loop-orchestrator.bats:1275-1277
    git reset -q --hard; git checkout -q main; printf 'Q-001: [1]\n' > 'docs/human-author/answers-a) from b.txt'; git rm -q "$A"; commit_all odd
    git checkout -q chore/dev-cycle-2026-10-12; git reset -q --hard main
    A='docs/human-author/answers-a) from b.txt'; close Q-001 "$(FL Q-001 1 1)"
```

`git rm -q "$A"` runs while `A` still holds fa's path, so it removes fa's file; the reassignment follows on :1277.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1272-1279`

---

## Claim 5: "No test needs the argument, so the brief's first-preference fix applies: drop it."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:11`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every use of `fa` and of the `A` it sets (FL at :1218, and :1215, :1242-1246, :1263, :1274-1278); does not cover the unrelated `A=` assignments in other tests (:200, :971, :1330), which set their own `A` and never call fa.

All three calls are bare (Claim 3). Every later use of `$A` in fa's tests reads the default path (`FL() { echo "$1: [$2] (from $A:$3)"; }` at `:1218`), except the one test that reassigns it (Claim 4). The other `A=` lines (`:200` `A="$(git rev-parse main)"`, `:971`, `:1330` `A="its first Asked: line adds"`) are in tests that do not call fa (paraphrased — no quote available because the claim is about absence: grep of `\bfa\b` returned no call near those lines). The brief's AC1 names this as first preference: "if no test needs the argument, drop it (`A=docs/human-author/answers-12-09-26.txt`)" (`docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:19`).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:200`, `:971`, `:1210-1218`, `:1330`, `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:19`

---

## Claim 6: "the brief orders three options (drop the argument, pass it where a test needs it, a disable directive)"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:15`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's text; does not establish that the choice among them needed no design pass beyond what Claim 5 shows.

Brief AC1: "if no test needs the argument, drop it ...; if a test should use another name, pass it there; a `# shellcheck disable=SC2120` directive with a one-line reason only if neither fits." (`docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:19`).

**Evidence:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:19`

---

## Claim 7: "Failure-pattern grep: two matches, neither relevant (keywords: `shellcheck|SC2[0-9]{3}|lint|unused arg` over docs/failure-patterns.md; FP-024 and FP-127 match "lint" but are about vacuous and overbroad lint gates, not an unused helper argument)"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep count and the two entries' descriptions at the worktree's HEAD; does not establish relevance judgments beyond the entries' own tags.

`grep -nE 'shellcheck|SC2[0-9]{3}|lint|unused arg' docs/failure-patterns.md` (2026-12-10T04:36Z, exit 0) returned 2 lines: `docs/failure-patterns.md:166` `- **FP-024** 2026-07-14 symptom:lint-gate-green-having-scanned-zero-files cause:vacuous-assertion ...` and `docs/failure-patterns.md:269` `- **FP-127** 2026-08-21 symptom:lint-gate-fails-on-vendored-and-archived-third-party-code cause:overbroad-guard ...`.

**Evidence:** `docs/failure-patterns.md:166`, `docs/failure-patterns.md:269`, `$S/fp.txt`

---

## Claim 8: "Failure-pattern skip: ... (the same call as the SC2154 sibling, research-2026-12-09-counts-bats-sc2154.md)."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the sibling doc exists and also skipped filing a failure pattern; does not establish that the sibling's stated reason is the same words (it is not: it cites "matching an existing in-repo pattern").

The sibling records: "Failure-pattern skip: a one-line lint suppression matching an existing in-repo pattern; no reusable cause-and-fix shape beyond what dev-cycle.bats already shows." (`docs/working/research-2026-12-09-counts-bats-sc2154.md:22`). "Same call" (skip, no reusable cause-and-fix shape) holds.

**Evidence:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:22`

---

## Claim 9: "`fa` now sets `A=docs/human-author/answers-12-09-26.txt`, the same value the default gave, and the comment above it drops `[NAME]` and names the file. Three lines changed; no assertion changed."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff to the bats file (3 removed, 3 added, all at :1207-1211) and value equality of the old default and the new literal for a bare call; does not establish behaviour for a caller passing an argument (none exists, Claim 3).

Old: `A="docs/human-author/answers-${1:-12-09-26.txt}"`; with `$1` unset this expands to `docs/human-author/answers-12-09-26.txt`. New, `test/scripts/build-loop-orchestrator.bats:1211`: `    mkdir -p docs/working docs/human-author; A=docs/human-author/answers-12-09-26.txt`. The branch diff of the file is the 3 comment/assignment lines only (`git diff --stat`: 6 +-, 3/3); no `@test` body or `[ ... ]` assertion line is touched.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1207-1211`

---

## Claim 10: "shellcheck as gate 6 runs it: exit 0, no output (before the change: exit 1 with the SC2120 warning)."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this one file under shellcheck 0.9.0 with gate 6's flags; does not establish the gate's verdict on other files at HEAD.

Command `timeout 120 shellcheck -x -e SC1091 -s bash -S warning test/scripts/build-loop-orchestrator.bats`, cwd the worktree, 2026-12-10T04:35:23Z: exit 0, empty output file. Before state: Claim 2 (exit 1, SC2120 only). Command matches `scripts/health-check.sh:529` (quoted in Claim 2).

**Evidence:** `scripts/health-check.sh:529`, `$S/sc-after.txt`, `$S/sc-before.txt`, `$S/ts.txt`

---

## Claim 11: "`bats test/scripts/build-loop-orchestrator.bats`: 68/68 ok, including the five cases the Q-450 merge added to this file (tests 51 to 55 ...). The merge's sixth case is in `test/scripts/dev-cycle.bats` ...: `bats -f 'answers-file-close-line' test/scripts/dev-cycle.bats` gave ok 1, exit 0 ... All six ran against main's `scripts/build-loop.sh` and `scripts/lib/dev-cycle-read.sh` (this branch changes neither)."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:30`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test counts and names, the 5+1 split of 6dbe468b's added tests, and that scripts/ is identical to main; does not establish confined (sandboxed) runs, which the probe refuses (Claim 12).

`git diff d6b805c6 6dbe468b -- test/` adds exactly six `@test`s: five in build-loop-orchestrator.bats, one in dev-cycle.bats ("--check-answer holds a closing line from an answers file to that file: ..."). Executed at 2026-12-10T04:35:34Z: `timeout 580 bats test/scripts/build-loop-orchestrator.bats` exit 0, `1..68`, 68 `ok` lines, no `not ok`; lines `ok 51` .. `ok 55` are the five cases, each ending "(brief 2026-12-09-answers-file-close-line)". `timeout 300 bats -f 'answers-file-close-line' test/scripts/dev-cycle.bats` exit 0, `1..1`, `ok 1 --check-answer holds a closing line ...`. `git diff refs/heads/main HEAD --stat -- scripts/` is empty (paraphrased — no quote available because the claim covers absence of a diff).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1220-1286`, `$S/bats-orch.txt`, `$S/bats-dc.txt`, `$S/bats-ts.txt`

---

## Claim 12: "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sandbox at run time; does not establish the probe's result on another host.

`timeout 60 scripts/confine-tests.sh --probe`, 2026-12-10T04:35Z: exit 3; first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** `$S/confine.txt`, `$S/bats-ts.txt`

---

## Claim 13: "`scripts/hermeticity-lint --root .`: exit 0."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lint's triage result at HEAD; does not establish hermeticity (the lint itself says "triage, not proof").

`timeout 120 scripts/hermeticity-lint --root .`, 2026-12-10T04:35Z: exit 0, `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.`

**Evidence:** `$S/lint.txt`, `$S/bats-ts.txt`

---

## Claim 14: "Health check (`scripts/health-check.sh` on the working tree later committed unchanged as 849705e3, under `timeout 580`): exit 0. Gate 6 printed `✓ test/scripts/build-loop-orchestrator.bats`; no `not ok` line in the test gate; the last lines were `── Running questions ──`, `✓ questions: structure valid, indexes current`, `All checks passed.`"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:33`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the quoted strings are exactly what the code prints in that order on success, and that gate 6's file-level result holds now; does not establish the reported run itself (execution required, not run per the reviewer's instruction: 10 minutes and a lock), nor the questions gate at HEAD, whose questions.md changed in the c323e960 merge of main.

What could be established: `pass() { green "  ✓ $*"; }` and `section() { echo; bold "── $* ──"; }` (`scripts/health-check.sh:85,88`); `check_questions_doc` is last in `main()` and opens with `section "Running questions"` (`scripts/health-check.sh:1048-1049`, `:1114`), its success line is `echo "  ✓ questions: structure valid, indexes current"` (`scripts/questions.sh:520`), followed by `green "All checks passed."` when `FAIL` is 0 (`scripts/health-check.sh:1116-1121`). Gate 6's pass for this file is reproduced (Claim 10) and the test file passes (Claim 11). `git diff 849705e3 HEAD --stat -- test/ scripts/` is empty, so the tested code tree is the same at HEAD (paraphrased — no quote available because the claim covers absence of a diff). The run's exit code and full output are not captured anywhere I could open.

**Evidence:** `scripts/health-check.sh:85-88`, `scripts/health-check.sh:1048-1056`, `scripts/health-check.sh:1096-1122`, `scripts/questions.sh:520`

---

## Claim 15: "No doc change beyond the comment above `fa`."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:37`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers user-facing docs (README, skills, workflows, guides); the branch's other doc files are the brief's Status line, this research doc and pass-1 review records, which the brief's AC4 does not count as doc changes.

`git diff --stat refs/heads/main...HEAD` lists six files: three under docs/reviews/, the brief (2 +-), the research doc, and the bats file (paraphrased — no quote available because the claim is about the file list, not a snippet).

**Evidence:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:20`

---

## Claim 16: "# fa: the questions files on main with open entries Q-001 and Q-002 (answered [1] and drop in the owner's answers file A, docs/human-author/answers-12-09-26.txt), Q-008 (open but already holding an answer line), Q-009 (a [4] in A) and Q-007 (not in A), then a chore branch."

**Location:** `test/scripts/build-loop-orchestrator.bats:1207-1209`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every clause against fa's body (:1210-1217, read whole) including the FL helper the comment's last sentence names; does not establish what `commit_all` does beyond committing on the current (main) branch.

```bash
# test/scripts/build-loop-orchestrator.bats:1210-1218
fa() {
    mkdir -p docs/working docs/human-author; A=docs/human-author/answers-12-09-26.txt
    printf '%s\n' '# Questions' '### Q-001 · x' "$N OPEN" '' 'Which?' '### Q-002 · y' "$N OPEN" '' 'Why?' '### Q-007 · v' "$N OPEN" '' 'When?' \
        '### Q-008 · w' "$N OPEN" '' 'Q-008: [1]' 'Who?' '### Q-009 · u' "$N OPEN" '' 'How?' > docs/working/questions.md
    printf '%s\n' '# Archive' > docs/working/questions-archive.md
    printf '%s\n' '# answers' 'Q-001: [1]' 'Q-002: drop, see' '  the note below' 'Q-008: [1]' 'Q-009: [4] another way' > "$A"
    commit_all questions; git checkout -q -b chore/dev-cycle-2026-10-12
}
FL() { echo "$1: [$2] (from $A:$3)"; }
```

Q-001 `[1]`, Q-002 `drop`, Q-009 `[4]` are in A; Q-007 is not; Q-008's entry holds `Q-008: [1]`; all five entries are `$N OPEN`; the path in the comment equals `A`; the chore branch follows the commit. `FL` matches "ID's closing line from A:LINE".

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1207-1218`

---

## Claim 17: 849705e3 "No caller passes an answers-file name to fa, so shellcheck gate 6 of the health check warned SC2120. fa now sets the default path directly." / "Notes: brief's first-preference fix; no assertion changed."

**Location:** `test/scripts/build-loop-orchestrator.bats:1207-1211`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit's bats-file change (6 +-) and stated cause; does not cover the research doc 849705e3 also added (then holding a `HEALTH_RESULT` placeholder, replaced in e8369b96).

`git show --stat 849705e3`: research doc (+36) and the bats file (6 +-). Cause and fix established in Claims 3, 9, 10 (executed); first preference per Claim 6.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1211`, `$S/sc-before.txt`, `$S/sc-after.txt`

---

## Claim 18: e8369b96 "Name the Q-450 merge's sixth case (in dev-cycle.bats) in place of test 10, fix the rename and grep-hit wording, fill in the health-check result." / "review records named with the brief stem"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:10`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what e8369b96 changed in the research doc and the names of the three review files it added; does not re-verdict the added review records.

`git show e8369b96` on the research doc: `-... and test 10), run against main's` replaced by the sixth-case sentence; `-... after renaming the file on main` replaced by the `git rm` wording; `-Failure-pattern grep: no matches found` replaced by `two matches, neither relevant`; `-- Health check: HEALTH_RESULT` replaced by the filled line (plus the hermeticity-lint line). The three added review files end `-2026-12-09-orchestrator-bats-sc2120.md` (paraphrased — no quote available because the claim is about file names).

**Evidence:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:10`, `:19`, `:30`, `:32-33`

---

## Claim 19a: 1ef53503 "acceptance criteria 1-4 met" (criteria 1, 2, 4 and the bats/probe/lint parts of 3)

**Location:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:17-22`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers AC1 for gate 6's command on this file, AC2 (six cases pass with scripts/ equal to main), AC3's bats/probe/lint steps, AC4; does not cover AC3's health-check run (Claim 19b).

AC1: Claims 9, 10. AC2: Claim 11. AC3 bats + `--probe` exit 3 + lint: Claims 11-13. AC4: Claim 15.

**Evidence:** `$S/sc-after.txt`, `$S/bats-orch.txt`, `$S/bats-dc.txt`, `$S/confine.txt`, `$S/lint.txt`

---

## Claim 19b: 1ef53503 "acceptance criteria 1-4 met" (AC3's "run `scripts/health-check.sh` and quote its last lines")

**Location:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:20`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the research doc quotes last lines consistent with the code's success output; does not establish that the run happened or exited 0 (execution required; not run per instruction).

The research doc does quote last lines (`docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:33`); see Claim 14 for what could and could not be established.

**Evidence:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:33`, `scripts/health-check.sh:1096-1122`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
(none)

### Unverifiable
- **Claim 14** (`docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:33`): the health-check run's exit 0 and last lines; needs a `scripts/health-check.sh` run (output to a file). The quoted strings match the code's success path and gate 6 passes for this file; the questions gate at HEAD (after the c323e960 merge of main) is not checked.
- **Claim 19b** (`docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:20`): same blocker, as 1ef53503's "criteria 1-4 met" rests on it for AC3.

## Goal-Alignment Note

**Success criterion (verbatim):** "a report saved to the path named at the end of this prompt, structured per the code-fact-check skill, with "Commit: 1ef53503" as its first line; and the report's summary in your final message."

**Answered:** every claim the brief listed: fa's callers and `$A` uses (Claims 3-5; no other file calls or sources fa; the build-loop.sh `fa` is an awk variable), the comment vs fa's printf lines (16), gate 6 command and before/after exit codes (2, 10), 68/68 and the 5+1 Q-450 cases with scripts/ unchanged (11), the failure-pattern grep and skip call (7, 8), the probe and lint (12, 13), the commit messages (17, 18, 19a/b). No Incorrect, Stale or Mostly accurate claims.

**Out of scope:** the pass-1 docs/reviews/ records (context only); code quality.

**Escalate:** nothing blocking. The only gap is the health-check run (Claims 14, 19b), which this pass was told not to run; if the merge gate wants it, the HEAD tree differs from 849705e3 only in docs (including main's questions.md via c323e960), so the questions gate is the part most worth re-running.
