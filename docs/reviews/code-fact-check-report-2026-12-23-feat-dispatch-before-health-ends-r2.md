Commit: 3b78ec0e

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-dispatch-before-health-ends (HEAD 3b78ec0e)
**Scope:** `git diff main...HEAD`, without docs/reviews/; skill steps 0.1, 0.3, 1, 9 and 10 read whole
**Checked:** 2026-12-23
**Total claims checked:** 28
**Summary:** 23 verified, 4 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

No claim matches a logged hallucination pattern. Execution logs are in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-dispatch-before-health-ends/f2/`, called F2 below. The checkout was not edited.

Each claim's heading paraphrases the text unless it is in quotes. Every Verified explanation without a quote is *paraphrased — no quote available because the claim spans several code sites or is an absence or run result*.

---

## Claim 1: plan D14 amendment: "So the iteration ends after the check, not after the dispatch as D12 says"

**Location:** `docs/working/plan-build-loop-handoff.md:119`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what D12 says and the new order in the skill; does not establish that D12's other bullets are current.
**Legibility-target:** for-orchestrator-synthesis

D12 at `:102` reads "After dispatch the iteration ends:". Skill step 10 now waits and lands after the dispatch.

**Evidence:** `docs/working/plan-build-loop-handoff.md:102`, `skills/dev-cycle/SKILL.md:1479-1508`

---

## Claim 2: skill size "124,407 bytes before, 128,712 after"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:21`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the byte counts at the merge base, main and HEAD; any later edit to the skill makes them stale.
**Legibility-target:** for-orchestrator-synthesis

`wc -c` gives 124407 for both the merge base and main, and 128712 at HEAD.

**Evidence:** `skills/dev-cycle/SKILL.md:1`

---

## Claim 3: the registry line was required, section 5 names two files, older records stay valid, and two blocks of 2026-12-10 say `unchanged since P` of a failed commit

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:25` and `scripts/lib/migrations.sh:169`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fingerprint match, the refusal of an unregistered template change, and the two blocks; does not establish how other repos' records read.
**Legibility-target:** for-orchestrator-synthesis

- `convention-migrations.bats` passes 15 of 15, including "every covered convention's source matches its newest registry line".
- The two blocks are iterations 2026-12-10-0427 and -0445. Both read "unchanged since 1e385d91… (failed there…". They are in the file dated the day before, `cycle-2026-12-09.md`, not in `cycle-2026-12-10.md`.
- Neither is the newest block, so the skip rule never reads them.

Provenance: `timeout 110 bats test/scripts/convention-migrations.bats`, cwd the checkout, exit 0, 2026-12-23T16:08:22Z.

**Evidence:** `F2/bats-mig.txt`, `docs/working/cycles/cycle-2026-12-09.md`

---

## Claim 4: "nothing in `docs/dev-cycle.md`, `README.md`, … says when the cycle waits for the check"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:27`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a case-insensitive grep for "health check" over the named files; does not cover wording that never uses that phrase.
**Legibility-target:** for-orchestrator-synthesis

The nearest hit is `docs/dev-cycle.md:51`, "the health check the orchestrator runs every iteration". It says nothing about order.

**Evidence:** `docs/dev-cycle.md:51-54`

---

## Claim 5: `record_kept` leaves out the `9. land:` and `10. dispatch:` lines, allows added lines only under `### Paths landed`, and refuses a result on the `1.` line or on its own line

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:31`; also `skills/dev-cycle/SKILL.md:1496-1497`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the record rule for the base's last block; does not establish that the gate checks what the `10.` line says (it is free text).
**Legibility-target:** for-orchestrator-synthesis

`RECORD_AWK` has `function kept(l) { return l !~ /^(9\. land|10\. dispatch):/ }` (`scripts/build-loop.sh`, excerpt is one function; the enclosing awk program and `record_kept` at `:2815-2830` — read). All five new tests pass.

Provenance: `timeout 110 bats -f '2026-12-23-dispatch-before-health-ends' test/scripts/build-loop-orchestrator.bats`, cwd the checkout, exit 0, 2026-12-23T16:08:16Z.

**Evidence:** `F2/bats-new.txt`, `scripts/build-loop.sh:2783-2830`, `test/scripts/build-loop-orchestrator.bats:1109-1133`

---

## Claim 6: three lands of one branch all read `chore`, so the extra land causes no check

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--land-cycle` and `--main-log` on the three-land sequence; does not cover merges amended by hand.
**Legibility-target:** for-orchestrator-synthesis

The third new test asserts `main SHA 3` and three `chore` lines, and passes (provenance as claim 5). `chore_record` needs the record to hold `Branch: B` and be added or changed, and each land does that.

**Evidence:** `F2/bats-new.txt`, `scripts/build-loop.sh:2543-2551`, `:2578-2583`

---

## Claim 7: recovery after another session's block landed first (put main's copy of the record back and commit; the next iteration merges it)

**Location:** `skills/dev-cycle/SKILL.md:1500-1506`; also `docs/working/research-2026-12-23-dispatch-before-health-ends.md:33`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate and git steps, including a commit that ends up changing nothing against main; does not establish that a session follows them, nor the case where merging main conflicts (the skill makes that a stop).
**Legibility-target:** for-orchestrator-synthesis

I ran the record-only case, with an added `### Paths landed` line, on a throwaway copy:

1. `--cycle-diff` before merging main said `ok`.
2. `--land-cycle` then refused with exactly the text the skill quotes.
3. Merging main in was clean.
4. The restore commit succeeded. It is not empty, because HEAD held our edit. Its diff to main is empty.
5. The next iteration's `--no-ff` merge of that commit worked, `--cycle-diff` said `ok`, the land worked, and `--main-log` read one `chore` line.

The refusal comes from `--land-cycle`, not from `--cycle-diff` before the merge. The skill's "with main merged into WT" covers that.

Provenance: `timeout 100 bats -f PROBE test/scripts/build-loop-orchestrator.bats` (one added test), cwd `F2/copy` (since removed), exit 0, 2026-12-23T16:08:55Z.

**Evidence:** `F2/recovery.txt`, `scripts/build-loop.sh:2815-2830`, `:3133-3167`

---

## Claim 8: "the next iteration's step 0.3 merges that commit"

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

---

## Claim 9: the H2 table: every death leads to a run unless a pass was landed; "the skip rests on a real pass"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:39-47`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all seven rows against steps 0.2, 0.3, 1, 9 and 10; does not establish that a recorded pass is correct if the orchestrator writes it wrongly.
**Legibility-target:** for-orchestrator-synthesis

- **SINCE bounds it.** It is the last block's `Main at:`, so code merged in step 7, or before a slower session's block, is listed as `gate` and forces a run.
- **Refused-land row.** I looked for another session's block showing `unchanged since` an older pass while newer code sat on main. Its older `Main at:` lists that code as `gate`, so the check runs.
- **Row 1.** It holds under its own condition, "no pass has been recorded since".

**Evidence:** `skills/dev-cycle/SKILL.md:373-400`, `:423-427`, `:493-507`, `scripts/build-loop.sh:2602-2619`

---

## Claim 10: every pre-mortem item marked "pinned" is pinned by a test

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:51-66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the presence of a matching string assertion for each item marked "pinned"; pins fix wording, not behaviour, as the doc says.
**Legibility-target:** for-orchestrator-synthesis

Each has an assertion in the first two new tests, and both pass (provenance as claim 5). The row quoting "Land as step 9 does, always" shortens the text, which reads "Land as step 9 does (1 to 4), always".

**Evidence:** `test/scripts/build-loop-orchestrator.bats:877-929`, `F2/bats-new.txt`

---

## Claim 11: "The tests pin the skill's words, and one runs the real gate"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:68`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of new tests that run `build-loop.sh`; the next sentence ("No test can show that a session follows the words") stands.
**Legibility-target:** for-author

Two of the five new tests now run the gate, and a third runs the skill's `flock` command. The second gate test (`test/scripts/build-loop-orchestrator.bats:1135`) came with the review fixes and calls `bl --land-cycle --main "$(git rev-parse main)"`. The same doc says so at line 33: "[observed: a second new test]". Fix: "two run the real gate, and one runs the slow-set command".

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1109`, `:1135`, `:1148`

---

## Claim 12: `timeout` puts its child in its own group; a background Bash call leads its own session; `ps -s` finds the rest

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:72`; also `skills/dev-cycle/SKILL.md:516-518`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this harness and image; does not establish it for another shell tool.
**Legibility-target:** for-orchestrator-synthesis

In a background Bash call the shell had PID = PGID = SID. `timeout` and its child shared a different PGID and the same SID, and `ps -s SID` listed both.

Provenance: `timeout 20 sleep 3 &` then `ps -o pid,ppid,pgid,sid,cmd -s SID`, cwd F2, exit 0, 2026-12-23T16:08:30Z.

**Evidence:** `F2/session-probe.txt`

---

## Claim 13: "except what a suite started with `setsid` (three suites do)"

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:72`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers suites that start a new session by the `setsid` command or Python's equivalent; does not cover indirect ways through other tools.
**Legibility-target:** for-author

Three suites call the `setsid` command: `init-firewall-rules.bats:908`, `cc-isolated-functions.bats:2966` and `build-loop-orchestrator.bats:748`. A fourth leaves the session by another route: `guides-paste-check.bats` uses `test/guides-paste-check.py`, whose `:170` passes `start_new_session=True`. Precise version: "three use `setsid`, and one starts a session from Python". The practical effect is small.

**Evidence:** `test/guides-paste-check.py:170`, `test/init-firewall-rules.bats:908`, `test/cc-isolated-functions.bats:2966`, `test/scripts/build-loop-orchestrator.bats:748`

---

## Claim 14: without the lock, `health-check.bats` in the slow set waits with no limit

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the unset-variable path of `take_lock`; not run against a live holder.
**Legibility-target:** for-orchestrator-synthesis

The suite is `@category slow` and runs the script. With `HEALTH_CHECK_LOCK_HELD` and `HEALTH_CHECK_LOCK_WAIT` unset, the second `flock` in `take_lock` has no `-w`.

**Evidence:** `scripts/health-check.sh:1072-1094`, `test/scripts/health-check.bats:2`, `:19`

---

## Claim 15: gotchas: FP-070 and FP-111 descriptions, and no conflict with the two sibling branches

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:81-84`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a trial merge at the branches' current tips; does not establish that the merged wording agrees.
**Legibility-target:** for-orchestrator-synthesis

The library lines match both descriptions. `git merge-tree --write-tree HEAD BRANCH` exits 0 for `feat/merge-entry-open-points` and `fix/refused-range-line-conflict`, and both edit the skill (cwd the checkout, about 2026-12-23T16:08Z).

**Evidence:** `docs/failure-patterns.md:212`, `:253`, `F2/mt-merge-entry-open-points.txt`, `F2/mt-refused-range-line-conflict.txt`

---

## Claim 16: the watch's numbers match section 5 (ten iterations, eight of ten, 5 minutes, none of five, 20.5 minutes, 3 in 48)

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md:110-128`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with the source and a re-run of its script; "none of five" and "3 in 48" were matched to the source text, not recounted.
**Legibility-target:** for-orchestrator-synthesis

`count.py /workspace 45b5dff4` (extracted from the source's appendix, exit 0) gives 48 runs, 9 red, and 19, 37, 21, 17, 24 and 20 minutes for the last six dispatching runs. Their median is 20.5. The output was not saved to a file; re-run `F2/count.py` to see it.

**Evidence:** `docs/working/research-2026-12-22-health-run-cost.md` (section 5 and appendix), `F2/count.py`

---

## Claim 17: `health-check.sh` can exit 0 without `bats` or `shellcheck`; the image has both; no time limit once the lock is taken

**Location:** `docs/working/research-2026-12-23-dispatch-before-health-ends.md` ("Two things found on the way")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two `warn … return` paths and this sandbox's image; no run with the tools missing.
**Legibility-target:** for-orchestrator-synthesis

Both guards call `warn` and return without setting `FAIL`. Both tools are in `/usr/bin`.

**Evidence:** `scripts/health-check.sh:393-409`, `:475-480`, `:1096-1123`

---

## Claim 18: flow diagram, the parallel-steps sentence and the Rules' "step 10's lands"

**Location:** `skills/dev-cycle/SKILL.md:84`, `:272`, `:275`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with steps 1 and 10; no remaining sentence makes an earlier step wait for the check.
**Legibility-target:** for-orchestrator-synthesis

The old "wait for it to finish before steps 2–4b" is gone, and a test asserts that.

**Evidence:** `skills/dev-cycle/SKILL.md:493-498`, `:1470-1508`, `test/scripts/build-loop-orchestrator.bats:877-891`

---

## Claim 19: step 0.1's release-entry line can be followed when it applies

**Location:** `skills/dev-cycle/SKILL.md:325`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers timing and the source of each fact; does not cover an iteration whose check never started (HC not made), where the line and the last red's name are not required.
**Legibility-target:** for-orchestrator-synthesis

Entries are written in WT, which exists only after step 0.3. The line says "once step 1 has started a check of W (so added before step 9's land, and in step 7's rerun)". Step 7 does rerun the image check. If the check fails, step 10 corrects the entry.

**Evidence:** `skills/dev-cycle/SKILL.md:325`, `:1497-1498`, step 7's "run step 0.1's image check again"

---

## Claim 20: step 1's skip rule against steps 0.2, 0.3, 9 and 10 and the newest records

**Location:** `skills/dev-cycle/SKILL.md:498-507`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers old-form and new-form blocks; it is prose, so whether a session follows it is not established.
**Legibility-target:** for-orchestrator-synthesis

- Current blocks read `health check passed at SHA` or `unchanged since SHA` on the `1.` line, so the first way still works. The newest on main (2026-12-23-1536) reads `unchanged since 199f0c7d…`.
- Step 10 writes the result right after the label, as the second way needs.
- An `answers`, `gate` or `other` line forces a run.

**Evidence:** `docs/working/cycles/cycle-2026-12-23.md`, `docs/working/cycles/cycle-2026-12-22.md`, `skills/dev-cycle/SKILL.md:1491-1496`

---

## Claim 21: the check waits at most an hour for the lock, then exits 75 having checked nothing, recorded as `not run`

**Location:** `skills/dev-cycle/SKILL.md:528-531`, `:1495`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `take_lock`'s exit codes; an existing test covers the timeout, and I did not run it.
**Legibility-target:** for-orchestrator-synthesis

`flock "${w[@]}" -E 75 -o "$lk" bash …` and then `exit "$rc"` (`scripts/health-check.sh:1090-1093`; the enclosing `take_lock` at `:1072-1094` — read). The script's own exits are 0 or 1.

**Evidence:** `scripts/health-check.sh:1072-1094`, `test/scripts/health-check-lock.bats:41-51`

---

## Claim 22: who reads old blocks ("reading them only for what steps 0.5, 1, 2, 4, 4b and 7 take …, and step 10 (a failed check's fix brief)")

**Location:** `skills/dev-cycle/SKILL.md:1306-1307`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the completeness of the "only" list after this change; does not affect the gate.
**Legibility-target:** for-author

This branch adds another reader that the list leaves out. Step 0.1 (`:325`) now needs "the last recorded result named too when that was not a pass (`failed at P` and its fix brief, or `not run`)", which is on an older block's `1.` or `10.` line. Precise version: add step 0.1 (the last result, for the release entry).

**Evidence:** `skills/dev-cycle/SKILL.md:325`, `:1304-1309`

---

## Claim 23: step 10 dispatches first "the fix brief that the newest `10.` line reading `health check failed at` names"

**Location:** `skills/dev-cycle/SKILL.md:1439-1441`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the case where the result landed; after a refused result land no line on main names the brief, so it is dispatched as an ordinary absent brief without the priority.
**Legibility-target:** for-orchestrator-synthesis

The brief's path goes on that line (`:1489`), and the brief lands with the result, so it is on main before the next dispatch. "while it is open and absent or sent back" stops a repeat dispatch.

**Evidence:** `skills/dev-cycle/SKILL.md:1439-1441`, `:1486-1495`

---

## Claim 24: "A red fast set stops the slow one"; "Exit 0 alone is a pass"

**Location:** `skills/dev-cycle/SKILL.md:1482-1484`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers check 5 and `main`'s exit; exit 0 can still hide a missing tool (claim 17).
**Legibility-target:** for-orchestrator-synthesis

On a red fast set the script prints `fail "Fast BATS suites failed — slow suites not run (fix fast first)"` and then returns (`scripts/health-check.sh`; the enclosing `check_bats` — read). `main` ends with `exit "$FAIL"`.

**Evidence:** `scripts/health-check.sh:393-450`, `:1122`

---

## Claim 25: the `flock … run-tests.sh --slow` line: "under the check's own lock", exit 75, `HEALTH_CHECK_LOCK_HELD=1`

**Location:** `skills/dev-cycle/SKILL.md:1487-1488`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lock path from a linked worktree, the held case and the passed variable, with a stub runner; the real slow set was not run.
**Legibility-target:** for-orchestrator-synthesis

Both use `git rev-parse --path-format=absolute --git-common-dir` plus `/health-check.lock`. The fifth new test runs the skill's own line. It gets `ran --slow --jobs 8 held=1` when the lock is free, and exit 75 with no output when it is held (provenance as claim 5). `run-tests.sh` never exits 75 in its own code, so 75 is unambiguous.

**Evidence:** `scripts/health-check.sh:1075-1090`, `test/scripts/build-loop-orchestrator.bats:1148-1158`, `F2/bats-new.txt`

---

## Claim 26: the Wait rule's new first sentence

**Location:** `skills/dev-cycle/SKILL.md:1522-1525`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with step 10's notes, step 7 and the rest of the Wait rule; does not establish session behaviour.
**Legibility-target:** for-orchestrator-synthesis

The notification is noted with its read time (`:1480-1482`), so the agent has it when the rule applies. "Otherwise" puts the old rules after it, so the end-the-loop branch cannot win over an uncollected loop. "that step 10 can dispatch" keeps a refused or capped brief from restarting the loop without end.

**Evidence:** `skills/dev-cycle/SKILL.md:1480-1482`, `:1522-1537`

---

## Claim 27: the new tests' names and comments

**Location:** `test/scripts/build-loop-orchestrator.bats:877-929`, `:1109-1158`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name and comment against its body; the prose tests check wording only.
**Legibility-target:** for-orchestrator-synthesis

Five of five pass (provenance as claim 5), and each body does what its name says.

**Evidence:** `F2/bats-new.txt`

---

## Claim 28: commit messages: "the slow set run apart takes the check's lock for at most an hour"

**Location:** commit `51662a3f`, body
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this sentence; every other statement in the four commit messages matches the diff.
**Legibility-target:** for-author

`flock -w 3600` (`skills/dev-cycle/SKILL.md:1487`) bounds the wait for the lock. Nothing bounds how long the lock is held. Precise version: "takes the check's lock, waiting at most an hour for it", as the research doc says at line 75. No committed file has the error, so rewriting history for it is not needed.

**Evidence:** `skills/dev-cycle/SKILL.md:1487`, `docs/working/research-2026-12-23-dispatch-before-health-ends.md:75`

---

## Claims Requiring Attention

All are Severity low. None is an Incorrect claim or a fail-open path.

### Incorrect
None.

### Stale
- **Claim 11** (`docs/working/research-2026-12-23-dispatch-before-health-ends.md:68`): "one runs the real gate" is now two, and a third runs the slow-set command. (for-author)

### Mostly Accurate
- **Claim 8** (`skills/dev-cycle/SKILL.md:423`, `:1504`): step 0.3's trigger says "stopped", but step 10 sends it a commit from an iteration that did not stop. Name the refused result land in step 0.3. (for-author)
- **Claim 13** (`docs/working/research-2026-12-23-dispatch-before-health-ends.md:72`): a fourth suite starts a session through Python. (for-author)
- **Claim 22** (`skills/dev-cycle/SKILL.md:1306`): the "only" list of old-block readers omits step 0.1. (for-author)
- **Claim 28** (commit `51662a3f`): the hour bounds the wait for the lock, not the hold. (for-author; no action needed)

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** "a code-fact-check report with a verdict for every checkable claim in the diff."
- **Answered:** every item the brief listed. The recovery after a refused land works, including for a commit that ends up changing nothing but the record. The `flock` line uses the health check's own lock file. The skip rule holds in every case I tried. Every item the research doc calls "pinned" is pinned.
- **Out of scope:** the whole health check and the full suite (not run, as told), code quality, and what the check runs.
- **Escalate:** nothing blocks the land on fact-check grounds. The two skill wording points (claims 8 and 22) and the stale count (claim 11) are one-line fixes. A skill edit also changes the byte count in claim 2.
