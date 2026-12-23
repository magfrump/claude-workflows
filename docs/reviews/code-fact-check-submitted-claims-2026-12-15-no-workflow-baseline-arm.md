Commit: 9bcb7e1f

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm (branch feat/no-workflow-baseline-arm)
**Scope:** `git diff 3147a00a..19b702d5` as those lines stand at HEAD 9bcb7e1f; submitted claims 17-20 only (no harvested claims)
**Checked:** 2026-12-23
**Total claims checked:** 4
**Summary:** 4 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

`docs/reviews/hallucination-patterns.md` was read first; no logged pattern matches these claims.

Execution provenance. Captured outputs are in the review scratch directory `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-15-no-workflow-baseline-arm/sub/` (written `SUB/` below), because this report is the only file this pass may write in the checkout. No probe was left running.

- **P1**, cwd the worktree root: `export REPORT_ARM=bogus; timeout 500 bats --tap test/generate-reports.bats test/generate-reports-web-grant.bats test/generate-reports-arm.bats`. Exit 0; 2026-12-23T20:50:34Z to 20:51:03Z. Output: `SUB/bogus-bats.txt`.
- **P2** (control), cwd `SUB/ctl`, a `git archive HEAD` export with the two older suites replaced by their 3147a00a versions (since removed): `REPORT_ARM=bogus timeout 400 bats --tap test/generate-reports.bats test/generate-reports-web-grant.bats`. Exit 1; 2026-12-23T20:51:40Z to 20:51:49Z. Output: `SUB/bogus-control-3147a00a.txt`.
- **P3**, cwd the worktree root: `git diff 19b702d5 HEAD -- test/generate-reports.bats test/generate-reports-web-grant.bats`. Exit code not recorded; 2026-12-23T20:51:25Z. Output: `SUB/merge-diff.txt`.
- **P4**, cwd the worktree root: `timeout 100 bash SUB/unset-bench.bash`. Exit 0; 2026-12-23T20:51:18Z to 20:51:25Z. Output: `SUB/unset-bench.txt`.

---

## Submitted Claims

## Claim 17: "with REPORT_ARM exported as an invalid value (`bogus`), the three generator suites pass at HEAD."

**Submitted by:** security-reviewer, api-consistency-reviewer
**Legibility-target:** security-reviewer, api-consistency-reviewer
**Location:** `test/generate-reports.bats:18`, `test/generate-reports-web-grant.bats:18`, `test/generate-reports-arm.bats:21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one serial run of the three suites at 9bcb7e1f with `REPORT_ARM=bogus` exported; does not establish the result for other invalid values, for exported CLAUDE_MODEL or CLAUDE_FLAGS, for `--jobs` runs, or for other suites that call the generator.

P1 printed the plan line `1..62`, with 62 `ok` lines, 0 `not ok` lines and exit 0. All three suites drop the variable in `setup()` with the same line:

```bash
# test/generate-reports.bats:18, test/generate-reports-web-grant.bats:18, test/generate-reports-arm.bats:21
  unset CLAUDE_MODEL CLAUDE_FLAGS REPORT_ARM
```
(one line of each `setup()`; the rest of all three was read.)

The control shows the line is what makes them pass. With the 3147a00a versions of the two older suites, which lack `REPORT_ARM` on that line, P2 printed `1..54`, 2 `ok` and 52 `not ok`, exit 1. The generator refuses the value when it does arrive:

```bash
# test/skills/generate-reports.bash:140-143
  *)
    echo "Error: REPORT_ARM must be skill or no-workflow, got $(printf '%q' "$REPORT_ARM")" >&2
    exit 1
    ;;
```
(excerpt is the last arm of the `case` at :137-144, read.)

**Evidence:** `test/generate-reports.bats:18`, `test/generate-reports-web-grant.bats:18`, `test/generate-reports-arm.bats:21`, `test/skills/generate-reports.bash:136-144`, `SUB/bogus-bats.txt`, `SUB/bogus-control-3147a00a.txt`

---

## Claim 18: "CLAUDE_MODEL, CLAUDE_FLAGS and REPORT_ARM are the only CLAUDE_* or REPORT_ARM variables test/skills/generate-reports.bash reads from the caller's environment."

**Submitted by:** api-consistency-reviewer
**Legibility-target:** api-consistency-reviewer
**Location:** `test/skills/generate-reports.bash:122-125`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the generator and everything it loads (`runner-contract.bash`, `transcript.jq`, every committed `runner.bash`); does not establish which CLAUDE_* variables the `claude` child process reads from the environment it inherits, nor that no variable outside the CLAUDE_*/REPORT_ARM names affects a run (PATH and TMPDIR do).

The generator's reads of the three variables:

```bash
# test/skills/generate-reports.bash:136
REPORT_ARM="${REPORT_ARM:-skill}"
# test/skills/generate-reports.bash:183
if [ "$FIXTURE_BASH" = "deny-record" ] && [ -n "${CLAUDE_FLAGS:+${CLAUDE_FLAGS//[[:space:]]/}}" ]; then
# test/skills/generate-reports.bash:250-251
  if [ -n "${CLAUDE_MODEL:-}" ]; then
    model_args=(--model "$CLAUDE_MODEL")
# test/skills/generate-reports.bash:335
      ${CLAUDE_FLAGS:-} \
```
(single lines from a file read in full, :1-449; `generate_one` runs :214-407.)

There is no other read (paraphrased — no quote available because the claim covers absence of code): `grep -nE 'CLAUDE_|REPORT_ARM'` over the generator, `runner-contract.bash`, `transcript.jq` and all `test/skills/*/runner.bash` finds only these three names, all in the generator. A grep of the shell files for indirect reads (`${!`, `printenv`, `env`, `compgen`, `declare -n`, `eval`) finds only prose and `echo` text, and `transcript.jq` uses neither `$ENV` nor `env`. The header's "Environment:" list (:121-125) names the same three.

**Evidence:** `test/skills/generate-reports.bash:121-125`, `test/skills/generate-reports.bash:136-144`, `test/skills/generate-reports.bash:161-164`, `test/skills/generate-reports.bash:183-184`, `test/skills/generate-reports.bash:250-251`, `test/skills/generate-reports.bash:335`, `test/skills/runner-contract.bash:27-33`

---

## Claim 19: "the merges of main added only a comment and `cd /` to the two older suites' teardown(); the unset in setup() runs before any generator call."

**Submitted by:** api-consistency-reviewer
**Legibility-target:** api-consistency-reviewer
**Location:** `test/generate-reports.bats:18`, `test/generate-reports.bats:44-50`, `test/generate-reports-web-grant.bats:18`, `test/generate-reports-web-grant.bats:71-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the whole 19b702d5..HEAD diff of the two suite files and the order of `unset` and generator calls within them; does not establish what the merges changed elsewhere (six files under `test/skills/` differ, none of them the generator, its contract or `transcript.jq`), nor whether the added comment's account of the getcwd warning is right.

P3 shows one hunk per file, identical in content, four lines added and none removed:

```diff
 teardown() {
+  # Leave the dir before removing it: bats runs rm after teardown, and an rm
+  # that is a /bin/sh script (Claude Code's rm guard) prints 'sh: 0: getcwd()
+  # failed' from a deleted cwd (research-2026-12-15-health-check-getcwd-warning).
+  cd /
   rm -rf "$TEST_TMPDIR"
 }
```

They came in with 49977f32 through the merge 9bcb7e1f. `teardown()` runs after each test body, so `cd /` cannot affect the `unset`.

In both files the `unset` is at line 18, inside `setup()`, which bats runs before each test. `setup()` only assigns the generator's path before it:

```bash
# test/generate-reports.bats:14-18 (web-grant:17-18 has the same GEN and unset lines)
  GEN="$TEST_TMPDIR/test/skills/generate-reports.bash"
  # The caller's environment must not reach the argv under test, and the stub
  # lists its working directory, which must not be the repo root (395k files
  # there made this suite take 10-14 s).
  unset CLAUDE_MODEL CLAUDE_FLAGS REPORT_ARM
```
(excerpt ends :18; enclosing `setup()` continues to :42, and to :69 in the web-grant suite — read; neither remainder calls the generator.)

Every `bash "$GEN"` call is in a test body, and neither file has a `setup_file` or top-level generator call (paraphrased — no quote available because the claim covers absence of code; both files were read in full). Some tests then set CLAUDE_MODEL or CLAUDE_FLAGS for a single call on purpose, for example `CLAUDE_MODEL="m" CLAUDE_FLAGS="--verbose" run bash "$GEN" demo` in the web-grant suite.

**Evidence:** `test/generate-reports.bats:9-50`, `test/generate-reports-web-grant.bats:12-77`, `SUB/merge-diff.txt`

---

## Claim 20: "adding REPORT_ARM to the existing `unset` line starts no process and adds no measurable time to either suite's setup()."

**Submitted by:** performance-reviewer
**Legibility-target:** performance-reviewer
**Location:** `test/generate-reports.bats:18`, `test/generate-reports-web-grant.bats:18`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cost of the extra name on the `unset` line, measured in an isolated loop; does not establish the total time of either `setup()` or suite, which was not compared before and after.

`unset` runs inside the shell: `type unset` prints `unset is a shell builtin`, and the changed line has no substitution or pipe that could fork:

```bash
# line 18 of both suites
  unset CLAUDE_MODEL CLAUDE_FLAGS REPORT_ARM
```

P4 timed 200,000 iterations of each form, two rounds, each iteration also exporting REPORT_ARM:

| Form | Round 1 | Round 2 |
|---|---|---|
| two names | 7,836 ns | 8,350 ns |
| three names | 8,954 ns | 8,682 ns |

The added name costs about 0.3 to 1.1 microseconds, no larger than about twice the 0.5 microsecond spread between the two-name rounds. It runs once per test. The same `setup()` starts several processes, among them `mktemp`, `mkdir`, `cp` and `chmod` (`test/generate-reports.bats:10-13`, `:40`), so the addition cannot be seen in its time.

"Starts no process" rests on the builtin and the line's text; `strace` is not installed, so no system-call trace was taken.

**Evidence:** `test/generate-reports.bats:9-42`, `test/generate-reports-web-grant.bats:12-69`, `SUB/unset-bench.bash`, `SUB/unset-bench.txt`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
None.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to the output path below, structured per the code-fact-check skill's "Submitted claims" section."
- **Answered:** claims 17-20, all Verified: 17, 19 and 20 by execution, 18 by reading.
- **Out of scope:** harvesting other claims; the Stage 1 claims 1-16; files the merges changed other than the two suites.
- **Escalate:** nothing.
