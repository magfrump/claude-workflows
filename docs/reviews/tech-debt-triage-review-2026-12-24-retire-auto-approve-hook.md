Commit: 5e026a41

# Tech Debt Triage: what removing the auto-approve hook leaves behind

Scope: `git diff main...HEAD` on `chore/retire-auto-approve-hook`, final confirming pass. The removal is a net reduction in debt: 1,073 lines of hook, 759 of tests and one image layer go. No orphaned code, helper, fixture or package was found. Nothing here blocks the merge. Four small items are new in this pass (T1 to T4); T1 and T2 are worth a minute each if the branch is touched again.

## Pass 1's items at this commit

| Pass 1 item | State |
|---|---|
| D1, decision 023 amendment C vouched for false text | Fixed. The amendment now names "deep equality" and "strands the old entry" as history |
| D2 to D5, text outside the unit that still rests on the hook | Deferred (rubric C9, override-log row). All are now listed under "For the dev cycle". Not raised again, except T1, which has new evidence about who does D5 |
| D6, D7, the way-back condition and the branch `feat/wiring-allowlist-b` | Won't-Fix (rubric C10). Not raised again |

## Checked and clean

- **Dead references in live code.** Outside records, `auto-approve` is left in three places: the generic comment at `hooks/guard-trusted-writes.py:719`, still true; the guide's removal notice; and the wiring test that needs the name. `shfmt` is left in records only.
- **Merge with the guard branch.** A trial `git merge-tree` of this HEAD with `feat/guard-pass-scratch-files` has no conflict, and the merged tree brings back no reference to the hook or `shfmt` in the hooks, guides, tests, README or Dockerfile. The same trial with `main` is clean.
- **Digest triggers.** Of the decision-log rows that mention the hook, only row 53 mentions revisiting. New row 97 adds no trigger.
- **Tests.** `test/link-claude-home-wiring.bats`: 18 of 18 pass.

---

## T1. Tech Debt Triage: the #39344 clean-up is handed to a build that is not doing it

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:118`
**Nature:** process; a hand-off with no owner
**Cost of Deferral:** `+0 — inert`
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** research doc `:118`, end of the bullet:

> `hooks/wiring.json` is corrected here; the rest waits for the build that is changing the guard.

On `feat/guard-pass-scratch-files`, `hooks/guard-trusted-writes.py:17`, `:576` and `:841` still carry the old wording, and that branch's plan, research and pre-mortem never mention #39344. For example, `:841`:

> # DO NOT "ask": that would override your permissions.deny (#39344).

### Carrying Cost: Low
The comments give an out-of-date reason for a design that is still safe. The risk is only that the cycle reads the bullet as "already assigned" and drops it when the guard branch merges.

### Fix Cost
- **Scope:** localized, one sentence here; the comments themselves are in three files
- **Effort:** minutes
- **Risk:** low — prose; the guard is an enforcement file, so its comments are best changed with other work on it
- **Incremental?** yes

### Urgency Triggers
- The guard branch merging without the change.

### Recommendation

**Recommendation:** Fix opportunistically

When the cycle files the "For the dev cycle" list, file this as its own small item to do after the guard branch merges. If the branch is edited again, say "after the guard branch merges" instead of "waits for the build".

---

## T2. Tech Debt Triage: the after-release check fails on a hook that has no command

**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:105`
**Nature:** a one-use check command with an unhandled input
**Cost of Deferral:** `+0 — inert`
**Legibility-target:** for-author

**Evidence:**

> jq '[.hooks[][]?.hooks[]?.command | select(contains("auto-approve"))] | length' ~/.claude/settings.json

Run on settings holding one hook of type `prompt`, it exits 5: "null (null) and string ("auto-approve") cannot have their containment checked". This confirms the fact-check's escalation.

### Carrying Cost: Low
It matters once, and only where a user's own hook has no `command`. It fails loudly, so it cannot report a false "gone".

### Fix Cost
- **Scope:** localized, one line
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The release that carries this change, when the check is run.

### Recommendation

**Recommendation:** Fix opportunistically

Write `.command // ""` in place of `.command`. If the branch is not edited again, the cycle can make the change when it runs the check.

---

## T3. Tech Debt Triage: the merge cannot retire the last hook of an event

**Location:** `hooks/lib/wiring-merge.jq:38`
**Nature:** structural limit; it predates this branch, which is the first removal to rely on the merge
**Cost of Deferral:** `+0 — inert` until an event loses its last hook
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**

> | reduce (($wiring.hooks // {}) | keys_unsorted[]) as $ev (

The loop visits only events the wiring still carries. Tested on a copy: settings merged from today's wiring, then merged again with the `UserPromptSubmit` key removed, kept both old `UserPromptSubmit` hooks.

### Carrying Cost: Low
This removal is not affected, because `PreToolUse` keeps other hooks. The wiring comment is exact ("for each event below"), but a reader could take "a removed hook leaves at the next run" as true of every removal. Today `UserPromptSubmit` has two hooks, and `PreToolUse` and `PostToolUse` have three each, so no single removal reaches the limit.

### Fix Cost
- **Scope:** localized: the merge program and one bats case
- **Effort:** hours, with review
- **Risk:** medium — the program rewrites every user's settings, in the container and on a bare host
- **Incremental?** yes

### Urgency Triggers
- A change that empties an event in `hooks/wiring.json`, such as retiring both routing reminders.

### Recommendation

**Recommendation:** Carry intentionally

There is a workaround that needs no code: leave the event in `hooks/wiring.json` with an empty list, and the merge clears our old groups under it. Revisit when a change would empty an event.

---

## T4. Tech Debt Triage: a retirement test that stays after its migration is over

**Location:** `test/link-claude-home-wiring.bats:213-243`
**Nature:** testing; names a file that no longer exists
**Cost of Deferral:** `+0 — inert`
**Legibility-target:** for-author

**Evidence:**

> [ ! -e "$REPO_ROOT/hooks/auto-approve-allowed-commands.sh" ]

### Carrying Cost: Low
Once every settings file has been merged again, the hook's name in this test has only historical meaning. The case still earns its place: it is the one that shows a hook dropped from a shared group leaves old settings while the user's own hook stays. A `git revert` of the removal, the way back row 97 names, also takes the test out, so it does not stand in the way.

### Fix Cost
- **Scope:** localized, one test
- **Effort:** minutes
- **Risk:** low — deleting it would lose the removed-hook coverage
- **Incremental?** yes

### Urgency Triggers
- None identified.

### Recommendation

**Recommendation:** Carry intentionally

Keep it as it is. If the name ever confuses someone, use an invented hook name and drop the "file is gone" line.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| T1 | #39344 clean-up handed to a build that is not doing it | Low | +0 (inert) |  | Minutes | Guard branch merging | Fix opportunistically |
| T2 | After-release check fails on a hook with no command | Low | +0 (inert) |  | Minutes | The release | Fix opportunistically |
| T3 | Merge cannot retire the last hook of an event | Low | +0 (inert) |  | Hours | None | Carry intentionally |
| T4 | Retirement test outlives its migration | Low | +0 (inert) |  | Minutes | None | Carry intentionally |

### Recommended Order

1. If the branch gets another commit for the fact-check's wording corrections: T1's sentence and T2's one-line fix go with it.
2. Otherwise the dev cycle handles both: T2 when it runs the check after the release, T1 when it files the deferred list.
3. T3 and T4: nothing to do now.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to docs/reviews/tech-debt-triage-review-2026-12-24-retire-auto-approve-hook.md, structured per the tech-debt-triage skill.
- **Answered:** pass 1's seven items accounted for; no dead code, orphaned package or leftover live reference; four new low-cost items triaged, none blocking.
- **Out of scope:** security, performance and API consistency; the fact-check's own wording corrections; the image was not built and no live Claude Code run was made.
- **Escalate:** T1, because the research doc assigns the #39344 clean-up to a build whose plan does not include it.
