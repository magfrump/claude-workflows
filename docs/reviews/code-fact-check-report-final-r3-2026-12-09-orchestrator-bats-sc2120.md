Commit: 1ef53503

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-orchestrator-bats-sc2120 (branch fix/orchestrator-bats-sc2120)
**Scope:** `git diff refs/heads/main...HEAD` at HEAD 1ef53503 (merge base d818f767): test/scripts/build-loop-orchestrator.bats, docs/working/research-2026-12-09-orchestrator-bats-sc2120.md, the brief's Status line, and the commit messages of `git log refs/heads/main..HEAD` (849705e3, e8369b96, c323e960, 1ef53503). The three docs/reviews/ files in the diff are pass-1 review records, read as context only and not verdicted.
**Checked:** 2026-12-09 (runs at 2026-12-10T04:35-04:36Z)
**Total claims checked:** 20
**Summary:** 18 verified, 0 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Hallucination-pattern log read first (docs/reviews/hallucination-patterns.md). The patterns nearest this diff are inflated test counts ("All 85 tests…", "2481 ok") and a `--check-answer` option attributed to the wrong script. The test count here (68/68) was re-counted from a fresh run and matches; this doc correctly places `--check-answer` in `scripts/dev-cycle.sh`.

Execution logs (scratch, not committed; the brief allows this report as the only written file): `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-orchestrator-bats-sc2120/fc-final-r3/` holding `sc-before.txt`, `sc-after.txt`, `bats-orch.txt`/`.rc`, `bats-dc.txt`/`.rc`, `confine.txt`/`.rc`, `herm.txt`/`.rc`, `bats-start.txt` (start/end timestamps), `before.bats` (f67a6b00's file). All commands ran with cwd `/workspace/.worktrees/wt-2026-12-09-orchestrator-bats-sc2120` unless stated. The working tree was clean at HEAD 1ef53503. Every process ran under `timeout` and had exited before this report was written.

---

## Claim 1: "Status: done"

**Location:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:3`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** dev-cycle orchestrator reading brief status on main
**Scope:** Covers that the line flips open → done in the merging change, as the brief's last criterion asks; does not establish criterion 3's health-check run (see Claim 16).

The diff changes only that line: `-Status: open` / `+Status: done` (`git diff refs/heads/main...HEAD -- docs/working/briefs/`), and the brief asks for it: "In the change that merges this work, change this brief's status line from open to done." (`docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:20`). Criteria 1, 2 and 4 check out below (Claims 10-13, 17).

**Evidence:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:3`, `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:16-20`

---

## Claim 2: "Reproduction: … printed `SC2120 (warning): fa references arguments, but none are ever passed.` at line 1210 and exited 1."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer reproducing the original gate failure
**Scope:** Covers the before-state file at f67a6b00 (byte-identical to main's file) under gate 6's exact flags; does not establish that this was the only gate-6 failure in the repo at that time.

Command: `git show f67a6b00:test/scripts/build-loop-orchestrator.bats > $S/before.bats; (cd test/scripts && timeout 120 shellcheck -x -e SC1091 -s bash -S warning $S/before.bats)`, at 2026-12-10T04:35:26Z, exit 1. Output in `sc-before.txt`:

```
… before.bats line 1210:
fa() {
^-- SC2120 (warning): fa references arguments, but none are ever passed.
```

`git diff --quiet f67a6b00 refs/heads/main -- test/scripts/build-loop-orchestrator.bats` exited 0, so main's file is the same. The flags match gate 6: `if shellcheck -x -e SC1091 -s bash -S warning "$f" 2>/dev/null; then` (`scripts/health-check.sh:529`, in `check_shellcheck()` at `:474-536`, read whole; it collects `*.bats` at `:503-507`).

**Evidence:** `scripts/health-check.sh:474-536`; `sc-before.txt`

---

## Claim 3: "The fixture helper `fa`, added by the Q-450 merge 6dbe468b, set `A="docs/human-author/answers-${1:-12-09-26.txt}"`."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer tracing the regression's origin
**Scope:** Covers which commit introduced `fa` and its old assignment; does not establish anything else about the merge.

`git diff 6dbe468b^1 6dbe468b -- test/` shows `+fa() {` in `test/scripts/build-loop-orchestrator.bats`, and `fa()` is not in `6dbe468b^1`'s file (count 0). The merge commit's message carries `Build-loop-approved: Q-450`. The old line is the diff's `-` side: `mkdir -p docs/working docs/human-author; A="docs/human-author/answers-${1:-12-09-26.txt}"`.

**Evidence:** commit 6dbe468b; `test/scripts/build-loop-orchestrator.bats:1211` (main side)

---

## Claim 4: "Its three callers (lines 1223, 1240, 1273) all call bare `fa`."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:9`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer judging whether dropping the argument can change any test
**Scope:** Covers every `fa` word in the file and the shell files under test/, scripts/ and hooks/; does not establish anything about callers outside this repo (none would be expected for a bats-local helper).

`grep -n '\bfa\b'` over the file gives only the comment (`:1207`), the definition (`:1210`) and `:1223 fa; close Q-001 …`, `:1240 fa; G="the one --check-answer's"`, `:1273 fa; L="$(FL Q-001 1 2)"`, all bare. The file loads only `../lib/build-loop-fixtures` (`:8`), which does not define or call `fa`. The only other hits repo-wide are an awk variable inside `scripts/build-loop.sh:2689-2698` (`fc = 0; fa = 0;`), unrelated to the helper (paraphrased — no quote available beyond that fragment because the claim covers absence of other callers, established by grep).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:8`, `:1207-1217`, `:1223`, `:1240`, `:1273`; `scripts/build-loop.sh:2689-2698`

---

## Claim 5: "the `a) from b.txt` case at line 1273 calls `fa`, then on main writes a new one-line file `answers-a) from b.txt` and `git rm`s `fa`'s file, then assigns `A` itself, so it does not need the argument either."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer judging whether the odd-name test lost coverage
**Scope:** Covers the whole test at `:1272-1280` and every `$A` use in the file; does not establish behaviour of the gate code the test exercises (outside this diff).

```bash
# test/scripts/build-loop-orchestrator.bats:1273-1278
    fa; L="$(FL Q-001 1 2)"
    …
    git reset -q --hard; git checkout -q main; printf 'Q-001: [1]\n' > 'docs/human-author/answers-a) from b.txt'; git rm -q "$A"; commit_all odd
    git checkout -q chore/dev-cycle-2026-10-12; git reset -q --hard main
    A='docs/human-author/answers-a) from b.txt'; close Q-001 "$(FL Q-001 1 1)"
```

(excerpt ends :1278; the enclosing @test continues to :1279 `}` — read). `$A` elsewhere: `:200`, `:207`, `:210`, `:971`, `:976` and `:1330-1342` assign `A` themselves to unrelated values in other tests; `:1215`, `:1218` and `:1242-1263` read fa's value. No use depends on a passed name.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1272-1279`, `:1210-1218`, `:1239-1270`

---

## Claim 6: "the brief orders three options (drop the argument, pass it where a test needs it, a disable directive). The first fits…"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:15`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer checking that the fix follows the brief
**Scope:** Covers the brief's order of preference; does not establish anything beyond it.

"Prefer the narrowest honest fix: if no test needs the argument, drop it (`A=docs/human-author/answers-12-09-26.txt`) and fix the comment above `fa`; if a test should use another name, pass it there; a `# shellcheck disable=SC2120` directive with a one-line reason only if neither fits." (`docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:16`).

**Evidence:** `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:16`

---

## Claim 7: "Failure-pattern grep: two matches, neither relevant (… FP-024 and FP-127 match "lint" but are about vacuous and overbroad lint gates…)"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer of docs/failure-patterns.md
**Scope:** Covers the stated grep and the two entries' slugs; does not judge whether a new pattern should be filed (Claim 8).

`grep -nE 'shellcheck|SC2[0-9]{3}|lint|unused arg' docs/failure-patterns.md` (exit 0, output quoted here as its capture) gave exactly two lines:

```
166:- **FP-024** 2026-07-14 symptom:lint-gate-green-having-scanned-zero-files cause:vacuous-assertion …
269:- **FP-127** 2026-08-21 symptom:lint-gate-fails-on-vendored-and-archived-third-party-code cause:overbroad-guard …
```

**Evidence:** `docs/failure-patterns.md:166`, `docs/failure-patterns.md:269`

---

## Claim 8: "Failure-pattern skip: … (the same call as the SC2154 sibling, research-2026-12-09-counts-bats-sc2154.md)."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer of docs/failure-patterns.md
**Scope:** Covers that the sibling doc also skipped filing a failure pattern; does not establish identical reasoning: the sibling's grep found no matches and its reason cites "matching an existing in-repo pattern".

The sibling doc exists and says "Failure-pattern skip: a one-line lint suppression matching an existing in-repo pattern; no reusable cause-and-fix shape beyond what dev-cycle.bats already shows." (`docs/working/research-2026-12-09-counts-bats-sc2154.md:22`).

**Evidence:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:20-22`

---

## Claim 9: "`fa` now sets `A=docs/human-author/answers-12-09-26.txt`, the same value the default gave, and the comment above it drops `[NAME]` and names the file. Three lines changed; no assertion changed."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer judging the fix's blast radius
**Scope:** Covers the whole diff to the test file; does not separately establish runtime equivalence (Claim 11 does).

With no argument, `"docs/human-author/answers-${1:-12-09-26.txt}"` expands to `docs/human-author/answers-12-09-26.txt`, the new literal at `test/scripts/build-loop-orchestrator.bats:1211`. The file's diff is `6 +-`: lines 1207, 1208 (comment) and 1211 (assignment), three out and three in, none of them an `@test` body.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1207-1211`

---

## Claim 10: "shellcheck as gate 6 runs it: exit 0, no output (before the change: exit 1 with the SC2120 warning)."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** self-merge gate deciding whether gate 6 is green for this file
**Scope:** Covers this one file at HEAD under gate 6's flags; does not establish gate 6's result over every other shell file in the repo.

Command: `timeout 120 shellcheck -x -e SC1091 -s bash -S warning test/scripts/build-loop-orchestrator.bats` at 2026-12-10T04:35:26Z: exit 0, `sc-after.txt` is 0 bytes. The before half is Claim 2.

**Evidence:** `scripts/health-check.sh:529`; `sc-after.txt`, `sc-before.txt`

---

## Claim 11: "`bats test/scripts/build-loop-orchestrator.bats`: 68/68 ok, including the five cases the Q-450 merge added to this file (tests 51 to 55, named "brief 2026-12-09-answers-file-close-line")."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** self-merge gate deciding whether the fix weakened any test
**Scope:** Covers one run at HEAD; does not establish freedom from flakiness or confinement of the run (Claim 14).

Command: `timeout 590 bats test/scripts/build-loop-orchestrator.bats`, 04:35:37Z start, exit 0; `bats-orch.txt` opens `1..68`, holds 68 `^ok` lines and no `not ok`. Lines 51-55 are the five `@test` names that `git diff 6dbe468b^1 6dbe468b -- test/` adds to this file, each ending "(brief 2026-12-09-answers-file-close-line)", e.g. `ok 51 --cycle-diff and --land-cycle take a close from an owner's answers file with --file-answered: …`.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1222-1300`; `bats-orch.txt`, `bats-orch.rc`

---

## Claim 12: "The merge's sixth case is in `test/scripts/dev-cycle.bats` ("--check-answer holds a closing line from an answers file ..."): `bats -f 'answers-file-close-line' test/scripts/dev-cycle.bats` gave ok 1, exit 0"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** self-merge gate checking acceptance criterion 2
**Scope:** Covers the one dev-cycle.bats case at HEAD; does not establish the rest of dev-cycle.bats.

`git diff 6dbe468b^1 6dbe468b -- test/` adds exactly six `@test`s, five here and one in `test/scripts/dev-cycle.bats` starting "--check-answer holds a closing line from an answers file to that file". Command: `timeout 200 bats -f 'answers-file-close-line' test/scripts/dev-cycle.bats`, exit 0, output `1..1` / `ok 1 --check-answer holds a closing line from an answers file …`.

**Evidence:** commit 6dbe468b; `bats-dc.txt`, `bats-dc.rc`

---

## Claim 13: "All six ran against main's `scripts/build-loop.sh` and `scripts/lib/dev-cycle-read.sh` (this branch changes neither)."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:32`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer checking the brief's out-of-scope rule (no scripts/ change)
**Scope:** Covers the branch diff against main at d818f767; does not establish what main held when the author ran the tests before merging main in (c323e960 brought only docs files).

`git diff refs/heads/main HEAD --stat -- scripts/` prints nothing; the full branch stat lists only the six files under docs/ and `test/scripts/build-loop-orchestrator.bats`. The merge of main (c323e960) brought `docs/roadmap.md`, the brief, `docs/working/cycles/cycle-2026-12-09.md` and `docs/working/questions.md` only (`git diff --stat e8369b96 c323e960`).

**Evidence:** `git diff refs/heads/main...HEAD --stat` (paraphrased — no quote available because the claim covers absence of changes under scripts/)

---

## Claim 14: "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer weighing hermeticity of the test run
**Scope:** Covers this sandbox at this time; does not establish the probe result on another host.

Command: `timeout 60 scripts/confine-tests.sh --probe`, exit 3 (`confine.rc`), first line in `confine.txt`: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** `confine.txt`, `confine.rc`

---

## Claim 15: "`scripts/hermeticity-lint --root .`: exit 0."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer weighing hermeticity of the test run
**Scope:** Covers the lint at HEAD; does not establish hermeticity itself (the lint says it is triage).

Command: `timeout 120 scripts/hermeticity-lint --root .`, exit 0, ending at 04:36:23Z; output: `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.`

**Evidence:** `herm.txt`, `herm.rc`

---

## Claim 16: "Health check (… on the working tree later committed unchanged as 849705e3, under `timeout 580`): exit 0. Gate 6 printed `✓ test/scripts/build-loop-orchestrator.bats`; no `not ok` line in the test gate; the last lines were `── Running questions ──`, `✓ questions: structure valid, indexes current`, `All checks passed.`"

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:35`
**Type:** Behavioral
**Verification mode:** static
**Verdict:** Unverifiable
**Confidence:** Medium
**Legibility-target:** self-merge gate deciding whether the health check is green
**Scope:** Covers that the quoted lines are strings the script can print and that gate 6's per-file check for this file passes; does not establish the whole run's exit 0, the other gates, or the state after main was merged in (c323e960 changed docs/working/questions.md, which gate 14 checks).

Execution required; blocked by the caller's instruction not to run `scripts/health-check.sh` (about 10 minutes, holds a lock). What could be established: gate 6 prints `pass "$relpath"` (`scripts/health-check.sh:530`) through `pass() { green "  ✓ $*"; }` (`:85`), and its command passes for this file (Claim 10); `section "Running questions"` (`:1049`) is the last gate, called last in `main()` (`:1101-1114`, read whole), followed by `green "All checks passed."` (`:1118`) when `FAIL` is 0; `scripts/questions.sh:520` prints `"  ✓ questions: structure valid, indexes current"`. The file test gate (Claim 11) and lint (Claim 15) pass at HEAD.

**Evidence:** `scripts/health-check.sh:85`, `:474-536`, `:1043-1060`, `:1095-1121`; `scripts/questions.sh:520`

---

## Claim 17: "No doc change beyond the comment above `fa`."

**Location:** `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:37`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer checking acceptance criterion 4
**Scope:** Covers behaviour-documenting docs (skills, workflows, guides, README); does not count the unit's own records (research doc, brief Status, docs/reviews/ files), which the diff also adds.

The branch stat lists only the brief, the research doc, three docs/reviews/ records and the test file (paraphrased — no quote available because the claim covers absence of other doc changes).

**Evidence:** `git diff refs/heads/main...HEAD --stat`

---

## Claim 18: "# fa: the questions files on main with open entries Q-001 and Q-002 (answered [1] and drop in the owner's answers file A, docs/human-author/answers-12-09-26.txt), Q-008 (open but already holding an answer line), Q-009 (a [4] in A) and Q-007 (not in A), then a chore branch. FL ID N LINE: ID's closing line from A:LINE."

**Location:** `test/scripts/build-loop-orchestrator.bats:1207-1209`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** test author writing the next fa-based case
**Scope:** Covers what fa and FL write as read from their whole bodies (`:1210-1218`) and the fixture's `main` branch; does not establish how the gate reads these files.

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

Every item checks: Q-001 `[1]` and Q-002 `drop` in A, Q-008 open with `Q-008: [1]` in its entry, Q-009 `[4]` in A, Q-007 absent from A, then a `chore/` branch. The questions files are committed on `main` because `bl_setup` runs `git init -q -b main` (`test/lib/build-loop-fixtures.bash:24`) and `commit_all` (`:29`) commits on the current branch. FL prints `ID: [N] (from A:LINE)`.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1207-1218`, `test/lib/build-loop-fixtures.bash:24-29`

---

## Claim 19: "No caller passes an answers-file name to fa, so shellcheck gate 6 of the health check warned SC2120. fa now sets the default path directly." / "Notes: brief's first-preference fix; no assertion changed."

**Location:** commit 849705e3 message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** future reader of `git log` on the test file
**Scope:** Covers the commit's code change and its warning before and after; does not establish the health check's overall result (Claim 16).

Same evidence as Claims 2, 4, 6, 9 and 10: bare callers only, SC2120 at f67a6b00, exit 0 after, `A=docs/human-author/answers-12-09-26.txt` at `test/scripts/build-loop-orchestrator.bats:1211`. The commit touches only the research doc and the test file (`git show --stat 849705e3`).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1211`; `sc-before.txt`, `sc-after.txt`

---

## Claim 20: "Name the Q-450 merge's sixth case (in dev-cycle.bats) in place of test 10, fix the rename and grep-hit wording, fill in the health-check result." (e8369b96) / "acceptance criteria 1-4 met; see the research doc." (1ef53503)

**Location:** commit e8369b96 and commit 1ef53503 messages
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** self-merge gate and future reader of `git log`
**Scope:** e8369b96's description of its own edit is Verified (the `git diff 849705e3 e8369b96 -- docs/working/` hunks do exactly those four things); 1ef53503's "criteria 1-4 met" is Verified for criteria 1, 2, 4 and the confine/lint half of 3, but its health-check half of criterion 3 is Unverifiable here (Claim 16), which sets this compound claim's verdict.

The e8369b96 diff replaces "and test 10" with the dev-cycle.bats sixth case, "after renaming the file on main" with "writes a new one-line file … and `git rm`s `fa`'s file", "no matches found" with "two matches, neither relevant", and `Health check: HEALTH_RESULT` with the result line (paraphrased — no quote available because the hunks are four separate edits summarised above, each quoted in Claims 5, 7, 12 and 16). Criterion 3 asks to "run `scripts/health-check.sh` and quote its last lines" (`docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:18`); the doc quotes them, but the run could not be repeated.

**Evidence:** commits e8369b96, 1ef53503; `docs/working/briefs/2026-12-09-orchestrator-bats-sc2120.md:16-19`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
(none)

### Unverifiable
- **Claim 16** (`docs/working/research-2026-12-09-orchestrator-bats-sc2120.md:35`): the full health-check run (exit 0, last lines). Re-running `scripts/health-check.sh` at HEAD would verify it. That run would also cover main's questions.md merged in by c323e960, which the author's pre-merge run did not see.
- **Claim 20** (commits e8369b96 / 1ef53503): "criteria 1-4 met" rests on that same health-check run for criterion 3's first half.

---

## Goal-Alignment Note

**Success criterion (verbatim):** a report saved to the path named at the end of this prompt, structured per the code-fact-check skill, with "Commit: 1ef53503" as its first line; and the report's summary in your final message.

**Answered:** All claims about the code change, comment, research doc, brief Status line and commit messages were checked. The fix is exact: fa's three callers are bare, the old default equals the new literal, SC2120 is gone (exit 1 → 0 under gate 6's flags), the file passes 68/68, and the sixth Q-450 case passes. No incorrect or stale claim was found.

**Out of scope:** the three docs/reviews/ pass-1 records (context only). The brief's `Paths:` line does not list docs/reviews/; the sibling SC2154 unit handled its records the same way, which e8369b96 notes. No hallucination-log entry was added because no claim is Incorrect.

**Escalate:** nothing blocking. The only open item is the health-check run (Claims 16 and 20), which this pass could not repeat by instruction.
