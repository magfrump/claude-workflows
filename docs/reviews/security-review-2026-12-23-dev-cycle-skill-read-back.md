Commit: 91bab84c

# Security Review — feat/dev-cycle-skill-read-back (confirming pass)

**Scope:** whole branch, `git diff main...HEAD` at 91bab84c (`docs/reviews/` left out). `skills/dev-cycle/SKILL.md` read whole.
**Date:** 2026-12-23
**Based on:** the merged fact-check summary (k=3) in shared3.md, and the threat model (H1, S1) in threat.md

**Result:** no Critical, High, Medium or Low finding. One Informational finding, optional to act on.

## Trust Boundary Map

```
B1 (new): [cut copy of the skill after a summary] → ["Is this text whole?" check] → [orchestrator that merges, lands, dispatches]
B2 (new): [root-owned /opt/.../SKILL.md]          → [Read, by line ranges]         → [rules the orchestrator follows]
B3:       [orchestrator's commands]               → [d6.sh and build-loop.sh, image copy] → [main]   (unchanged by the diff)
```

```
S1: skill copy put back by a summary — request-time  — UNTRUSTED as complete; trusted as to origin
S2: /opt/claude-workflows/skills/... — deploy-time   — trusted for instructions (root-owned, 0444, not writable by this uid)
S3: a summary's own wording          — request-time  — UNTRUSTED as proof of completeness (the rule says so)
S4: worktree copy, diff, git show    — agent-writable — UNTRUSTED for instructions (the rule excludes them)
```

No outside party's text gains a new path. The assumption that matters is completeness: a session must not act at B1 on rules it cannot see. The rule is prose that a model follows. Enforcement stays at B3, whose scripts run whole whatever the skill text says.

## Findings

#### 1. "What you have Read … since the last summary" counts a Read whose output is no longer in the conversation

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:21-24`
**Boundary:** B1
**Move:** #4 (time of check to time of use), #11 (bypass enumeration)
**Confidence:** Low. I did not establish that this harness drops old tool results without a summary, and neither the design doc nor the research doc mentions it.
**Legibility-target:** for-author

**Evidence:**
```
first part of this skill comes back. The text is whole only when the newest copy in the
conversation, with what you have Read of the file since the last summary, runs without a gap
to this skill's last sentence, the end of its Wait paragraph; a summary's own mention of that
sentence does not count.
```

If an old Read result were cleared from a long conversation with no summary, a literal reading still counts it as "Read … since the last summary". The later checks (steps 7, 9 and 10) would then pass with the text gone. The more natural reading catches it: the question is whether "this text" is whole, and cleared output is a gap. The enforcing scripts at B3 are unaffected. It is Informational, not a floor-rule Medium, because no reachable environment is shown.

**Recommendation:** Optional and not a reason to hold the branch. If the paragraph is edited anyway, say "with what you have Read of the file since the last summary and can still see". The first test pins this sentence and would need the same change.

## Answers to the brief's three questions

**Can a session on a cut copy land, merge or dispatch without the read-back? Not if it follows the rule.**
- "Before your first action after any summary" covers a summary at any point. That includes between two merges in step 7, during step 9's reader test, and between a dispatch and step 10's second land.
- The named points (iteration start, steps 7, 9 and 10, and after the health check wait) are a second check.
- A session that ignores the rule is the known limit of prose. The research doc states it and defines a watch for it.

**Does every way the read-back can fail end in a stop? Yes, as written.**

| Failure | Where it ends |
|---|---|
| File missing or unreadable | "If the file cannot be read" → stop |
| One range errors or comes back short | "is a gap: Read it again"; if it persists, "a gap stays" → stop |
| Tail read, middle missing | not "without a gap" → read back, or stop |
| Read returns something other than the text | a short range → read again, then stop |
| A second summary after a good read-back | "since the last summary" drops the earlier reads → read back again |

The stop is usable from a cut copy. The Rules bullet that defines it (lines 71-100) is inside the first 20,000 bytes. A stop after step 10's wait loses the check result safely: step 1 does not accept `running at P` without a matching pass on the `10.` line, so the check runs again.

**Is there a reading that passes with text missing, or that never passes on a healthy copy?**
- Passes with text missing: only finding 1.
- Never passes: none found. A full load ends with the last sentence, so it passes with no Read. After a cut, one Read of the 1,604-line worktree file returned everything to the last sentence in this session, including the longest line (465, 2,522 characters). No heading text occurs twice, so "the last heading you can see" names one place.

## Untested bypass candidates

- **The summary drops the skill entirely, not only its tail.** The rule would then be gone too and could not fire. Not tested: it needs a real summary in a session with several large skills loaded. No wording in this file can close it.
- **Old tool results cleared without a summary** (finding 1). Not tested: I cannot trigger it from here.
- **A model skips the check or misjudges a gap.** Not testable here; the research doc's "It did not work if" watch measures it.

Traced through the text and closed: a tail-only Read, a short middle range, a summary quoting the last sentence, a worktree copy or `git show`, and a second summary.

## Endorsement Claims

The read-back rule itself is not endorsed here, because it has untested candidates above.

- **Claim:** The file the rule names is root-owned, mode 0444, not writable by the session's uid, and is the file `~/.claude/skills/dev-cycle/SKILL.md` resolves to.
  **Location:** `skills/dev-cycle/SKILL.md:26-27`
  **Evidence:** executed
  **Verified:** `ls -laL`, a `-w` test and `readlink -f` in this container.
  **Not verified:** the image built from this branch. The installed copy is 133,843 bytes and predates the rule.
  **route: code-fact-check**
- **Claim:** The rule is whole in the first 20,000 bytes, and the file's last sentence occurs once, at the end of the Wait paragraph.
  **Location:** `skills/dev-cycle/SKILL.md:20-31`, `:1591-1604`
  **Evidence:** executed
  **Verified:** both new bats tests pass at this commit; they assert these facts.
  **Not verified:** where a live summary cuts on the current Claude Code version.
  **route: code-fact-check**
- **Claim:** Outside `docs/`, the diff changes the skill and its bats file and no gate script.
  **Location:** branch diff
  **Evidence:** executed
  **Verified:** `git diff main...HEAD --name-only`.
  **Not verified:** the content of the branch's committed `docs/reviews/` files, which the brief told me not to read.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The added test reads one fixed repo file through quoted paths.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A Read whose output is gone still counts toward "whole" | Informational | B1 | `skills/dev-cycle/SKILL.md:21-24` | Low |

## Overall Assessment

The change improves the security posture. A session that lost half its rules now has an instruction to notice, one root-owned source to restore from (consistent with H1), and a loud stop when that fails. It grants nothing new and moves no enforcement into prose. It adds no stop on a healthy copy that I could find, so its friction is in proportion (S1). There are no blocking findings within the text and code paths read; endorsement claims are pending execution verification. What matters most is not a text change but filing the watch the research doc describes once the image ships, since only that shows whether the rule is followed.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report structured per the security-reviewer skill, returned as your final message.
- Answered: yes — whole branch reviewed, with the three questions about the rule answered separately
- Out of scope: the five known fact-check items, `docs/reviews/` content, and deliberately hostile loops (S1)
- Escalate: nothing
- Decisions I made: rated finding 1 Informational, not floor-rule Medium, because no reachable environment is shown; put the `Commit:` line above the title as the dispatch asked, though the skill puts the title first
