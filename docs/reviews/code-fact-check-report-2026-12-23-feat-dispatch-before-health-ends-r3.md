Commit: 3b78ec0e

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-dispatch-before-health-ends
**Scope:** `git diff main...HEAD` (docs/reviews/ excluded, not read)
**Checked:** 2026-12-23
**Total claims checked:** 26
**Summary:** 21 verified, 5 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and none belongs in it.

**Executed evidence.** All of it ran in the checkout. `S` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-dispatch-before-health-ends/f3`.
- **E1:** `timeout 400 scripts/run-tests.sh test/scripts/build-loop-orchestrator.bats test/scripts/convention-migrations.bats --jobs 2`. Started 2026-12-23T16:07:22Z, exit 0, 90 of 90 ok. Output: `S/bats.txt`.
- **E2:** `timeout 100 bash S/probe.sh S $PWD`, about 16:08Z. This is my own throwaway-repo replay of a refused result land whose commit changes only the record. The gate's exit codes are in the output. Output: `S/probe.txt`.
- **E3:** `timeout 100 python3 S/count.py . 45b5dff4`, about 16:08Z. This is the source doc's appendix script. Output: `S/count.txt`.
- **Not saved to a file.** These ran about 16:08Z and are quoted inline:
  - `scripts/lib/migrations.sh check .` (exit 0) and `fingerprint .`
  - `git merge-tree --write-tree HEAD <branch>` for the two named branches
  - the process-group probe `S/pg.sh`

---

## Claim 1: "Amended 2026-12-23 … the iteration ends after the check, not after the dispatch as D12 says"
**Location:** `docs/working/plan-build-loop-handoff.md:119`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-automated-gate
**Scope:** Covers D12's wording and the skill's order; does not cover iterations with no check running, which still end after the dispatch.

D12 reads "After dispatch the iteration ends:", and the skill's step 10 now waits after dispatching.
**Evidence:** `docs/working/plan-build-loop-handoff.md:119`, `skills/dev-cycle/SKILL.md:1478-1506`

## Claim 2: "Size of the skill: 124,407 bytes before, 128,712 after"
**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:21`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-automated-gate
**Scope:** Covers main's copy, the merge base's copy and HEAD's; does not judge whether the growth was needed.

`wc -c` gives 124407 on main and at the merge base, and 128712 at HEAD.
**Evidence:** `skills/dev-cycle/SKILL.md:1`

## Claim 3: "Its test refuses a changed record template without one … No existing record needs changing … (Two blocks of 2026-12-10 say `unchanged since P` of a commit that had failed …)"
**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:25`, `scripts/lib/migrations.sh:169`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fingerprint, the old forms still being read, and the two blocks; does not establish that every historical record is well formed.

- `fingerprint .` prints `record f5728191c31cf91b`, the registry line's value, and `check` exits 0.
- The two blocks are iterations 2026-12-10-0427 and -0445 (UTC IDs). They sit in the file `cycle-2026-12-09.md`, not `cycle-2026-12-10.md`. The first reads "unchanged since 1e385d91… (failed there: SC2120, briefed)" (`:874`).
- A scan of all records for `unchanged since` a commit recorded as failed found only these two.

**Evidence:** `docs/working/cycles/cycle-2026-12-09.md:804`, `:874`, `:907`, `S/bats.txt`

## Claim 4: "Searched and left alone: nothing in docs/dev-cycle.md, README.md, AGENTS.md, GEMINI.md, guides/, workflows/ or global-instructions/ says when the cycle waits for the check"; the 2026-11-19 doc quotes the old order
**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:27`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-automated-gate
**Scope:** Covers a "health" / "health check" grep of the named paths; does not cover other files under docs/working/.

The nearest hit is `docs/dev-cycle.md:51`, "the health check the orchestrator runs every iteration", which gives no order. The dated doc's line 35 quotes "in the background, and wait for it to finish".
**Evidence:** `docs/dev-cycle.md:51`, `docs/working/research-2026-11-19-loops-wait-foreground.md:35`

## Claim 5: `record_kept` compares line for line, leaves out `9. land:` / `10. dispatch:` lines and allows additions only under `### Paths landed`; a changed `1.` line or a separate line refuses; three lands all read `chore`
**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:31-32`, `skills/dev-cycle/SKILL.md:1496-1497`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-automated-gate
**Scope:** Covers the last block on the base; an edit to an earlier block is Claim 6.

`function kept(l) { return l !~ /^(9\. land|10\. dispatch):/ }` (`scripts/build-loop.sh:2792`; excerpt ends there; RECORD_AWK and `record_kept` read to their ends). E1 test 48 passes.
**Evidence:** `scripts/build-loop.sh:2791-2835`, `S/bats.txt`

## Claim 6: Another session's block landing in between refuses the result; put main's copy back and commit, and the next iteration merges it and lands
**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:33`, `skills/dev-cycle/SKILL.md:1500-1505`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a commit that also carries other files and one that changes only the record; does not cover a git conflict when main is merged into WT (a stop by step 9) or a session that ends before its next iteration.

- E1 test 49 covers a commit carrying another file.
- E2 covers the record-only commit, using the skill's own merge flags:
  - The refusal text matches the skill's quote.
  - The restore commit is not empty and exits 0, because the merge commit held the edit. Its tree then equals main's.
  - The next iteration's merge exits 0, `--cycle-diff` prints `ok`, `--land-cycle` prints `landed chore/dev-cycle-2026-10-12-0300 …`, and `--main-log` reads it as `chore`.

**Evidence:** `scripts/build-loop.sh:2815-2835`, `S/probe.txt`, `S/bats.txt`

## Claim 7: The H2 table: each point where a session dies causes a run, never a skip
**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:35-47`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all seven rows against the skip rule as written and SINCE being the last block's `Main at:`; does not establish that an agent follows the rule.

- Rows 2 to 5 follow from the rule's own words: "no result (a session that ended first)", "read from the default branch and never from WT", "a commit since that is not `chore`".
- Row 6 ("the skip rests on a real pass") holds even when the other session's block reads `unchanged since P` from before a gate merge. SINCE is then that block's own older `Main at:`, so `--main-log` lists the gate merge and the check runs.

**Evidence:** `skills/dev-cycle/SKILL.md:493-507`, `scripts/build-loop.sh:2600-2620`

## Claim 8: The pre-mortem table: each item called "pinned" is pinned by a test
**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:49-66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-automated-gate
**Scope:** Covers the presence of an assertion for every row marked "pinned"; those assertions match text, not behaviour. One row's mechanism is Claim 9.

I matched each quoted rule to a string in E1 tests 39 and 40. The "gate test shows both refusals" row is test 48 (result on the `1.` line, and on its own line).
**Evidence:** `test/scripts/build-loop-orchestrator.bats:877-910`, `S/bats.txt`

## Claim 9: "A known red vanishes when the next iteration rewrites the release entry | The entry names the last recorded result when it was not a pass"
**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:65`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers when step 0.1 requires the line; does not cover how often the exception occurs.

The skill makes the whole line conditional: "once step 1 has started a check of W (…), a line saying … with the last recorded result named too when that was not a pass" (`skills/dev-cycle/SKILL.md:325`; the rest of step 0.1 read). After a red, the next iteration normally runs the check, so the line appears. If that iteration records `skipped: HC not prepared` or `skipped: HC not made`, no check starts, and nothing requires the rewritten entry to name the red.

Precise version: "…whenever this iteration started a check".
**Evidence:** `skills/dev-cycle/SKILL.md:325`, `skills/dev-cycle/SKILL.md:507-531`

## Claim 10: "The tests pin the skill's words, and one runs the real gate"
**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:68`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the count of new tests that call the gate; the next sentence (no test shows that a session follows the words) is not disputed.

Two new tests run the real gate, not one. The first is "a cycle record's landed 10. line takes…". The second is "a result refused because another session's block landed meanwhile…", which ends in `bl --land-cycle --main …`. A third new test runs the skill's slow-set command. The doc's own line 33 already cites "a second new test".

Precise version: "two run the real gate".
**Evidence:** `test/scripts/build-loop-orchestrator.bats:1109-1158`, `S/bats.txt`

## Claim 11: "`timeout` … puts its child in a process group of its own … A background Bash call leads its own session here, so `ps -s` finds the rest, except what a suite started with `setsid` (three suites do)"
**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:72`, `skills/dev-cycle/SKILL.md:516-518`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-automated-gate
**Scope:** Covers the mechanism and the suite count; I saw the session leadership on a foreground Bash call (PID = PGID = SID), not on a background one.

- After `kill -- -PGID`, `timeout 40 sleep 39` and its child were still listed by `ps -s SID`. Killing those PIDs left none.
- `setsid` is used in `test/init-firewall-rules.bats`, `test/cc-isolated-functions.bats` and `test/scripts/build-loop-orchestrator.bats`.

**Evidence:** `test/init-firewall-rules.bats:908`, `test/cc-isolated-functions.bats:2966`, `test/scripts/build-loop-orchestrator.bats:748`

## Claim 12: "Without it, `test/scripts/health-check.bats` inside that set waits for the lock with no limit"
**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-automated-gate
**Scope:** Covers the unbounded wait when nothing sets the variables; does not establish how likely a loop is to hold the lock.

The suite never sets `HEALTH_CHECK_LOCK_HELD` or `HEALTH_CHECK_LOCK_WAIT` (paraphrased — no quote available because the claim covers absence: grep returned nothing). Without a wait value, `take_lock` runs `flock "${w[@]}" …` with `w=()`.
**Evidence:** `scripts/health-check.sh:1070-1094`, `test/scripts/health-check.bats:13-21`

## Claim 13: FP-070 and FP-111 descriptions; the two open branches merge without conflict
**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:80-84`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-automated-gate
**Scope:** Covers the branches' tips today; a clean text merge does not show that the merged rules agree.

Both library entries match their glosses. `git merge-tree --write-tree HEAD` exits 0 for `feat/merge-entry-open-points` and for `fix/refused-range-line-conflict`.
**Evidence:** `docs/failure-patterns.md:212`, `docs/failure-patterns.md:253`

## Claim 14: The watch's numbers against section 5 (eight of ten, 5 minutes, none of five, 20.5 minutes, 3 in 48, 200 minutes)
**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:110-123`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-automated-gate
**Scope:** Covers agreement with the source doc and a recomputation of 20.5, 48, 9 and 31; "3 with no change to blame" was a hand reading there, which I did not redo.

E3's last six waits are 19, 37, 21, 17, 24 and 20, median 20.5. It also prints "runs 48, red 9 … dispatch after the check 31".
**Evidence:** `docs/working/research-2026-12-22-health-run-cost.md` section 5, `S/count.txt`

## Claim 15: health-check.sh "warns and can still exit 0 when `bats` or `shellcheck` is missing … The image has both"; neither the check nor the wait has a limit once the lock is taken
**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:127-128`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-automated-gate
**Scope:** Covers the script's branches and this sandbox; does not check the image's build file.

`warn "bats not installed, skipping"` is followed by `return`, and `warn` never sets `FAIL`. `/usr/bin/bats` and `/usr/bin/shellcheck` both exist here.
**Evidence:** `scripts/health-check.sh:411-414`, `scripts/health-check.sh:477-478`

## Claim 16: Step 1's skip rule and its near misses
**Location:** `skills/dev-cycle/SKILL.md:495-507`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with steps 0.2, 0.3, 0.5, 9 and 10, the record template and the newest records; does not establish an agent's compliance.

- The newest block (2026-12-23-1536) has `1. … health check unchanged since 199f0c7d…` and `10. dispatch: (after the land)`, so the old form still reads.
- When step 0.3 merged a commit, W differs from `Main at:`. The rule compares only the `1.` line's P with the `10.` line's, and both carry W.

**Evidence:** `docs/working/cycles/cycle-2026-12-23.md` last block, `skills/dev-cycle/SKILL.md:491-535`

## Claim 17: "a wait past an hour ends it with exit 75 having checked nothing, which step 10 records as `not run`"
**Location:** `skills/dev-cycle/SKILL.md:528-531`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-automated-gate
**Scope:** Covers the timeout path with `HEALTH_CHECK_LOCK_WAIT=3600`; the script's own checks exit only 0 or 1.

`[[ "$rc" -ne 75 ]] || red "gave up waiting … nothing was checked"`, then `exit "$rc"` (`scripts/health-check.sh`, `take_lock`; read whole). Step 10 lists "exit 75" under `not run`.
**Evidence:** `scripts/health-check.sh:1070-1094`

## Claim 18: "first the fix brief that the newest `10.` line reading `health check failed at` names" / a fix brief "takes the next free slot, ahead of all others"
**Location:** `skills/dev-cycle/SKILL.md:1439-1441`, `skills/dev-cycle/SKILL.md:1491`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers how a later iteration finds the brief that goes first; the normal, landed path works as written.

In the refused-land recovery, the `10.` line that named the brief is replaced by main's copy: "put main's copy of the record back … and its `0.` line names this result" (`:1503-1505`). The selection rule reads only a `10.` line. On the recovery path the carried brief is therefore just an "absent" brief, third in the order, or an older failed `10.` line decides. "Ahead of all others" is not delivered there. The brief is not lost, and the Wait rule still starts the next iteration at once.

Precise version: the selection rule also reads the brief that this iteration's `0.` line names.
**Evidence:** `skills/dev-cycle/SKILL.md:1437-1442`, `skills/dev-cycle/SKILL.md:1488-1506`

## Claim 19: "now wait … never by a wakeup"; "Exit 0 alone is a pass"; "A red fast set stops the slow one"; "this land is never skipped"
**Location:** `skills/dev-cycle/SKILL.md:1478-1500`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the script's exit codes, pr-prep step 5a's three classes and the skipped-land sentence above; does not cover a check that hangs.

`fail "Fast BATS suites failed — slow suites not run (fix fast first)"` then returns, and the script ends with `exit "$FAIL"`. The "skip this land" sentence now sends those two lines "with the check's result below", so the two rules do not conflict.
**Evidence:** `scripts/health-check.sh:434-438`, `workflows/pr-prep.md:315-330`, `skills/dev-cycle/SKILL.md:1470-1474`

## Claim 20: The `flock -w 3600 -E 75 -o … run-tests.sh --slow --jobs 8` line runs "under the check's own lock" (exit 75: did not run)
**Location:** `skills/dev-cycle/SKILL.md:1485-1488`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-automated-gate
**Scope:** Covers the lock path from a linked worktree, the held flag reaching the runner, and exit 75 with a holder; run with a stub runner and a 1 s wait, not the real slow set.

Both sides build the path from `rev-parse --path-format=absolute --git-common-dir` plus `/health-check.lock`. E1 test 50 passes.
**Evidence:** `scripts/health-check.sh:1073-1074`, `S/bats.txt`

## Claim 21: "the next iteration's step 0.3 merges that commit"
**Location:** `skills/dev-cycle/SKILL.md:1504`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether step 0.3's trigger matches this case; the merge itself works (Claim 6).

Step 0.3's trigger reads "When this session's previous iteration **stopped** after committing (its branch not in main)" (`:423-424`). Step 10 says of this same case "One refusal is no stop". The parenthesis fits and the intent is clear, but the two sentences disagree literally. Step 0.3 also covers only this session's previous iteration, so the carry is lost if the session ends first.

Precise version: step 0.3 "stopped after committing, or had its result's land refused".
**Evidence:** `skills/dev-cycle/SKILL.md:423-428`, `skills/dev-cycle/SKILL.md:1500-1505`

## Claim 22: The Wait rule's new first sentence, and "Otherwise, with a loop running…"
**Location:** `skills/dev-cycle/SKILL.md:1522-1525`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers whether it can be followed when it applies, and its order before the fallback and end-of-loop rules; the brief's priority after a refusal is Claim 18.

Both conditions are known at that moment: notifications are noted with their read time in steps 9 and 10, and slots come from `--settings`. The new sentence comes before "Otherwise every thread waits on the user: end the `/loop`", so it is not pre-empted.
**Evidence:** `skills/dev-cycle/SKILL.md:1522-1537`

## Claim 23: The flow diagram, "steps 2, 3, 4 and 4b … (not on the end of its health check)", the Rules' and step 0.3's plural lands, and the record template
**Location:** `skills/dev-cycle/SKILL.md:78`, `:272`, `:275`, `:428`, `:1307`, `:1333-1334`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-automated-gate
**Scope:** Covers every line matching "health", "HC", "step 10" or "the check" in the skill; found no sentence that still assumes the check has ended before step 10.

The template's `running at MAIN` is covered by step 1's note that a merged W is named "in MAIN's place".
**Evidence:** `skills/dev-cycle/SKILL.md:268-276`, `skills/dev-cycle/SKILL.md:1318-1343`

## Claim 24: Test names and comments of the five new tests
**Location:** `test/scripts/build-loop-orchestrator.bats:877-1158`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-automated-gate
**Scope:** Covers what each comment says its assertions do. The comment "Nothing in the skill still waits for the check before step 10" is true of the skill (Claim 23), but the test checks only three old phrases.

All five pass in E1 (tests 39, 40, 48, 49 and 50).
**Evidence:** `S/bats.txt`

## Claim 25: Commit 88904037's message, and the subjects of d2703c52 and 3b78ec0e
**Location:** commits 88904037, d2703c52, 3b78ec0e
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-automated-gate
**Scope:** Covers the messages against their diffs and section 5; does not judge the self-assigned confidence tags.

Section 5's "Files" names only the skill and the test file, so "the registry line … is not in section 5" holds. 3b78ec0e rewords two bullets in the research doc and one rubric row.
**Evidence:** `docs/working/research-2026-12-22-health-run-cost.md` section 5

## Claim 26: "the slow set run apart takes the check's lock for at most an hour"
**Location:** commit 51662a3f message
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers this one phrase; the message's other statements match the diff.

`flock -w 3600` bounds the wait for the lock, not how long it is held. 3b78ec0e corrected the same wording in the research doc ("waiting at most an hour for it"). Only the commit message keeps it, and rewriting history for it is not needed.
**Evidence:** `skills/dev-cycle/SKILL.md:1487`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 18** (`skills/dev-cycle/SKILL.md:1439`, `:1491`): Severity Low. After a refused result land, the fix brief is named only on the next `0.` line, which the "goes first" rule does not read. It loses its priority but is not lost.
- **Claim 21** (`skills/dev-cycle/SKILL.md:1504`): Severity Low. Step 0.3's trigger says "stopped", while step 10 says this case "is no stop".
- **Claim 9** (`docs/working/research-2026-12-23-dispatch-before-health-ends.md:65`): Severity Low. The entry names an earlier red only when this iteration started a check, not when the health checkout could not be made or prepared.
- **Claim 10** (`docs/working/research-2026-12-23-dispatch-before-health-ends.md:68`): Severity Informational. Two new tests run the real gate, not one.
- **Claim 26** (commit 51662a3f): Severity Informational. The hour bounds the wait, not the hold. No action needed.

### Unverifiable
None.

## Goal-Alignment Note
- **Success criterion:** a code-fact-check report with a verdict for every checkable claim in the diff.
- **Answered:** every item the brief listed. The recovery after a refused land works as written, including for a commit that then changes nothing but the record (E2, run against the real gate).
- **Out of scope:** the full health check and full suite (not run, as instructed), docs/reviews/, and whether a session follows the skill's words.
- **Escalate:** nothing blocking. Claims 18 and 21 are one-clause skill edits, if the author wants the recovery path to keep the fix brief's priority. No process of mine is still running, and the checkout is unmodified.
