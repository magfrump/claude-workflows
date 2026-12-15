# Tech-debt triage: research/edit-deny-untested-cases (pass 3, final confirming)

Commit: 47f4152d
Date: 2026-12-15
Scope: `git diff main...HEAD` (29 files). Under review: `docs/working/research-2026-12-15-edit-deny-untested-cases.md`, the 16-file harness under `runs/edit-deny-probe-2026-12-15/harness/` (stored as `.txt`, kept as it ran) and the three files under `runs/edit-deny-probe-2026-12-15/results/`. The `docs/reviews/` files are this loop's records. I read them only for the dispositions.
Critic: tech-debt-triage (contextual, advisory). The bar is the one for research run data. Nothing here ships or runs on a schedule, and no hook, settings or wiring file changes.

How the claims below were checked:
- The research doc at 47f4152d is byte-identical to 368b6af2. `git diff 368b6af2 47f4152d --stat` touches only `docs/reviews/`, so pass 2's fixes are the doc's current state.
- C21: every unparenthesized cell in the E3 guard column was checked against `results/run-all.txt`, sections `e3-*-guard` (`:268`, `:458`, `:648`, `:724`) and `e4-bare-bypassPermissions-guard` (`:876`).
- C19 and C10: `docs/working/watching.md:298-304` (Q-476 on this branch's base, bb4cb1eb) and the brief's Out of scope (`docs/working/briefs/2026-12-15-edit-deny-untested-cases.md:39`).
- Filability: the doc's `:180-199` was checked against the global entry grammar for the running questions doc (heading, Needs, question, Why, Read, the four-column options table, Blocks, Interim, If the answer differs) and the rule that a bare `[N]` must be a complete instruction. `~/.claude/scripts/questions.sh check` enforces only the heading and Needs line, so the rest falls to the filer.

## Do the C10 and C19-C21 dispositions hold?

| Rubric row | Disposition | Holds at 47f4152d? | Evidence |
|---|---|---|---|
| C10: second copy of the re-test harness (TD1) | Deferred: "revisit when Q-476 (the version watch) fires or the next permission-probe unit is briefed; it should extend this `runs/` copy in place" | **Partly.** The trigger is now visible in the doc through Q-476 (`:185`). The action, "extend this copy in place" instead of building a third copy, is still only in `docs/reviews/`. See TD12. | `rg -n "in place\|second copy\|C10"` on the doc finds neither the action nor the debt |
| C19: Q-476 not mentioned (TD7) | Fixed (368b6af2) | **Yes**, with one inaccurate clause that Stage 1 also flagged | `:185` "**the dev cycle should add `runs/edit-deny-probe-2026-12-15/harness/` to it** (this unit may not edit `watching.md`)". `:190` now ends "until Q-476 fires and someone re-runs and diffs `run-all.sh`". The doc's "Its Read line names only the re-test's harness" is loose. `watching.md:303` names three docs and a roadmap idea, and only one of them is a permission-probe harness. See TD12. |
| C20: option [1] carried the comment fixes; N12 unglossed (TD8) | Fixed (368b6af2) | **Yes** | `:189` "[1] Keep the tier as it is \| No behaviour change (the comment fixes below are a separate item whatever the pick) \| Nothing now". `:190` glosses N12 in the cell: "the guard's deny on a checkout file that a per-file link in a real `hooks/` dir makes a live hook". N13 no longer appears in the table. |
| C21: guard column mixed observed and inferred cells (TD9) | Fixed (368b6af2) | **Yes** | The legend at `:140` says "a plain entry was observed in the `guard` runs; an entry in parentheses is inferred". Every plain cell matches results. "Denies first": `run-all.txt:284-301` (HOOKDENY on `cfg-link/*`, `lnk-hook.sh`, `lnk-sl.json`). "Denies (HOOKDENY), in `bypassPermissions` too": `:670` and the e4 guard section, line 23 of that section (`HOOKDENY … Write T/opt/cw/hooks/x.sh`). "Not called": `NotebookEdit T/opt/cw/hooks/n.ipynb` shows `hook=-`, and it RAN under `bypassPermissions` with the guard installed. |

No disposition regressed. C10 holds only in part, and that gap is folded into TD12.

## Is "For the dev cycle" filable as it stands?

Mostly, yes. The section has one owner question, one judgment axis (what happens to the file-tool HARD tier's own denies) and a four-column options table. The table states the owner's cost and the consequence of a wrong pick. A cheap path is named, and two constraints are cited with glosses (S1 and H2). It also separates the two pieces of agent work from the question: the Q-476 edit (`:185`) and the comment and guide fixes (`:199`, "their own item"). Both belong outside the questions doc, as the routing rule requires.

The filer still has to supply four things. Three of them are mechanical: the `Q-NNN · slug` heading, a **Read:** line pointing to this doc's E3 section (the entry says "the E3 table above", which means nothing in `questions.md`), and the **Blocks**, **Interim** and **If the answer differs** bullets. The interim is obviously "[1]: nothing changes", but the doc never says so. The fourth is not mechanical. The precondition line at `:197` leaves open whether [2] and [3] include building an asserting check, so a bare `[2]` is not a complete instruction (TD10). One term is unglossed (TD11).

## Findings

### TD10: The "asserting check" precondition leaves a bare `[2]` or `[3]` answer incomplete

**Severity:** Medium (contextual, advisory)
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:193`, `:197`
**Evidence:**
> No pick: this is the owner's call (brief, Out of scope). [1] is the cheap path.

(`:193`)

> A precondition worth stating with [2] or [3]: turning `run-all.sh` into a check that fails (expected verdict per row, a timeout that fails the run, the child killed on a driver timeout) would give their residual risk the detector it now lacks. It would need a call site, Q-476's re-run item or a check something runs (constraint S6), and if it ever gated a change it would have to read its expected deny list from a copy that change cannot edit, not the checkout's `hooks/wiring.json` (constraint H1).

(`:197`)

**Confidence:** High that the text does not say whether the check is part of [2] and [3], a prerequisite for them, or an optional extra. "A precondition worth stating" reads as both a requirement and a remark. Medium on the impact. A careful filer may resolve it by adding an option, but the doc gives no basis for choosing between the two readings.
**Legibility-target:** for-orchestrator-synthesis

**Nature:** an owner-facing decision card with an unresolved second axis. The owner can pick [2] or [3] with or without the detector, and that choice changes both the build cost and the residual risk.
**Cost of Deferral:** `+0 — inert` in the doc. It costs once, when the dev cycle files the entry. If it is filed as is, an owner's `[2]` sends the build loop to guess: building the check adds days of harness work (S6 call site, H1 deny-list copy), and skipping it ships [2]'s residual risk without the detector the doc says it needs.
**Failure Cost:** `Low × Med`. The owner picks [2], the check is skipped, a later release stops resolving links, and the "no deny at all" case in `:190` goes unseen until someone diffs by hand.

#### Carrying Cost: Low
Nothing pays this until the entry is filed. At filing it decides whether the owner's one-line answer can be acted on. The global grammar requires that a bare `[N]` be complete, and the "one judgment per entry" rule says that an entry splitting along two axes is two entries.

#### Fix Cost
- **Scope:** one sentence in `:197`, or one extra table row at filing
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

#### Urgency Triggers
- The dev cycle filing the owner question from `:180-197`. That is the next step after merge.

#### Recommendation

**Recommendation:** Fix opportunistically

The cheapest fix is at filing, and it does not need this branch to change. Make the detector explicit in the cost cells of [2] and [3] ("…plus turning `run-all.sh` into a failing check first, days"). Alternatively, add "[4] [2] now, with the check as a separate roadmap item afterwards", so whichever number the owner picks also settles the detector. Either way, the filer should not leave `:197` as free prose under the table.

---

### TD11: "SOFT tiers" in option [3] has no gloss in the doc

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:191`
**Evidence:**
> | [3] Drop the file-tool HARD tier | Defer on every file-tool HARD path; Bash and SOFT tiers stay | …

(`:191`. `rg -n SOFT` on the doc finds only this line. The term is defined at `hooks/guard-trusted-writes.py:41-45`: "SOFT = skills / memories / commands / agents / project CLAUDE.md|AGENTS.md / *.mdc … Gated to "ask" only when the session is web-tainted.")

**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Nature:** an unglossed reference in owner-facing text. The global rule says to gloss every reference in an entry the owner reads.
**Cost of Deferral:** `+0 — inert`

#### Carrying Cost: Low
The owner has to open the guard's header to learn what [3] keeps. "HARD tier" is explained at `:127`, well above the table but in the same doc. "SOFT" is not explained anywhere in the doc.

#### Fix Cost
- **Scope:** a few words in one cell, or at filing
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

#### Urgency Triggers
- The dev cycle filing the entry.

#### Recommendation

**Recommendation:** Fix opportunistically

At filing, write "Bash and SOFT tiers stay (SOFT: skills, commands, agents, memories and project policy files, asked about only in a web-tainted session)". Gloss "HARD tier" in the question line too, for example "the four policy paths `permissions.deny` names".

---

### TD12: The Q-476 instruction adds a path but not the action, and C10's "extend in place" is still off the doc

**Severity:** Low
**Location:**
- `docs/working/research-2026-12-15-edit-deny-untested-cases.md:185`
- `docs/working/watching.md:303-304` (Q-476, not in this branch's diff)

**Evidence:**
> What prompts a re-run is the watch Q-476 (in `docs/working/watching.md`: fires when the container's Claude Code moves past 2.1.347 and turns the permission re-probes into one agent item). Its Read line names only the re-test's harness; **the dev cycle should add `runs/edit-deny-probe-2026-12-15/harness/` to it** (this unit may not edit `watching.md`).

(`:185`)

> - **Read:** `docs/working/research-2026-12-15-permission-premises-retest.md` ("For the dev cycle": re-run `run-all.sh` and the corpus, …) · `docs/working/research-2026-12-15-which-code-review-runs.md` (…) · `docs/working/research-2026-12-15-mod-gap-probe.md` (…) · roadmap Idea "`guard-trusted-writes.py`'s `ask` can turn a Bash deny into a prompt", …

(`watching.md:303`)

> | C10 | Second copy of the re-test harness (constraint S3, one source of truth) | … | Deferred: revisit when Q-476 (the version watch) fires or the next permission-probe unit is briefed; it should extend this `runs/` copy in place |

(`docs/reviews/code-review-rubric-2026-12-15-edit-deny-untested-cases.md:60`)

**Confidence:** High on the text. The doc's "names only the re-test's harness" understates what the Read line holds (Stage 1 marked it Mostly accurate). The requested edit is a bare directory path. Medium on the impact. An agent that opens the directory may find the research doc on its own, but the directory holds no README, and the run instructions (copy first, `QPP_W=/workspace`, diff against `results/run-all.txt`) live only in the research doc's Method (`:61`) and interactive steps 1-3 (`:170-172`).
**Legibility-target:** for-orchestrator-synthesis

**Nature:** an under-specified hand-off to the watch, plus the C10 action stranded in a review record.
**Cost of Deferral:** `+1 version bump re-run without the instructions to read it`. When Q-476 fires, its agent item gets a harness path with no instructions for running it or reading the result, and nothing tells it not to make a third copy of the harness (C10, constraint S3).
**Failure Cost:** leave blank. A re-run that is misread is caught by the person who diffs it; this is friction, not an incident path.

#### Carrying Cost: Low
The pass-2 fix routed the trigger correctly, which was TD7's main point. The rest is two clauses that a filer can add. TD7's recommendation in pass 2 included them ("That item should extend this copy in place and point the re-test's Appendix A at it"). The fix took the trigger and left these two clauses out.

#### Fix Cost
- **Scope:** one clause in `:185`, or the text the dev cycle writes into Q-476
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

#### Urgency Triggers
- The dev cycle editing Q-476, which happens in the same step as filing the owner question.
- Q-476 firing.

#### Recommendation

**Recommendation:** Fix opportunistically

When the dev cycle edits Q-476, add this to its Read line: "`docs/working/research-2026-12-15-edit-deny-untested-cases.md` (Method: run `run-all.sh` from a copy with `QPP_W=/workspace` and diff against `runs/edit-deny-probe-2026-12-15/results/run-all.txt`; extend that harness in place rather than copying it again)". Point it at the doc, not at the bare harness path. That one line also discharges C10's action. Correct "names only the re-test's harness" if the doc is touched again. Otherwise it can stand, because the action it asks for is right either way.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| TD10 | `:197` precondition leaves open whether [2]/[3] include the asserting check, so a bare `[2]` is incomplete | Low | +0 (inert; costs once at filing) | Low × Med: [2] shipped without the detector | Minutes | At Q filing | Fix opportunistically |
| TD11 | "SOFT tiers" unglossed in option [3] | Low | +0 (inert) | | Minutes | At Q filing | Fix opportunistically |
| TD12 | Q-476 hand-off adds a bare harness path, without the run and diff action or C10's "extend in place" | Low | +1 version bump re-run without the instructions to read it | | Minutes | Q-476 edit at filing; Q-476 firing | Fix opportunistically |
| TD1 / C10 (pass 1) | Second harness copy | Low | +1 partial copy per probe unit | | Hours | Q-476 firing | Defer and monitor (holds; its action rides on TD12) |
| C19-C21 (pass 2) | As pass 2 | — | — | | — | — | Dispositions hold |

### Recommended Order
1. TD10, TD11 and TD12 together, at the dev cycle's filing step: one decision card (explicit detector in [2]/[3] or a [4], glossed SOFT, plus the Read, Interim, Blocks and If-differs bullets) and one Q-476 Read-line edit. None of them needs this branch to change again.
2. Nothing else. TD1/C10 waits on Q-476. TD4/C12 stays carried.

None of these blocks self-merge. Nothing in the branch is reachable code, and every item is either inert or concerns how the dev cycle files the owner question and edits the watch.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/tech-debt-triage-review-2026-12-15-edit-deny-untested-cases.md (overwrite), structured per the tech-debt-triage skill.
- Answered: yes. C10, C19, C20 and C21 were each checked against the doc at 47f4152d. C19, C20 and C21 hold, C10 holds in part, and C21's observed cells were checked against `results/run-all.txt`. The report also says whether "For the dev cycle" is filable: yes, once the filer adds the mechanical fields and settles TD10. It adds three new items with Severity, Location, verbatim Evidence, Confidence and Legibility-target, plus a summary table and an order.
- Out of scope: the Stage-1 Incorrect on the taint-read ordering at `:68` and the other Stage-1 wording findings (fact-check's lane), harness security (security critic), and the harness text, which stays as it ran.
- Escalate: TD10, TD11 and TD12 go to the dev cycle's filing step. That step files the owner question from `:180-197` and edits Q-476, which this unit may not touch.
- Decisions I made: I rated TD10 Medium (contextual, advisory) because it decides whether the owner's one-line answer can be acted on. I kept TD11 and TD12 Low because each is a one-clause filing fix. I recommended fixing at filing rather than in another round on this branch, since the fixes are all to text the dev cycle writes anyway.
