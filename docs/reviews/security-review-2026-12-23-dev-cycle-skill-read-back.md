Commit: 26e12c37

# Security Review — feat/dev-cycle-skill-read-back

**Scope:** whole branch diff, main...26e12c37 (`skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, one research doc)
**Date:** 2026-12-23
**Based on:** the fact-check summary (`fcsum.md`, k=1) and the threat-model lines H1 and S1 from main (`threat.md`)

**Result:** one Medium finding, fixable with one clause. The read-back source follows H1. No HALT pattern matched.

### Trust Boundary Map

```
B1 (new): [cut or partial skill text in the conversation] → [is the last sentence in sight?]   → [orchestrator merges, lands, dispatches]
B2 (new): [root-owned /opt/.../dev-cycle/SKILL.md]        → [Read as ranges, same check]       → [rules the orchestrator acts on]
B3:       [worktree copy, diff, git show, summary prose]  → ["Only that file counts" exclusion] → [must not reach the rules]
```

```
S1: skill copy left after a summary  — runtime-mutable — trusted as to origin; UNTRUSTED as to completeness
S2: /opt image copy                  — deploy-time     — trusted as a source of rules (root-owned, read-only to uid 1000)
S3: worktree copy, diff, git show    — runtime-mutable — UNTRUSTED as a source of rules (agent-writable; H1)
S4: summary prose                    — runtime-mutable — UNTRUSTED as proof of completeness
S5: Read results since the summary   — request-time    — trusted as to content when from S2; UNTRUSTED as to completeness
```

The rule turns one observation, the last sentence, into "I have all my rules", and the orchestrator then merges on that basis. Origin is handled well. Completeness is where the assumption is weak.

### Findings

#### 1. A read-back with a hole in the middle passes the check

**Severity:** Medium (the skill's floor rule: a concrete, reachable mechanism)
**Location:** `skills/dev-cycle/SKILL.md:24-30`
**Boundary:** B1, B2
**Move:** #11 (bypasses for every guardrail), #3 (error path)
**Confidence:** Medium. The gap in the text is certain. How often a read comes back short was not measured.
**Legibility-target:** the orchestrator session that follows the rule, and the owner reading the merge entry

**Evidence (verbatim):**
> Look in the newest copy in the conversation, or in what you have Read since the last summary; a summary's own mention of it does not count.

> as line ranges with no gap between them, all in one message, and check that the last sentence came.

> If the file cannot be read, or the last sentence did not come, that is a stop

"No gap" is an instruction, but the only things checked are that the file is readable and that the tail arrived. Two honest slips pass:

- **A short range.** The ranges go out together. One before the last errors on size or returns only its first page, while the final range succeeds. The last sentence came and the file was readable, so neither stop condition fires. The Read tool's own description says a longer file "comes as its first page, or as an error that says how to read it".
- **An earlier tail-only Read.** Someone reads just the Wait paragraph after a summary. At every later checkpoint the last sentence is in "what you have Read since the last summary", so the read-back is never triggered.

In both cases the missing part can be step 7 (collect and merge) or step 9's land rules. The session acts without them and believes it is whole, which is the fault this branch exists to remove. This needs no hostile author, so S1 does not put it out of scope. `scripts/build-loop.sh` still applies its own merge refusals; what is lost is the rules held only in prose.

**Recommendation:** make completeness the thing checked, both when looking and after reading. For example: "The text is whole only if the copy and your Reads together run without a gap from the top to that sentence. A range that errored or came back short is a gap: read it again, and if it still does not come, that is a stop." Pin that clause in the first new test. The fact-check found the tests stay green when the "as line ranges ... check that the last sentence came" clause is removed.

### Untested bypass candidates

- **Session resumed after an image upgrade.** The conversation would hold the old release's first part and the read-back would supply the new release's tail. Not tested: it needs a real rebuild and resume. The tail would match the installed scripts, so I do not raise it as a finding.
- **A summary that quotes the last sentence.** The text excludes it ("a summary's own mention of it does not count"). Whether a model honours that cannot be tested here, and no test pins the clause.

Two other candidates were traced through the text:

- **The last sentence seen in the test file or a review report.** `Never poll for an answer.` also stands in `test/scripts/build-loop-orchestrator.bats` and in the untracked fact-check report. "Only that file counts" excludes both.
- **The rule satisfying itself.** It describes the sentence without quoting it, and a search found the sentence once in the skill.

### Do all failures stop?

| Failure | Stops? |
|---|---|
| File missing or unreadable | Yes, named in the rule |
| Tail did not arrive | Yes, named in the rule |
| Middle range errored or came back short | **No** (finding 1) |
| Stop before step 9's land | Yes. Nothing lands, and the next iteration starts from the same `Main at:` |
| Stop after step 10's wait | Yes. The earlier land stands and the check's result is not recorded |

What a stop does is defined in the Rules, inside the first 20,000 characters. Its worktree clean-up points to step 0.3, which a 60,000-character cut keeps and a 20,000-character cut loses (also in the fact-check). That could leave a worktree behind but permits no unsafe action, so it is not a finding.

### Endorsement Claims

- **Claim:** The file the rule names is owned by root and not writable by the session's uid.
  **Location:** `skills/dev-cycle/SKILL.md:26`
  **Evidence:** executed
  **Verified:** `ls -l` shows `-r--r--r-- root root` on the file and `dr-xr-xr-x root root` on `/opt/claude-workflows`, `skills/` and `dev-cycle/`; the session's uid is 1000.
  **Not verified:** the installer step that sets these modes in the next image.
  **route: code-fact-check**
- **Claim:** The rule names the image path directly, not the `~/.claude/skills` link, which is owned by `node`.
  **Location:** `skills/dev-cycle/SKILL.md:26`
  **Evidence:** executed
  **Verified:** `ls -ld` shows the link owned by `node`, pointing to `/opt/claude-workflows/skills`; the rule's text holds the absolute `/opt` path.
  **Not verified:** which path Claude Code itself uses when it puts the skill back after a summary.

### Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff adds prose and tests that read one fixed repo file.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A read-back with a hole in the middle passes the check | Medium | B1, B2 | `skills/dev-cycle/SKILL.md:24-30` | Medium |

### Overall Assessment

The change improves on main, where nothing tells a cut session to look. Its source choice follows H1: a root-owned file by absolute path, with worktree copies, diffs and `git show` excluded. The one thing to fix is that seeing the tail is treated as proof of the whole. That is a wording change plus one test assertion, not a design problem. Beyond finding 1, there are no findings within the text and code paths read; endorsement claims marked for routing are pending execution verification by code-fact-check. Whether a model follows the rule can only be shown by the watch the research doc describes.

## Goal-Alignment Note
- Success criterion (restated verbatim): a security critique structured per the security-reviewer skill, returned as your final message.
- Answered: yes — partial-copy bypass, H1 source and stop coverage each assessed
- Out of scope: hostile-author mechanisms (S1); the research doc's factual slips, already in the fact-check
- Escalate: nothing
- Decisions I made: rated finding 1 Medium under the floor rule, though the gate script limits the impact and Low was defensible
