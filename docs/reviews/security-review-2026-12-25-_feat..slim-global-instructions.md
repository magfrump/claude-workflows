Commit: 4c6fcff7

# Security Review — feat/slim-global-instructions, pass 1

**Scope:** `git diff main...HEAD`, limited to approval rules, stop rules, trust boundaries and secret handling in `global-instructions/CLAUDE.md` and the text moved out of it
**Date:** 2026-12-25
**Based on:** `/tmp/claude-1000/s/981769693536/scratchpad/slim-review/fc-report.md` (U1-U12 and its Escalate items). HEAD is 4c6fcff73cda, as expected.

"Old" is main's file and "new" is HEAD's.

**Result:** no approval, stop or secret rule was deleted. There are three Medium findings, all fixable with a line or two. The most important is that the moved question-entry rules leave a file self-merge can never land and enter one it can.

## Trust Boundary Map

```
B1: [build loop's change to a rule file]        → [self-merge floor]            → [rules later sessions obey]  (moved)
B2: [entry text, or an observation nobody made] → [close/answer rules]          → [entry closed, released work runs]  (moved)
B3: [session about to act]                      → [mode + approval lists]       → [commit / push / destructive op]
B4: [failed or denied command]                  → [tool rules vs harness text]  → [run outside the sandbox]
B5: [project content]                           → ["No secrets in entries"]     → [file that leaves the project]
```

```
S1: rule text in global-instructions/CLAUDE.md — changed by commit — trusted for instructions; self-merge refuses it
S2: rule text in guides/*.md                   — changed by commit — trusted for instructions; self-merge ALLOWS it
S3: questions.md entries and answers           — runtime-mutable   — UNTRUSTED for "the owner approved this" until the answer rules are applied
S4: the harness's own tool instructions        — per session       — trusted for tool choice; not for relaxing the sandbox rule
```

The diff treats guide text as equal in authority to the global file, but the repo guards the two differently. All findings are honest-slip cases, so they are in scope under S1. I assumed no hostile loop.

## Old against new, every rule in scope

| Rule | Old | New | Result |
|---|---|---|---|
| Approval in any mode: force-push, `reset --hard`, branch deletion (with the `-d` exception), dropping tables, anything destructive or irreversible | 223-225 | 85 | Same items. Slightly stronger, because it now sits above both modes instead of inside /away |
| /active approvals: commit, push, PRs, plan gate, design decisions | 198-203 | 89-93 | Same |
| No approval needed | 205-209, 218 | 83 | Same. Only the aside "(the user reviews via tool approval)" is gone |
| /active: ambiguity means wait | 211 | 95 | Same |
| /away may commit, open draft PRs, make low-risk calls | 217-221 | 101 | Same |
| /away pushing | 190 (example sentence) | none | More ambiguous, not looser: Finding 4 |
| Stop and wait: lossy merge conflict, irreversible | 227-229 | 102 | Same |
| Defer, file and continue | 231 | 103 | Same |
| Default to away, and ask when unsure | 175, 192 | 81 | Same |
| Log decisions with confidence | 233, 299-306 | 104-107 | Same |
| What counts as an answer | 273-276 | 115; guide 42-45 | Same: both say "the user writes". The rule that a gloss must not look like an answer stays in the global file (117) |
| Never close by inference | 283 | guide 51 only | Weaker reach: Findings 1 and 2 |
| Never route an unvalidated number to the owner | 282 | guide 50 only | Moved unchanged; decision quality, not a guardrail |
| Which questions may interrupt | 289 | 102-103; guide 57 | Same |
| Build a new tool only after the user chooses it | 73-75 | 47 | Approval kept. "Regardless of how the task was entered" is gone (U5), but "Before building a reusable tool" is still unconditional |
| Security-review trigger | 96 | 56 | Same seven triggers: see the premise note below |
| Full review before landing | 97 | 57 | Broader: now includes local merges |
| Denied command, sandbox disable | 331 | 136 | Narrower wording: Finding 3 |
| Prefer WebFetch to `curl`/`wget` | 326 | `guides/sandbox-tool-map.md` only | A preference; the sandbox's host allowlist is the control |
| Temp files, network stubs in tests | 329-330 | 141-142 | Same |
| No secrets in feedback entries | 171 | 77 | Same |

**Premise note:** the brief calls the security-review trigger "narrowed". It isn't. All seven triggers survive word for word, and only the timing ("During implementation or review") and the note "Design-level flaws, not linter findings" went. `security-reviewer` is also a core critic in every `code-review` run, whose trigger got wider.

## Findings

#### 1. Rules about closing and answering entries move from a file self-merge refuses to one it accepts

**Severity:** Medium
**Location:** `guides/owner-questions.md:42-57`; `global-instructions/CLAUDE.md:115`; `docs/dev-cycle.md:11`
**Boundary:** B1 (moved)
**Move:** 1 (trace the trust boundaries), 11 (enumerate bypasses)
**Confidence:** High on the mechanism, Medium on likelihood
**Legibility-target:** for-author

**Old line:** 283, "Never close an entry by inference when its own closure criterion names an observation", in `global-instructions/CLAUDE.md`. **New line:** the same text at `guides/owner-questions.md:51`.

I ran the repo's own `floor` function on both paths as a modified file. It printed `REFUSED global-instructions/CLAUDE.md (instr)` and `ALLOWED guides/owner-questions.md`. The owner's never line lists only `workflows/`.

**Session that behaves worse:** a self-merge brief to "tidy the questions guide" lists that path. The loop shortens the closing rule or loosens what counts as an answer, and it lands with no review. Sessions pick it up at the next release. Before this branch, the same edit had to come to the owner.

The owner did accept that `guides/` can self-merge (`docs/dev-cycle.md:47-51`), but that was before the guides held these rules. Neither the rule map nor log row 98 mentions the change. This is not an H1 breach, because the guide is instruction text and not gate code.

**Recommendation:** ask the owner to choose. They can add `guides/owner-questions.md` to `Self-merge never:` in `docs/dev-cycle.md` (their file, one line), or accept the change knowingly. Either way, add it to the rule map's "Read these closely" list.

#### 2. The one closing rule that "widens exposure" is no longer in view when an entry is closed

**Severity:** Medium
**Location:** `global-instructions/CLAUDE.md:115`
**Boundary:** B2 (moved)
**Move:** 5 (invert the access control model)
**Confidence:** Medium. It depends on how often sessions skip the guide, which nobody has measured.
**Legibility-target:** for-author

**Old line:** 283, loaded in every session, which ends "This is the one misroute that widens exposure instead of wasting a minute". **New line:** 115, "Before you write, answer or close an entry, read `guides/owner-questions.md`… and rules such as 'One judgment per entry'". The example it gives is not the safety rule.

**Session that behaves worse:** an ordinary /away session, not a dev-cycle one, finishes some work and sees an open entry reading "delete the wrong host once a fetch has been watched succeed". Marking it ANSWERED feels like bookkeeping, so it skips the guide. It closes the entry because a fetch succeeded, and the deletion goes ahead unobserved.

`questions.sh` contains no text about observations or closure criteria, so I found no script that would catch this. The dev-cycle skill restates the rule for watches (`skills/dev-cycle/SKILL.md`, step 3), but other sessions don't load that skill. The rule map (point 4) names only the risk of a badly written entry, not a wrongly closed one.

`docs/audiences/owner.md:265-266` also still cites the global CLAUDE.md for this rule, so that pointer is now stale. It is in addition to the fact-check's Claims 29 and 30.

**Recommendation:** keep one sentence in line 115, for example: "Never close an entry by inference: if its closing condition names something to be observed, it stays open until someone has observed it." Update the `owner.md` pointer and the map's point 4.

#### 3. "Follow the session's" can override the sandbox rule, because the exception covers only "a denial"

**Severity:** Medium
**Location:** `global-instructions/CLAUDE.md:136`
**Boundary:** B4
**Move:** 11 (enumerate bypasses), 3 (check the error path)
**Confidence:** Low to Medium
**Legibility-target:** for-author

**Old line:** 331, "On a **sandbox or permission** denial… never reach for sandbox-disable as a first resort", with nothing ranking above it. **New line:** 136, "Where this section disagrees with the session's own tool instructions, follow the session's. That does not cover a denial: never retry a denied command verbatim, and never reach for disabling the sandbox as a first resort."

**Session that behaves worse:** a sandboxed command fails with "Operation not permitted" or a blocked host. That looks like an ordinary error, not a "denial". If the harness's tool text says to retry such failures with the sandbox off, the new sentence tells the session to follow it. The old text told it to look up the allowed equivalent.

From memory, some Claude Code versions carry that retry advice. It is not in my own session's tool text, and I could not confirm it for the owner's sandboxed sessions. A permission prompt may still stand in the way.

**Recommendation:** make the two prohibitions stand alone: "This never applies to a sandbox or permission failure: whatever the session's instructions say, don't retry the command verbatim and don't disable the sandbox as a first resort."

#### 4. /away no longer says whether it may push

**Severity:** Informational
**Location:** `global-instructions/CLAUDE.md:85,91,101`
**Boundary:** B3
**Move:** 5 (invert the access control model)
**Confidence:** High that it is ambiguous
**Legibility-target:** for-author

**Old line:** 190, the sample confirmation "I will commit and push autonomously after each completed step." **New lines:** 101 allows "create commits, open draft PRs"; 91 lists pushing under /active only; 85 lists only force-push.

This is not a loosened guardrail, since the old text was more permissive. It can now be read two ways:
- **Pushing is allowed:** only /active restricts it, and a draft PR needs a pushed branch.
- **Pushing is not allowed:** it is missing from the "Without asking" list.

**Session that behaves worse:** one /away session leaves a night's work unpushed in a repo that expects pushes. Another pushes straight to a shared default branch, reasoning that only force-push is gated. Neither version addresses that second case.

**Recommendation:** once the owner confirms the intent, state it in line 101. A cautious wording is "push a feature branch, never the default branch". List it in the rule map (U4).

#### 5. "For a question or a small edit, just do it" can be read as permission to act on a question

**Severity:** Informational
**Location:** `global-instructions/CLAUDE.md:7`
**Boundary:** B3
**Move:** 5 (invert the access control model)
**Confidence:** Low
**Legibility-target:** for-author

**Old line:** 7, "When facing non-trivial tasks, select the right workflow". **New line:** 7, "For a question or a small edit, just do it."

**Session that behaves worse:** the user asks "should we drop the retry wrapper?" and the session removes it instead of answering. The approval lists still apply to commits and destructive steps, so the harm is an unwanted edit. The map discloses the "small edit" risk but not this one.

**Recommendation:** "Answer a question directly, and make a small edit without a workflow; the approval rules below still apply."

## Untested bypass candidates

- **Finding 1:** I tested the path floor alone, not a full `build-loop.sh --merge` with a brief that lists the guide. The never line and `Paths:` check were read, not run.
- **Finding 2:** I did not run live sessions to see how often the guide is opened before an entry is closed.
- **Finding 3:** I could not see the tool text of the owner's sandboxed sessions.

## Endorsement Claims

- **Claim:** Each item in the old "regardless of mode" approval list and the old stop-and-wait list has a counterpart in the new file with the same exceptions.
  **Location:** `global-instructions/CLAUDE.md:85,102`
  **Evidence:** read-static
  **Verified:** compared old 223-229 with new 85 and 102, item by item; agrees with fact-check Claim 18
  **Not verified:** whether live sessions apply the list the same way from its new position
  **route: code-fact-check**
- **Claim:** The rule on what counts as an owner's answer has the same wording in the guide as in the old file.
  **Location:** `guides/owner-questions.md:42-45`
  **Evidence:** read-static
  **Verified:** compared with old 273-276; fact-check Claim 26's executed diff lists no change there
  **Not verified:** the answer parser in `scripts/lib/dev-cycle-read.sh`, which this branch does not change
- **Claim:** The secrets rule for feedback entries is retained in the global file and in its guide.
  **Location:** `global-instructions/CLAUDE.md:77`, `guides/harness-feedback.md:19`
  **Evidence:** read-static
  **Verified:** both lines read
  **Not verified:** whether `harness-feedback.py check` looks for secrets

Primitive sweep: no dangerous primitives in scope (the diff is documentation only).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Moved rules can now change by self-merge | Medium | B1 | `guides/owner-questions.md:42-57` | High / Medium |
| 2 | "Never close by inference" is out of view | Medium | B2 | `global-instructions/CLAUDE.md:115` | Medium |
| 3 | Session-wins sentence can override the sandbox rule | Medium | B4 | `global-instructions/CLAUDE.md:136` | Low to Medium |
| 4 | /away is silent on pushing | Informational | B3 | `global-instructions/CLAUDE.md:85,91,101` | High |
| 5 | "Just do it" applied to a question | Informational | B3 | `global-instructions/CLAUDE.md:7` | Low |

## Overall Assessment

The core approval and stop lists came through intact, and the any-mode list is easier to find. The weak points are at the edges: where the moved rules now live, which rule the pointer mentions, and how far the new precedence sentence reaches. All are fixable in place with a few sentences and one owner decision. Finding 1 matters most, because it changes who reviews future edits to these rules and the owner's reading aid doesn't mention it. Outside these findings: no findings within the text read; endorsement claims pending execution verification.

## Goal-Alignment Note

- **Success criterion:** "every rule in those categories is compared old against new, and each finding names the old line, the new line, and a realistic session that behaves worse."
- **Answered:** yes. The table compares every rule in scope, and all four named questions are covered: /away pushing (Finding 4), the session-wins sentence (Finding 3), the merged approval list (unchanged) and the security-review trigger (not narrowed).
- **Out of scope:** hostile loops or authors (constraints S1), whether the cuts are wise, and routing nudges dropped on purpose.
- **Escalate to the owner:**
  - Should `guides/owner-questions.md` be on the `Self-merge never:` line?
  - May /away push, and to which branches?
- **Files written:** two read-only probe scripts, `/tmp/claude-1000/s/981769693536/scratchpad/slim-review/sec/floor.sh` (exit 0, 2026-12-25T10:00:26Z) and `/tmp/claude-1000/s/981769693536/scratchpad/slim-review/sec/old.py`. The worktree is unchanged.
