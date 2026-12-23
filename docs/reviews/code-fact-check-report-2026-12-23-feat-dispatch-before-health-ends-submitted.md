Commit: 69c600ea

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-dispatch-before-health-ends (HEAD 69c600ea)
**Scope:** `git diff 3b78ec0e HEAD -- . ':!docs/reviews'`, the messages of bbd41a48 and 69c600ea, and eight submitted claims. I read skill steps 0.1, 0.3, 1, 7, 9 (record and land) and 10 whole.
**Checked:** 2026-12-23
**Total claims checked:** 26
**Summary:** 21 verified, 4 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Nothing here blocks the land, and I found no fail-open path. The one Incorrect is a commit-message sentence about the rubric, which becomes true once the rubric is updated. No claim matches the last five entries of the hallucination log, which is the only part I read. Nothing here belongs in that log.

**Provenance for "executed" claims.** F4 = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-dispatch-before-health-ends/f4`. All runs were at 2026-12-23T16:18Z.

| Log | Command (cwd) | Exit |
|---|---|---|
| F4/tests.log | `bats -f '2026-12-23-dispatch-before-health-ends' test/scripts/build-loop-orchestrator.bats` (checkout) | 0, 5 of 5 |
| F4/mig.log | `bats test/scripts/convention-migrations.bats` (checkout) | 0, 15 of 15 |
| F4/lock.log | `bats test/scripts/health-check-lock.bats` (checkout) | 0, 3 of 3 |
| F4/probe.log | `bash F4/probe.sh F4 CHECKOUT` (F4/p) | 0; the exit code of each part is in the log |

Byte counts, `migrations.sh check` and `rg` counts were run inline from the checkout. Their output is quoted below and was not saved to a file.

---

# Part A: the fixes

## Claim 1: "a release entry says so when no recorded pass covers its commit: the last pass, any later result, and that a check is running"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the step 0.1 text; does not establish that a session follows it.

`skills/dev-cycle/SKILL.md:325`: "unless a recorded health check pass covers M … a line giving the last commit that passed, any later result (…), and that what merged after that pass is not checked; while step 1's check of W runs, also that the day's record will give its result" (excerpt; step 0.1 continues to :383, read).

**Evidence:** `skills/dev-cycle/SKILL.md:287-383`

## Claim 2: "Step 9 | readers of old blocks also read the `10.` line; the record template"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:17`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row against step 9's list; the row was true before 69c600ea.

The list now also names the `0.` line: "`0.` (a refused result), `1.`, `4.`, `7.` and `10.`" (`skills/dev-cycle/SKILL.md:1308-1309`). Precise version: "also read the `10.` line and, after a refused land, the `0.` line".

**Evidence:** `skills/dev-cycle/SKILL.md:1304-1312`

## Claim 3: "124,407 bytes before, 128,904 after"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:21`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the committed file at the merge base and at HEAD; any further skill edit changes it.

`git show REV:skills/dev-cycle/SKILL.md | wc -c` printed "size HEAD: 128904 base: 124407 main: 124407".

**Evidence:** `skills/dev-cycle/SKILL.md:1-1536`

## Claim 4: "Two blocks of 2026-12-10, in `cycle-2026-12-09.md`, say `unchanged since P` of a commit that had failed"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count within that file; other record files were not searched.

- Line 804: "health check failed at 1e385d91…"
- Lines 874 and 907 (iterations 0427 and 0445): "unchanged since 1e385d91… (failed there"
- Every other `unchanged since` `1.` line in the file names a commit that an earlier line records as passed (paraphrased — no quote available because it covers about a dozen lines).

**Evidence:** `docs/working/cycles/cycle-2026-12-09.md:804`, `:874`, `:907`

## Claim 5: "Unless a recorded pass covers the entry's commit, the entry names the last pass and any later result; pinned"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rule and its pin. It does not cover a red recorded at a commit that also has a recorded pass (two sessions, or a flaky run). The entry is then silent about the red, which matches the "another session's pass" row the doc already accepts.

The test pins "a line giving the last commit that passed, any later result" (`test/scripts/build-loop-orchestrator.bats:890`), and it passes.

**Evidence:** `skills/dev-cycle/SKILL.md:325`, F4/tests.log

## Claim 6: "two run the real gate, and one runs the slow-set command"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:68`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this brief's five tests only.

- The tests at `:1109` and `:1135` call `bl --land-cycle` and `cd_is` (`--cycle-diff`).
- The test at `:1148` runs the skill's `( cd HC && flock …` line.
- The tests at `:877` and `:893` pin words.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:877-905`, `:1109-1158`, F4/tests.log

## Claim 7: "three suites do; `test/guides-paste-check.py` does the same from Python"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:72`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `setsid` in `test/` and `scripts/`, and `start_new_session` in the tests' Python files.

- `setsid` is run in three suites: `build-loop-orchestrator.bats`, `cc-isolated-functions.bats` and `init-firewall-rules.bats`.
- The Python file has "`start_new_session=True`" (`test/guides-paste-check.py:170`).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:748`, `test/cc-isolated-functions.bats:2966`, `test/init-firewall-rules.bats:908`, `test/guides-paste-check.py:170`

## Claim 8: "Three things found on the way … Q-482 … counts `8.` lines only … so the count should be `rg …`"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:125-129`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of three, the watch's current pattern, and that the new pattern parses and matches the existing `8.` lines. No `10.` line with such a reason exists yet to match.

- The watch says "Count with `rg -n '^8\. briefs: .*review by choice' docs/working/cycles/`" (`docs/working/watching.md:304`).
- Step 10 says "its path and any review reason go on the `10.` line" (`skills/dev-cycle/SKILL.md:1492`).

**Evidence:** `docs/working/watching.md:304`, `skills/dev-cycle/SKILL.md:1490-1494`

## Claim 9a: Step 0.1's release-entry line can be followed in each state

**Location:** `skills/dev-cycle/SKILL.md:325`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the states below; does not cover a repo with no recorded pass at all, where "the last commit that passed" has no value and the text does not say what to write.

Derived from `:325`, `:498-514`, `:527` and `:1068-1073`:

| State | What the line gives |
|---|---|
| Check running | Last pass, any later result, "not checked", and that the record will give the result |
| `unchanged since P`, nothing merged | No line: P covers M with only `chore` commits since |
| `unchanged since P`, then a step 7 merge | The rerun has a new M that P does not cover, so the line appears, with no "running" part |
| `skipped: HC not made` / `not prepared` | Last pass, then `skipped` as the later result |
| `failed at` earlier | Last pass, then `failed at P` and its fix brief, whether or not a check runs now |

The timing works: entries are written in WT ("so once it exists", `:354`), before step 9's land.

**Evidence:** `skills/dev-cycle/SKILL.md:325`, `:354`, `:491-534`, `:1068-1073`

## Claim 9b: "while step 1's check of W runs, also that the day's record will give its result (… and in step 7's rerun)"

**Location:** `skills/dev-cycle/SKILL.md:325`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the entry tells the owner when step 7 merged code after W; no wrong statement results, only a missing one.

69c600ea dropped the earlier words "that it does not cover what merged after W". After a step 7 merge, M is newer than W. The entry then says only that code after the older pass is unchecked and that the record will give a result. If W then passes, step 10 leaves the entry alone ("Unless it passed, a release entry this iteration wrote … is corrected", `:1499-1500`). The owner finds `passed at W` in the record, and only the SHA shows that it does not cover M. Precise version: "…will give its result, for W only".

**Evidence:** `skills/dev-cycle/SKILL.md:325`, `:1068-1073`, `:1499-1500`

## Claim 10: Step 0.3's trigger, "or had its check's result refused (step 10; its branch not in main)"

**Location:** `skills/dev-cycle/SKILL.md:423-427`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the record refusal that step 10 calls no stop. Any other refusal is a stop and falls under the sentence's first half.

Step 10 says "One refusal is no stop" and "the next iteration's step 0.3 merges that commit" (`:1502-1506`). The trigger now names exactly that case.

**Evidence:** `skills/dev-cycle/SKILL.md:420-428`, `:1501-1510`, `test/scripts/build-loop-orchestrator.bats:1135-1146`, F4/tests.log

## Claim 11: "only for what steps 0.1 (the last check's result), 0.5, 1, 2, 4, 4b and 7 take from the last ones, and step 10 …: `0.` (a refused result), `1.`, `4.`, `7.` and `10.` lines"

**Location:** `skills/dev-cycle/SKILL.md:1306-1310`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 0.1's part of the list; the line numbers listed are complete for the readers I read.

Step 0.1 now needs "the last commit that passed" plus "any later result" (`:325`), not just "the last check's result". That pass can be several blocks back. In `cycle-2026-12-09.md` the four blocks 1920 to 2207 all read `failed at`, and the last actual `passed at` line before them is the file's first block. The list says "only", so a literal reader could stop at the newest block. Precise version: "0.1 (the last pass and any later result)". The phrase is pinned at `test/scripts/build-loop-orchestrator.bats:890`.

**Evidence:** `skills/dev-cycle/SKILL.md:325`, `:1304-1312`, `docs/working/cycles/cycle-2026-12-09.md:10`, `:235-420`

## Claim 12: Template, "health check <running at W / unchanged since P / skipped: reason>"

**Location:** `skills/dev-cycle/SKILL.md:1326`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 1's three forms.

Step 1: "the `1.` line reads `health check running at W` (W below, in full)" (`:497-498`).

**Evidence:** `skills/dev-cycle/SKILL.md:497-514`, `:527`

## Claim 13: "the newest `10.` line (or, after a refused land, `0.` line) reading `health check failed at` names"

**Location:** `skills/dev-cycle/SKILL.md:1441-1443`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the two places match where step 10 puts the text. The template at `:1325` still shows only `0. digest: done`.

`:1507-1508`: "its `0.` line gives this result in the same words". Those words include the fix brief: "(then what failed, what the slow set showed, and the fix brief)" (`:1496-1497`).

**Evidence:** `skills/dev-cycle/SKILL.md:1440-1443`, `:1494-1508`

## Claim 14: Step 10's correction of the release entry still fits the new line

**Location:** `skills/dev-cycle/SKILL.md:1499-1508`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers failed, not-run and refused results; the passed case is claim 9b.

"Unless it passed, a release entry this iteration wrote (step 0.1) is corrected to say so." For `failed at` or `not run`, this replaces "the record will give its result" with a later result, a form the new line already allows. After a refused land the correction travels in the merged commit ("which carries the fix brief and the entry's correction").

**Evidence:** `skills/dev-cycle/SKILL.md:325`, `:1481-1510`

## Claim 15: Commit bbd41a48's message

**Location:** `skills/dev-cycle/SKILL.md:423`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every sentence of the message at that commit; its release-entry wording was replaced by 69c600ea.

- The run reports do show the gaps: r2 claim 8 and r3 claim 21 on step 0.3, r1 claim 21 and r3 claim 18 on the fix brief. Run 2 did not raise the fix brief; the message speaks of the three runs together.
- The diff adds "or had its check's result refused", "(or, after a refused land, `0.` line)", "check started or not, the last recorded result" and "running at W".

**Evidence:** `skills/dev-cycle/SKILL.md:423`, `:1326`, `:1442`, `docs/reviews/code-fact-check-report-2026-12-23-feat-dispatch-before-health-ends-r1.md`, `-r2.md`, `-r3.md`

## Claim 16a: Commit 69c600ea, "critics found no red or amber. This fixes two of their small findings…"

**Location:** `skills/dev-cycle/SKILL.md:325`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the severities and the two named fixes. The commit also records a third finding (the Q-482 count, API finding 2) in the research doc, which the message does not mention.

The critics' reports give one Low (security), one Low and one Informational (performance), and two Minor (API consistency). Both named gaps existed at bbd41a48 and are closed at `:325` and `:1308`.

**Evidence:** `docs/reviews/security-review-2026-12-23-feat-dispatch-before-health-ends.md`, `performance-review-…md`, `api-consistency-review-…md`

## Claim 16b: Commit 69c600ea, "the performance critic's two notes stay as they are, with reasons in the rubric"

**Location:** `docs/reviews/code-review-rubric-2026-12-23-feat-dispatch-before-health-ends.md:38-42`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric as it stands now, committed and in the working tree; "stay as they are" is true.

The rubric is still pass 1's ("Commit: 88904037"). Its performance rows C1 to C5 are pass 1's findings. Neither final-pass note is there: the up-to-an-hour lock wait before a known red's fix brief is dispatched, and the fixed `--jobs 8`. **The sentence becomes true once the final rubric has both rows with reasons**, so no amend is needed if that lands with the branch.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-feat-dispatch-before-health-ends.md:1-46`

---

# Part B

## Submitted Claims

The brief did not name the submitting critic for each claim. I name one only where that critic's own report endorses the same claim.

## Claim 17: "`--cycle-diff` refuses a result on the landed block's `1.` line or on its own line and accepts it at the head of the `10.` line"

**Submitted by:** api-consistency-reviewer (similar endorsement)
**Location:** `scripts/build-loop.sh:2791-2826`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the last landed block, with the own-line result placed directly after the `10.` line. The gate does not enforce "head": it ignores any change to a `9. land:` or `10. dispatch:` line, and it takes lines added under `### Paths landed`.

`function kept(l) { return l !~ /^(9\. land|10\. dispatch):/ }` (`:2792`). The test checks both refusals and accepts failed, not-run and passed forms.

**Evidence:** `scripts/build-loop.sh:2791-2827`, `test/scripts/build-loop-orchestrator.bats:1109-1133`, F4/tests.log

## Claim 18: "After a refused result land, putting main's copy of the record back lets the commit merge into the next iteration and land"

**Submitted by:** not stated in the brief
**Location:** `skills/dev-cycle/SKILL.md:1502-1508`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one foreign block landed in between and one other carried file; does not cover a merge conflict, which stays a stop.

The test gets the quoted refusal, restores the record, merges into the next branch, and checks "landed $N2" and that `fix.md` is on main.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1135-1146`, F4/tests.log

## Claim 19: "The slow-set line exits 75 without running anything while another process holds the lock, and otherwise passes `--slow --jobs 8` with HEALTH_CHECK_LOCK_HELD=1; it names the same lock file as take_lock"

**Submitted by:** not stated in the brief
**Location:** `skills/dev-cycle/SKILL.md:1489`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the free and held cases with a stub runner; the full 3600 s wait was not run.

The line does not exit 75 at once: it waits up to an hour first (`-w 3600`), and it runs normally if the lock frees in time. Probe results:
- Free: "ran --slow --jobs 8 held=1", exit 0.
- Held, with `-w 1`: no output, exit 75.
- Held, as written: still waiting when `timeout` cut it off at 3 s.

The lock file is the same: `take_lock` uses `git -C "$REPO_ROOT" rev-parse --path-format=absolute --git-common-dir`, then "`lk="$d/health-check.lock"`" (`scripts/health-check.sh:1075-1076`). The skill's own text ("waits … at most an hour" in the research doc, "exit 75: the slow set did not run") is right. Only the submitted wording is loose.

**Evidence:** `scripts/health-check.sh:1072-1094`, F4/probe.log, F4/tests.log

## Claim 20: "Step 1 requires the previous block to be read from the default branch and runs the check on a missing result, `failed at`, `not run` or a different SHA"

**Submitted by:** not stated in the brief
**Location:** `skills/dev-cycle/SKILL.md:498-507`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text; whether a session follows it cannot be tested here.

"read from the default branch and never from WT", and "Anything else runs the check: a commit since that is not `chore`, another SHA, `failed at`, `not run`, no result (a session that ended first), or `passed at` later in the `10.` line."

**Evidence:** `skills/dev-cycle/SKILL.md:491-534`

## Claim 21: "The slow set run apart cannot start a nested full suite, because test/scripts/health-check.bats exports HEALTH_CHECK_SKIP_BATS=1"

**Submitted by:** performance-reviewer
**Location:** `scripts/health-check.sh:406-409`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard (run) and which suites run the script (read). `health-check.bats` itself was not run.

- `export HEALTH_CHECK_SKIP_BATS=1` is at `test/scripts/health-check.bats:19`.
- The two places that unset it (`:299`, `:610`) pass a stub runner.
- The only other suite that runs the script, `health-check-lock.bats`, is tagged fast and uses a stub.
- With the variable set, the probe printed "BATS gate skipped (nested run…)" and called no runner.

**Evidence:** `test/scripts/health-check.bats:19`, `:299`, `:610`, `scripts/health-check.sh:403-409`, F4/probe.log

## Claim 22: "`flock -o` keeps the lock's descriptor from the child, so a process a suite leaves behind does not hold the lock"

**Submitted by:** performance-reviewer
**Location:** `skills/dev-cycle/SKILL.md:1489`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `health-check.lock` only. `run-tests.sh`'s own `.bats/lock` is deliberately inherited by a suite's processes ("held until bats and every process it started have exited").

With `-o` and a leftover child still alive, relocking exits 0. Without `-o`, it exits 75.

**Evidence:** `scripts/health-check.sh:1066-1068`, F4/probe.log, F4/lock.log (test 2)

## Claim 23: "After a red fast set, the checks after check_bats still run, so running only the slow set apart covers what was missed"

**Submitted by:** performance-reviewer
**Location:** `scripts/health-check.sh:434-438`, `:1105-1114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a fast set that exits non-zero; does not cover a check that was killed, which step 10 records as `not run`. The `--slow` run uses the same report gating, so suites gated out there stay unrun either way.

I sourced the real script, replaced the other checks with name-printing stubs and used a runner that fails `--fast`. `check_shellcheck` through `check_questions_doc` all ran after the failure, `--slow` was never called, and the exit was 1. The runner fails on an untagged suite, so fast and slow together cover every file.

**Evidence:** `scripts/health-check.sh:403-450`, `:1096-1123`, `scripts/run-tests.sh:200-234`, F4/probe.log

## Claim 24: "The registry line's hash matches the record template"

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/lib/migrations.sh:169`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the template at HEAD; any edit inside the template block changes the hash.

`migrations.sh fingerprint` prints "record 6aa0314ca174b86b", the hash on line 169, and `migrations.sh check` exits 0. Main has no such line, so changing its hash on this branch breaks no append-only rule.

**Evidence:** `scripts/lib/migrations.sh:120-169`, F4/mig.log

---

## Claims Requiring Attention

All are Severity Low. Legibility-target: for-author, except 16b and 19 (for-orchestrator-synthesis).

### Incorrect
- **Claim 16b** (`docs/reviews/code-review-rubric-…md:38-42`): 69c600ea says the performance critic's two final-pass notes have reasons in the rubric, but the rubric does not hold them yet. Add both rows.

### Stale
None.

### Mostly Accurate
- **Claim 2** (`docs/working/research-2026-12-23-dispatch-before-health-ends.md:17`): the Step 9 row should also name the `0.` line.
- **Claim 9b** (`skills/dev-cycle/SKILL.md:325`): the entry no longer says the running check does not cover what merged after W. If W passes, nothing adds it.
- **Claim 11** (`skills/dev-cycle/SKILL.md:1307`): "the last check's result" should read "the last pass and any later result". The phrase is pinned by a test.
- **Claim 19** (submitted wording): exit 75 comes only after a wait of up to an hour. No text in the branch needs changing.

A skill edit for 9b or 11 also changes the byte count in claim 3. Neither touches the template, so the registry hash stays.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** "a verdict for every submitted claim below and for every checkable claim in the last two fix commits."
- **Answered:** all eight submitted claims and every changed sentence, including each question in Part A.
- **Out of scope:** the whole health check and full suite (not run, as told), and whether sessions follow the text.
- **Escalate:** nothing blocks the land. Claim 16b needs the rubric update before the branch lands. Claims 9b and 11 are optional one-phrase edits.

My probes have exited, and I edited nothing in the checkout. It already had modified and untracked files under `docs/reviews/` when I started.
