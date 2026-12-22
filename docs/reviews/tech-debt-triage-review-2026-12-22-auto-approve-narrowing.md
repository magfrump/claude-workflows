Commit: 0a88f681

# Tech Debt Triage: fix/auto-approve-narrowing (final pass, advisory)

**Bottom line:** no debt here needs to block the merge. One item is worth fixing on this branch: a missing bats case of about four lines (D1). The others belong to follow-up work. D2 and D3 are the ones that need someone to file something.

I read the hook, the bats diff and the research doc in full. I ran no hook probe: the write guard refused my one attempt, because its command named a settings path. D1 therefore rests on the fact-check's executed mutation plus my reading of the code.

## D1: The check that stops another repository's local rules has no test

**Location:** `hooks/auto-approve-allowed-commands.sh:238`; `test/auto-approve-allowed-commands.bats`, the test "P4b: project rules count only for the session's own project folder"
**Nature:** testing
**Legibility-target:** for-author
**Evidence:**
- hook:238 `[[ "$root" == "$proot" ]] && user_local=allow` (excerpt; `settings_files` runs :216-255, read)
- bats, same test: `for dir in "$TEST_TMPDIR/other" "$TEST_TMPDIR/missing" . ''; do`. `other` is never trusted, so `workspace_trusted` fails first and :238 is never what decides.

**Cost of Deferral:** +0 (inert) until someone edits `settings_files`
**Failure Cost:** `Low × High`. If the condition is lost, a session in a trusted project that moves into an untrusted clone gets that clone's local allow rules approved, and no test fails.

### Carrying Cost: Low
The code is right today. But the function was rewritten in both review rounds of this branch, and this is one of the lines that defines P4b.

### Fix Cost
- **Scope:** localized, one test
- **Effort:** about 4 lines
- **Risk:** low (test only)
- **Incremental?** yes

Suggested case, after the existing loop: `git init -q "$TEST_TMPDIR/other"`, trust `other`'s real path, set `CLAUDE_PROJECT_DIR` to it, stay in `$PROJECT/sub`, and expect `mkdir x` to be silent. I have not run it. Confirm that it fails with the condition removed.

### Urgency Triggers
- The next edit to `settings_files`

### Recommendation
**Recommendation:** Fix now

Trivial, so fix in place. It covers a silent-to-allow path in an enforcement file at almost no cost.

## D2: The hook copies Claude Code's trust rules, and the version watch does not cover the copy

**Location:** `hooks/auto-approve-allowed-commands.sh:183-255`; `docs/working/watching.md:303-310` (Q-492, the watch for Claude Code moving past 2.1.354); `devcontainer-config/devcontainer.json:29`
**Nature:** structural, a second implementation of external behaviour
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
- hook:123-125 `Claude Code ignores a project's allow rules until` / `the user trusts the workspace, and so does the hook (measured on 2.1.354:` / `docs/working/research-2026-12-22-auto-approve-narrowing.md)`
- devcontainer.json:29 `"CLAUDE_CODE_VERSION": "latest",`
- Q-492's **Read** line points only to `docs/working/briefs/2026-12-22-probe-rerun-2-1-354.md`. That brief covers the permission re-test, the Edit-deny harness and the mod-gap probe. A search of it for "trust" or "matrix" found nothing.

**Cost of Deferral:** +1 hand re-check per Claude Code version change that touches permissions (2.1.347, 2.1.348 and 2.1.354 were all seen between 2026-12-14 and 2026-12-21)
**Failure Cost:** `Low × Med`. If Claude Code tightens trust or moves the record, the hook could keep approving from a stale one. Most other drift only adds prompts.

### Carrying Cost: Medium
This kind of drift has already caused defects: P4a and P4b were both differences from Claude Code's own matching. The branch adds about 75 lines of trust and folder logic (:179-255) to the surface that can drift.

### Fix Cost
- **Scope:** watch only, one line in Q-492; the full fix (retire or redesign the hook) is systemic
- **Effort:** minutes for the watch; days for the redesign
- **Risk:** low for the watch; medium for the redesign
- **Incremental?** yes

### Urgency Triggers
- Q-492 fires
- The owner answers Q-475 (keep, retire or redesign this hook)

### Recommendation
**Recommendation:** Defer and monitor

Leave the redesign to Q-475. When this branch lands, add `runs/auto-approve-narrowing-2026-12-22/trust-matrix.sh.txt` and `live-check.sh.txt` to Q-492's Read line. Without that, the next version re-run can pass without testing the new trust logic.

## D3: Two known over-approvals remain, recorded only in the research doc

**Location:** `hooks/auto-approve-allowed-commands.sh:345`, `:398`; `docs/working/research-2026-12-22-auto-approve-narrowing.md:146-147`
**Nature:** behavioural difference from Claude Code; older than this branch and deliberately out of scope
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
- hook:345 `RULE_BODY=${RULE_BODY%:\*}`. The `:*` is dropped here, so the matcher at :398 cannot tell `Bash(touch)` from `Bash(touch:*)`.
- doc:146 `` On 2.1.354 Claude Code runs `touch` but prompts for `touch x` under `Bash(touch)`; the hook approves both. ``
- doc:147 `` **A hook `allow` skips an `Edit(...)` ask rule, not fixed here** ``

**Cost of Deferral:** +0 (inert); the gap does not grow
**Failure Cost:** `Med × Med`. A user who writes an exact rule or an `Edit` ask rule on purpose does not get the prompt they asked for. How many real rules have these shapes was not measured.

### Carrying Cost: Medium
Same class as the three cases fixed here, so the rating follows the skill's rule for debt that has already caused a defect.

### Fix Cost
- **Scope:** localized to the same hook and test file. Exact rules need a flag carried from `parse_bash_rule` to `is_command_allowed`. Ask rules can probably reuse the `E` record that Edit denies use, but literal targets need a decision: today's check refuses only non-literal ones.
- **Effort:** hours, plus the review an enforcement file requires
- **Risk:** medium; existing exact-form rules would prompt more often
- **Incremental?** yes, the two are independent

### Urgency Triggers
- Q-475 answered "keep" or "redesign" (a "retire" answer removes the item)
- An allow list shipped in `hooks/wiring.json`

### Recommendation
**Recommendation:** Fix opportunistically

Do not widen this branch. File both as one roadmap item when it lands. I found no roadmap, questions or watching entry for the exact-rule gap, so the research doc is its only record.

## D4: Two descriptions outside the branch become false on merge

**Location:** `guides/bare-host-hook-wiring.md:210`; `hooks/wiring.json:48-49`
**Nature:** documentation
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
- guide:210 `` It emits only `allow` or nothing, and it does not read deny rules: Claude Code ``
- wiring.json:48-49 `so that hook does` / `not read deny rules (Q-092).`

Neither file is touched by the branch. The research doc already lists both (:150-151).

**Cost of Deferral:** +0 (inert)

### Carrying Cost: Low
The main point of both passages still holds: the credentials rule is enforced by Claude Code alone. The guide also omits trust, so someone wiring a bare host would not learn why their project rules stopped approving.

### Fix Cost
- **Scope:** two files, a few lines
- **Effort:** under an hour
- **Risk:** low; check whether `hooks/wiring.json` needs the enforcement-file trailer
- **Incremental?** yes

### Urgency Triggers
- This branch merging, which is what makes the text wrong

### Recommendation
**Recommendation:** Fix opportunistically

Make it a small follow-up right after the merge. The guide matters more than the JSON comment.

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| D1 | No test for the check at hook:238 | Low | +0 (inert) | Low × High | Minutes | Next edit to `settings_files` | Fix now |
| D2 | Copied trust rules, not covered by the version watch | Medium | +1 hand re-check per relevant release | Low × Med | Minutes (watch); days (redesign) | Q-492 or Q-475 | Defer and monitor |
| D3 | Exact `Bash(X)` rules and `Edit` ask rules still over-approved | Medium | +0 (inert) | Med × Med | Hours | Q-475 | Fix opportunistically |
| D4 | Guide and wiring comment go stale on merge | Low | +0 (inert) | | Under an hour | On merge | Fix opportunistically |

### Recommended Order
1. D1, on this branch.
2. At landing: the D2 watch line, a roadmap item for D3, and the D4 text.
3. Any larger restructuring of the 1,067-line hook waits for Q-475.

## Goal-Alignment Note
- **Success criterion:** "A markdown tech-debt triage structured per the tech-debt-triage skill, every item with location, verbatim evidence, cost to carry, cost to fix and a recommendation."
- **Answered:** yes
- **Out of scope:** correctness, security and performance findings; the header and doc wording points already in the fact-check summary
- **Escalate:** nothing blocks the merge; D2's watch line and D3's roadmap item need filing by the dev cycle
- **Decisions I made:** did not retry the refused probe by another route; reported the fourth over-approval as debt, not as a defect of this branch, as the brief directs
