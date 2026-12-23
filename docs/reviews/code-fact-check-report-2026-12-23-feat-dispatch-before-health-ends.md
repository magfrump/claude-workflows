Commit: 88904037
**Commit:** 88904037
**Replication:** k=1 (loop pass, decision 031)

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-dispatch-before-health-ends (claude-workflows)
**Scope:** `git diff main...HEAD` (one commit, 88904037, 5 files); enclosing units read whole: skill steps 0.1 to 0.5, 1, 9 and 10
**Checked:** 2026-12-23
**Total claims checked:** 27
**Summary:** 21 verified, 6 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

`docs/reviews/hallucination-patterns.md` was read; no claim matches a logged pattern.

**Execution logs.** All are under `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-dispatch-before-health-ends/fc/`. WT is the checkout above. CLONE is a scratch clone of 88904037, since removed.

| Run | Command | cwd | Exit | UTC | Log |
|---|---|---|---|---|---|
| R1 | `bats -f 'brief 2026-12-23-dispatch\|record\|block' test/scripts/build-loop-orchestrator.bats` (18/18), then `bats test/scripts/convention-migrations.bats` (15/15) | WT | 0, 0 | 15:48:47, 15:49:01 | `bats.log` |
| R2a | Registry line removed, then `bats -f 'every covered convention' test/scripts/convention-migrations.bats` | CLONE | 1 (expected) | from 15:50:13 | `clone.log` |
| R2b | `scripts/run-tests.sh --slow --jobs 8 FILE...` (output cut by `head`) | CLONE | 141 (my pipe) | same run | `clone.log` |
| R2c | `bats -f '[Ff]ast' test/scripts/health-check.bats` (3/3) | CLONE | 0 | same run | `clone.log` |
| R2d | `bats test/scripts/health-check-lock.bats` (3/3) | CLONE | 0 | same run, ended 15:55:03 | `clone.log` |
| R3 | Background Bash call running `flock` → `bats --jobs 2`, one test under `timeout`; then `kill -- -PGID`, then kill of what `ps -s SID` lists | `fc/` | the job died of the signal | 15:53:21 | `pg.log` |
| R4 | Health lock held by another process, then `timeout 25 scripts/run-tests.sh --slow --jobs 8 test/scripts/health-check.bats`; also a `setsid` child against `ps -s` | CLONE | 124 (still waiting) | 15:55:19 | `lock.log` |
| R5 | Temporary bats case: another session's block lands between the first land and the result | CLONE | 0 | 15:55:53 | `probe.log` |
| R6 | The source doc's `count.py WT 45b5dff4` | `fc/` | not captured (piped; output complete) | 15:53:14 | `count.txt` |
| R7 | `git merge-tree --write-tree HEAD BRANCH`, twice, plus byte counts | WT | 0, 0 | 15:56:35 | `misc.log` |

---

## Claim 1: "the orchestrator no longer waits for its health check before it goes on ... So the iteration ends after the check, not after the dispatch as D12 says."

**Location:** `docs/working/plan-build-loop-handoff.md:119`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what D12 says and what steps 1 and 10 now say; does not establish that the plan's older flow diagram (`:261-265`, `→ 10 dispatch (after the land is verified) → wait or go again (D12)`) was updated. It was not.
**Legibility-target:** for-orchestrator-synthesis

D12 reads "After dispatch the iteration ends:" (`docs/working/plan-build-loop-handoff.md:102`). Step 1 reads "in the background, and go on without waiting" (`skills/dev-cycle/SKILL.md:496-497`). Step 10 reads "now wait for the check inside this iteration, never by a wakeup" (`:1478`). (Excerpts end inside their steps; the rest of each was read.)

**Evidence:** `docs/working/plan-build-loop-handoff.md:102-119`, `skills/dev-cycle/SKILL.md:493-534`, `skills/dev-cycle/SKILL.md:1477-1498`

---

## Claim 2: "Size of the skill: 124,407 bytes before, 127,436 after."

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:21`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's copy and HEAD's copy; does not establish that the growth is the least possible.
**Legibility-target:** for-automated-gate

R7 printed `124407` and `127436`.

**Evidence:** `skills/dev-cycle/SKILL.md:1`, `misc.log`

---

## Claim 3: The "What changed" table (Rules, 0.3, flow diagram, 1, 9, 10, final wait rule)

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:14-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every row but step 0.1's, which is Claim 20; does not establish that a session follows the text.
**Legibility-target:** for-orchestrator-synthesis

Quotes that match the rows:
- "one in step 10's lands comes after it" (Rules)
- "once step 10's last land is verified" (0.3)
- "(not on the end of its health check)" (`skills/dev-cycle/SKILL.md:275`)
- "`1.`, `4.`, `7.` and `10.` lines" (`:1306-1307`)
- "the next iteration starts at once instead" (final wait rule)

**Evidence:** `skills/dev-cycle/SKILL.md:270-275`, `skills/dev-cycle/SKILL.md:1303-1333`, `skills/dev-cycle/SKILL.md:1435-1521`

---

## Claim 4: "Its test refuses a changed record template without one, so this could not be left out, although section 5 names only two files."

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:25` (also the commit message's Notes)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal and section 5's file list; does not establish the truth of the registry line's reason (Claim 5).
**Legibility-target:** for-automated-gate

With the line removed, R2a printed "refuse record: its source's fingerprint is 0a1c495271d8e91b, its newest registry line's 81cc4749eb504322: the convention changed, so add ...". With it, R1 passes. Section 5's "**Files:**" bullet names only the skill and the orchestrator test file.

**Evidence:** `scripts/lib/migrations.sh:169`, `clone.log`, `bats.log`

---

## Claim 5: "No existing record needs changing: step 1 still reads the older `passed at P`" / "step 1 still reads the older passed at and unchanged since forms, so every record written before stays valid"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:25`, `scripts/lib/migrations.sh:169`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `1.` lines of all records on main as text; does not establish how a session treats free text after the SHA.
**Legibility-target:** for-author

The rule accepts "its `1.` line reads `passed at P` or `unchanged since P`" (`skills/dev-cycle/SKILL.md:502-503`), and nearly all old lines use those forms with a real pass behind them.

Two old blocks use `unchanged since P` where P had **failed**:
- Iteration 2026-12-10-0427: "health check unchanged since 1e385d914a3423a230230dfee7b155ba8d404267 (failed there: SC2120, briefed)"
- Iteration 2026-12-10-0445: "unchanged since 1e385d91... (failed there on SC2120, fixed by step 7's merge; ..."

Read literally, the new text calls that "a pass at P".

There is no live effect. Only the newest record's last block is read, and that block (2026-12-23-1536) reads `unchanged since 199f0c7d...`, which passed in block 1038. The old rule accepted the same form, so this is not a regression. Precise version: "every record the rule will still read stays valid; `unchanged since P` counts as a pass only because the rule now writes it after one."

**Evidence:** `docs/working/cycles/cycle-2026-12-23.md:268`, `docs/working/cycles/cycle-2026-12-23.md:393`, `skills/dev-cycle/SKILL.md:498-507`; the two 2026-12-10 blocks under `docs/working/cycles/`

---

## Claim 6: "`docs/dev-cycle.md`, `README.md`, `AGENTS.md`, `GEMINI.md`, `guides/`, `workflows/` and `global-instructions/` mention the check but not when the cycle waits for it."

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:27`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a case-insensitive search of the named paths, plus a wider search of `docs/`, `scripts/`, `skills/` and `test/`; does not establish anything about `docs/reviews/` or `archive/`.
**Legibility-target:** for-author

The conclusion holds: none of the named files says when the cycle waits. "Mention the check" is loose:
- `README.md` has no occurrence of "health" (R7: `0`).
- `AGENTS.md:36` and `GEMINI.md:36` say only "health and cleanup".

Outside the named list, two places still describe the old order:
- `docs/working/research-2026-11-19-loops-wait-foreground.md:35`: "health check "to a file, in the background, and wait for it to finish"". This is a dated research record.
- The plan's old flow diagram (Claim 1).

(Paraphrased — no quote available because the rest is absence of matches.)

**Evidence:** `AGENTS.md:36`, `GEMINI.md:36`, `docs/dev-cycle.md:51`, `docs/working/research-2026-11-19-loops-wait-foreground.md:35`, `misc.log`

---

## Claim 7: "`record_kept` ... compares the last landed block line for line, leaving out lines that start `9. land:` or `10. dispatch:`, and allows added lines only under `### Paths landed`. So a changed `1.` line refuses, a result on a line of its own refuses, and a changed `10.` line passes."

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `record_kept` and `RECORD_AWK` through `--cycle-diff` and `--land-cycle`; does not establish any check of the `10.` line's content. The gate leaves every line with that prefix out, so a wrong or missing result lands too.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/build-loop.sh:2792
function kept(l) { return l !~ /^(9\. land|10\. dispatch):/ }
```
(excerpt ends :2792; `RECORD_AWK` and `record_kept()` continue to about :2833 — read.) The comparison is "if (i <= no && o[i] == n[j]) i++; else same = (ps && j > ps && j < pe)". Test 17 in R1 shows the `1.` line refused with the `10.` line right or not, a separate line refused, and the head of the `10.` line accepted for passed, failed and not run.

**Evidence:** `scripts/build-loop.sh:2791-2833`, `test/scripts/build-loop-orchestrator.bats:1109-1133`, `bats.log`

---

## Claim 8: "`--land-cycle` lands the same branch three times, and `--main-log` reads all three as `chore`"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers three lands with nothing else moving main; does not establish the class of a land made after main was merged in.
**Legibility-target:** for-automated-gate

Test 17 asserts `"main $(git rev-parse main) 3"` and `[ "$(grep -c '^chore ' <<<"$output")" -eq 3 ]`, and passes. `log_class` needs a clean merge, the chore subject and a record holding "Branch: B" (`scripts/build-loop.sh:2552-2598`; paraphrased — no quote available because the condition spans three helpers).

**Evidence:** `scripts/build-loop.sh:2530-2598`, `bats.log`

---

## Claim 9: "If another session's block lands in between, our edit is to an earlier block and is refused. ... the existing test covers an edit to an earlier block"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers another block landing in the same day's file; does not cover one landing in a different day's file. There our block stays last and the edit would pass, but the skip rule would read the newer record.
**Legibility-target:** for-orchestrator-synthesis

The doc tags this "[inferred]"; R5 now observes it. After merging main in, `--cycle-diff` and `--land-cycle` both exit 2 with "the base's text before its last ## Iteration block changed (an earlier block dropped or edited)". The existing test covers an earlier block's `9.` line ("only the last block's are free").

**Evidence:** `scripts/build-loop.sh:2815-2833`, `test/scripts/build-loop-orchestrator.bats:1070-1107`, `probe.log`

---

## Claim 10: The H2 case table (seven rows)

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:39-47`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers each row against steps 0.2, 0.3, 1, 7, 9 and 10 and the gate; does not establish that an agent reads the prose this way.
**Legibility-target:** for-orchestrator-synthesis

- **Row 1 (before the first land):** the skip decision reads only the default branch, so the same inputs give the same decision to run.
- **Row 2 (after a step 7 merge):** a gate merge classes `gate`, so "step 0.2 listed only `chore` lines" fails.
- **Rows 3 and 4 (no result on main):** "no result (a session that ended first)" runs the check (`skills/dev-cycle/SKILL.md:506-507`).
- **Row 5 (result not landed):** "read from the default branch and never from WT (step 0.3 may have merged a stopped iteration's commit there)". Step 0.2 also reads by `ls-tree` and `show`, "never from a working tree".
- **Row 6 (land refused):** "Refused, the result counts as not recorded and the next iteration runs the check".
- **Row 7 (result landed):** matches the rule's second way.

In the same session, a refused result may land with the next iteration's step 9 through step 0.3's merge. That is after that iteration's skip decision, so it stays closed.

Confidence is medium because the subject is prose.

**Evidence:** `skills/dev-cycle/SKILL.md:385-427`, `skills/dev-cycle/SKILL.md:493-534`, `skills/dev-cycle/SKILL.md:1466-1498`

---

## Claim 11: The pre-mortem table, and what it calls "pinned"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:51-66`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each "pinned" row has a matching string in the two text tests and that they pass; does not establish behaviour. The near misses are pinned as words only, as line 66 says.
**Legibility-target:** for-orchestrator-synthesis

| Row | String asserted in the tests |
|---|---|
| Result's land skipped | "Land as step 9 does (1 to 4), always", "this land is never skipped" |
| `running at` taken for a pass; later in line; other SHA | "opens, right after the `10. dispatch:` label, with `health check passed at P`, the same P"; "another SHA"; "`passed at` later in the `10.` line" |
| Merged code counts as tested | "a commit since that is not `chore`" |
| Flaky pass | "Exit 0 alone is a pass (a red run whose failure then passes alone stays `failed at`)" |
| Lock or killed | "(exit 75, or a run that ended without a verdict)" |
| Read from an unlanded commit | "read from the default branch and never from WT" |
| Slots full | "which takes the next free slot, ahead of all others"; "the next iteration starts at once instead" |
| Slow set hidden | "so then run that apart before HC goes" |

Row 1's quotation drops "(1 to 4)" from the skill's text. The "refused `1.` line" row's "the gate test shows both refusals" is true (Claim 7).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:877-910`, `bats.log`

---

## Claim 12a: "`timeout`, which the suites use, puts its child in a process group of its own, so killing one group leaves it. A background Bash call leads its own session here"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:70`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container's coreutils `timeout`, bats with GNU parallel, and this harness's Bash tool; does not establish the same elsewhere.
**Legibility-target:** for-orchestrator-synthesis

In R3 the background shell was pid = pgid = sid (282684), and `timeout 60 sleep 47` had its own pgid (282939) in the same session. After `kill -- -PGID`, only `timeout` and its `sleep` were left. GNU parallel also gave each test file its own group, but those died with parallel. 20 `.bats` files call `timeout`.

**Evidence:** `pg.log`, `skills/dev-cycle/SKILL.md:516-518`

---

## Claim 12b: "so `ps -s` finds the rest"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:70`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers processes that stay in the call's session; does not cover ones a suite starts in a new session, which both kills miss.
**Legibility-target:** for-author

`ps -s SID` finds what stays in the session. Some suites use `setsid`:
- `SLOW_DIG=1 setsid bash "$FW"` (`test/init-firewall-rules.bats:908`)
- `setsid env --default-signal=INT bash "$CONFIG_SRC/cc-isolated.sh"` (`test/cc-isolated-functions.bats:2966`)
- `setsid -w` in `test/scripts/build-loop-orchestrator.bats:748`

In R4 a `setsid` child had its own sid and was missing from the `ps -s` list. Precise version: "finds the rest, except what a suite started with `setsid`". The skill's own wording ("any process `ps -s SID` still lists") is accurate.

**Evidence:** `test/init-firewall-rules.bats:904-908`, `test/cc-isolated-functions.bats:2966`, `lock.log`

---

## Claim 13: "the check has no time limit of its own beyond the hour's wait for the lock. A hung check held the iteration before and still does"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:73`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the main check and the slow set run apart; does not establish how often a loop holds the lock at that moment.
**Legibility-target:** for-author

It is true of the main check: a grep of `scripts/health-check.sh` finds no `timeout`, and the only bound is `HEALTH_CHECK_LOCK_WAIT`.

It omits a second, **unbounded** wait that this change makes likelier. After a red fast set, step 10 runs `( cd HC && scripts/run-tests.sh --slow --jobs 8 )`. That slow set includes `test/scripts/health-check.bats`, whose `setup_file` runs the whole script (`run bash "$SCRIPT"`, `:29`). It exports `HEALTH_CHECK_SKIP_BATS=1` but not `HEALTH_CHECK_LOCK_HELD`.

Inside a health check that variable is inherited, so no lock is taken. Run apart it is not, so `take_lock` waits for any other holder. The skill's command sets no `HEALTH_CHECK_LOCK_WAIT`, so `flock "${w[@]}" -E 75 ...` has no `-w`.

In R4, with the lock held elsewhere, the apart run printed `1..40` and no result until its 25 s limit (exit 124). The loops just dispatched run health checks of their own, so they are the likely holders. The wait ends when the holder does; it is not a deadlock.

**Evidence:** `scripts/health-check.sh:1072-1094`, `test/scripts/health-check.bats:19-35`, `skills/dev-cycle/SKILL.md:1483-1484`, `lock.log`

---

## Claim 14: The Gotchas section (FP-070, FP-111, and no conflict with two open branches)

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:77-80`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two entries and a textual merge at tips 97b402c0 and d3c2fda6; does not establish that the merged skill reads consistently or that its pins pass. True as of 15:56 UTC.
**Legibility-target:** for-orchestrator-synthesis

FP-070 is "gate-failed-open-missing-sentinel-recorded-skip" and FP-111 is "provenance-write-after-loop-skipped-by-in-loop-exit"; the quoted grep lists both. Both `merge-tree` runs exit 0.

**Evidence:** `docs/failure-patterns.md:212`, `docs/failure-patterns.md:253`, `misc.log`

---

## Claim 15: "Kept: ... one full run at a time per repository; a red fast set stops the slow one; an iteration changes only the `9.` and `10.` lines of its landed block."

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:84`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lock, the fast-then-slow order and the record rule; "full run" leaves out the slow set run apart, whose suites do not wait for the lock, except `health-check.bats` (Claim 13).
**Legibility-target:** for-author

The last item leaves out what the same doc says at line 31 and the source doc says in full: lines may also be added under `### Paths landed`. Step 10's lands do that. The other parts hold (R2c, R2d).

**Evidence:** `scripts/build-loop.sh:2804-2814`, `scripts/health-check.sh:434-437`, `clone.log`

---

## Claim 16: "step 9's reader test already waits inside an iteration for a notification, and notes a build loop's notification for the next iteration"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording; the reader test also has a 540 s poll and a 2700 s cut-off, which step 10's wait does not.
**Legibility-target:** for-orchestrator-synthesis

"Wait inside this iteration, never by a wakeup ... A build loop's notification read here is noted with its read time for the next iteration's step 7." (excerpt of `skills/dev-cycle/SKILL.md:1229-1232`; the paragraph continues — read)

**Evidence:** `skills/dev-cycle/SKILL.md:1222-1240`

---

## Claim 17: The "For the dev cycle" numbers (eight of ten, 5 minutes, none of five on 2026-12-22, 20.5 minutes, 3 in 48, 200 minutes)

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:112-117`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with section 5 and a rerun of the source's script; "none of five" and "3 with no change to blame" come from the source's hand reading and were not re-derived.
**Legibility-target:** for-orchestrator-synthesis

Every number matches section 5. R6 gives "runs 48, red 9 ... dispatch after the check 31". The last six dispatching iterations took 19, 37, 21, 17, 24 and 20 minutes, median 20.5.

**Evidence:** `docs/working/research-2026-12-22-health-run-cost.md:119-140`, `count.txt`

---

## Claim 18: Registry line `record-1-10-health-running record 0a1c495271d8e91b`: "a new record's 1. line says the health check is running and its 10. line opens with the result"

**Location:** `scripts/lib/migrations.sh:169`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fingerprint and the description of the new template; the "stays valid" half is Claim 5.
**Legibility-target:** for-automated-gate

The merge check passes with this line and names this fingerprint without it. The template reads "health check <running at MAIN / unchanged since P / skipped: reason>" and "10. dispatch: <first, once a check the 1. line calls running ends: ...".

**Evidence:** `skills/dev-cycle/SKILL.md:1323`, `skills/dev-cycle/SKILL.md:1333`, `bats.log`, `clone.log`

---

## Claim 19: The skip rule in step 1 is consistent with steps 0.2, 0.3 and 9

**Location:** `skills/dev-cycle/SKILL.md:498-507`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers each listed case against steps 0.2, 0.3, 9 and 10's formats, the record template and the records on main; two old `unchanged since P (failed there ...)` lines are in Claim 5.
**Legibility-target:** for-orchestrator-synthesis

- **0.2:** it takes SINCE from the newest record's last `Main at:`, which belongs to the same last block the rule reads, so "only `chore` since" covers the right range.
- **0.3:** a stopped iteration's merged commit is excluded by name.
- **9 and 10:** the result's place and forms match the rule. The forms are `health check passed at SHA`, `failed at SHA` and `not run: REASON`, "right after its label", with the SHA "the `1.` line's in full".
- **`skipped:` lines** (HC not made or not prepared) fall under "Anything else".

Step 9's reader list ends "...`10.` lines, verdicts and `Model:` from the last full block", which could be read as sending the `1.` and `10.` lines to the last *full* block. Step 1 says "the previous block, the last one in step 0.2's newest record", and that is the operative text.

**Evidence:** `skills/dev-cycle/SKILL.md:385-427`, `skills/dev-cycle/SKILL.md:1303-1312`, `skills/dev-cycle/SKILL.md:1487-1492`, `docs/working/cycles/cycle-2026-12-23.md:393`

---

## Claim 20: "when the `1.` line reads `running at W`, a line saying that check of W had not ended when this was written" (doc: "a release entry written while the check runs says so")

**Location:** `skills/dev-cycle/SKILL.md:325`, `docs/working/research-2026-12-23-dispatch-before-health-ends.md:15`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the order of steps 0.1, 0.3 and 1; does not establish when a session really writes the entry.
**Legibility-target:** for-author

The condition reads a `1.` line that does not exist when step 0.1 runs. The entry is written "in WT, so once it exists" (step 0.3), and the check starts in step 1, after that.

It works if the entry is written or finished after step 1, or in step 7's rerun of the image check. A session that writes it straight after step 0.3 finds no `running at W` and could leave the line out. Precise version: the line is added once step 1 has started the check, before step 9's land. Step 10's correction after a failure does not depend on this line.

**Evidence:** `skills/dev-cycle/SKILL.md:325`, `skills/dev-cycle/SKILL.md:353-356`, `skills/dev-cycle/SKILL.md:493-498`

---

## Claim 21: "Nothing in the skill still waits for the check before step 10, or records its result on the 1. line."

**Location:** `test/scripts/build-loop-orchestrator.bats:877-891` (comment in the test)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every line of the skill that matches health, "the check", step 1, red or green; the test itself greps only three old phrases, so it does not guard against a reworded one.
**Legibility-target:** for-orchestrator-synthesis

No leftover sentence was found. (Paraphrased — no quote available because the claim is an absence of matches.) The nearest lines are all consistent:
- `:483`: a light pass still runs "step 1's health check".
- `:514-516`: HC is removed "once the check exits ... and step 10 has triaged it".
- `:523`: "the commit its `passed at` names". That phrase now sits on the `10.` line.
- `:1435`: "the health check then runs any merged script".

History: the removed wait was itself a review fix (`docs/reviews/code-review-rubric-2026-09-29-feat-dev-cycle.md:29`, A7, "Nothing makes the skill wait for the background health check before step 4", from the performance critic). The source doc's section 4 accepts the added load knowingly.

**Evidence:** `skills/dev-cycle/SKILL.md:270-275`, `skills/dev-cycle/SKILL.md:483`, `skills/dev-cycle/SKILL.md:493-534`, `skills/dev-cycle/SKILL.md:1435`

---

## Claim 22: "The `1.` line stays as it landed: `--cycle-diff` refuses a change to it."

**Location:** `skills/dev-cycle/SKILL.md:1491-1492`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the last landed block; before the first land the line is free.
**Legibility-target:** for-automated-gate

Test 17 expects "changed other than its 9. land: and 10. dispatch: lines and lines added under its ### Paths landed" for a changed `1.` line, and passes. `--land-cycle` applies the same `cycle_rules`.

**Evidence:** `scripts/build-loop.sh:2791-2833`, `bats.log`

---

## Claim 23: "A red fast set stops the slow one ... `( cd HC && scripts/run-tests.sh --slow --jobs 8 )`"

**Location:** `skills/dev-cycle/SKILL.md:1482-1484`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stop, the flags and that the category selects slow files; the whole slow set was not run, and the command's unbounded wait on the health lock is in Claim 13.
**Legibility-target:** for-orchestrator-synthesis

`fail "Fast BATS suites failed — slow suites not run (fix fast first)"` is followed by `return` (`scripts/health-check.sh:434-437`). "gate 5: red fast blocks slow and fails the gate" passes. The runner accepted `--slow --jobs 8` and printed "=== Running slow tests ===", dropping the fast files it was given.

**Evidence:** `scripts/health-check.sh:434-437`, `scripts/run-tests.sh:150-190`, `clone.log`

---

## Claim 24: "a wait past an hour ends it with exit 75 having checked nothing, which step 10 records as `not run`"

**Location:** `skills/dev-cycle/SKILL.md:528-530`, `skills/dev-cycle/SKILL.md:1490`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exit 75 with a short wait; the 3600 s value was not waited out.
**Legibility-target:** for-automated-gate

"HEALTH_CHECK_LOCK_WAIT bounds the wait: past it the run exits 75 having run nothing" passes. The script's own exits are 0 or 1 (`exit "$FAIL"`), so 75 is unambiguous.

**Evidence:** `scripts/health-check.sh:1072-1094`, `scripts/health-check.sh:1122`, `clone.log`

---

## Claim 25: "stops the check, its whole process group (`kill -- -PGID`) and then any process `ps -s SID` still lists in its session"

**Location:** `skills/dev-cycle/SKILL.md:516-518`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a `flock` → bats → parallel tree like the check's; does not cover `setsid` children (Claim 12b).
**Legibility-target:** for-orchestrator-synthesis

In R3 the group kill left only the `timeout` pair, and the second kill left nothing.

**Evidence:** `pg.log`

---

## Claim 26: The commit message ("The next iteration skips the check only on a pass recorded for the same commit with nothing but chore commits since; anything missing runs it.")

**Location:** commit 88904037
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the skill's text; the registry note is Claim 4.
**Legibility-target:** for-orchestrator-synthesis

The skill reads "Anything else runs the check: a commit since that is not `chore`, another SHA, `failed at`, `not run`, no result ..." (`skills/dev-cycle/SKILL.md:505-507`; the bullet continues — read).

**Evidence:** `skills/dev-cycle/SKILL.md:498-507`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 13** (`docs/working/research-2026-12-23-dispatch-before-health-ends.md:73`, `skills/dev-cycle/SKILL.md:1484`): the slow set run apart has an unbounded wait of its own. `health-check.bats` takes the shared health lock when it is not run inside a check, and loops just dispatched may hold it. Name it, or bound it in the command.
- **Claim 20** (`skills/dev-cycle/SKILL.md:325`): the release entry's condition reads the `1.` line before step 1 has written it. Say when the line is added.
- **Claim 12b** (`docs/working/research-2026-12-23-dispatch-before-health-ends.md:70`): "finds the rest" misses children that suites start with `setsid`.
- **Claim 5** (`docs/working/research-2026-12-23-dispatch-before-health-ends.md:25`, `scripts/lib/migrations.sh:169`): two 2026-12-10 blocks read `unchanged since P (failed there ...)`. No live effect.
- **Claim 6** (`docs/working/research-2026-12-23-dispatch-before-health-ends.md:27`): `README.md` does not mention the check at all. The conclusion holds.
- **Claim 15** (`docs/working/research-2026-12-23-dispatch-before-health-ends.md:84`): add "and lines added under its `### Paths landed`".

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** "a code-fact-check report with a verdict for every checkable claim in the diff."
- **Answered:** every item in the brief's list has a verdict. The gate, lock, process-group, byte-count, merge and count-script claims were executed.
- **Out of scope:** the whole suite and the full slow set were not run. Whether a session follows the prose cannot be tested here. Nothing in the checkout was edited, and no hallucination-log entry is due, since no verdict is Incorrect.
- **Escalate:** Claim 13 is the one with a behavioural consequence: an unbounded wait inside step 10, in the case where the fast set was red. Claim 20 is a step-order gap in the skill text.
