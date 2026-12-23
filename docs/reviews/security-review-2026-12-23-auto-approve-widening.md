# Security Review: auto-approve-widening research document, pass 3 (final)

**Scope:** `git diff main...HEAD`, one file: `docs/working/research-2026-12-23-auto-approve-widening.md` (DOC, read whole)
**Date:** 2026-12-23
**Based on:** the known fact-check results in crit3-brief.txt (it replaced crit2-brief.txt mid-run), pass 2's security review, and S1, H1 and H2 from `git show main:docs/constraints.md`

Commit: 648858c6

No HALT pattern matched. There are two new findings, one Low and one Informational. Neither changes a recommendation, and each is fixed with a sentence.

## Trust Boundary Map

```
B1: [web text, via a steered agent] → [guard's ask on Write/Edit]            → [skills, memories, instruction files, project .claude/]
B2: [same agent]                    → [G2: scratchpad or jobs/ID/tmp] (new)  → [scratch files, including other jobs' scripts]
B3: [same agent, Bash]              → [guard's text match; mode/classifier]  → [any file the uid can write]
B4: [file in scratch]               → [a session or job that loads or runs it] → [agent instructions, shell]
B5: [DOC's two drafts]              → [owner's decision]                     → [enforcement code]
```

- S1: web text. Request-time. UNTRUSTED for instruction, config and exec sinks.
- S2: agent-chosen `file_path` or command. Request-time. UNTRUSTED for path classification.
- S3: scratch contents. Runtime-mutable. UNTRUSTED for exec and instruction sinks when another session or job uses them.
- S4: DOC's risk text. It is the owner's view of the residual risk.

Nothing in the diff executes. The exposure is an option approved on incomplete risk text (B5). G2 assumes that scratch belongs to the session writing it. DOC states that for the scratchpad but not for the job folder.

## Findings

#### 1. G2 covers every job's `tmp/`, not only the writing session's own, and does not say so

**Severity:** Low. The security property is already open by a shell route, so the effect is an unnamed residual risk, not a new capability (S1).
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:164`, `:194`, `:196`, `:297`
**Boundary:** B2, B4, B5
**Move:** 11 (enumerate bypasses), 5 (invert the access control model)
**Confidence:** High on the guard's behaviour; Low that it matters in practice
**Legibility-target:** for-author

**Evidence:**
> `Write and Edit get no ask for a file under the session scratchpad or the config dir's `jobs/ID/tmp/`, unless it is in a git worktree checked out there`

> `To design in that unit: how to know this session's scratchpad from something the agent cannot choose (the guard has no such input today)`

- **What happens today.** I replayed this branch's guard in a marked session. A Write to `~/.claude/jobs/OTHER/tmp/setup.sh` gives "ask". A shell redirect onto the same file gives no answer.
- **What G2 changes.** That Write no longer asks. If a web page steered one session, it could overwrite a script that another job then runs. The risk cell names only "a planted instruction or settings file".
- **What limits it.** The shell redirect already passes the guard. The brief also records that another job's folder went to the classifier in a probe.
- **Why it needs a design line.** In the transcripts, none of 51 Writes to `jobs/ID/tmp/` used an ID that is a prefix of the recorded session ID. So "own job" cannot be read off the session ID that way.

**Recommendation:** Extend the design rule at `:196` to "this session's scratchpad and this session's job". If the job cannot be established, either keep the ask or state the residual risk. In the G2 risk cell add: "or replace a script that another job runs; a shell redirect can do that today". Draft [1] needs only "the session's own" in front of the two folders, if the rule is adopted.

#### 2. "A session started in that folder" should be "in or below that folder"

**Severity:** Informational
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:164`, `:195`, `:297`
**Boundary:** B4, B5
**Move:** 2 (implicit assumption)
**Confidence:** Medium. That Claude Code loads `CLAUDE.md` from parent folders is from my knowledge of the product; I did not test it here.
**Legibility-target:** for-author

**Evidence:**
> `It could steer, or run commands in, a session started in that folder; in these records only this repo's own probes start there`

A `CLAUDE.md` at the top of the scratchpad also reaches a session started in any folder below it. That includes a worktree checked out in scratch. The worktree rule does not catch this, because the planted file sits above the worktree's `.git`. In the project's transcripts, no record has a working folder in scratch, so I found no case of it.

**Recommendation:** Write "in or below" in the G2 cell and "in or below a scratch folder" in draft [1]. No new rule is needed.

## Risk statements checked, by option

| Item | True and complete enough to decide on? |
|---|---|
| G0 | Yes |
| G1, "Nothing" | Yes. I read its hook diff: a subagent's shell ask becomes a refusal, and no other verdict changes. It is unmerged, so "all 67 with G1" depends on it landing |
| G2 | Yes for the decision. Findings 1 and 2 are wording and design notes. Pass 2's worktree exposure is now named and excluded in the option, the design rules and the draft |
| G3 | Yes, once the planned fixes land |
| G4 | Yes |
| `PermissionRequest` row | Yes |
| Widening table | Yes. What the classifier would pass is unmeasured, and DOC says so at `:150` |
| Q-475 draft | Yes. All three leaks are named, and option [1] withdraws no refusal |
| New-entry draft | Yes, once the planned fixes land, plus the few words above |

**Planned wording that would still be wrong:** none that I can see from the brief's summaries. Two notes on applying it:
- The fact that a relative `sed -i` onto a skill is judged by neither guard nor classifier belongs in G3's "What already lets it through" cell too. It makes G3 look less costly for skills. It does not reverse the pick, because G1 and G2 already cover every recorded stop.
- The "built-in rule for `jobs/ID/tmp/` was seen for one job" fix and finding 1 concern the same sentence, so make them together.

## Endorsement Claims

- **Claim:** The guard gives "ask" for a Write to another job's `tmp/` script in a marked session, and no answer for a shell redirect to it.
  **Location:** `hooks/guard-trusted-writes.py:379-393`, `:606-625`
  **Evidence:** executed
  **Verified:** both calls replayed against this branch's guard with a scratch marker folder.
  **Not verified:** what the live `auto`-mode classifier says to either call.
  **route: code-fact-check**
- **Claim:** No instruction file was recorded as loaded from scratch in this project's transcripts.
  **Location:** DOC `:164`
  **Evidence:** executed
  **Verified:** all 1,501 `nested_memory` records point into `/workspace`.
  **Not verified:** whether a running session would load one. None of the 4,124 scratch Reads was below a folder that had been given a `CLAUDE.md` or `AGENTS.md` by the Write tool, so the records hold no test of it. Sessions started in scratch have their own project folders, which I did not scan.

G2 is not endorsed, because it is unbuilt and has open bypass candidates.

## Untested bypass candidates

- **A `CLAUDE.md` planted in scratch, then a Read of a file beside it in the same session.** This session carries the web marker, so planting the file would have raised the ask, and I did not route around it.
- **A full clone in scratch whose changes are fetched back.** DOC names this at `:195` as not caught.
- **A skill or memory linked into scratch, against a G2 build.** There is no build to run; `:196` covers it by design.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope (the diff is prose).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | G2 covers other jobs' `tmp/`, unnamed | Low | B2, B4, B5 | DOC `:164`, `:194`, `:196`, `:297` | High / Low |
| 2 | "In that folder" should be "in or below" | Informational | B4, B5 | DOC `:164`, `:195`, `:297` | Medium |

## Overall Assessment

The document changes no enforcement, and its risk statements are good enough to decide on once the planned fixes land. Both recommendations hold. Retiring the auto-approve hook removes no refusal. G2 is proportionate under S1, now that worktrees keep their ask. The most useful remaining edit is to tie the job-folder exemption to the session's own job, or to say that it is not tied. There are no other findings within the code paths read; endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** a security review in the final message, structured per the security-reviewer skill, so the owner can decide which permission hooks to retire or widen.
- **Answered:** whether each option's risk statement is true and complete (table above), and whether the recommended option opens something unnamed (one small thing, finding 1).
- **Out of scope:** the G1 branch's own review, findings already listed in the brief, and a hostile branch author (S1).
- **Escalate:** nothing to the owner. Both findings can be fixed by the author without another security pass.

I changed nothing in the repo, `git status` is clean, and none of my processes is running. My two read-only scripts, `nested.py` and `jobs.py`, are in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-crit2-yddKhN/`. That folder has the earlier brief's name prefix because I created it with the old command.
