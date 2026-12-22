Commit: 34b2a527

# Tech-debt triage: research/probe-rerun-2-1-354 at 34b2a527 (advisory)

Nothing here blocks landing. Items 1-3 each need only a sentence or so in the research doc, and are worth making before merge because the next re-run will follow that text. Item 1 matters most: `expected/retest-verdicts.tsv` will stop matching when a parallel branch merges, with no Claude Code change.

I ran copies of the branch's comparison scripts in the scratch dir. I did not run `claude` or modify the worktree, and no process of mine is left running. A write guard refused one check, which would have fed commands to the old and new hook from a scratch config dir. Item 1's flip list therefore comes from stored results, not a fresh run.

Paths: `DOC` = `docs/working/research-2026-12-22-probe-rerun-2-1-354.md`, `RUN` = `runs/probe-rerun-2-1-354-2026-12-22`, `OLD` = `runs/probe-rerun-2-1-348-2026-12-15`.

## Triage summary

| # | Debt item | Carrying cost | Cost of deferral | Fix cost | Urgency | Recommendation |
|---|---|---|---|---|---|---|
| 1 | Expected verdicts depend on this repo's hook, not only on Claude Code | Medium | +1 false "version changed" result per merged hook change | Minutes (doc) | Imminent | Fix now |
| 2 | `compare-editdeny.sh` always exits 0 and ignores missing lines | Low | +0 (inert) | Minutes (doc); about 5 lines (script) | Next re-run | Fix now (doc line) |
| 3 | Doc says the re-run-script Idea is answered; it is only partly met | Medium | +1 build loop per version re-probe | Minutes (wording) | When the cycle reads this doc | Fix now (wording) |
| 4 | Script copies per run dir, hard-coded `BASE=`, harness layered from several sources | Medium | +1 near-identical tools copy per re-run | Hours | Next re-run | Fix opportunistically |
| 5 | Mod-gap and code-review rows have no expected file or mechanical diff | Medium | +1 hand reading of those outputs per re-run | Hours | None | Fix opportunistically |
| 6 | Duplicated mod scaffolding and an incomplete header in the managed-flag probe | Low | +0 (inert) | Under an hour | None | Carry intentionally |

Order: 1, 2 and 3 in one doc edit. Then 4, with 5 and the script half of 2 inside it.

## 1. The expected file mixes hook drift with version drift

**Location:** `RUN/expected/retest-verdicts.tsv`; `DOC:9`, `DOC:172`, `DOC:176`; `RUN/harness/p9-realhook.json.txt:23`
**Nature:** test baseline with an unrecorded input

**Evidence**
- 59 of the 424 rows are `*-realhook` rows. They run the hook from whichever checkout is passed in: `"command": "bash \"$QPP_W/hooks/auto-approve-allowed-commands.sh\""`.
- `DOC:172` presents the file as a version check: "`expected/retest-verdicts.tsv`, 424 verdicts for P0-P9." Neither it nor the recipe says which hook commit the rows need. The commit appears only at `DOC:8`: "worktree at 48f27327".
- `fix/auto-approve-narrowing` (629b62ed) changes that hook. Its research doc says: "`bats test/foo.bats` under `Bash(bats test:*)`: PROMPTED (was RAN). All 57 write-target rows now match what Claude Code answers with no hook, except `sed -n 1p $HOME/…`".
- **Predicted flips after that merge, RAN to PROMPTED:**
  - `p4a-realhook`, 1 row (that branch measured this case).
  - `p4b-realhook`, 1 row (inferred from its new trust rule).
  - The seven `${HOME}` rows of `p9-realhook` (inferred).
  - Probably also `cp a.txt $HOME/other.json`, and possibly the `~/other.json` row.
- The corpus has the same problem. `RUN/tools/rerun-retest.sh.txt:24` builds it from `"$QPP_W/test/auto-approve-allowed-commands.bats"`, and that file goes from 37 to 45 tests on the branch. So the advice at `DOC:172`, "`diff` its `compare-all.out` against the stored one", should also show differences.
- `DOC:9` ("Relevant paths") lists neither the hook nor the bats file, so a freshness check on those paths would miss the change.

**Carrying cost: Medium.** The next runner sees about ten differences and has to work out that a hook change caused them, which is the reading the file was meant to remove.
**Fix cost:** localized, minutes, low risk, incremental.
**Urgency:** the narrowing branch merging.
**Recommendation: Fix now.** Two doc edits:
- In step 3, add: "Pass a checkout at 48f27327 as CHECKOUT to test a version change alone. With a newer checkout, differences in `*-realhook` rows or the corpus may come from the hook or its tests."
- Add `hooks/auto-approve-allowed-commands.sh` and `test/auto-approve-allowed-commands.bats` to `DOC:9`.

Do not regenerate the file on this branch. It correctly records this run.
**Legibility-target:** the agent running the next version's re-probe.

## 2. `compare-editdeny.sh` cannot signal a failure

**Location:** `RUN/tools/compare-editdeny.sh.txt:19-25`; `DOC:176`
**Nature:** check whose exit status carries no result

**Evidence**
- `DOC:176` lists it beside the script that does signal: "`rerun-retest.sh`, then `diff-verdicts.sh`; `rerun-editdeny.sh`, then `compare-editdeny.sh SCRATCH OLD_RESULTS`".
- It pairs lines with `zip(a, b)`, which drops any surplus, and never sets a failing status.
- **Changed line:** I altered one line of a copied `run-all.txt`. It printed "differ at full width: 1" and exited 0.
- **Truncated file:** I cut the copy from 914 lines to 40. It printed "lines old=914 new=40; differ at 70 columns: 0; differ at full width: 0" and exited 0.

This branch's own result is unaffected: the line counts match at 914, 72 and 159. The behaviour predates the branch, which edited this script for other reasons.

**Carrying cost: Low** while someone reads the output. It rises if the cycle runs the script unattended, as the Idea proposes.
**Fix cost:** one doc sentence now. The script fix is about 5 lines: exit 1 on unequal counts or any full-width difference.
**Urgency:** any automation that trusts the exit status.
**Recommendation: Fix now**, doc line only: "`compare-editdeny.sh` always exits 0: check that old and new line counts match and that both differ counts are 0." Leave the stored script as the one that ran, and fix the code under item 4.
**Legibility-target:** the next re-run's agent, and whoever automates the recipe.

## 3. The doc says the re-run-script Idea is answered, but it is only partly met

**Location:** `DOC:173`; `docs/roadmap.md:129`; `docs/working/watching.md:309`
**Nature:** wording that could close or misfire a follow-up

**Evidence**
- `DOC:173`: "this answers the Idea "Make a version re-probe a script, not a loop": the parts are scripts now".
- The Idea (`docs/roadmap.md:129`) asks for more: "one harness under `scripts/` with a stored expected-verdict file, which the cycle runs when the version moves; a loop starts only on a difference."
- What landed is the expected-verdict file, for one harness, plus a multi-step manual recipe.
- Watch Q-492 (has the container's Claude Code moved past 2.1.354?) uses that Idea as a condition: "file a re-run only if there is one, or if a script makes the re-run cheap". If the cycle reads `DOC:173` as "done", every new version qualifies, and the container installs `latest`.

The version trigger itself exists and is sound. It fixes the gap the 2.1.348 doc recorded as "Nothing triggers the next re-run."

**Carrying cost: Medium.** The Idea's own signal is "the same probes have now needed a build loop three times in a week".
**Fix cost:** one clause.
**Urgency:** the cycle's next read of this section.
**Recommendation: Fix now.** Suggested text: "This answers what the Idea was waiting for (an expected-verdict file is cheap) but does not complete it. One harness under `scripts/`, run by the cycle, is still to build. Until then a re-run is an agent task, so Q-492's changelog check should decide whether to file one."
**Legibility-target:** the dev cycle, when it updates the Idea and Q-492.

## 4. Each run dir carries its own copy of the tools

**Location:** `RUN/tools/`; `DOC:174-175`
**Nature:** duplication and configuration by editing source

**Evidence**
- Five scripts (`cr-fake.sh`, `cr-registry.sh`, `modgap-load.sh`, `extract.py`, `modgap-guard.py`) match the `OLD` copies apart from any `BASE=` line. They are 361 of the 807 lines in `RUN/tools/`.
- Seven scripts hard-code a session path, for example `RUN/tools/rerun-retest.sh.txt:10`: `BASE=/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-probe-rerun-2-1-354/tmp`. `DOC:174` makes editing it a step: "edit each `BASE=` line".
- The re-test harness is assembled in order from three sources (`DOC:175`): the re-test doc "at cc4e280f", then `OLD/harness`, then `RUN/harness`. `run-all.sh` exists in all three and the last copy wins. The Edit-deny harness comes from a fourth place.
- The copies have already diverged: `normalize.py`, `compare-editdeny.sh`, `rerun-retest.sh`, `modgap-deny-fake.sh` and `assemble.sh` all changed in substance between the two runs.

**Carrying cost: Medium.** Per-run copies are useful as a record of what ran. The cost comes from also using them as the source for the next run.
**Fix cost:** hours, medium risk. Moving to one harness needs a verification run against the stored results, and repo rules for `scripts/` (lint, hermeticity) would then apply. A smaller step is `BASE=${PROBE_BASE:?}` in the seven scripts.
**Urgency:** the next re-run, which would otherwise add a third tools copy.
**Recommendation: Fix opportunistically**, as the Idea at `docs/roadmap.md:129`. It is outside this brief's paths, so not on this branch. Afterwards run dirs should hold results plus the harness commit, not copies.
**Legibility-target:** the author of the brief for that Idea.

## 5. Mod-gap and code-review rows still have to be read by hand

**Location:** `DOC:172`, `DOC:176`; `RUN/tools/modgap-deny-fake.sh.txt:24`
**Nature:** partial baseline coverage

**Evidence**
- The expected file covers "P0-P9" only. `DOC:176` lists the four `modgap-*` scripts and "the two `cr-*` scripts" with no comparison step.
- A plain diff cannot work for 2c (does a mod answer a denied Read?), because its output holds random values: `echo "CANARY-S$i-$RANDOM$RANDOM"`. Diffing the stored 2.1.348 and 2.1.354 `2c-deny-fakeapi.txt` gives 24 differing lines, though the verdicts are the same.
- These rows support the mod-gap design, including the new F3 result (the policy-plugin option that stops planted mods).

**Carrying cost: Medium.** It costs a careful read each time, on the results the next design decision rests on.
**Fix cost:** hours, low risk. Extract only the verdict lines (`LOADED`/`not loaded`, `MOD-ANSWERED`, hook ran yes/NO) into a small file per probe.
**Urgency:** none before the next re-run.
**Recommendation: Fix opportunistically**, with item 4. Optionally add to `DOC:176` now: "the mod-gap and `cr-*` outputs have no expected file; compare their verdict lines by eye."
**Legibility-target:** the next re-run's agent, and the mod-gap design pass.

## 6. Duplicated scaffolding in the managed-flag probe

**Location:** `RUN/tools/modgap-managed-flag.sh.txt:9-13`, `:32-37`, `:88-101`
**Nature:** duplication and an incomplete comment

**Evidence**
- `mkmod()` and the fake plugin-marketplace files largely repeat `RUN/tools/modgap-load.sh.txt:30-56`. A third `mkmod()` is in `modgap-deny-fake.sh.txt`.
- The header's "Phases:" list omits the plugin-option phases at `:88-101`, such as `flag-pluginopt-long`. Those produced the main finding, F3. An inline comment at `:88-89` does explain them.

**Carrying cost: Low.** The script works and its output labels each phase.
**Fix cost:** under an hour, but editing it now would make the stored script differ from the one that ran.
**Urgency:** none identified.
**Recommendation: Carry intentionally.** Revisit if item 4 is built.
**Legibility-target:** whoever consolidates the harness.

## Goal-Alignment Note

- **Success criterion restated:** at most six debt items on what this branch adds (script copies, recipe clarity, expected-file drift, next re-run trigger), each with cost to carry, cost to fix, whether to fix now, path:line evidence and a Legibility-target.
- **Answered:** yes, six items. Three are fix-now doc edits, two are opportunistic, one is carried. Copies are item 4, recipe clarity items 2 and 5, expected-file drift item 1, and the trigger item 3.
- **Out of scope:** the fact-check findings you listed (not re-filed), whether the probe verdicts are correct, the security meaning of F3 and F6, and changes to the roadmap, watch file or hooks.
- **Escalate:** nothing for the owner. For the orchestrator: if `fix/auto-approve-narrowing` lands first or soon after, item 1's note is needed for the expected file to be usable. I inferred most of its flip list rather than running it.
