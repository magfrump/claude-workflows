Commit: f351b14c

# Tech debt triage: feat/mod-check-gate-code, main...HEAD at f351b14c (pass 2)

**Verdict: no tech debt blocks landing.** There are three advisory items and no "Fix now". I read the hook, the `GATE_CODE` block, the script header, the guide sections, and the hook and orchestrator tests around the change. I ran no test suites and no probes.

## 1. The list of what the hook gates is restated by hand in prose

**Location:** README.md:162; guides/cc-isolated-usage.md:1077; guides/devcontainer-setup.md:289; skills/code-review/SKILL.md:766. The source is `enforcement` and `host_tools` in hooks/live-verify-gate.sh.
**Nature:** documentation duplication. This is the hook's list, not the `GATE_CODE` copies settled in pass 1.
**Evidence:**
- README.md:162: "touching a cc-isolated enforcement file (`scripts/cc-mod-check.sh` included) unless the message carries a `Live-verified:` trailer, or a host-only tool (`cc-push.sh`, `cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-verify.sh`, `cc-first-open.sh`)"
- skills/code-review/SKILL.md:766: "the owners of the lists, plus `install.sh` and `scripts/cc-mod-check.sh`; host tools carry their own trailer but are"
- It has already drifted. On main, README.md:162 names only three host tools. `cc-first-open.sh` joined the hook in 2dbe0ada2 (2026-12-09). This branch repairs that.
- README still leaves out the comment-only exemption that both guides now state (the fact-check's "mostly accurate").

**Cost of Deferral:** `+4 prose edits per path added to the hook's lists`

### Carrying Cost: Medium
A copy has gone stale once, which sets the floor at Medium. The effect is limited: the hook enforces its regex, not the prose, and its refusal names the file. The code-review line also points to the regex, so a stale copy there misleads less.

### Fix Cost
- **Scope:** localized, four documents
- **Effort:** under an hour
- **Risk:** low. A shorter README line loses some detail at a glance.
- **Incremental?** yes

### Urgency Triggers
- The next path added to `enforcement` or `host_tools`.

### Recommendation
**Recommendation:** Fix opportunistically

**Later, not in this branch.** At the next list change, have README point to the hook or the guide instead of listing names. That also removes the missing-exemption wording. A test over the prose is not worth its cost.
**Confidence:** High on the drift, Medium on the rating.
**Legibility-target:** a maintainer adding a gated file.

## 2. A hook comment describes `enforcement` more loosely than it now is

**Location:** hooks/live-verify-gate.sh:125
**Nature:** stale comment, extended by this diff. `install\.sh$` was already an exception; the new path adds a second.
**Evidence:**
- hooks/live-verify-gate.sh:125: "# Not end-anchored, like `enforcement`: a stray sibling such as cc-push.sh.orig is"
- The `enforcement` pattern in the same file ends "`install\.sh$|egress/)|^scripts/cc-mod-check\.sh$'`".

**Cost of Deferral:** `+0 — inert`

### Carrying Cost: Low
A reader could think `scripts/cc-mod-check.sh.orig` is gated. The new test "neighbours of scripts/cc-mod-check.sh are not gated" states the opposite and would catch a wrong edit.

### Fix Cost
- **Scope:** localized, one comment, for example "like most of `enforcement`"
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- None identified.

### Recommendation
**Recommendation:** Fix opportunistically

**Later,** or in this branch only if another commit to the hook is needed anyway. It does not justify a new review round.
**Confidence:** High.
**Legibility-target:** a maintainer editing either pattern.

## 3. A dated observation sits in a long-lived guide

**Location:** guides/devcontainer-setup.md:212-215
**Nature:** a point-in-time record in a living document.
**Evidence:** "- **Seen to pass:** on 2026-12-23, in the image built from 09bb6e06 with Claude Code" / "2.1.357, the script printed "refused all four planted mods". A logged-in session there"
**Cost of Deferral:** `+0 — inert`. The date, image and version keep it true as history.

### Carrying Cost: Low
It ages with each Claude Code update, but nobody has to refresh it: the check runs again at every launch. The logged-in observation is worth keeping, because the script covers only a logged-out session.

### Fix Cost
- **Scope:** localized
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- Watch entry Q-494 (the managed-mods file seen working) moves out of `docs/working/watching.md`, which would leave the guide's pointer stale.

### Recommendation
**Recommendation:** Carry intentionally

**No action.** Revisit if that pointer breaks.
**Confidence:** Medium.
**Legibility-target:** the owner reading the setup guide.

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| 1 | Hook's gated list restated in prose | Medium | +4 prose edits per path added |  | Under an hour | Next list change | Fix opportunistically |
| 2 | "Not end-anchored, like `enforcement`" | Low | +0 (inert) |  | Minutes | None | Fix opportunistically |
| 3 | Dated "Seen to pass" note | Low | +0 (inert) |  | Minutes | None | Carry intentionally |

### Recommended Order
Do 1 and 2 together at the next change to the hook's lists. Leave 3.

**Debt this diff reduces:** "PATHS' nine" in the dev-cycle skill is now pinned by a test. The release paste's count was already computed from PATHS in the test, so the move from 11 to 12 is guarded.

**Settled items:** I found no new evidence on the hand-copied `GATE_CODE` list, the ungated Dockerfile and launcher lines, the shebang case, or the "gate that runs differs" wording, so none is re-filed.

## Goal-Alignment Note
- **Success criterion restated:** a complete triage of what main...HEAD adds or extends, in the tech-debt-triage structure, returned as the final message.
- **Answered:** yes. Three advisory items; none needs action before landing.
- **Out of scope:** what the check does and its exit codes, debt that predates the diff, and the items settled in pass 1. The plan document's stale "implementing" status is already in the fact-check, so it is not filed here.
- **Escalate:** none.
