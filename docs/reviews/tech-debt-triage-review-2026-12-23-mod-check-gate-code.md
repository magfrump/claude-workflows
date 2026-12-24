Commit: a3f42d18

# Tech debt triage: feat/mod-check-gate-code (main...HEAD)

**Result:** no debt here blocks the merge. One item is worth fixing in this branch: two inaccurate sentences in the working docs (D1). The rest can be carried or done later. I read the code, tests and git history; I ran no tests.

## D1: The plan and pre-mortem overstate which copies tests pin

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:9`; `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:22`
**Evidence:**
- Plan: `Every copy, count and prose list follows, and tests pin the copies that had no pin.`
- Pre-mortem: `| Only one of the copies updated | Yes. Tests hold the skill's copies and the paste's count to the lib's pattern |`

**Nature:** documentation accuracy. The research doc lists three unpinned copies. This branch pins only "PATHS' nine" (`test/scripts/build-loop-orchestrator.bats:786`). The `build-loop.sh` header and the comment above `GATE_CODE` still have no pin.
**Cost of Deferral:** `+0 — inert`

### Carrying Cost: Low
The next person adding a gate file may trust the claim and miss the header copy.

### Fix Cost
- **Scope:** localized, two sentences
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The next gate-code file.

### Recommendation
**Recommendation:** Fix now

Say that "PATHS' nine" gained a pin and that the header and the lib comment are still kept by hand. Reword the pre-mortem's bare "Yes" to match.
**Confidence:** High · **Legibility-target:** the next author who adds a gate-code path · **When:** this branch

## D2: The gate-code list is copied by hand

**Location:** source `scripts/lib/dev-cycle-read.sh:1065`. Copies: `scripts/lib/dev-cycle-read.sh:1055-1061`, `scripts/build-loop.sh:575-577`, `skills/dev-cycle/SKILL.md` (PATHS line, paste count, prose counts, heading rule), `test/scripts/build-loop-orchestrator.bats:639-640,786`
**Evidence:**
- `scripts/lib/dev-cycle-read.sh:1065`: `GATE_CODE='^scripts/(build-loop|cc-mod-check|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'`
- `scripts/build-loop.sh:575`: `#                 scripts/build-loop.sh, cc-mod-check.sh, d6.sh, dev-cycle.sh, questions.sh, anything`

**Nature:** structural duplication, already there and extended by one path. `docs/reviews/override-log.md:1175` marked it Won't-Fix with "Revisit trigger: the next gate-code file", so this branch fires that trigger.
**Cost of Deferral:** `+about 9 hand edits per gate-code path added`. The size of each addition is flat. The `GATE_CODE` line has changed four times since it was created on 2026-10-07 (10-10, 11-05, 12-14, 12-23).

### Carrying Cost: Low
The copies that decide behaviour fail loudly:
- The PATHS line and heading rule are tested against the lib.
- The paste's count is computed from PATHS (`build-loop-orchestrator.bats:693`).

Only explanatory comments can drift silently, and both are correct in this diff.

### Fix Cost
- **Scope:** localized for a header pin (one assertion); cross-cutting to generate the skill's copies from the lib
- **Effort:** under an hour for the pin; about a day for generation (rough estimate)
- **Risk:** low for the pin; medium for generation, because the release paste is deliberately a fixed literal
- **Incremental?** yes

### Urgency Triggers
- A comment copy is found to have drifted.
- A gate-code path is added that the current PATHS-to-pattern mapping cannot express.

### Recommendation
**Recommendation:** Carry intentionally

Generation is not worth it while the behavioural copies are pinned. Renew the override row and replace its trigger, since "the next gate-code file" fires on routine additions. Suggested: "a copy found drifted, or two gate-code additions in one month". The header pin is optional and can come with the next addition.
**Confidence:** High on the copies and pins; Medium on generation effort · **Legibility-target:** the dev-cycle maintainer · **When:** later; only the override-row update belongs with this review

## D3: Prose lists of what the trailer hook gates have no pin

**Location:** `README.md:162`; `guides/cc-isolated-usage.md:1076-1077`; `guides/devcontainer-setup.md:288-290`; `hooks/live-verify-gate.sh:13-16`
**Evidence:**
- `README.md:162`: ``or a host-only tool (`cc-push.sh`, `cc-exit-scan.sh`, `cc-gitdir.sh`) unless it carries `Host-tool-tested:` (decision log row 71)``
- `hooks/live-verify-gate.sh:125` (the `host_tools` line): `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh|cc-first-open\.sh)'`

**Nature:** documentation duplication. This diff adds the new path to all four places. The README line it edits already omits `cc-verify.sh` and `cc-first-open.sh`.
**Cost of Deferral:** `+4 prose edits per gated file added outside the existing lists`

### Carrying Cost: Medium
It has already drifted once, in the README. The effect is small: the hook itself is right and names the file when it blocks.

### Fix Cost
- **Scope:** localized. Either add the two names, or have the README point to the hook instead of listing files
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- None identified.

### Recommendation
**Recommendation:** Fix opportunistically

The omission predates this branch. Adding the two names here is cheap because the line is already in the diff, but it is not needed to land.
**Confidence:** High · **Legibility-target:** a README reader deciding which trailer a commit needs · **When:** optional in this branch, otherwise the next README edit

## D4: The mod check is gate code, but the files that call it are not

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md`, "The change made elsewhere" row; callers at `devcontainer-config/Dockerfile:563,570` and `devcontainer-config/cc-isolated.sh:749`
**Evidence:**
- `Dockerfile:570`: `RUN /opt/claude-workflows/scripts/cc-mod-check.sh`
- `cc-isolated.sh:749`: `out="$(devcontainer exec "$@" /opt/claude-workflows/scripts/cc-mod-check.sh 2>&1)" || rc=$?`
- Pre-mortem: `Neither is in `GATE_CODE`, so a self-merge can still land such a change.`

**Nature:** a boundary gap that was there before. The branch states it openly and leaves it out of scope.
**Cost of Deferral:** `+0 — inert`
**Failure Cost:** `Low × Med — an honest edit could drop or bypass the call, and a self-merge could land it. Both files still need a Live-verified: trailer.`

### Carrying Cost: Low
There is no daily friction. The cost is that row 96's reason ("Its exit status decides whether the image build and every `cc-isolated` launch go on") covers only the script and not its callers.

### Fix Cost
- **Scope:** two more paths, with D2's copies
- **Effort:** hours
- **Risk:** medium. Both files would then need an owner-answered merge entry for every change, which costs owner attention (S1, proportionate measures)
- **Incremental?** yes

### Urgency Triggers
- A self-merge that changes the `probe_mods` call or either Dockerfile `RUN` line.

### Recommendation
**Recommendation:** Defer and monitor

Re-evaluate when that trigger fires. I did not check whether the roadmap already holds this item.
**Confidence:** High on the gap; Medium on its probability · **Legibility-target:** the owner, who sets what self-merge may touch · **When:** later

## D5: Dated evidence in the setup guide

**Location:** `guides/devcontainer-setup.md:212-215`
**Evidence:** `- **Seen to pass:** on 2026-12-23, in the image built from 09bb6e06 with Claude Code`
**Nature:** a point-in-time observation in a long-lived guide
**Cost of Deferral:** `+0 — inert`

### Carrying Cost: Low
It carries its date, commit and version, so it ages without becoming false. The check also runs at each launch. Watch Q-494 (whether the managed mods file was seen working) asked for this sentence.

### Fix Cost
- **Scope:** localized
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- None identified.

### Recommendation
**Recommendation:** Carry intentionally

Do not refresh it at each release.
**Confidence:** High · **Legibility-target:** a guide reader asking whether the check has ever worked · **When:** no action

## Triage Summary

| # | Debt item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| D1 | Plan and pre-mortem overstate the pins | Low | +0 (inert) | | Minutes | Next gate file | Fix now |
| D2 | Gate-code list copied by hand | Low | +about 9 edits per path | | <1 hour (pin) / about a day (generate) | None | Carry intentionally |
| D3 | Unpinned prose lists of gated files | Medium | +4 edits per file | | Minutes | None | Fix opportunistically |
| D4 | Callers of the check are not gate code | Low | +0 (inert) | Low × Med | Hours | None | Defer and monitor |
| D5 | Dated "seen to pass" note | Low | +0 (inert) | | Minutes | None | Carry intentionally |

### Recommended Order
1. In this branch: D1, plus D3's two README names if that line is touched again.
2. With this review's records: renew the D2 override row with a sharper trigger.
3. Later: D4, only on its trigger.

The diff also reduces debt: it pins the full prose count that row 1175 named as unpinned, and adds hook, scan, floor and merge cases for the new path.

## Goal-Alignment Note

- **Success criterion restated:** a complete triage of the diff main...HEAD in the tech-debt-triage structure, returned as the final message.
- **Answered:** yes. Five items; one to fix in this branch (D1), none blocking.
- **Out of scope:** what the check does, its exit codes, and debt the diff neither adds nor extends. D4 is included only because the diff documents it as accepted.
- **Escalate:** none needed to land. The D2 override row's revisit trigger has fired, so record a fresh decision.
