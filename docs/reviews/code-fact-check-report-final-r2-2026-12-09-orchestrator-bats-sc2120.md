Commit: 1ef53503

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-orchestrator-bats-sc2120 (branch fix/orchestrator-bats-sc2120)
**Scope:** `git diff refs/heads/main...HEAD` at 1ef53503: test/scripts/build-loop-orchestrator.bats, docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md, docs/working/research-2026-12-09-orchestrator-bats-sc2120.md, and the commit messages of `git log refs/heads/main..HEAD` (849705e3, e8369b96, c323e960 merge, 1ef53503). The three docs/reviews/ files in the diff are pass-1 records, read as context only and not verdicted.
**Checked:** 2026-12-09 (executions 2026-12-10T04:35Z to 04:37Z UTC)
**Total claims checked:** 22
**Summary:** 20 verified, 0 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Hallucination-pattern log read first (docs/reviews/hallucination-patterns.md). No claim here matches a logged pattern. The closest class is "test tally in a commit message or doc taken from a combined count" (the "All 85 tests", "mode1-equiv 33" and "fast suite 2481" entries): the research doc's 68/68 was checked against the `1..68` plan line of a fresh run, and it matches.

Scratch and captured output directory (referred to below as SCR): `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-orchestrator-bats-sc2120/fc-final-r2/`. Every executed command ran with cwd `/workspace/.worktrees/wt-2026-12-09-orchestrator-bats-sc2120`, except the before-state shellcheck, which ran in `SCR/beforetree`. All ran under `timeout`, and none is still running.

---

## Claim 1: "fa: the questions files on main with open entries Q-001 and Q-002 (answered [1] and drop in the owner's answers file A, docs/human-author/answers-12-09-26.txt), Q-008 (open but already holding an answer line), Q-009 (a [4] in A) and Q-007 (not in A), then a chore branch. FL ID N LINE: ID's closing line from A:LINE."

**Location:** `test/scripts/build-loop-orchestrator.bats:1207-1209`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the whole of `fa` (1210-1217) and `FL` (1218) create and print; does not establish how the gate scripts interpret these fixtures (the tests at 1222-1279 exercise that, and they pass, per Claim 12).
**Legibility-target:** test maintainer reading the fixture

The whole function, read from start to end:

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

All five entries are OPEN. Q-001 is `[1]` and Q-002 is `drop` in A. Q-008 holds `'Q-008: [1]'` inside its entry. Q-009 is `[4]` in A. Q-007 has no line in A. `commit_all questions` commits on main, then `chore/dev-cycle-2026-10-12` is checked out. `FL` prints `ID: [N] (from $A:LINE)`. The path named in the comment equals the value at :1211.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1207-1218`

---

## Claim 2: `A=docs/human-author/answers-12-09-26.txt` is "the same value the default gave" (research doc :25), and the commit's "sets the default path directly"

**Location:** `test/scripts/build-loop-orchestrator.bats:1211`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the value of `A` for a bare `fa` call, the only kind there is (Claim 5); does not establish anything about a call with an argument, which the new code no longer supports.
**Legibility-target:** reviewer of the diff

The old line was `A="docs/human-author/answers-${1:-12-09-26.txt}"` (removed line in the branch diff at `test/scripts/build-loop-orchestrator.bats:1211`). With `$1` unset, it expands to `docs/human-author/answers-12-09-26.txt`, which is byte for byte the new literal `A=docs/human-author/answers-12-09-26.txt` (:1211). The new value holds no spaces or glob characters, so leaving it unquoted is equivalent.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1211`; `git diff refs/heads/main...HEAD -- test/scripts/build-loop-orchestrator.bats`

---

## Claim 3: Brief "Status: done" (flipped from open in the merging change)

**Location:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:3`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the status line's value and that the flip lives on this branch (commit 1ef53503); does not establish that every acceptance criterion is met (see Claims 19a and 19b).
**Legibility-target:** dev-cycle orchestrator reading brief status

The diff shows `-Status: open` and `+Status: done` at `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:3`. The brief's last bullet asks for exactly this: "In the change that merges this work, change this brief's status line from open to done." 1ef53503 touches only this file (`1 file changed, 1 insertion(+), 1 deletion(-)`).

**Evidence:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:3`, `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:23`

---

## Claim 4: "Reproduction: `shellcheck -x -e SC1091 -s bash -S warning test/scripts/build-loop-orchestrator.bats` (the command gate 6 of `scripts/health-check.sh` runs per file) printed `SC2120 (warning): fa references arguments, but none are ever passed.` at line 1210 and exited 1."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:5`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate-6 command line and the before state at f67a6b00 (byte-identical to main's file, per `cmp`); does not establish the before state of other gates.
**Legibility-target:** reviewer confirming the bug is real

Gate 6 is `check_shellcheck`. Its whole body was read (`scripts/health-check.sh:474-533`). It collects `*.sh`, `*.bash` and `*.bats` files and runs, for each one:

```bash
# scripts/health-check.sh:529
        if shellcheck -x -e SC1091 -s bash -S warning "$f" 2>/dev/null; then
```

`main()` calls `check_shellcheck` sixth (`scripts/health-check.sh:1101-1106`).

Execution: I wrote `git show f67a6b00:test/scripts/build-loop-orchestrator.bats` to SCR/before.bats. `cmp` with main's copy gave exit 0, so they are identical. I placed it at `SCR/beforetree/test/scripts/` with the fixture lib beside it, then ran `timeout 120 shellcheck -x -e SC1091 -s bash -S warning test/scripts/build-loop-orchestrator.bats` (cwd SCR/beforetree, 2026-12-10T04:35:26Z). Exit 1. Output: `In test/scripts/build-loop-orchestrator.bats line 1210: fa() { ^-- SC2120 (warning): fa references arguments, but none are ever passed.`

**Evidence:** `scripts/health-check.sh:474-533`, `scripts/health-check.sh:1101-1106`; SCR/sc-before.txt, SCR/ts.txt

---

## Claim 5: "The fixture helper `fa`, added by the Q-450 merge 6dbe468b ... Its three callers (lines 1223, 1240, 1273) all call bare `fa`."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:9`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every call of `fa` in the repo's shell, bash and bats files, plus the merge's provenance; does not establish anything beyond the fact that the function was written in bccd0142 on the feature branch and reached main through 6dbe468b ("added by" here means it landed through the merge).
**Legibility-target:** reviewer checking no caller is broken

A word-bounded grep over the file finds only the definition (:1210), the comment (:1207) and three calls: `fa; close Q-001 ...` (:1223), `fa; G="the one --check-answer's"` (:1240) and `fa; L="$(FL Q-001 1 2)"` (:1273). None passes an argument. Calls from outside this file were checked too (paraphrased — no quote available because the claim covers absence of code): `rg` over `*.bats`, `*.bash` and `*.sh` found no other `fa` command. The only other hits are an awk variable `fa` inside `scripts/build-loop.sh:2689-2698`, which is unrelated. The only fixture file loaded is `load ../lib/build-loop-fixtures` (:8), and it neither defines nor calls `fa`. Provenance: `git log -S 'fa() {'` names bccd0142. That commit is an ancestor of 6dbe468b, but not of its first parent. 6dbe468b's message carries `Build-loop-approved: Q-450`, and `docs/working/questions-archive.md:13947` is `### Q-450 · merge-gate-2026-12-09-answers-file-close-line-...`.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:8`, `test/scripts/build-loop-orchestrator.bats:1210`, `test/scripts/build-loop-orchestrator.bats:1223`, `test/scripts/build-loop-orchestrator.bats:1240`, `test/scripts/build-loop-orchestrator.bats:1273`, `scripts/build-loop.sh:2689-2698`, `docs/working/questions-archive.md:13947`

---

## Claim 6: "The one test that needs another answers-file name (the `a) from b.txt` case at line 1273) calls `fa`, then on main writes a new one-line file `answers-a) from b.txt` and `git rm`s `fa`'s file, then assigns `A` itself"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the whole test at 1272-1279; does not establish that this is the only test needing a non-default name (Claim 7 covers that).
**Legibility-target:** reviewer checking no caller is broken

```bash
# test/scripts/build-loop-orchestrator.bats:1273-1278
    fa; L="$(FL Q-001 1 2)"
    ...
    git reset -q --hard; git checkout -q main; printf 'Q-001: [1]\n' > 'docs/human-author/answers-a) from b.txt'; git rm -q "$A"; commit_all odd
    git checkout -q chore/dev-cycle-2026-10-12; git reset -q --hard main
    A='docs/human-author/answers-a) from b.txt'; close Q-001 "$(FL Q-001 1 1)"
```

(excerpt elides :1274; enclosing test continues to :1279 — read.) At :1275, `$A` is still fa's default when `git rm` runs, so fa's file is the one removed. The new file has one line.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1272-1279`

---

## Claim 7: "No test needs the argument"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:11`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every use of `$A` in the file and every `fa` call in the repo; does not establish whether a future test would want one.
**Legibility-target:** reviewer checking no caller is broken

The `$A` and `A=` uses fall into two groups (paraphrased — no quote available because the evidence is a 30-line grep result). Lines 200-210, 971-976 and 1330-1342 sit in other tests, which assign their own `A` (`A="$(git rev-parse main)"` at :200 and :971; `A="its first Asked: line adds"` at :1330) and never call `fa`. Lines 1211-1278 are fa's tests, which use the default path or reassign `A` themselves (Claim 6). The test at :1281-1286 writes `docs/human-author/answers-12-09-26.txt` directly and does not call `fa`.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:200`, `test/scripts/build-loop-orchestrator.bats:971`, `test/scripts/build-loop-orchestrator.bats:1282`, `test/scripts/build-loop-orchestrator.bats:1330`

---

## Claim 8: "Failure-pattern grep: two matches, neither relevant (keywords: `shellcheck|SC2[0-9]{3}|lint|unused arg` ...; FP-024 and FP-127 match "lint" but are about vacuous and overbroad lint gates, not an unused helper argument)"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's hit count and the two entries' descriptions; does not establish relevance judgments beyond those descriptions.
**Legibility-target:** dev-cycle reader auditing the failure-pattern step

`rg -n -e 'shellcheck|SC2[0-9]{3}|lint|unused arg' docs/failure-patterns.md` (cwd worktree, 2026-12-10T04:37Z, exit 0) returned exactly two lines:

```
# docs/failure-patterns.md:166, :269
- **FP-024** 2026-07-14 symptom:lint-gate-green-having-scanned-zero-files cause:vacuous-assertion ...
- **FP-127** 2026-08-21 symptom:lint-gate-fails-on-vendored-and-archived-third-party-code cause:overbroad-guard ...
```

**Evidence:** `docs/failure-patterns.md:166`, `docs/failure-patterns.md:269`; output quoted above in full (two lines, captured in this session's tool log, not saved to SCR)

---

## Claim 9: "Failure-pattern skip: ... (the same call as the SC2154 sibling, research-2026-12-09-counts-bats-sc2154.md)"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the sibling doc's existence and that it also skipped filing a failure pattern; does not establish that the two grep results were the same (the sibling's grep found no matches).
**Legibility-target:** dev-cycle reader auditing the failure-pattern step

`docs/working/research-2026-12-09-counts-bats-sc2154.md:22`: "Failure-pattern skip: a one-line lint suppression matching an existing in-repo pattern; no reusable cause-and-fix shape beyond what dev-cycle.bats already shows."

**Evidence:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:20-22`

---

## Claim 10: "`fa` now sets `A=docs/human-author/answers-12-09-26.txt` ... and the comment above it drops `[NAME]` and names the file. Three lines changed; no assertion changed."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the branch diff to the bats file; does not establish anything about the test bodies' runtime (Claim 12 covers that).
**Legibility-target:** reviewer of the diff

`git diff refs/heads/main...HEAD --numstat -- test/` gives `3	3	test/scripts/build-loop-orchestrator.bats`. The three changed lines are the two comment lines (:1207-1208) and the `A=` line (:1211), as quoted in Claims 1 and 2. No `[ ... ]`, `cd_is` or `lc_is` line changed. The file at 849705e3 equals HEAD's (`git diff --quiet 849705e3 HEAD` exit 0).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1207-1211`

---

## Claim 11: "shellcheck as gate 6 runs it: exit 0, no output (before the change: exit 1 with the SC2120 warning)."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers gate 6's per-file command on this file at HEAD (before state: Claim 4); does not establish gate 6's result on every other file (the branch touches no other shell file).
**Legibility-target:** reviewer confirming the gate goes green

`timeout 120 shellcheck -x -e SC1091 -s bash -S warning test/scripts/build-loop-orchestrator.bats` (cwd worktree, 2026-12-10T04:35:26Z) exited 0. The captured output file is empty.

**Evidence:** `scripts/health-check.sh:529`; SCR/sc-after.txt (0 bytes), SCR/ts.txt

---

## Claim 12a: "`bats test/scripts/build-loop-orchestrator.bats`: 68/68 ok, including the five cases the Q-450 merge added to this file (tests 51 to 55, named "brief 2026-12-09-answers-file-close-line")."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:30`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the full file run at HEAD and the mapping of tests 51-55 to the merge's added `@test`s; does not establish confined (sandboxed) execution, because confine-tests.sh refuses to run here (Claim 14).
**Legibility-target:** reviewer confirming no test weakened

`timeout 580 bats test/scripts/build-loop-orchestrator.bats` (cwd worktree, started 04:35Z, exit 0) printed plan line `1..68`, 68 `ok` lines and no `not ok`. Tests 51-55 are the five `@test` lines that `git diff 6dbe468b^1 6dbe468b -- test/scripts/build-loop-orchestrator.bats` adds, all suffixed `(brief 2026-12-09-answers-file-close-line)`. Test 50 and test 56 are other briefs' cases.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1222`, `test/scripts/build-loop-orchestrator.bats:1239`, `test/scripts/build-loop-orchestrator.bats:1272`, `test/scripts/build-loop-orchestrator.bats:1281`, `test/scripts/build-loop-orchestrator.bats:1288`; SCR/bats-orch.txt, SCR/ts-bats.txt

---

## Claim 12b: "The merge's sixth case is in `test/scripts/dev-cycle.bats` ... `bats -f 'answers-file-close-line' test/scripts/dev-cycle.bats` gave ok 1, exit 0"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:30`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sixth case's location and that it passes at HEAD; does not establish the rest of dev-cycle.bats.
**Legibility-target:** reviewer confirming no test weakened

The 6dbe468b diff adds one `@test` to dev-cycle.bats: "--check-answer holds a closing line from an answers file to that file: ... (brief 2026-12-09-answers-file-close-line)". `timeout 300 bats -f 'answers-file-close-line' test/scripts/dev-cycle.bats` (cwd worktree, 04:36Z) exited 0 and printed `1..1`, then `ok 1 --check-answer holds a closing line ...`.

**Evidence:** `git diff 6dbe468b^1 6dbe468b -- test/scripts/dev-cycle.bats`; SCR/bats-dc.txt, SCR/ts-bats.txt

---

## Claim 12c: "All six ran against main's `scripts/build-loop.sh` and `scripts/lib/dev-cycle-read.sh` (this branch changes neither)."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:30`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the content of both scripts at HEAD versus refs/heads/main; does not establish anything about other scripts the tests call (no script under scripts/ is in the branch diff at all).
**Legibility-target:** reviewer confirming gate code untouched

`git diff --quiet refs/heads/main HEAD -- scripts/build-loop.sh scripts/lib/dev-cycle-read.sh` exits 0. `git diff --name-only refs/heads/main...HEAD` lists only docs/reviews/ (3 files), the brief, the research doc and the bats file (paraphrased — no quote available because the claim covers absence of changes).

**Evidence:** `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh` (whole-file comparison)

---

## Claim 13: "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe in this sandbox at check time; does not establish the probe's result on another host.
**Legibility-target:** reviewer judging how hermetic the test run was

`timeout 60 scripts/confine-tests.sh --probe` (cwd worktree, 04:36Z) exited 3. Its first line is exactly the one quoted.

**Evidence:** SCR/confine.txt, SCR/ts-bats.txt

---

## Claim 14: "`scripts/hermeticity-lint --root .`: exit 0."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lint's exit status at HEAD; does not establish runtime hermeticity (the lint itself prints "this is triage, not proof").
**Legibility-target:** reviewer judging how hermetic the test run was

`timeout 120 scripts/hermeticity-lint --root .` (cwd worktree, 04:36Z) exited 0 and printed `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.`

**Evidence:** SCR/herm.txt, SCR/ts-bats.txt

---

## Claim 15: "Health check (`scripts/health-check.sh` on the working tree later committed unchanged as 849705e3, under `timeout 580`): exit 0. Gate 6 printed `✓ test/scripts/build-loop-orchestrator.bats`; no `not ok` line in the test gate; the last lines were `── Running questions ──`, `✓ questions: structure valid, indexes current`, `All checks passed.`"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:33`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the quoted lines match what the script prints in that order, and that the file's gate-6 result holds at HEAD; does not establish the full run's exit 0, the other 13 gates, or any health-check result for the post-merge tree c323e960 and HEAD.
**Legibility-target:** owner deciding to self-merge on a green health check

Blocker: execution required, and the brief for this pass forbids running `scripts/health-check.sh` (10 minutes, holds a lock). No captured run log is in the repo. What I could establish:
- The quoted tail fits the script. `check_questions_doc` is the last gate in `main()` (`scripts/health-check.sh:1114`). It prints `section "Running questions"` (:1049), where `section() { echo; bold "── $* ──"; }` (:88). `questions.sh check` prints `"  ✓ questions: structure valid, indexes current"` (`scripts/questions.sh:520`). Then `main` prints `green "All checks passed."` when `FAIL` is 0 (`scripts/health-check.sh:1116-1118`). The `✓ <relpath>` form for gate 6 comes from `pass "$relpath"` (:530) with `pass() { green "  ✓ $*"; }` (:85).
- The gate-6 line for this file would print ✓ at HEAD (Claim 11). The tests pass (Claim 12a).
- The bats file at 849705e3 equals HEAD's. But the merge c323e960 later brought in main's changes to docs/roadmap.md, docs/working/questions.md and docs/working/cycles/cycle-2026-12-09.md. Gates that read those files (questions-doc, doc-freshness) have not been re-run on the merged tree by anyone I can see.

**Evidence:** `scripts/health-check.sh:85`, `scripts/health-check.sh:88`, `scripts/health-check.sh:529-530`, `scripts/health-check.sh:1049`, `scripts/health-check.sh:1097-1122`, `scripts/questions.sh:520`

---

## Claim 16: "No doc change beyond the comment above `fa`."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:37`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers user-facing docs; the branch's only other doc edits are its own working records (the brief's status, the research doc and the pass-1 review records), which the brief's criterion 4 does not count.
**Legibility-target:** reviewer checking doc impact

`git diff --name-only refs/heads/main...HEAD` lists no file outside the brief, the research doc, docs/reviews/ and the bats file (paraphrased — no quote available because the claim covers absence of changes).

**Evidence:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:20`

---

## Claim 17: Commit 849705e3: "No caller passes an answers-file name to fa, so shellcheck gate 6 of the health check warned SC2120. fa now sets the default path directly." Notes: "brief's first-preference fix; no assertion changed."

**Location:** `test/scripts/build-loop-orchestrator.bats:1211`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each sentence against Claims 2, 4, 5, 10 and the brief's criterion 1; does not establish gate 6's green state for the whole repo.
**Legibility-target:** git log reader

The brief's criterion 1 ranks the fixes: "if no test needs the argument, drop it (`A=docs/human-author/answers-12-09-26.txt`)" (`docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:17`). The code at :1211 is that line verbatim. The commit's stat also includes the research doc (36 lines), which the message does not mention; nothing it says is contradicted.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1211`, `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:17`

---

## Claim 18: Commit e8369b96: "Name the Q-450 merge's sixth case (in dev-cycle.bats) in place of test 10, fix the rename and grep-hit wording, fill in the health-check result." Notes: "review records named with the brief stem, as the sibling SC2154 unit did."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:10`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each named edit is in the commit's research-doc diff and the naming parallel; does not establish the health-check value it filled in (Claim 15).
**Legibility-target:** git log reader

`git show e8369b96` makes each named change. It replaces "and test 10" with the dev-cycle.bats sixth case. It replaces "after renaming the file on main" with the write plus `git rm` wording. It replaces "no matches found" with "two matches, neither relevant". It replaces the placeholder `- Health check: HEALTH_RESULT` with the filled line. The sibling's records are `docs/reviews/code-fact-check-report-p1-2026-12-09-counts-bats-sc2154.md` and `code-review-rubric-2026-12-09-counts-bats-sc2154.md`, both with the brief stem. This branch's records follow the same pattern (paraphrased — no quote available because the claim is about file naming, not a snippet).

**Evidence:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:10`, `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:19`, `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:30-33`

---

## Claim 19a: Commit 1ef53503 Notes: "acceptance criteria 1-4 met" (criteria 1, 2, 4 and the test, probe and lint parts of 3)

**Location:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:15-20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers criterion 1 (gate-6 command exits 0 on the file, first-preference fix), criterion 2 (all six Q-450 cases pass on main's gate scripts), criterion 3's bats, probe and lint parts, and criterion 4; does not establish criterion 3's health-check part (Claim 19b).
**Legibility-target:** owner deciding to self-merge

Rests on executed Claims 11, 12a, 12b, 13 and 14, and on static Claims 12c and 16. Command, cwd, exit code and timestamp for each are recorded in those claims.

**Evidence:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:15-20`; SCR/sc-after.txt, SCR/bats-orch.txt, SCR/bats-dc.txt, SCR/confine.txt, SCR/herm.txt

---

## Claim 19b: Commit 1ef53503 "acceptance criteria 1-4 met" (criterion 3's "then run `scripts/health-check.sh` and quote its last lines")

**Location:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:18`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the research doc does quote last lines that are consistent with the script; does not establish that the run happened or exited 0.
**Legibility-target:** owner deciding to self-merge

Same blocker as Claim 15: execution is required and was forbidden for this pass. The quoting half of the criterion is met (`docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:33`). The run's own result is not established.

**Evidence:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:33`, `scripts/health-check.sh:1097-1122`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
(none)

### Unverifiable
- **Claim 15** (`docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:33`): the health check's exit 0 needs a run of `scripts/health-check.sh`, which was out of bounds here. Its quoted tail matches the script's output order, and its gate-6 line for this file holds at HEAD. No run covers the post-merge tree (c323e960 brought in main's questions.md and roadmap changes).
- **Claim 19b** (`docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:18`): the health-check part of criterion 3 rests on the same unrun health check.

---

## Goal-Alignment Note

- **Success criterion (verbatim):** "a report saved to the path named at the end of this prompt, structured per the code-fact-check skill, with "Commit: 1ef53503" as its first line; and the report's summary in your final message."
- **Answered:** every claim the brief listed for checking. That covers fa's callers and `$A` uses (checked in-file and repo-wide), the comment against fa's printf lines, gate 6's command with before (exit 1, SC2120) and after (exit 0), 68/68 with tests 51-55 and the dev-cycle sixth case, scripts left unchanged, the failure-pattern grep and skip, the confine probe and hermeticity lint, the health-check line (what could be established), and all commit messages. There are 20 Verified, 2 Unverifiable and no Incorrect.
- **Out of scope:** the claims in the docs/reviews/ pass-1 records; running `scripts/health-check.sh`; code quality.
- **Escalate:** none blocking. Before merge, the orchestrator may want one health-check run on HEAD (the post-merge tree), since the recorded run predates the c323e960 merge from main.
