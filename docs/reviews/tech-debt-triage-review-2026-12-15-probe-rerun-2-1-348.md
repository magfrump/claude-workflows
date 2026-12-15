Commit: e55f1399

# Tech-debt triage: research/probe-rerun-2-1-348 (review loop, final confirming pass)

Scope: `git diff refs/heads/main...HEAD` in `/workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348` (49 files, +5408 -1). This critic is advisory. It asks what the next person pays to re-run these probes when Claude Code moves past 2.1.348, and whether the doc's re-run recipe (`doc:129`) and "For the dev cycle" section (`doc:123-131`) now record that debt well enough. This pass overwrites the pass-1 report (at f076bc36, items D1-D7). Pass-1 D1, D2, D4 and D5 were answered by doc notes in 472e287d.

Read in full: the research doc (131 lines); every file under `tools/` that the recipe names (`rerun-retest`, `rerun-editdeny`, `cr-fake`, `cr-registry`, `modgap-deny-fake`, `compare-editdeny`, `normalize`, `extract`, `assemble`); `harness/run-all.sh.txt`; `modgap-load.sh.txt` lines 1-45 (the header, `cc()` and the version read; the rest is the load cases, which have no part in the recipe, so this excerpt is truncated); and the pass-1 triage. I also checked the roadmap lines the doc cites at HEAD and at main's tip 09819fc2, `docs/working/watching.md:314-316` (Q-476), and `docs/roadmap.md:194`. I ran only one probe: a `python3 -I` check of `normalize.py`'s path regex on one stored line. No `claude` binary and no network.

Path shorthand: `R/` is `runs/probe-rerun-2-1-348-2026-12-15/`. `doc` is `docs/working/research-2026-12-15-probe-rerun-2-1-348.md`.

## Context

The scripts are a `.txt` record of what ran, and nothing calls them (constraint S6, a script needs a call site). Most of this debt is inert between version bumps and costs something once per bump, so "per version bump" is the unit below. The container installs `latest`, and 2.1.347 to 2.1.348 took about a day (pass-1 D2).

## Status of the pass-1 items

| Pass-1 item | Pass-1 recommendation | Now |
|---|---|---|
| D1 no run recipe | Fix now | Mostly paid: `doc:129` gives the three-step re-test sequence, and the other scripts' arguments are on their `# usage:` lines. Three gaps remain (T1 below). |
| D2 no successor watch | Fix now | Half paid: `doc:130` names the condition but only says the cycle "may want" a watch (T2). |
| D3 hard-coded `BASE=` | Carry intentionally | Carried. `doc:33` and `:129` now scope it to "the six probe scripts", and note that `cr-fake` and `cr-registry` stop at `mktemp`. |
| D4 version mask | Fix opportunistically | Paid as a note: `doc:129` says "widen its version pattern first". The regex is unchanged, as intended. |
| D5 no expected-verdict file | Defer and monitor | Noted: `doc:129` calls `results/retest/run-all.txt` "a stored baseline". The diff it promises has no tool and some mask noise (T4). |
| D6 three fake-API copies | Carry intentionally | Unchanged. Still carried. |
| D7 rebuilt mod-gap scripts, loose version reads | Carry intentionally | Carried. `doc:33` now states the caveat. The fact-check found five such reads, not three, but that is an accuracy point, not debt. |

---

## Tech Debt Triage: T1. The re-run recipe still leaves three setup steps implicit

**Location:** `doc:129`; `R/tools/cr-fake.sh.txt:7,10,30`; `R/tools/compare-editdeny.sh.txt:8-15`; `R/harness/` (8 files)
**Nature:** documentation / reproducibility (residual of pass-1 D1)
**Cost of Deferral:** `+0 — inert`. Each bump costs a few minutes of reading usage lines and failing loudly once, and that cost does not grow.
**Severity:** Low · **Confidence:** high · **Legibility-target:** the next re-runner (an agent at the next version bump)

**Evidence:**
- `doc:129`: "copy the seven `harness/*.txt` files over HARNESS_DIR with the suffix dropped". `R/harness/` holds eight: `run-all.sh`, six `p8-*.json` and `fakeapi-log.py` (the fact-check's doc:129 item).
- `doc:129`: "`modgap-deny-fake`, `cr-fake` and `cr-registry` take the HARNESS_DIR built above." `cr-fake.sh.txt:10` sets `H=$(realpath -- "$1")` and never uses `H` again. The server it starts is `python3 "$F/fakeapi-log.py"` (`:30`), and `F` is the second argument, CRFAKE_DIR (`:7`, "usage: cr-fake.sh HARNESS_DIR CRFAKE_DIR RESULTS_FILE"). The recipe does not say that CRFAKE_DIR must hold `fakeapi-log.py` with its suffix dropped.
- `compare-editdeny.sh.txt:8-15` takes `SCRATCH CHECKOUT`. It runs `python3 -I tools/normalize.py` from `$S`, writes to `$S/tmp/old-$f`, and reads the new results from `$S/results/edit-deny`. So it needs a suffix-dropped `tools/` and a `tmp/` under SCRATCH, and `rerun-editdeny.sh`'s RESULTS_DIR must be `SCRATCH/results/edit-deny`. The recipe calls it a mechanical diff but does not give this layout.

### Carrying Cost: Low
Each gap fails loudly and safely. With no `fakeapi-log.py` in CRFAKE_DIR, the server never writes its port file, and `PORT=$(cat "$T/port") || exit 1` stops the script after about 5 seconds. A missing `tmp/` stops `compare-editdeny` at `|| exit 1`. A re-runner who copies all eight files with a glob happens to make HARNESS_DIR work as CRFAKE_DIR as well. Pass-1 D1's real risk was a missing run order, and that is now written down.

### Fix Cost
- **Scope:** localized, two clauses in `doc:129`
- **Effort:** minutes
- **Risk:** low. It is a doc edit, and no stored script changes.
- **Incremental?** yes

### Urgency Triggers
- The next version bump, when this session's context is gone.

### Recommendation

**Recommendation:** Fix opportunistically

This fits into the edit that fixes the fact-check's "seven" anyway. Change "seven" to "eight", and add "`cr-fake`'s second argument is a directory holding `fakeapi-log.py` (HARNESS_DIR works if all eight files were copied); `compare-editdeny` expects `SCRATCH/tools/` (suffix dropped), `SCRATCH/tmp/` and the Edit-deny results in `SCRATCH/results/edit-deny/`." None of this blocks a merge.

---

## Tech Debt Triage: T2. The successor watch is a suggestion, and nothing guarantees a reader

**Location:** `doc:130`; `docs/working/watching.md:314-316` (Q-476, met and answered); `docs/roadmap.md:194`
**Nature:** process / trigger (residual of pass-1 D2)
**Cost of Deferral:** `+0 until the next bump, then every result here goes unverified with nothing to say so`
**Failure Cost:** `Low × Med`. Four roadmap items on the permission hooks and the guard (a security path) would rest on an unchecked version. The probability is low because a later cycle may notice the version by hand.
**Severity:** Medium · **Confidence:** medium (the session that collects this merge may well file the watch; nothing makes it) · **Legibility-target:** the dev-cycle session that collects and merges this branch

**Evidence:**
- `doc:130`: "Nothing triggers the next re-run. … The dev cycle may want a successor watch on the version moving past 2.1.348, since four roadmap items rest on these results."
- `docs/roadmap.md:194` (an open Idea): "its 'For the dev cycle' section … reaches the cycle only if the session that collects the brief reads it; on 2026-11-25 seven units left such sections and each was applied by hand."

### Carrying Cost: Medium
The doc now names the right condition. But "may want" reads as optional, and the one channel this note travels by is known to be manual (`roadmap.md:194`). If the collecting session skips it, Q-476 stays answered and no watch fires at 2.1.349. Then T1, D3 and D4 never come due, because no one re-runs the probes.

### Fix Cost
- **Scope:** localized. One sentence in `doc:130`, or one watch entry, which the cycle files at merge.
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The next in-container Claude Code update. Its timing is unknown, and the last bump took about a day.
- The merge of this branch. That is the one moment a session is sure to read `doc:130`.

### Recommendation

**Recommendation:** Fix now

The cheapest fix is for the session that self-merges this branch to file the successor watch to Q-476 ("Claude Code in the container moves past 2.1.348"), with its Read line naming `doc:129`. If the branch is edited again first, `doc:130` should say "File a successor watch …" instead of "may want". The watch decides whether any of the other carried debt is ever paid.

---

## Tech Debt Triage: T3. The roadmap line-number cites have already drifted against main

**Location:** `doc:6`, `doc:125`, `doc:126`, `doc:127`
**Nature:** documentation / stale references
**Cost of Deferral:** `+1 stale cite per roadmap edit above the cited line`. `docs/roadmap.md` changes several times a day.
**Severity:** Low · **Confidence:** high · **Legibility-target:** the dev-cycle session that acts on "For the dev cycle"

**Evidence:**
- `doc:125`: "'narrow the auto-approve hook's two over-approvals' (`docs/roadmap.md:44-45`)". `doc:127`: "(`docs/roadmap.md:45`)".
- At HEAD, line 45 is the auto-approve item. At main's tip 09819fc2, the commit after the branch's base ded8a10e moved the Android-records item from Now to In flight. Now line 43 is the mod-gap item, line 44 is the auto-approve item, and line 45 is "**Agent: `lite-review.py` crashes when the headless call returns a JSON list**". `:55-57` and `:359-364` still match.
- `doc:6` records that the cites were "checked at ded8a10e", and commit f076bc36 already re-pointed them once after a merge of main.

### Carrying Cost: Low
Every cite in `doc:125-127` also quotes the item's title, so a reader who follows `:45` to the wrong item can recover from the title. Re-pointing them is still a chore that comes back after every merge of main. Under self-merge, the merge that lands this branch is the last chance to fix it cheaply.

### Fix Cost
- **Scope:** localized, four cites in one file
- **Effort:** minutes: merge main, then re-point the cites or drop the line numbers and keep the titles
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The merge to main, after which the doc is frozen and nobody re-points it.

### Recommendation

**Recommendation:** Fix opportunistically

Re-point the cites when main is next merged into the branch before landing. That merge is already due, since main has moved past the base. Citing by title alone would stop the drift for good. It is not a merge blocker, because the titles carry the meaning.

---

## Tech Debt Triage: T4. The re-test "stored baseline" has no diff tool, and its masks don't match a fresh run's

**Location:** `doc:129`; `R/results/retest/run-all.txt` (178 lines, 11 with an `S/tmp/` path); `R/tools/normalize.py.txt:15`; `R/tools/compare-editdeny.sh.txt:11,13`
**Nature:** testing / comparison tooling (residual of pass-1 D5)
**Cost of Deferral:** `+1 manual read of about 180 lines per version bump`. The cost is flat.
**Severity:** Low · **Confidence:** high (I probed the regex on one stored line) · **Legibility-target:** the next re-runner

**Evidence:**
- `doc:129`: "`results/retest/run-all.txt` is now a stored baseline the next run can be diffed against."
- `compare-editdeny.sh.txt:11,13` hard-codes the Edit-deny results directory and the file names `run-all check hook-logs`, so it cannot diff the re-test.
- `normalize.py.txt:15`'s mask `/\S*?/tmp/tmp\.[A-Za-z0-9]{10}` → `T`. On the stored line `'echo x > S/tmp/retest.lu47Il/tmp/tmp.7GgXAEnKQ4/home/.qpp/target.json'` it gives `ST/home/…`. On a fresh, unassembled run's absolute path it gives `T/home/…`. That makes 11 false differences, unless the new output first goes through `assemble.sh`'s `S` mask too. The 220-character cut shift that `doc:118` describes applies here as well.

### Carrying Cost: Low
The re-test output is short, and a person can read it. The noise is easy to recognise and hides no real change. The "can be diffed" wording makes the diff sound turnkey when it takes a small adaptation.

### Fix Cost
- **Scope:** localized. Copy `compare-editdeny.sh` for the re-test's one file in the next run's working copy, and assemble or mask both sides the same way.
- **Effort:** under an hour at the next re-run
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The next re-run.
- The auto-approve narrowing item (`docs/roadmap.md`, "narrow the auto-approve hook's two over-approvals") landing and legitimately changing the real-hook rows. Then the diff has to tell an intended change from a regression.

### Recommendation

**Recommendation:** Defer and monitor

Build the diff in the next run's working copy, not here. That would change the "as they ran" record. If the branch is edited again, one clause at `doc:129` would set the expectation: "mask both sides the same way (assemble first), because `normalize.py` turns the stored `S/…/tmp.X` into `ST`".

---

## Triage Summary

| # | Debt Item | Severity | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|:---:|---|
| T1 | Recipe leaves three setup steps implicit (`doc:129`, `cr-fake.sh.txt:10,30`, `compare-editdeny.sh.txt:8-15`) | Low | Low | +0 (inert) | | Minutes | Next bump | Fix opportunistically |
| T2 | Successor watch only suggested ("may want", `doc:130`) | Medium | Medium | +0 until the bump, then silent staleness | Low × Med: the guard and permission items rest on an unchecked version | Minutes | This merge | Fix now |
| T3 | Roadmap line cites drifted vs main 09819fc2 (`doc:125-127`) | Low | Low | +1 stale cite per roadmap edit above it | | Minutes | This merge | Fix opportunistically |
| T4 | "Stored baseline" has no diff tool; masks mismatch (`doc:129`, `normalize.py.txt:15`) | Low | Low | +1 manual read per bump | | < 1 hour (next run) | Next re-run | Defer and monitor |
| D3 | Hard-coded `BASE=` (pass 1) | Low | Low | +0 (inert) | | Minutes | None | Carry intentionally |
| D6 | Three fake-API / `run-all.sh` copies (pass 1) | Low | Low | +1 copy per re-run that adds a probe | | Days | A fake-API or driver fix | Carry intentionally |
| D7 | Rebuilt mod-gap scripts; loose version reads (pass 1) | Low | Low | +0 (inert) | | Minutes | None | Carry intentionally |

Only T2's failure cost is filled in, because only T2 decides whether the permission and guard premises get re-checked at all. The others are ergonomic.

### Recommended Order
1. At self-merge, file the successor watch to Q-476 (T2). It is not a branch edit.
2. If the branch gets one more doc commit (the fact-check's "three" to "five" and "seven" to "eight" corrections are due anyway), fold in T1's two clauses, T3's re-pointing after merging main, and optionally T4's one clause.
3. T4's diff tool and D4's regex belong to the next run's working copy. D3, D6 and D7 stay carried.

### Does the doc now record the debt well enough for the next version bump?
Yes, with one exception. The run order, the arguments, the `BASE=` edit, the version mask, the orphan-process risk and the stored baseline are all written down (`doc:129`), and every remaining recipe gap fails loudly (T1, T4). The exception is the trigger (T2). The doc names the right watch but frames it as optional, through a channel that `roadmap.md:194` records as manual. Nothing here blocks a merge. The one action worth taking now is filing the watch when the branch lands.

## Goal-Alignment Note
Success criterion, restated verbatim: "a markdown report saved to /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348/docs/reviews/tech-debt-triage-review-2026-12-15-probe-rerun-2-1-348.md (overwrite the pass-1 file in place), structured per the tech-debt-triage skill, with `Commit: e55f1399` at the top."
