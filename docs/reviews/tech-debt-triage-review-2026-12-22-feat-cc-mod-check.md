Commit: c819b753

# Tech debt triage: `feat/cc-mod-check` (c819b753), advisory

**Verdict: nothing here should hold the merge.** The change is cheap to carry, and its main running cost (reading an unversioned debug-log line) was accepted in the design and fails loudly.

- **Worth doing now:** two small fixes, D1 and D2.
- **Worth scheduling:** D3 (the build-arg position) and D4 (gate-code listing).
- **Leave alone:** the rest.

I read the script, tests, Dockerfile steps, guide sections and design doc. I ran one probe, a scratch copy of the bats suite with the Dockerfile's `--control` line duplicated. No processes are left running and nothing was written in the worktree.

## Triage Summary

| # | Debt item | Carrying cost | Cost of deferral | Failure cost | Fix cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| D1 | Dockerfile order test accepts duplicate steps, and its comment says it does not | Low | +0 (inert) | | Minutes | None | Fix now |
| D2 | Exit codes and recovery steps are written in several places, and the guide copy is already inexact | Medium | +1 copy to keep in step when unit 2 lands | | Minutes | Unit 2 | Fix now (wording only; keep the copies) |
| D3 | `CLAUDE_CODE_VERSION` is declared at the top of the Dockerfile, so the documented "hold a version" recovery rebuilds the heavy layers | Low | +1 heavy rebuild per version hold (up to 2 with the undo) | | One line, plus one full rebuild | A bad upstream release | Fix opportunistically |
| D4 | The check script is outside the self-merge gate list and the live-verify list | Low | +0 (inert) | Low × High: a self-merged edit could weaken the check | One regex entry, owner merge | Next edit to the script | Defer and monitor |
| D5 | The verdict depends on debug-log wording and undocumented plugin file formats | Medium | +1 chance of a blocked build per Claude Code refresh | | Hours per break | Upstream rewording | Defer and monitor |
| D6 | 130-line Python stub with a mode ladder | Low | +1 mode per new verdict case | | 1–2 hours | None | Carry intentionally |
| D7 | Refreshing Claude Code is a manual date edit | Low | +0 (inert): the running container updates itself | | n/a | None | Carry intentionally |

---

## D1: The order test accepts a duplicated step
**Location:** `test/scripts/cc-mod-check.bats:407-410`
**Evidence:**
```
  # One line each: a second copy would make the comparisons below fail on a newline.
  [ "${payload%% *}" -lt "${control%% *}" ]
  [ "${control%% *}" -lt "${file%% *}" ]
  [ "${file%% *}" -lt "${check%% *}" ]
```
**Nature:** testing; misleading comment.
**Cost of Deferral:** `+0 — inert`
**Confidence:** High. With the `--control` line duplicated, all 21 tests passed. `${x%% *}` cuts at the first space, so it keeps only the first match's number and never sees the newline. I did not probe a duplicate managed-file line; the fact-check (Claim 30) covers that.
**Legibility-target:** for-author

**Carrying Cost: Low.** The Dockerfile seldom gains a second such step. The cost is that the next editor trusts a guard that is not there.
**Fix Cost:** localized, minutes, low risk, incremental.
**Urgency Triggers:** none identified.
**Recommendation:** Fix now

Trivial, so fix in place. Before the comparisons, assert that each of the four variables is non-empty and holds no newline, for example `[[ -n "$v" && "$v" != *$'\n'* ]]`. Correct the comment to match.

## D2: The exit-code contract and recovery text live in several places
**Location:** `scripts/cc-mod-check.sh:15-19`, `guides/devcontainer-setup.md:395-424`, and a third summary in `docs/working/research-2026-12-22-cc-mod-check-build.md`
**Evidence** (guide line 400, then script line 127):
```
| 4 | `cannot tell` | No verdict: Claude Code did not start, ran out of time, or logs in words the script does not know. The control may still hold, but nothing shows it. |
```
```
      admitted) odd+=" $m(admitted, did not run)" ;;
```
**Nature:** documentation duplication.
**Cost of Deferral:** `+1 copy to keep in step when unit 2 lands` (the launcher will print its own recovery commands).
**Confidence:** High on the mismatch; Medium on the growth.
**Legibility-target:** for-author

**Carrying Cost: Medium.** The guide row was already inexact on the day it was written. It leaves out "admitted, did not run", where the control is probably *not* holding. This text is read when no session will start, so an error costs more than usual.
**Fix Cost:** localized, minutes, low risk, incremental.
**Urgency Triggers:** unit 2, which adds another consumer.
**Recommendation:** Fix now

Fix the wording only. The copies serve different readers (`--help` inside the image, the guide on the host), so merging them is not worth it. In the same edit, fix the stale "*last* layer" sentence at guide lines 484-485 (fact-check Claim 21). Unit 2 should link to the guide section, not restate it.

## D3: Holding a version rebuilds the heavy layers
**Location:** `devcontainer-config/Dockerfile:19`, `:417-418`; `guides/devcontainer-setup.md:408-410`
**Evidence:**
```
ARG CLAUDE_CODE_VERSION=latest
```
```
ARG CLAUDE_CODE_REFRESH=2026-12-22
RUN : "$CLAUDE_CODE_REFRESH" && npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}
```
```
3. **If the newest version is the bad one, hold the image at one that works.** In
   `devcontainer-config/devcontainer.json` set the build arg `CLAUDE_CODE_VERSION` to a
```
**Nature:** build structure. The version ARG is older than this branch, but this branch makes changing it a documented recovery step.
**Cost of Deferral:** `+1 heavy rebuild per version hold`, and possibly a second on undo if the old layers have left the cache.
**Confidence:** Medium. This is Docker's documented rule that a changed ARG value misses the cache for later `RUN`s; I had no Docker to test it. The fact-check caveats say the same.
**Legibility-target:** for-orchestrator-synthesis

**Carrying Cost: Low.** It costs nothing until an upstream release fails the check. Then the owner, who already cannot start a session, also waits for the Android, Rust and .NET layers. The new refresh argument was placed low in the file to avoid exactly this.
**Fix Cost**
- **Scope:** localized: move the ARG down beside `CLAUDE_CODE_REFRESH`.
- **Effort:** minutes to edit. The first build after the move probably rebuilds every heavy layer once.
- **Risk:** low. The install-line test requires `CLAUDE_CODE_REFRESH` to be *directly* above the `RUN`, so the version ARG must go above that one.
- **Incremental?** yes

**Urgency Triggers:** a Claude Code release that fails the check; any planned change that rebuilds the upper layers anyway.
**Recommendation:** Fix opportunistically

Move it with the next change that already rebuilds the heavy layers, so the one-off cost is free. For now, add a clause to guide step 3 saying that this edit also rebuilds the toolchain layers and will be slow.

## D4: The check script is outside both gate lists
**Location:** `scripts/lib/dev-cycle-read.sh:1064`; `hooks/live-verify-gate.sh:116`
**Evidence:**
```
GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'
```
```
enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)'
```
**Nature:** process coverage.
**Cost of Deferral:** `+0 — inert`
**Failure Cost:** `Low × High — an edit to judge() that wrongly returns "left out" would let an image build while mods load, and mods bypass the deny rules`. The bats suite makes this unlikely.
**Confidence:** High that neither pattern matches `scripts/cc-mod-check.sh`; Medium on the consequence.
**Legibility-target:** for-orchestrator-synthesis

**Carrying Cost: Low.** No daily friction.
**Fix Cost:** localized, minutes, low risk. It needs the owner's merge: the research doc says the self-merge floor refuses this edit to this unit.
**Urgency Triggers:** the next build loop that edits the script, most likely a log-wording fix (D5).
**Recommendation:** Defer and monitor

This is not a defect in the branch, whose research doc already lists the follow-up under "For the dev cycle". Re-evaluate before any later unit edits the script. The orchestrator should make sure the note becomes a tracked item.

## D5: Dependence on Claude Code's internal wording and file formats
**Location:** `scripts/cc-mod-check.sh:111-116` (verdict lines); the `plant()` and `setup()` functions in the same file (plugin formats)
**Evidence:**
```
    case $line in
      *": admitted") said=admitted; return ;;
      *": hooks module left out by "*) [ "$said" = unclear ] || said="left out" ;;
      *) said=unclear ;;
    esac
  done < <(grep -F "plugin.register: cc-probe-$1 (" "$T/debug.log" 2>/dev/null)
```
**Nature:** dependency on an unversioned interface.
**Cost of Deferral:** `+1 chance of a blocked build per Claude Code refresh`. After unit 2, that becomes per launch following an auto-update.
**Confidence:** High on the coupling; Low on how often upstream rewords it.
**Legibility-target:** for-orchestrator-synthesis

**Carrying Cost: Medium.** This is the real price of the change. When it breaks, the owner cannot build until someone updates `judge()` and the stub. The dependency is confined to a few lines, exits 4 instead of passing, and has guide text.
**Fix Cost:** no better fix is known. The design rejected relying on the marker file alone, because two earlier sketches passed wrongly that way. Each break should take hours, at low risk.
**Urgency Triggers:** exit 4 on a build that a retry does not clear; unit 2 landing; Claude Code offering a supported way to list refused mods.
**Recommendation:** Defer and monitor

Do not simplify the unknown-wording branch: it is what makes a rewording loud.

## D6: The stub `claude`
**Location:** `test/scripts/cc-mod-check.bats:34-166`
**Evidence** (excerpt; the ladder continues):
```
    if special and mode == "refuse-but-silent":
        says = []
    elif special and mode == "refuse-but-admits":
        says = [ADMITTED]
    elif special and mode == "refuse-then-admits":
        says = [LEFT_OUT, ADMITTED]
```
**Nature:** test complexity.
**Cost of Deferral:** `+1 mode per new verdict case`
**Confidence:** High
**Legibility-target:** for-author

**Carrying Cost: Low.** The suite is about three times the script's length (442 lines to 151), and a new load path means editing both. The strictness is deliberate: the repo's rules require a stub at least as strict as the real tool.
**Fix Cost:** localized, 1–2 hours, low risk. Seven of the modes are only a list of verdict lines, so tests could pass that list as data. That would save roughly 15 lines.
**Urgency Triggers:** a fifth load path, or several new verdict wordings.
**Recommendation:** Carry intentionally

The saving is too small to reopen tested code now.

## D7: The refresh date is edited by hand
**Location:** `devcontainer-config/Dockerfile:417`
**Evidence:** `ARG CLAUDE_CODE_REFRESH=2026-12-22`
**Nature:** manual process.
**Cost of Deferral:** `+0 — inert`
**Confidence:** Medium
**Legibility-target:** for-author

**Carrying Cost: Low.** The image's version ages, but containers update themselves. An automatic date would reinstall, and so risk a blocked build, at times nobody chose.
**Fix Cost:** not estimated; no fix is recommended.
**Urgency Triggers:** auto-update being turned off for a version hold (guide step 3), since the container then stays behind until someone undoes it.
**Recommendation:** Carry intentionally

---

### Recommended Order
1. **In this branch:** D1 and D2 together, plus the one-clause "this will be slow" note from D3.
2. **Owner merge, before the script is next edited:** D4.
3. **With the next change that rebuilds the upper image layers:** the D3 ARG move.
4. **No action:** D5 (watch for exit 4), D6, D7.

**Looked at and not counted as debt:** the separate `--version` call (it names the version in every failure message), the signal and timeout handling (each branch has a test), and running the check on every project's rebuild (the design measured 0.5 to 0.9 seconds a run, with one of 2.0).

## Goal-Alignment Note
- **Success criterion:** "a short report structured per the tech-debt-triage skill, returned as your final message."
- **Answered:** what the change costs to carry (mainly D5) and what is worth simplifying now (D1 and D2, both small; no structural simplification).
- **Out of scope:** correctness, security and performance review; the launch-time check (unit 2); the merged design.
- **Escalate:** D4 needs the owner's merge and a tracked item. It does not block this branch.
- **Decisions:** I rated D3 "Fix opportunistically" rather than "Fix now" because the move itself probably costs one full image rebuild.
