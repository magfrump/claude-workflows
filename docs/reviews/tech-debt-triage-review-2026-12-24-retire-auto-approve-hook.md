Commit: 5e089c4a

# Tech Debt Triage: what removing the auto-approve hook leaves behind

Scope: `git diff main...HEAD` on `chore/retire-auto-approve-hook`, full branch, third and last pass. The removal is a net reduction in debt: 1,073 lines of hook, 759 of tests and one image layer go, and no code, helper or package is orphaned. Nothing here blocks the merge. Two low-cost items are new (V1, V2); neither needs another commit on this branch.

## Earlier passes' items at this commit

| Item | State |
|---|---|
| Pass 2 T1, the #39344 clean-up was assigned to a build that does not plan it | Fixed: the research doc (`:118`) now calls for an item of its own after the guard branch merges |
| Pass 2 T2, the after-release check failed on a hook with no `command` | Fixed: run on settings holding a `prompt` hook, it prints a count and no error |
| Pass 1 D1 | Fixed in pass 1 |
| Pass 1 D2 to D7, pass 2 T3 and T4 | Deferred or Won't-Fix in the override log. Not raised again |

## Checked and clean

- **Dead references.** In hooks, guides, scripts, skills, workflows, tests, README and `devcontainer-config/`, the hook is named only in the guide's removal notice and the wiring test that needs the name. The generic comment at `hooks/guard-trusted-writes.py:719` is still true. `shfmt` is named nowhere in them.
- **Merging with other work.** Trial merges (`git merge-tree`) with `main` and with `feat/guard-pass-scratch-files` have no conflict, and neither brings a reference to the hook or `shfmt` back.
- **Tests.** `test/link-claude-home-wiring.bats`: 18 of 18 pass on an exported copy.

---

## V1. Tech Debt Triage: no test covers a hook group that mixes our hook with a user's

**Location:** `hooks/lib/wiring-merge.jq:41-45`; the missing case belongs in `test/link-claude-home-wiring.bats`
**Nature:** testing; the code predates this branch, but the branch is the first to document and rely on this behaviour
**Cost of Deferral:** `+0 — inert`
**Failure Cost:** `Low × Med — a slip in one word of the merge program would silently remove a user's own hook from their settings`
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** the rule, `hooks/lib/wiring-merge.jq:41-45`:

```
                    | map(select(((.hooks // []) | length) > 0
                                 and ((.hooks // [])
                                      | all((.command // "")
                                            | contains($dir + "/hooks/")))
                                 | not)))
```

This branch's guide now tells readers of it (`guides/bare-host-hook-wiring.md`, last bullet):

> stay if the merge did not run, if it shares a group with a hook of your own, or if it

On a copy, changing `all` to `any` leaves all 18 cases in `test/link-claude-home-wiring.bats` passing, and all 13 `Q-106` (settings merge) cases in `test/install-host.bats`. With one group holding both our old hook and `/user/own.sh`, the real program keeps the user's hook; the changed one drops it.

### Carrying Cost: Low
The behaviour is right today, and the merge program last changed on 2026-10-30. The cost is that the "a user's hook survives" promise is only half guarded: the existing cases put the user's hook in a group of its own.

### Fix Cost
- **Scope:** localized, one bats case
- **Effort:** minutes
- **Risk:** low — test only
- **Incremental?** yes

### Urgency Triggers
- Any change to `hooks/lib/wiring-merge.jq`, including the one the deferred "last hook of an event" limit would need.

### Recommendation

**Recommendation:** Fix opportunistically

Add the case with the next change to the merge program: a group holding one of our hooks and `/user/own.sh` keeps both. It is not worth another review pass here, because this branch does not change the program.

---

## V2. Tech Debt Triage: a fourth roadmap idea speaks of the hook as present

**Location:** `docs/roadmap.md:345-351`
**Nature:** documentation; an idea whose question is already answered
**Cost of Deferral:** `+0 — inert`
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `docs/roadmap.md:348-349`:

> target, and per #39344 an `ask` overrides a matching deny. "Never asks" holds for the
> auto-approve hook only.

The research doc's "For the dev cycle" list (`:116`) names three roadmap ideas and not this one. The idea, "`guard-trusted-writes.py`'s `ask` can turn a Bash deny into a prompt", carries a 2026-12-14 note saying that on 2.1.347, headless, an `ask` does not override a Bash deny rule.

### Carrying Cost: Low
Someone who picks the idea up reads a premise the re-tests did not find, and a contrast with a hook that is gone. The dated note below it limits the harm.

### Fix Cost
- **Scope:** localized, one roadmap entry
- **Effort:** minutes
- **Risk:** low — prose
- **Incremental?** yes

### Urgency Triggers
- None identified.

### Recommendation

**Recommendation:** Fix opportunistically

When the dev cycle closes the two ideas the research doc names, it should read this one too, and either close it or fold it into the #39344 clean-up. The roadmap is outside this branch's scope.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| V1 | No test for a group mixing our hook with a user's | Low | +0 (inert) | Low × Med — a user's hook silently unwired | Minutes | Next change to the merge program | Fix opportunistically |
| V2 | A fourth roadmap idea speaks of the hook as present | Low | +0 (inert) |  | Minutes | None | Fix opportunistically |

### Recommended Order

1. V2 goes with the dev cycle's other roadmap clean-up after this merge.
2. V1 goes with the next change to `hooks/lib/wiring-merge.jq`.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to docs/reviews/tech-debt-triage-review-2026-12-24-retire-auto-approve-hook.md, structured per the tech-debt-triage skill.
- **Answered:** earlier items accounted for; no dead code, orphaned package or leftover live reference; two new low-cost items, neither blocking.
- **Out of scope:** security, performance and API consistency; the image was not built and no live Claude Code run was made; `test/install-host.bats` was run only for its 13 `Q-106` cases.
- **Escalate:** V1 and V2 to the dev cycle; neither is in the research doc's "For the dev cycle" list.
