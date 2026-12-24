# Code Fact-Check Report

**Commit:** 3b78ec0e
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-2026-12-23-dispatch-before-health-ends
**Scope:** `git diff main...HEAD`, without docs/reviews/
**Checked:** 2026-12-23
**Total claims checked:** 28
**Summary:** 19 verified, 7 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

Merged from the three runs beside this file (`-r1`, `-r2`, `-r3`), most severe verdict first. Everything but claims 24 and 27 that is not Verified was fixed in bbd41a48. That commit, the next one and the critics' routed claims were then checked in the `-submitted` report. Logs named in a claim are its run's own scratch files and are not kept.

---

## Claim 1: D14 amendment: the check no longer blocks; "the iteration ends after the check, not after the dispatch as D12 says"

**Location:** `docs/working/plan-build-loop-handoff.md:119`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with D12 and with skill steps 1 and 10; does not establish that sessions follow it.
**Legibility-target:** for-orchestrator-synthesis

D12 reads "After dispatch the iteration ends:" (`plan-build-loop-handoff.md:102`). Step 10 says "now wait for the check inside this iteration".
**Evidence:** `docs/working/plan-build-loop-handoff.md:102`, `skills/dev-cycle/SKILL.md:1479-1509`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 2: "124,407 bytes before, 128,712 after"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:21`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the size at HEAD and on main; any further skill edit makes it stale.
**Legibility-target:** for-automated-gate

`wc -c` gives exactly 128712 and 124407.
**Evidence:** `misc.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 3: One `none:` line; its test refuses a changed template without one; "Two blocks of 2026-12-10 say `unchanged since P` of a commit that had failed", with no effect

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:25`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the registry test and the two blocks. Does not establish anything about other wordings in old records.
**Legibility-target:** for-orchestrator-synthesis

The blocks are iterations 2026-12-10-0427 ("unchanged since 1e385d91… (failed there: SC2120, briefed)") and -0445. Iteration -0415 reads "health check failed at 1e385d91…". All three sit in `cycle-2026-12-09.md`, not in the 2026-12-10 file. The dates are right, but a reader opening the 2026-12-10 file will not find them. The newest block on main, 2026-12-23-1536, reads `unchanged since 199f0c7d…`, a commit recorded as passed at 1038.
**Evidence:** `docs/working/cycles/cycle-2026-12-09.md`, `docs/working/cycles/cycle-2026-12-23.md:393`, `bats.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 4: Nothing in dev-cycle.md, README, AGENTS, GEMINI, guides, workflows or global-instructions says when the cycle waits; the 2026-11-19 doc quotes the old order

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:27`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listed locations, searched for "health check"; other wordings were not searched.
**Legibility-target:** for-orchestrator-synthesis

The only orchestrator mention is `docs/dev-cycle.md:51`, "the health check the orchestrator runs every iteration", which gives no order. The dated doc's row W12 quotes "in the background, and wait for it to finish".
**Evidence:** `docs/dev-cycle.md:51-52`, `docs/working/research-2026-11-19-loops-wait-foreground.md:35`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 5: What `record_kept` compares; three lands of one branch all read `chore`

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:31-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a changed `1.` line, a result on its own line, and a changed `10.` line. Does not establish anything about what the `10.` line may hold: the gate does not check it.
**Legibility-target:** for-orchestrator-synthesis

`function kept(l) { return l !~ /^(9\. land|10\. dispatch):/ }` (RECORD_AWK), and additions pass only between `### Paths landed` and the next `### `. The gate test passes.
**Evidence:** `scripts/build-loop.sh:2780-2834`, `bats.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2: "the gate does not check what the `10.` line may hold"

---

## Claim 6: Another session's later block makes our edit refuse; merged as it is, that commit would refuse the next land too; restoring main's copy fixes it

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both blocks in the same day's file. "Would refuse the next land too" follows from the `cmp -n` prefix rule and the test's refusal on the first branch; no test runs that exact next land.
**Legibility-target:** for-orchestrator-synthesis

The code compares the text before the base's last block with `cmp -s -n "$k" "$2" "$3"` and refuses on a difference.
**Evidence:** `scripts/build-loop.sh:2815-2822`, `bats.txt`, `probe.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "does not cover a git conflict when main is merged into WT"

---

## Claim 7: The H2 table: a session that dies at any point causes a run, never an unearned skip

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:39-47`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all seven rows against skill steps 0.2, 0.3, 1, 7, 9 and 10, for an agent that follows the text. Does not establish compliance.
**Legibility-target:** for-orchestrator-synthesis

- "A skip rests on a real pass" holds with two sessions. The next iteration's SINCE is the last block's own `Main at:`, so any code merged after that block's commit shows as a `gate` or `other` line and forces a run.
- A chained `unchanged since P` carries only `chore` commits since P.
- Step 7 merges come after `Main at:`, so the next iteration lists them.

(Paraphrased, no quote available because the invariant comes from several steps read together.)
**Evidence:** `skills/dev-cycle/SKILL.md:383-420`, `:493-507`, `:1320-1355`, `scripts/build-loop.sh:2543-2618`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: "does not establish that a recorded pass is correct if the orchestrator writes it wrongly"

---

## Claim 8: The pre-mortem table: each row marked "pinned" is pinned by a test

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:51-66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the presence of a passing assertion on each rule's words. The pins are string matches on the skill, not behavior.
**Legibility-target:** for-orchestrator-synthesis

I matched every "pinned" row to a string in the tests at `:877` or `:893`. "The gate test shows both refusals" is also right: the test makes the `1.` line and own-line cases refuse.
**Evidence:** `test/scripts/build-loop-orchestrator.bats:877-910`, `:1109-1133`, `bats.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 9: "The tests pin the skill's words, and one runs the real gate."

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:68`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count only; does not question that no test shows a session following the words.
**Legibility-target:** for-author

- **Severity:** Low

This was true at 88904037. Since 51662a3f two tests run the real gate: `:1109`, and `:1135`, which calls `cd_is …` and `bl --land-cycle --main …`. A third (`:1148`) runs the skill's lock command. The doc itself says "[observed: a second new test]" at `:33`. Precise version: "two run the real gate, and one runs the slow-set command".
**Evidence:** `test/scripts/build-loop-orchestrator.bats:1109`, `:1135-1146`, `:1148-1157`

**Replicate verdicts:** r1=Stale · r2=Stale · r3=Mostly accurate
**Replicate annotations:** none

---

## Claim 10: "except what a suite started with `setsid` (three suites do)"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:72`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers suites that start a new session by the `setsid` command or Python's equivalent; does not cover indirect ways through other tools.
**Legibility-target:** for-author

Three suites call the `setsid` command: `init-firewall-rules.bats:908`, `cc-isolated-functions.bats:2966` and `build-loop-orchestrator.bats:748`. A fourth leaves the session by another route: `guides-paste-check.bats` uses `test/guides-paste-check.py`, whose `:170` passes `start_new_session=True`. Precise version: "three use `setsid`, and one starts a session from Python". The practical effect is small.

**Evidence:** `test/guides-paste-check.py:170`, `test/init-firewall-rules.bats:908`, `test/cc-isolated-functions.bats:2966`, `test/scripts/build-loop-orchestrator.bats:748`

**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r3: session leadership seen on a foreground call; r2 saw it on a background one

---

## Claim 11: Without the lock, health-check.bats waits with no limit; the check has no time limit beyond the hour's wait

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:75-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `take_lock` and the suite's calls; does not measure how likely contention is.
**Legibility-target:** for-orchestrator-synthesis

The suite runs `run bash "$SCRIPT"` and sets no `HEALTH_CHECK_LOCK_*` variable. `take_lock` adds `-w` only when `HEALTH_CHECK_LOCK_WAIT` is set, and `main` has no other timeout.
**Evidence:** `test/scripts/health-check.bats:29`, `scripts/health-check.sh:1073-1094`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 12: Gotchas: FP-070 and FP-111; no conflict with the two open branches; the reader-test prior art

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:81-91`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the branches' tips at check time; later commits on them are not covered.
**Legibility-target:** for-orchestrator-synthesis

Both `merge-tree` runs exit 0 with no conflict lines. The entries are at `docs/failure-patterns.md:212` and `:253`. The reader-test wait is at `SKILL.md:1231-1233`.
**Evidence:** `misc.txt`, `docs/failure-patterns.md:212,253`, `skills/dev-cycle/SKILL.md:1231-1233`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 13: The watch's numbers against section 5 (8 of 10, 5 minutes, none of five, 20.5, 3 in 48)

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:119-123`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 3 in 48, 20.5, and agreement with section 5. "None of five" was compared with the source text only.
**Legibility-target:** for-orchestrator-synthesis

The source's script prints 48 runs and 9 red. Its last six waits are 19, 37, 21, 17, 24 and 20, median 20.5. The 3 comes from the source's hand reading.
**Evidence:** `misc.txt`, `docs/working/research-2026-12-22-health-run-cost.md:134-136`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 14: health-check.sh warns and can still exit 0 when `bats` or `shellcheck` is missing

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:128`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script; "the image has both" was not checked beyond `bats` running here.
**Legibility-target:** for-orchestrator-synthesis

`warn "bats not installed, skipping"` (`:412`, the function continues, read) and `warn "shellcheck not installed, skipping"` (`:478`). `warn` never sets FAIL.
**Evidence:** `scripts/health-check.sh:412`, `:478`, `:1122`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2: exit 0 can hide a missing `bats`

---

## Claim 15: Registry line `record-1-10-health-running`: "step 1 still reads the older passed at and unchanged since forms"

**Location:** `scripts/lib/migrations.sh:169`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fingerprint, append-only order and the step 1 text.
**Legibility-target:** for-automated-gate

Step 1 reads: "its `1.` line reads `passed at P` or `unchanged since P`". The registry suite passes.
**Evidence:** `skills/dev-cycle/SKILL.md:502-503`, `bats.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 16: "A known red vanishes when the next iteration rewrites the release entry | The entry names the last recorded result when it was not a pass"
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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** none

---

## Claim 17: Step 1's skip rule

**Location:** `skills/dev-cycle/SKILL.md:498-507`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with steps 0.2, 0.3, 9 and 10 and with the ten newest real blocks. No real record in the new form exists yet.
**Legibility-target:** for-orchestrator-synthesis

- All ten 2026-12-23 blocks from 0815 on read `health check passed at SHA` or `health check unchanged since SHA`, so the old branch of the rule matches them.
- Step 0.2 reads the record with `ls-tree` and `show`, "never from a working tree", which agrees with "never from WT".
- Step 0.5 leaves step 1's check to its own rule in a light pass.

**Evidence:** `docs/working/cycles/cycle-2026-12-23.md:10-393`, `skills/dev-cycle/SKILL.md:383-388`, `:483-484`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 18: Exit 75 after an hour's wait means nothing was checked; step 10 records `not run`

**Location:** `skills/dev-cycle/SKILL.md:528-531`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the code path. `health-check-lock.bats` test 3 also passed, but its log was not kept.
**Legibility-target:** for-orchestrator-synthesis

`flock "${w[@]}" -E 75 -o "$lk" …` then `gave up waiting for health-check.lock after …: nothing was checked`, then `exit "$rc"`. The script's own exits are 0 or 1.
**Evidence:** `scripts/health-check.sh:1086-1093`, `:1122`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 19: The template's `1.` line, "health check <running at MAIN / …>"

**Location:** `skills/dev-cycle/SKILL.md:1324`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the placeholder name; the skip rule is unaffected as long as both lines carry the same SHA.
**Legibility-target:** for-author

- **Severity:** Low

Step 1 says the line reads `health check running at W`, and that W is "MAIN, or step 0.3's merge of an earlier iteration's commit, which the `1.` line then names in MAIN's place". The template names only MAIN. The refused-land recovery makes the W ≠ MAIN case a planned one. The old template had the same gap (`passed at MAIN`). Precise version: `running at W`. That changes the template's fingerprint, so the registry line must change with it.
**Evidence:** `skills/dev-cycle/SKILL.md:496-497`, `:508-509`, `:1324`

**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Verified
**Replicate annotations:** none

---

## Claim 20: Step 9's list of who reads earlier blocks

**Location:** `skills/dev-cycle/SKILL.md:1306-1308`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reader list; does not establish that an agent would skip step 0.1's read because of it.
**Legibility-target:** for-author

- **Severity:** Low

The text is "reading them **only** for what steps 0.5, 1, 2, 4, 4b and 7 take from the last ones, and step 10 (a failed check's fix brief)". This branch gave step 0.1 a read of earlier blocks too: "with the last recorded result named too when that was not a pass (`failed at P` and its fix brief, or `not run`)". That result is on an earlier block's `10.` line, so the "only" list should name step 0.1.
**Evidence:** `skills/dev-cycle/SKILL.md:1306-1308`, `:334`

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=—
**Replicate annotations:** none

---

## Claim 21: The fix brief "takes the next free slot, ahead of all others", found by "the newest `10.` line reading `health check failed at`"

**Location:** `skills/dev-cycle/SKILL.md:1439-1441`, `:1487-1490`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how step 10 finds the brief. The normal path works, including when later passes sit on newer `10.` lines.
**Legibility-target:** for-author

- **Severity:** Low

It holds when the result lands. After the refused-land recovery it does not. Main's copy of the record is restored, so the `10.` line naming the brief is gone. The next iteration's "`0.` line names this result", and step 10 looks only at `10.` lines. The brief still lands and is dispatched as an ordinary absent one, without its priority. The same gap touches the Wait rule and step 0.1's "last recorded result", which rest on the same line. Precise version: the lookup also covers a `0.` line that names a failed result, or the recovery has the next iteration's `10.` line name the brief.
**Evidence:** `skills/dev-cycle/SKILL.md:1439-1441`, `:1504-1507`

**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** none

---

## Claim 22: The slow-set command takes the check's own lock, exits 75 when it gives up, and sets HEALTH_CHECK_LOCK_HELD

**Location:** `skills/dev-cycle/SKILL.md:1486-1488`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lock path, exit 75 and the variable, with a stub runner and a one-second wait. The real slow set was not run.
**Legibility-target:** for-automated-gate

Both sides use `git rev-parse --path-format=absolute --git-common-dir` plus `/health-check.lock`. `HEALTH_CHECK_LOCK_HELD=1` returns early from `take_lock`. `--slow --jobs 8` is valid for `run-tests.sh`.
**Evidence:** `scripts/health-check.sh:1073-1086`, `scripts/run-tests.sh` (flag parsing), `bats.txt` (test 5)

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r3: the real slow set was not run

---

## Claim 23: "The check's result", the rest: exit 0 alone is a pass, a red fast set stops the slow one, `1.` and `8.` stay as landed, and the refused-land recovery

**Location:** `skills/dev-cycle/SKILL.md:1479-1509`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the recovery with and without other changes in the commit, both blocks in one day's file. Does not cover a merge conflict (step 9's stop applies), and the brief's priority after recovery is Claim 21.
**Legibility-target:** for-orchestrator-synthesis

- `fail "Fast BATS suites failed — slow suites not run (fix fast first)"` then `return` (`scripts/health-check.sh`, `check_bats`, read to its end).
- **Record-only recovery works.** In my probe:
  1. `--cycle-diff` said `ok` before main was merged in.
  2. `--land-cycle` refused with the exact text the skill quotes.
  3. After the merge and `git checkout refs/heads/main -- RECORD`, a plain `git commit` succeeded, because the index still differed from HEAD.
  4. The resulting tree equalled main's.
  5. The next iteration merged that commit with `--no-ff`, passed `--cycle-diff` and landed, and `--main-log` read the land as `chore`.
- The quoted refusal leaves out the gate line's tail ("(an earlier block dropped or edited); …"), which is harmless.

**Evidence:** `probe.txt`, `bats.txt` (tests 3 and 4), `scripts/build-loop.sh:2815-2834`, `:3134-3166`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 24: "its exit notifies" (waiting inside the iteration, never by a wakeup)

**Location:** `skills/dev-cycle/SKILL.md:1480-1482`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the harness's notification for a background Bash call in the orchestrator's session; the rest of the paragraph is Claim 23.
**Legibility-target:** for-orchestrator-synthesis

- **Severity:** Informational

This is Claude Code behavior, not repo code. The Bash tool's own text says a background command "re-invokes you when it exits", and earlier iterations relied on it. Checking it needs a top-level session.
**Evidence:** `skills/dev-cycle/SKILL.md:1480-1482`

**Replicate verdicts:** r1=Unverifiable · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 25: The Wait rule's new first sentence

**Location:** `skills/dev-cycle/SKILL.md:1522-1525`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether it can be followed, and agreement with steps 7, 8 and 10 and the end-of-loop rule.
**Legibility-target:** for-orchestrator-synthesis

"Otherwise" now guards the later cases, so the loop no longer ends over an uncollected notification. "That step 10 can dispatch" stops a restart loop on a brief that would be refused.
**Evidence:** `skills/dev-cycle/SKILL.md:1522-1537`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 26: The names and comments of the five new tests

**Location:** `test/scripts/build-loop-orchestrator.bats:877-1157`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each test asserts. "Nothing in the skill still waits for the check before step 10" is tested only as three absent phrases; my own reading of steps 0 to 10 found no other such sentence.
**Legibility-target:** for-automated-gate

All five pass, and each body does what its name says.
**Evidence:** `bats.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 27: The branch's commit messages

**Location:** `git log main..HEAD` (88904037, 51662a3f, d2703c52, 3b78ec0e)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all four messages against their diffs; one phrase carries the verdict.
**Legibility-target:** for-author

- **Severity:** Informational

51662a3f says the slow set "takes the check's lock **for at most an hour**". The hour bounds the wait (`flock -w 3600`), not how long the lock is held. 3b78ec0e already fixed the same wording in the research doc. The rest of the messages match. No history rewrite is worth it.
**Evidence:** `skills/dev-cycle/SKILL.md:1487`, `docs/working/research-2026-12-23-dispatch-before-health-ends.md:75`

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

---

## Claim 28: "the next iteration's step 0.3 merges that commit"

**Location:** `skills/dev-cycle/SKILL.md:1504`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether step 0.3's trigger, read literally, takes this case; the git mechanics are claim 7.
**Legibility-target:** for-author

Step 10 says this refusal "is no stop" (`:1500`). Step 0.3's trigger at `:423` is worded for a stop:

> When this session's previous iteration stopped after committing (its branch not in main), merge the commit the session made there

The parenthesis fits and the intent is clear, but the verb "stopped" does not. Precise version: step 0.3 also names a commit left by a refused result land. If a reader skips the merge, the fix brief and the entry's correction stay off main. The check still runs again.

**Evidence:** `skills/dev-cycle/SKILL.md:423-427`, `:1499-1506`

**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- Claim 9: "The tests pin the skill's words, and one runs the real gate."

### Mostly Accurate
- Claim 10: "except what a suite started with `setsid` (three suites do)"
- Claim 16: "A known red vanishes when the next iteration rewrites the release entry | The entry names the last recorded result when it was not a pass"
- Claim 19: The template's `1.` line, "health check <running at MAIN / …>"
- Claim 20: Step 9's list of who reads earlier blocks
- Claim 21: The fix brief "takes the next free slot, ahead of all others", found by "the newest `10.` line reading `health check failed at`"
- Claim 27: The branch's commit messages
- Claim 28: "the next iteration's step 0.3 merges that commit"

### Unverifiable
- Claim 24: "its exit notifies" (waiting inside the iteration, never by a wakeup)

## Escalations

None: no run named a critic. Runs 1 and 3 asked for a decision on claim 21 and it was fixed.

## Verdict stability

28 clusters; all reporting runs agreed on 23 (82%). Disagreements:

- Claim 9: r1=Stale · r2=Stale · r3=Mostly accurate
- Claim 10: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 16: r1=Verified · r2=Verified · r3=Mostly accurate
- Claim 19: r1=Mostly accurate · r2=— · r3=Verified
- Claim 21: r1=Mostly accurate · r2=Verified · r3=Mostly accurate
