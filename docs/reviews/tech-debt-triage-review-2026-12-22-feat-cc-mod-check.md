Commit: 27c2635a

# Tech debt triage: `feat/cc-mod-check` (27c2635a), advisory

**Verdict: nothing here should hold the merge, and no structural simplification is worth doing now.**
- **Main running cost:** reading an unversioned Claude Code log line (D1). It fails loudly.
- **Worth doing now:** one small wording fix in the guide (D2), which you already plan.
- **Needs an owner or a tracker:** D3 and D4, both cheap, neither blocking.

I judged the tree by reading it: the script, the bats file, the Dockerfile steps, the guide sections, the build research doc, git history and the roadmap. I read the pass 1 triage after my first read of the diff. I ran no tests and no Docker, and left no processes running. I wrote only two read-only helper scripts, in my scratch directory.

## Triage Summary

| # | Debt item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| D1 | Verdict depends on debug-log wording and internal plugin file formats | Medium | +1 chance of a blocked build per Claude Code refresh | | Hours per break | Upstream rewording; unit 2 | Defer and monitor |
| D2 | Exit codes and recovery text kept in several places; the guide copy is wrong again | Medium | +1 copy when unit 2 lands | | Minutes | Unit 2 | Fix now |
| D3 | A version hold is slow to apply, and nothing reminds anyone to end it | Low | +1 heavy rebuild per hold | | One-line move, plus one full rebuild | A bad upstream release | Fix opportunistically |
| D4 | The check script is on neither gate list | Low | +0 (inert) | Low × High | Minutes, owner merge | Next edit to the script | Defer and monitor |
| D5 | The managed JSON sits inline in a `printf`, and a test pins its whole content | Low | +0 (inert) | | Under an hour | Roadmap item on guard wiring | Carry intentionally |
| D6 | 130-line Python stub with a mode ladder | Low | +1 mode per new verdict case | | 1–2 hours | None | Carry intentionally |

---

## D1: Dependence on Claude Code's internal wording and formats
**Location:** `scripts/cc-mod-check.sh:115-120`; also `plant()` at `:65` and `setup()` at `:71`
**Evidence:**
```
    case $line in
      *": admitted") said=admitted; return ;;
      *": hooks module left out by "*) [ "$said" = unclear ] || said="left out" ;;
      *) said=unclear ;;
    esac
  done < <(grep -F "plugin.register: cc-probe-$1 (" "$T/debug.log" 2>/dev/null)
```
**Nature:** dependency on an unversioned interface
**Cost of Deferral:** `+1 chance of a blocked build per Claude Code refresh`. After unit 2, also per launch that follows an auto-update.
**Confidence:** High on the coupling; Low on how often upstream rewords it (2.1.354 and 2.1.356 match).
**Legibility-target:** for-orchestrator-synthesis

### Carrying Cost: Medium
A rewording stops builds until someone edits `judge()` and the stub. The coupling is confined to a few lines, ends in exit 4 instead of a false pass, and the guide says where to fix it.

### Fix Cost
- **Scope:** localized
- **Effort:** hours per break
- **Risk:** low — the bats suite covers reworded and unknown lines
- **Incremental?** yes

### Urgency Triggers
- Exit 4 that a retry does not clear
- Unit 2 landing
- Claude Code offering a supported way to list refused mods

### Recommendation
**Recommendation:** Defer and monitor

I know of no better signal: a missing marker alone also fits a session that never started. Keep the `unclear` branch, because it is what makes a rewording loud.

## D2: The exit-code contract is kept in several places
**Location:** `guides/devcontainer-setup.md:400`. Other copies: the script header and the "For the dev cycle" section of `docs/working/research-2026-12-22-cc-mod-check-build.md`.
**Evidence:**
```
| 4, with `admitted, did not run` | `cannot tell` | Treat it as `LOADED`: Claude Code let the mod in, and only the mod's own write failed. |
```
**Nature:** documentation duplication
**Cost of Deferral:** `+1 copy to keep in step when unit 2 lands`
**Confidence:** High on the mismatch (all three fact-check runs raised it); Medium on the growth.
**Legibility-target:** for-author

### Carrying Cost: Medium
This one table row was inexact in pass 1, and its fix is wrong for `--control`, where a mod being admitted is the expected result. The table is read when no session will start, so a wrong row costs more than usual.

### Fix Cost
- **Scope:** localized
- **Effort:** minutes
- **Risk:** low — wording only
- **Incremental?** yes

### Urgency Triggers
- Unit 2, which adds a consumer. The research doc's note for it ("word it like exit 3") is right only because unit 2 never runs `--control`.

### Recommendation
**Recommendation:** Fix now

Your planned split into a plain-run row and a `--control` row is the right size. Do not merge the copies: `--help` serves the image and the guide serves the host. Unit 2 should link to the guide section, not restate it.

## D3: Holding a version is slow to apply and easy to forget
**Location:** `devcontainer-config/Dockerfile:19`; `guides/devcontainer-setup.md:425-427`
**Evidence:**
```
ARG CLAUDE_CODE_VERSION=latest
```
```
alone would bless the unchanged installed copy. **Undo the edits** once a build with a new
refresh date passes both check steps on `latest`; until then the container stays off
`latest` without saying so.
```
**Nature:** build structure and manual process. The argument's position predates this branch; the branch makes changing it a recovery step.
**Cost of Deferral:** `+1 heavy rebuild per version hold`, and possibly another on undo if the old layers have left the cache.
**Confidence:** Medium. The rebuild follows Docker's documented cache rule and was not tested here. The guide itself states that the hold is silent.
**Legibility-target:** for-orchestrator-synthesis

### Carrying Cost: Low
It costs nothing until a release fails the check. Then the owner, already without a session, waits for the Android, Rust and .NET layers. Afterwards the image and auto-update both stay frozen until someone remembers.

### Fix Cost
- **Scope:** localized: move the argument down beside `CLAUDE_CODE_REFRESH`
- **Effort:** minutes, plus one full rebuild
- **Risk:** low — `test/scripts/cc-mod-check.bats:451` requires the refresh argument directly above the install line, so the version argument must go above that one
- **Incremental?** yes

### Urgency Triggers
- A Claude Code release that fails the check
- Any change that rebuilds the upper layers anyway

### Recommendation
**Recommendation:** Fix opportunistically

Move the argument with the next change that rebuilds those layers. For the reminder, one guide clause is enough: "file a watch entry when you apply a hold". It fits the guide edit you already plan on ending a hold.

## D4: The check script is on neither gate list
**Location:** `scripts/lib/dev-cycle-read.sh:1064`; `hooks/live-verify-gate.sh:116`
**Evidence:**
```
GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'
```
```
enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)'
```
**Nature:** process coverage
**Cost of Deferral:** `+0 — inert`
**Failure Cost:** `Low × High — a self-merged edit that made judge() too lenient could let an image build while mods load`. The bats suite makes this unlikely.
**Confidence:** High that neither pattern matches `scripts/cc-mod-check.sh`; Medium on the consequence.
**Legibility-target:** for-orchestrator-synthesis

### Carrying Cost: Low
No daily friction.

### Fix Cost
- **Scope:** localized, one entry per list
- **Effort:** minutes, plus the owner's merge
- **Risk:** low — later edits to the script would need more ceremony
- **Incremental?** yes

### Urgency Triggers
- The next edit to the script, most likely a D1 repair

### Recommendation
**Recommendation:** Defer and monitor

This is not a defect in the branch. The research doc (line 91) asks for the `GATE_CODE` entry and an instruction-file mention, but **does not mention the live-verify list**. My search of the roadmap, watching and questions files showed no item for either list, though long lines were cut in that output.

## D5: The managed JSON is inline in the Dockerfile
**Location:** `devcontainer-config/Dockerfile:566`; `test/scripts/cc-mod-check.bats:435-436`
**Evidence:**
```
want = {"pluginConfigs": {"cc-plugin-sec-default@builtin": {"options": {"allowManagedModsOnly": True}}}}
assert json.loads(text) == want, text
```
**Nature:** structural
**Cost of Deferral:** `+0 — inert`
**Confidence:** High on the coupling; Medium on when it will matter.
**Legibility-target:** for-orchestrator-synthesis

### Carrying Cost: Low
For one key, the inline line is simpler than a separate file, and it matches how `/etc/cc-egress-profile` is written.

### Fix Cost
- **Scope:** localized: a JSON file in the config dir, a `COPY`, and two test edits
- **Effort:** under an hour
- **Risk:** low — the file must still land after the control step
- **Incremental?** yes

### Urgency Triggers
- `docs/roadmap.md:207`, which wants this same file to also wire the guard hooks. That JSON will not read well inside a `printf`, and the equality test will fail on any added key.

### Recommendation
**Recommendation:** Carry intentionally

Move it to a file as part of that roadmap item, not before.

## D6: The stub `claude`
**Location:** `test/scripts/cc-mod-check.bats:34-166` (excerpt; the ladder continues)
**Evidence:**
```
    if special and mode == "refuse-but-silent":
        says = []
    elif special and mode == "refuse-but-admits":
        says = [ADMITTED]
```
**Nature:** test complexity
**Cost of Deferral:** `+1 mode per new verdict case`
**Confidence:** High
**Legibility-target:** for-author

### Carrying Cost: Low
The tests are about three times the script's length (452 lines to 155), and a new load path means editing both. The strictness is deliberate: the repo requires a stub at least as strict as the real tool.

### Fix Cost
- **Scope:** localized
- **Effort:** 1–2 hours to pass verdict lines as data instead of modes
- **Risk:** low — it reopens tested code
- **Incremental?** yes

### Urgency Triggers
- A fifth load path, or several new verdict wordings

### Recommendation
**Recommendation:** Carry intentionally

It would save only a few lines.

---

### Recommended Order
1. **In this branch:** D2, plus the one-clause hold reminder from D3.
2. **Owner merge, before the script is next edited:** D4, covering both lists.
3. **With the next change that rebuilds the upper layers:** the D3 argument move.
4. **With the guard-wiring roadmap item:** D5.
5. **No action:** D1 (watch for exit 4) and D6.

**Looked at and not counted as debt:**
- **Hand-edited refresh date:** an automatic date would risk a blocked build at times nobody chose.
- **Check repeated on each project's rebuild:** about a second, accepted in the design.
- **Separate `--version` call:** it names the version in most messages.
- **Signal and timeout handling:** the timeout, kill, crash and Ctrl-C paths have tests.

## Goal-Alignment Note
- **Success criterion:** "a short report structured per the tech-debt-triage skill, returned as your final message."
- **Answered:** what the change costs to carry (mainly D1) and what is worth simplifying now (only the D2 wording).
- **Out of scope:** correctness, security and performance review; unit 2; the merged design.
- **Escalate:** D4 needs the owner's merge and a tracked item that names both lists. It does not block this branch.
- **Decisions:** I rated D3 "Fix opportunistically" because the move itself costs about one full image rebuild. D2 is "Fix now" for wording only, not for merging the copies.
