Commit: 88904037

# API Consistency Review: feat/dispatch-before-health-ends

**Scope:** `git diff main...HEAD` (commit 88904037), with steps 0.1-0.5, 1, 7-10 and the Wait rule of `skills/dev-cycle/SKILL.md`, and `record_kept` / `RECORD_AWK` in `scripts/build-loop.sh`
**Date:** 2026-12-23
**Based on:** the fact-check results in shared.md (21 verified, 6 mostly accurate, 0 incorrect)

No Breaking finding. Four Inconsistent and three Minor. The skip gate's reader and writer agree. The disagreements are in what happens around the new wait. All line numbers are in the checkout.

### Baseline Conventions

- **Record lines:** `N. label: <value>; <clause>`. Alternatives are separated by ` / ` and reasons follow a colon (`skipped: reason`, `not checked: why`). Dispatch entries use `not started (REASON)`.
- **Times:** `EVENT UTC VALUE` (`lock UTC LOCKTIME`, `notified UTC ENDTIME`).
- **Mutability:** once landed, only a block's `9.` and `10.` lines, and lines added under `### Paths landed`, may change. Earlier blocks are byte-frozen.
- **Migration lines:** a template change adds one `mig record-<lines>-<what>` line with `none: WHY`.
- **Waits inside an iteration:** step 9's reader test is the precedent. It is never a wakeup, and a build-loop notification is noted for the next iteration's step 7.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `health check running at W` | record value (`1.`) | `passed at P`, `unchanged since P` | `docs/working/cycles/*.md`, skill step 1 | Consistent |
| `health check passed at SHA` / `failed at SHA` | record value (`10.`) | the same words on the old `1.` line | `docs/working/cycles/*.md` | Consistent; same words, moved line |
| `not run: REASON` | record value | `skipped: reason`, `not checked: why` | `skills/dev-cycle/SKILL.md:1323-1324` | Consistent |
| `ended UTC TIME` | record field | `lock UTC LOCKTIME`, `notified UTC ENDTIME` | `skills/dev-cycle/SKILL.md:1330-1333` | Consistent; `TIME` avoids the `ENDTIME` that `--ended` takes |
| "fix brief" | skill term | "brief", "review brief" | `skills/dev-cycle/SKILL.md` steps 7-10 | Clear; see findings 3 and 4 |
| `record-1-10-health-running` | migration ID | `record-7-10-ended`, `record-7c-hash-line` | `scripts/lib/migrations.sh:160-169` | Consistent |

### Writer to reader check

| Reader | Needs | Writer's form | Result |
|---|---|---|---|
| Step 1 skip rule, `1.` line | `running at P` | `health check running at W`, in full | Satisfied |
| Step 1 skip rule, `10.` line | `health check passed at P` right after `10. dispatch:` | "right after its label and before any dispatch", SHA in full | Satisfied |
| Step 1, older records | `passed at P` / `unchanged since P` | existing blocks | Satisfied, extra parentheses included |
| `record_kept` | the prefix `10. dispatch:` kept, one line | "all on that one line" | Satisfied |
| `--ended` LOCKTIME | `lock UTC` on the entry with that task ID | unchanged; `ended UTC` is distinct | Satisfied |
| Migration check | newest `record` fingerprint | `0a1c495271d8e91b` | `migrations.sh check` exits 0 |
| An older image's step 1 reading a new block | `passed at` / `unchanged since` | `running at` | Not matched, so it runs the check (fails closed) |
| Step 10, fix brief first | a failed check's `10.` line | `failed at SHA` (… the fix brief) | Form satisfied; which block is unstated (finding 4) |
| Step 9's `8.` line readers | each brief's review reason | none possible for a fix brief | Not satisfied (finding 3) |

### Findings

#### 1. The Wait rule can end the `/loop` over a build loop that finished during the check wait

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1477-1480` against `:1511-1521`
**Move:** 3 (consumer contract)
**Confidence:** Medium-High (read from the text, not observed)
**Legibility-target:** for-author

**Evidence** (:1478-1480): "its exit notifies (a build loop's notification read here is noted with its read time for the next iteration's step 7)"
**Evidence** (:1511-1512, :1515-1518; excerpt, the middle covers the fallback wakeup): "with a loop running, the next iteration starts when one finishes (its task notification)" … "With none running but a dispatch left to retry (…), or a merge entry's answer this iteration landed through `--answered` (…), one wakeup in 1200-1800 s runs the next iteration. Otherwise every thread waits on the user: end the `/loop`"

Step 10 uses up the notification and defers it to "the next iteration". If that was the only live loop, the Wait rule then finds:
- no loop running;
- no dispatch left to retry;
- no answer landed.

It falls to "Otherwise every thread waits on the user" and ends the `/loop`, leaving a finished branch uncollected. If other loops still run, collection waits for one of them or for the 1800 s fallback. The gap existed on main, but dispatched loops now run beside a wait of several minutes or more (recent runs took 7 to 11), so it becomes reachable in ordinary use.

**Recommendation:** Add to the Wait rule that a build loop's notification already read in this iteration and not yet collected starts the next iteration at once. Pin it in the step 10 test.

#### 2. A refused result land leaves a commit that step 0.3 merges, and that makes the next iteration's land refuse

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1494-1495` against `:423-427`, `:1399-1408`; `scripts/build-loop.sh:2820-2822`
**Move:** 3 and 9 (retry safety)
**Confidence:** High on the gate's behaviour; Medium on how often it happens
**Legibility-target:** for-author

**Evidence** (:1494-1495): "Refused, the result counts as not recorded and the next iteration runs the check."
**Evidence** (:423-427): "When this session's previous iteration stopped after committing (its branch not in main), merge the commit the session made there (by its id, not the branch name) into WT first"
**Evidence** (build-loop.sh:2821): "the base's text before its last ## Iteration block changed (an earlier block dropped or edited)"

The likely cause of a refusal is another session's block landing on main during the wait. The refused commit then edits a block that is no longer the last one. Step 0.3 carries it into the next WT, and step 1 expects exactly this ("step 0.3 may have merged a stopped iteration's commit there").

I reproduced it in a scratch repository with the real `record_kept`. The merge was clean, and the next iteration's record was then refused with the line above. So the skip rule fails closed as designed, but the next iteration cannot land its record or dispatch until it works out that it must restore main's copy of that block. The text also does not say whether this refusal is a stop, as step 9.4's "any other refusal is a stop" (:1408) would make it, or a report that lets the final message go out. The same hazard exists on main for the dispatch land; the long wait widens it.

**Recommendation:** State that this refusal is a report and not a stop. Then say what becomes of the commit: either step 0.3 does not merge a commit that holds only a refused result, or after the merge the earlier blocks are restored to main's text. Note that the commit may also hold the fix brief and the release entry correction, which should still be carried.

#### 3. A fix brief written in step 10 cannot meet step 8's own record rule

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1484-1486` against `:1133-1139`, `:1331`
**Move:** 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

**Evidence** (:1484-1486): "A real failure the cycle cannot fix in place gets a fix brief now (step 8's form, however full the queue; none when an open brief covers it)"
**Evidence** (:1135-1139): "The record's `8.` line gives each by-choice brief's reason inside its `briefs:` text … so the reasons can be counted from the records alone."

Step 8's form requires the `8.` line to carry the reason for any review brief, as `(review by choice: REASON)` or `(review: REASON)`. By step 10 the `8.` line has landed, and `record_kept` allows changes only to `9.`, `10.` and `### Paths landed`. An agent following step 8 literally will edit the `8.` line and have the land refused, taking the health result with it. A count from `8.` lines also misses these briefs. The skill warns about this only for the `1.` line.

**Recommendation:** Say that the fix brief's path and any review reason go on the `10.` line beside the failure, and that the `8.` line, like the `1.` line, stays as it landed.

#### 4. Which block holds the "failed check's `10.` line" is not stated, and step 9's reader list leaves step 10 out

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1438`, `:1305-1307`
**Move:** 3
**Confidence:** High on the omission; Medium on impact
**Legibility-target:** for-author

**Evidence** (:1438): "the fix brief a failed check's `10.` line names first"
**Evidence** (:1305-1306): "reading them only for what steps 0.5, 1, 2, 4, 4b and 7 take from the last ones: `1.`, `4.`, `7.` and `10.`"

When step 10 fills slots, this iteration's own `10.` line has no health result yet, so the line meant must be in an earlier block. Step 9 limits reading earlier blocks to a list of steps that omits step 10, so the two statements disagree. If all slots are full for an iteration and its own check is then `not run`, the newest `10.` line no longer names the fix brief, and "ahead of all others" is lost without notice.

**Recommendation:** Add step 10 to the list. At :1438, name the block, for example "the newest `10.` line that reads `failed at` or `passed at`".

#### 5. "The next iteration starts at once" has no test that the fix brief can be dispatched

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1520-1521`
**Move:** 3
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** "With a slot free for a failed check's fix brief, the next iteration starts at once instead."

No fix brief is written "when an open brief covers it". That open brief may be ready and waiting on the owner, blocked or capped. An agent that treats it as the failed check's fix brief starts at once, reruns the check, fails again and repeats, where the previous sentence would have ended the `/loop`. The sentence also comes after the closing instruction it overrides.

**Recommendation:** Limit it to a fix brief that step 10 can dispatch next (absent, or sent back), and move it before "Otherwise every thread waits on the user".

#### 6. The release entry's condition reads a line that does not exist yet

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:325`
**Move:** 8 (absent values)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:** "when the `1.` line reads `running at W`, a line saying that check of W had not ended when this was written and the day's record gives its result (step 10 corrects it after a failure)"

This builds on fact-check claim 20. Step 0.1 comes before step 1 decides whether the check runs, and W is set only once WT exists. Step 7's rerun of the image check is fine. An agent working in order finds no `1.` line and leaves the warning out, so the owner may release without knowing the check was still running.

**Recommendation:** Say the line is added once step 1 has started the check, and before step 9's land.

#### 7. The template and step 9 still describe a single step 10 land

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1332`, `:1362`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence** (:1332): "9. land: <NEW, written with the 10. line before step 10's land>"
**Evidence** (:1362): "step 10's land lists its own"

The branch changed the Rules to "step 10's lands" and step 0.3 to "step 10's last land", but left these two in the singular. When nothing was dispatched, the `9.` line is written with the check's result, which the template does not say. Changing :1332 also changes the record fingerprint, so the registry line's hash must be updated in the same commit.

**Recommendation:** Use "before step 10's first land" and "step 10's lands list their own".

### What Looks Good

- The skip rule's required wording and the writer's wording match exactly, including label position and full SHA. Near misses are named and pinned.
- Old and new record forms are both read, so no migration is needed, and an older image fails closed on new blocks.
- The step 1, step 10 and template forms agree on `running at`, `passed at`, `failed at` and `not run`.
- Steps 1 and 10 agree on when HC is removed, and steps 0.3 and 10 agree on when WT is.
- The gate test uses the real `--cycle-diff`, `--land-cycle` and `--main-log`, and shows both wrong placements refused.
- The new wait copies the reader test's wording for noted notifications.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Wait rule can end the `/loop` over a loop that finished during the wait | Inconsistent | `SKILL.md:1477-1480`, `:1511-1521` | Medium-High |
| 2 | Refused result commit is merged by step 0.3 and blocks the next land | Inconsistent | `SKILL.md:1494`, `:423`; `build-loop.sh:2820` | High / Medium |
| 3 | Fix brief cannot meet the `8.` line rule | Inconsistent | `SKILL.md:1484`, `:1133-1139` | High |
| 4 | Source block of the fix brief unstated; reader list omits step 10 | Inconsistent | `SKILL.md:1438`, `:1305` | High / Medium |
| 5 | Immediate restart lacks a dispatchable test | Minor | `SKILL.md:1520` | Medium |
| 6 | Release entry reads the `1.` line before it exists | Minor | `SKILL.md:325` | High |
| 7 | Two places still say one step 10 land | Minor | `SKILL.md:1332`, `:1362` | High |

### Overall Assessment

The record-line contract itself is sound: every machine reader accepts the new forms, and the skip rule fails closed. The problems are in neighbouring rules written when nothing followed the dispatch: the Wait rule, step 0.3's recovery merge, step 8's `8.` line and step 9's reader list. All can be fixed with short wording changes in the skill. Findings 1 and 2 should be fixed before landing, because one can stop the cycle with finished work uncollected and the other can block the next iteration's land.

## Goal-Alignment Note

- **Success criterion:** "an API-consistency review report of the branch diff, structured per the api-consistency-reviewer skill."
- **Answered:** the `1.` and `10.` line forms against each reader I found; statements that disagree across steps 0.1, 0.3, 1, 8, 9, 10, the Wait rule, the stop rules and the template; the migration line; the new terms. I found no disagreement in the stop rules.
- **Out of scope:** what the check runs, its speed, and the unbounded slow-set wait (fact-check claim 13). I did not run the bats tests.
- **Escalate:** findings 1 and 2. The scratch probe is at `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-dispatch-before-health-ends/api/p.nVki`; it left no process running, and I changed nothing in the checkout.
