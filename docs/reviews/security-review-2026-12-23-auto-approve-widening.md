Commit: 86e3c846

# Security Review: auto-approve-widening research document, pass 2

**Scope:** `git diff main...HEAD`, one file: `docs/working/research-2026-12-23-auto-approve-widening.md` (DOC, read whole)
**Date:** 2026-12-23
**Based on:** the fact-check results and planned fixes in the critic brief; pass 1's security review; S1 and H1 from `git show main:docs/constraints.md`

Commit: 86e3c846

No HALT pattern matched. There are two new findings. The first is what the recommended option opens without naming.

## Trust Boundary Map

```
B1: [web text, via a steered agent] → [guard's ask on Write/Edit]           → [skills, memories, instruction files, project .claude/]
B2: [same agent]                    → [G2: path is under scratch] (new)     → [scratch files, AND any repo worktree checked out there]
B3: [same agent, Bash]              → [guard's text match, then classifier] → [any file the uid can write]
B4: [commit on a scratch worktree]  → [merge]                               → [main: files later sessions trust]
B5: [DOC's two drafts]              → [owner's decision]                    → [enforcement code]
```

- S1: web text. Request-time. UNTRUSTED for instruction and config sinks.
- S2: agent-chosen `file_path` or command. Request-time. UNTRUSTED for path classification.
- S3: what a scratch folder contains. Runtime-mutable. UNTRUSTED as evidence that a file is throwaway, because it can be a live checkout.
- S4: DOC's risk text. It is the owner's view of the residual risk.

Nothing in the diff executes. The exposure is an option approved on incomplete risk text. G2 assumes that a file under scratch stays in scratch; B4 is where that fails.

## Findings

#### 1. G2 also drops the ask on real repository policy files when a worktree sits in scratch

**Severity:** Medium
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:160`, `:185`, `:286`
**Boundary:** B2, B4, B5
**Move:** 11 (enumerate bypasses), 2 (implicit assumption)
**Confidence:** High that the path exists and the ask goes; Low that it has mattered so far
**Legibility-target:** for-author

**Evidence:**
> `A planted instruction or settings file in a scratch folder. It could steer, or run commands in, a session started in that folder; only this repo's own probes start there`

> `No ask in those two folders. Skills, memories and instruction files elsewhere still ask`

- **It happens here.** The transcripts hold at least six `git worktree add -b BRANCH <session scratchpad>/wt-… main` calls. Two of those branches are merged on main: `3ae0a0524` (chore/q350-walkthrough-answers) and `d14102f63` (chore/subtraction-pass-2026-12-04). Many more calls use variables I could not resolve, so six is a floor.
- **The guard's ask covers it today.** I replayed this branch's guard in a marked session, on a linked worktree under scratch. A Write to its `skills/s/SKILL.md`, `CLAUDE.md` or `.claude/settings.json` gave "ask" each time. G2 as written removes all three.
- **The harm is not limited to "a session started in that folder".** The edit is committed on a branch, merged, and then trusted by every later session. That is the harm the guard exists to stop.
- **The planned design rules do not catch it.** Line 185 requires the path to qualify as written and resolved. A scratch worktree passes both tests.
- **The cautious variant at `:183` does not catch it either.** It keeps the ask on `.claude/` only, not on root `skills/` or `CLAUDE.md`.
- **What limits it.** Neither merged branch changed a policy file. Merge review still applies, and a relative `sed -i` already gets past the guard for skills.

**Recommendation:** Keep G2 as the pick, and add one design rule at `:185`: no exemption for a path inside a linked git worktree. The sign is a regular `.git` file in an ancestor folder. `_verified_worktree` in the guard already reads that shape, though it also refuses worktrees in the config dir, so an unverifiable `.git` file should keep the ask (H2). Then add to G2's risk cell and to draft [1]: "A repository worktree placed in scratch keeps its ask." If the rule is not adopted, both places must state the exposure instead. I could not confirm that the rule keeps all 37: the fixture folders I looked for are gone. Ordinary `git init` fixtures have a `.git` directory, so they would stay exempt.

#### 2. The new draft presents the ask as a working barrier and leaves out the two routes past it

**Severity:** Low
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:278`, `:286-287` (the fact is at `:154`)
**Boundary:** B1, B3, B5
**Move:** 5 (invert the access control model)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
> `Skills, memories and instruction files elsewhere still ask`

> `Two routes past the ask exist today, both replayed on this branch's guard: a shell `sed -i` on `skills/NAME/SKILL.md` by its relative path, and a shell write to a memory file. Neither draws an answer from it.`

The second quote is in the body only. The owner answers from the draft, where "still ask" reads as complete. That overstates what [1] and [3] keep, and so overstates what [2] gives up on skills and memories. This is an accuracy gap, not a new exposure, hence Low. The wording fixes in the brief do not cover it.

**Recommendation:** In [1], write "Write and Edit to skills, memories and instruction files elsewhere still ask". Add one bullet: "The ask is not complete today: some shell edits of a skill or a memory pass the guard without it." The recommendation stands, because [2] also drops the ask on a project's own settings and hooks.

## Risk statements checked, by option

| Item | True and complete enough to decide on? |
|---|---|
| G0 | Yes. |
| G1, "Nothing" | Yes. Its diff turns a subagent's ask into a deny and changes no other verdict. It is unmerged, and its branch's last commit records a stopped review, so "all 67 with G1" depends on it landing. |
| G2 | No: finding 1, plus the fixes already planned. |
| G3 | Yes, once the planned fixes land. The "keep the ask for those settings and hooks" fallback at `:181` is right. |
| G4 | Yes. |
| `PermissionRequest` row | Yes. It names the real reason to reject it (the prompt does not carry the guard's reason) and says the ask is not a floor. |
| Widening table | Yes. "Whatever the classifier passes" is unmeasured, and DOC says so at `:150`. |
| Q-475 draft | Yes. The third leak is now named. Option [1] withdraws no refusal. |
| New-entry draft | No: findings 1 and 2, plus the planned fixes. |

**Planned wording that would still be wrong:** none that I can see from the brief's summaries. The planned G2 note about a `CLAUDE.md` in scratch outside `.claude/` is related to finding 1 but does not cover it. It concerns who checks the write, not that the file can reach main.

## Endorsement Claims

- **Claim:** G1 covers the shell share of the stops, because no stop on the main thread was a shell command.
  **Location:** DOC `:46`, `:159`
  **Evidence:** executed
  **Verified:** counted by thread over the transcripts. The main thread's `user_temporary` approvals were 2 Writes and 3 `AskUserQuestion` calls; all approved and all rejected Bash calls were subagents'.
  **Not verified:** that every one of those subagent calls carried the `agent_id` field G1 tests for.
  **route: code-fact-check**
- **Claim:** The 54 approvals reproduce at DOC's cut-off time.
  **Location:** DOC `:22`
  **Evidence:** executed
  **Verified:** 57 `user_temporary` records before 21:08 UTC, less the 3 `AskUserQuestion` calls. Three more came after the cut-off (22:01, 22:01, 22:31).
  **Not verified:** what those three later calls were.
  **route: code-fact-check**
- **Claim:** No recorded session here loaded an instruction file from scratch by reading a file near it.
  **Location:** DOC `:160`
  **Evidence:** executed
  **Verified:** none of the 1,494 `nested_memory` records in this project's transcripts has a scratch path.
  **Not verified:** sessions started inside a scratch folder, whose transcripts sit under other project folders. So "only this repo's own probes start there" rests on the earlier fact-check.

G2 is left out because it is unbuilt and has open bypass candidates.

## Untested bypass candidates

- A full clone (not a worktree) in scratch, edited and then pushed or fetched back into the main repository. The rule in finding 1 would not catch it. I did not look for instances.
- A Write to a scratch worktree's `.claude/settings.json` in `auto` mode with no guard ask. This needs a live classifier.
- A skill or memory path linked into scratch, against a G2 build. There is no build to run; `:185` covers it by design.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope (the diff is prose).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | G2 drops the ask on repository policy files in a scratch worktree | Medium | B2, B4, B5 | DOC `:160`, `:185`, `:286` | High / Low |
| 2 | Draft omits the known routes past the ask | Low | B1, B3, B5 | DOC `:278`, `:286-287` | High |

## Overall Assessment

The document changes no enforcement, and both findings are fixable with a few sentences. Both recommendations hold: retiring the auto-approve hook removes no refusal, and G2 is proportionate under S1 once it excludes worktrees. Finding 1 matters most. "Scratch" is a location, not proof that a file is throwaway, and this repo has merged branches that were checked out there. I found no other undisclosed exposure in the text and code I read; endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** a security review in the final message, structured per the security-reviewer skill, so the owner can decide which permission hooks to retire or widen.
- **Answered:** whether each option's risk statement is true and complete (table above), and whether the recommended option opens something unnamed (yes, finding 1).
- **Out of scope:** the G1 branch's own review, the findings already listed in the brief, and a hostile branch author (S1).
- **Escalate:** fix finding 1 before the new-entry draft reaches the owner, since it changes what [1] means. Have the fact-check re-run my counts before quoting them; they come from one-off scripts: `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/crit2-count.py`, `crit2-wt.py`, `crit2-late.py` and `crit2-guard.sh` in the same folder.

I changed nothing in the repo, and none of my processes is running. `git status` shows three untracked fact-check reports (`r1` to `r3`) under `docs/reviews/`, which are not mine.
