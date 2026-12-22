Commit: 78a05213

# Tech Debt Triage: mod-gap design and its evidence folder

DOC = `docs/working/research-2026-12-22-mod-gap-design.md`; CHK = `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt`.

**Verdict:** three items are worth fixing in DOC before units 1 and 2 are briefed (D1, D2, D3). Each is a few lines of text. The rest can be carried or filed. None changes the choice of control.

I read DOC, CHK, the other tools, the Dockerfile's install and tail layers, `probe_boundary` and the end of `main`. I built no image and ran no Claude Code. Statements about Docker caching come from the Dockerfile and the repo's own guide.

## Triage summary

| # | Debt item | Carrying cost | Cost of deferral | Failure cost | Fix cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| D1 | One recovery recipe for two different failures, no known-good version kept, no end to the workaround | Medium | +1 blocked-owner lookup per bad Claude Code release | Med × Med: every project's launch stops | Minutes (doc), about 5 lines in the units | Before briefing | Fix now |
| D2 | Moving the receipt leaves stale comments and two success paths | Medium | +1 misleading comment set, once, when unit 2 lands | | Minutes | Before unit 2 is briefed | Fix now |
| D3 | The number of checks is written by hand in three places | Low | +3 text edits per new check | | Minutes | Unit 2 edits these lines anyway | Fix now |
| D4 | The check script is outside both edit gates | Low | +1 ungated edit path per later change to the script | Low × High: a weakened check passes quietly | Hours, owner merge | After Q-487 merges | Defer and monitor |
| D5 | Case runner edits the script with unchecked `sed` | Low | +0 (inert) while it stays in `runs/` | | Minutes | If the runner is reused | Carry intentionally |
| D6 | Probe harness copied across files and runs | Low | +1 to 2 harness copies per version re-probe | | Days | Next re-probe | Defer and monitor |

## D1. Recovery recipe

**Severity:** Medium
**Location:** DOC:171 (also DOC:228 and DOC:245)
**Evidence:**
> If auto-update brings the bad version back, two edits to `devcontainer-config/devcontainer.json` stop the loop: `"DISABLE_AUTOUPDATER": "1"` in `containerEnv`, and a version in place of `latest` in `CLAUDE_CODE_VERSION`. […] A version alone may not hold, since the container would update past it. The message names both. That is a choice for that day, not now.

**Confidence:** High that the two cases differ and that the text gives no version or end condition. Medium that the auto-update edit alone is enough, because I inferred that from layer caching.
**Legibility-target:** for-author

The recipe treats two failures as one:

- **A launch check refuses after an auto-update.** The image's own version passed the build check. `guides/devcontainer-setup.md:419-421` says a re-bless reinstalls Claude Code only when the change sits above the install layer. A `containerEnv` edit does not, so the cached good version should stay. Turning auto-update off should therefore be enough, and the version edit is an extra lookup. The version edit also changes the install command, so it forces a reinstall.
- **An image build refuses**, because the cache was pruned or the refresh date was bumped while `latest` is bad. No container starts, so unit 2's message never prints. Here the version edit is the one that helps, and turning auto-update off matters only afterwards.

Two gaps make both cases slower:

- **No known-good version is recorded.** The build's success line names one, but only in build output. The launch refusal names the bad version.
- **The workaround has no end.** Once set, auto-update stays off with nothing to prompt its removal. That quietly reverses the owner's choice to stay on `latest`, which DOC:166 protects.

**Fix cost:** localized, minutes in DOC, low risk, can be done in pieces.
1. Split DOC:171 into the two cases, each with its own edit.
2. Have unit 1's guide text name 2.1.354 as the version measured to work, to be updated with each refresh date.
3. Say when to undo the edits: when a build with a new refresh date on `latest` passes both check steps.

**Recommendation:** Fix now. The text will be copied into a launcher message that is read only when the owner is locked out.

## D2. The receipt move

**Severity:** Medium
**Location:** DOC:253, against `devcontainer-config/cc-isolated.sh:127-129` and `:976-1014`
**Evidence:**
> a function `probe_mods`, about 15 lines, that `main` calls once after `probe_boundary` has passed, on a launch and on `--probe-only`; `record_verified_live` moves from the end of `probe_boundary` to after `probe_mods` passes

and the comment that move makes false:
> `# Called by probe_boundary on a full pass. The probe has by then asserted that the`

**Confidence:** High
**Legibility-target:** for-author

This adds to the fact-check note about the broken bats case and the "passed" and "Recorded" lines:

- **Two success paths.** The `--probe-only` branch runs its probe and then `exit 0`. The launch branch has a first probe and a retry. "After `probe_mods` passes" is therefore two places in `main`. Writing the record and message steps in both would leave two copies that can drift apart, in a file already 1,040 lines long.
- **Comments to update.** The one at `:127-129` goes stale. Unit 2's table does not mention it.

**Fix cost:** localized, minutes, low risk. Say in the unit 2 row that one small function runs `probe_mods`, records the receipt and prints the two lines, and that both branches call it. Add the comment to the row.

**Recommendation:** Fix now, as a line in the plan.

## D3. The hand-written count of checks

**Severity:** Low
**Location:** DOC:255, against `guides/cc-isolated-usage.md:91`, `guides/cc-isolated-usage.md:1032` and `guides/devcontainer-setup.md:198`
**Evidence:**
> the lists that say "seven" checks, and a troubleshooting row for the new failure

> Every launch refuses to `exec claude` unless all seven pass:

**Confidence:** High
**Legibility-target:** for-author

The count sits in three sentences across two guides, and unit 2 would change each to "eight". The next check would repeat the job. `guides/cc-isolated-usage.md` already mentions "the old five-check probe", so the number has moved before.

**Fix cost:** none beyond unit 2's own edit. Tell unit 2 to drop the number ("unless all of these pass") and to name the three locations.

**Recommendation:** Fix now, as wording in the unit 2 row.

## D4. The check script is outside both edit gates

**Severity:** Low
**Location:** DOC:152, DOC:267 and DOC:311
**Evidence:**
> `scripts/cc-mod-check.sh` is not on that hook's list, so later edits to it alone need none; its bats file and the next image build are what test them.

> **A small change for the owner to merge, if wanted:** add `scripts/cc-mod-check.sh` to `GATE_CODE`

**Confidence:** High on the facts, Medium on the weight
**Legibility-target:** for-orchestrator-synthesis

The two exemptions are argued separately. Together they mean a later edit to the script needs no `Live-verified:` trailer and can be self-merged. The owner's release review remains, and so does the control step, which catches a script that can no longer see a loaded mod. Nothing catches a script that wrongly calls a loaded mod refused, except its bats cases.

DOC is right to keep this out of units 1 and 2. The risk is that "if wanted" gets lost. File it as a roadmap item with DOC's own trigger, after the Q-487 branch (the git exec-state check) merges.

**Recommendation:** Defer and monitor. Revisit when Q-487 merges, or at the first edit to the script after unit 1.

## D5. Unchecked `sed` edits in the case runner

**Severity:** Low
**Location:** `runs/mod-gap-design-2026-12-22/tools/mod-check-cases.sh.txt:29`, `:38`, `:43`
**Evidence:** (line 38)
> `sed 's/fs\.write(/fs.writeRenamed(/' "$C" > "$D/renamed.sh"; C0=$C C=$D/renamed.sh`

**Confidence:** High. I changed the `cd proj ||` line in a copy to `cd -- proj ||`, and line 29's pattern then changed nothing and reported nothing.
**Legibility-target:** for-author

The runner makes its variants by editing CHK with `sed` and never checks that the edit took. The stored results are fine, because the patterns match the stored sketch. The trap is reuse against the shipped script, which may be worded differently. The case where the user's settings try to undo the file expects exit 0, so a missed edit would still look like a pass.

**Recommendation:** Carry intentionally in `runs/`. Add one sentence to unit 1's test paragraph (DOC:247): a case that edits the script must first assert that the edited copy differs.

## D6. Copied probe harness

**Severity:** Low
**Location:** `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:21-103` and `managed-file.sh.txt:19-101`
**Evidence:** (`managed-file-2.sh.txt:2-3`)
> `# Second set of phases (the environment variable, --add-dir, --plugin-url). The part`
> `# above the line that sets E is managed-file.sh's, unchanged.`

**Confidence:** High. `diff` shows the two 83-line ranges are identical.
**Legibility-target:** for-orchestrator-synthesis

The planted-mod setup also appears in the stored tools of the 2.1.348 and 2.1.354 runs, and unit 1 will ship one more version of it. As frozen evidence this costs nothing. It costs something when the next re-probe copies a file again. `docs/roadmap.md:131` already holds the idea of one re-probe script, and DOC:314 points to it. Refactoring the stored files would only make them differ from what produced the results.

**Recommendation:** Defer and monitor. Revisit when that roadmap idea is taken up, or when Q-492 (the watch for a newer Claude Code in the container) is met.

## Looked at and not raised as debt

- **The settings JSON written by `printf` in the Dockerfile.** It follows the existing pattern for root-owned `/etc` files, and a separate file would need entries in more lists.
- **Dependence on a debug-log line.** DOC:186 states it, and it fails loudly.
- **The size of the evidence folder.** About 110 KB of text, inert.

## Recommended order

1. D1, D2 and D3 as edits to DOC in this loop's fix batch, with D5's one sentence.
2. D4 as a roadmap item when the dev cycle files the two briefs.
3. D6 stays with the existing roadmap idea.

## Goal-Alignment Note

- **Success criterion:** every item worth fixing before units 1 and 2 are briefed is named with a location, or the report says there is none.
- **Answered:** yes. D1 (DOC:171), D2 (DOC:253) and D3 (DOC:255) are worth fixing before briefing. D4, D5 and D6 are not blockers.
- **Out of scope:** whether the control is the right one, exploitability, and the fact-check's listed corrections except where D1 and D2 add to them.
- **Escalate:** to the api-consistency-reviewer, D2's single function for the receipt and the "passed" line, since it touches the same output.
