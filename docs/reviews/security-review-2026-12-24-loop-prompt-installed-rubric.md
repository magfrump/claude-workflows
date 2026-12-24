Commit: f70833eb

# Security Review — fix/loop-prompt-installed-rubric (confirming pass)

**Scope:** `git diff 4e7d61e5..HEAD`, whole branch at f70833eb, in `/workspace/.worktrees/wt-2026-12-24-loop-prompt-installed-rubric`
**Date:** 2026-12-24
**Based on:** the three-replicate fact-check results in shared2.md (0 Incorrect, 0 Stale); pass 1's rubric and security review

### Trust Boundary Map

```
B1 (moved):     [branch's skills/code-review/references/rubric.md] → [loop prompt line, build-loop.sh:2479]                → [loop's severity and row-closing decisions]
B2 (moved):     [branch's scripts/lite-review.py]                  → [drift-check step, pr-prep.md 3c / review-fix-loop.md] → [check of the loop's own fix commits]
B3 (unchanged): [branch's workflows/*.md]                          → [router skill, "handoff: ready" prompt line]          → [which steps the loop runs and when it stops]
B4 (unchanged): [branch's diff and .gitattributes]                 → [git diff in the installed lite-review.py]            → [text the drift model reads]
B5 (new):       [loop-written "Fix-commit drift check:" line]      → [rubric_parse, scripts/lib/rubric-check.sh]           → [gate's advisory rubric lines]
```

```
S1: branch's rubric.md, workflows, scripts — runtime-mutable — UNTRUSTED as rules or code that judge the branch; trusted as review subject
S2: installed payload under ~/.claude      — deploy-time     — trusted for rules and exec (links to root-owned /opt/claude-workflows; lite-review.py is not writable by this uid)
S3: --range value the loop types           — request-time    — passed as one argv element; UNTRUSTED for correctness (an honest slip can name the wrong range)
S4: branch's .gitattributes                — runtime-mutable — UNTRUSTED as a source of check logic (H1)
S5: rubric text the loop writes            — runtime-mutable — UNTRUSTED toward the parser
S6: transcripts read by the research script — runtime-mutable — UNTRUSTED for exec; read as text and JSON only
```

The diff moves two inputs that judge a branch (the rubric rules and the drift script) from the branch to the installed copy, as H1 asks. It adds no privilege, network access or enforcing parser. Nothing verifies which copy a loop read, which S1 (honest slips, not hostile loops) accepts.

### Findings

#### 1. A drift check over an empty range exits 0, so the new "not done" rule does not cover it

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:180-182`; `scripts/lite-review.py:303-306` (script unchanged by this branch)
**Boundary:** B2
**Move:** 3 (error path)
**Confidence:** High on the mechanism (executed); Low that it causes harm
**Legibility-target:** for-author

**Evidence:**

`workflows/review-fix-loop.md:180-182` (sentence starts mid-line 180)
> When there is no installed script, or it
> exits non-zero, say so in the rubric under its `**Scope:**` line
> (`Fix-commit drift check: not done, <reason>`) and go on to the full pass.

`scripts/lite-review.py:305`
> `        print("lite-review: empty diff, nothing to review")`

With the range `HEAD..HEAD`, the installed script printed that line and exited 0. An honest slip gets there: running the check before the fix batch is committed, or naming HEAD as the last review commit. The check then read nothing, and the text calls for no rubric line. The script does say so on screen, and the full pass still follows, so H2's rule for a cost-saving pre-step holds. That is why this names no violated security property and stays Informational.

**Recommendation:** Optional, not worth another pass: when this text is next opened, add "or reports an empty diff".

#### 2. Coverage note: the rule that picks the installed drift script is itself read from the branch's workflow

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:177-178`, `workflows/pr-prep.md:233`, `skills/pr-prep/SKILL.md:20-21`
**Boundary:** B3, onto B2
**Move:** 1 (trace the trust boundaries)
**Confidence:** High on the path; Low on harm
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**

`workflows/review-fix-loop.md:177-178` (excerpt; line 178 continues)
> **Which copy runs.** The installed script, in claude-workflows too: a branch must not change
> the check that reads its own fixes.

`skills/pr-prep/SKILL.md:20-21`
> `~/.claude/workflows/pr-prep.md`, or this repo's own file when working inside
> claude-workflows. Never follow a same-named file that belongs to another project.

This is part of acknowledged amber A4, not a new row. The rubric rule is anchored in the prompt, which the gate prints. The drift-script rule is anchored only in the two workflow files, which a loop here may read from its own branch. A4's row names the exit conditions and rubric links; the research doc's "its own review steps" covers this case too.

I checked A4's reasoning and it holds:
- The gap is older than this branch.
- Criterion 5 excludes the routers.
- The revisit trigger is concrete.
- The gate and the owner's review still judge the result.

**Recommendation:** Nothing on this branch. The follow-up brief should list the drift-check step beside the exit conditions.

#### 3. Coverage note: pass 1's security findings at f70833eb

**Severity:** Informational
**Location:** `test/scripts/build-loop-dispatch.bats:115-118`, `workflows/review-fix-loop.md:180-182`, `scripts/lite-review.py:303`
**Boundary:** B1, B2, B4
**Move:** 11 (enumerate bypasses)
**Confidence:** High (executed, except where noted)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**

`test/scripts/build-loop-dispatch.bats:116` and `:118`
> `    run grep -oE '[^ ("]*skills/[a-z0-9-]+/[^ )"]*' <<<"$p"`
> `    ! grep -vE '^~/\.claude/skills/' <<<"$output" || { echo "not the installed path"; return 1; }`

- **Test pattern (pass 1 finding 2): fixed.** It now refuses `skills/…`, `./skills/…`, `../skills/…`, an absolute worktree path and a backticked path. Four spellings still get past it: `skills/code-review` with no trailing slash, `skills//…`, any `workflows/…` path, and `~/.claude/skills/../…`. The first two are already in the fact-check results. This is a regression test, not a runtime control, and the wording pins beside it hold the current sentence.
- **Script that ran and failed (pass 1 finding 4): fixed.** The text now covers a non-zero exit. The empty range in finding 1 is what remains.
- **Git attributes (pass 1 finding 3): unchanged and disclosed.** `.gitattributes` still holds only `text=auto eol=lf` and `linguist-generated` (read, not run), so it hides nothing. Deliberately planted attributes are out of scope (constraints S1).
- **"No installed copy" section missing from the installed release (pass 1 finding 5): unchanged.** The prompt still carries the essential rule itself.

**Recommendation:** None.

## Untested bypass candidates

- A prompt line that names a worktree rules file in words, with no path. The test cannot see it, and I did not trace whether a loop would follow it.
- A loop that opens the branch's `rubric.md` through a relative link in the branch's `review-fix-loop.md`. This needs a live loop run; it is part of A4.

### Endorsement Claims

- **Claim:** The installed `lite-review.py` exits non-zero on the failed calls I tried.
  **Location:** `scripts/lite-review.py:245-330` (byte-identical to the installed copy)
  **Evidence:** executed
  **Verified:** With a stub `claude`, an `is_error` envelope and non-JSON output each exited 1, and a reply with no FINDINGS exited 2. A bad git range exited 1.
  **Not verified:** a timeout, an oversized diff and a list envelope with no result element.
  **route: code-fact-check**

- **Claim:** Adding a `Skill file:` line and a `Fix-commit drift check:` line under Scope leaves `rubric_parse`'s output unchanged for this branch's rubric.
  **Location:** `skills/code-review/references/rubric.md:61-66`, `scripts/lib/rubric-check.sh` (`rubric_parse`)
  **Evidence:** executed
  **Verified:** I parsed this branch's rubric with and without the two lines; the outputs were byte-identical.
  **Not verified:** a `<reason>` that spans lines or contains a code fence or table row.
  **route: code-fact-check**

- **Claim:** The new prompt sentences appear on both `--start` and `--prompt`, and the new test for them passes.
  **Location:** `scripts/build-loop.sh:2479`, `test/scripts/build-loop-dispatch.bats:104-120`
  **Evidence:** executed
  **Verified:** That one test passed when run alone. In `review-fix-discipline.bats` and `subagent-context-delivery.bats`, the output I kept (the last lines of each run) was all passes.
  **Not verified:** the other tests in `build-loop-dispatch.bats`, and the earlier lines of the other two files' output.
  **route: code-fact-check**

- **Claim:** The added prompt text introduces no new shell expansion in the unquoted heredoc.
  **Location:** `scripts/build-loop.sh:2479`
  **Evidence:** read-static
  **Verified:** The added sentences hold no `$`, backtick or backslash, and `~` is not expanded in a heredoc.
  **Not verified:** the values of variables already in the heredoc, which this diff leaves alone.

### Primitive sweep

Primitive: process exec (the drift-check script)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `workflows/pr-prep.md:230` (step 3c command) | S2 script, S3 range | installed path | cleared: root-owned copy |
| `workflows/review-fix-loop.md:133` | S2 script, S3 range | installed path | finding 1 (empty range) |
| `workflows/review-fix-loop.md:178-180` (checkout's script, as a test) | S1 | "it never replaces the installed run" | cleared: a deliberate test of the branch's own code |
| `scripts/lite-review.py:303` `git diff` | S3, S4 | argv list, no shell | finding 3 (attributes, disclosed) |
| `scripts/lite-review.py:245` `claude -p` | diff text on stdin | `--tools ""`, `--strict-mcp-config`, empty cwd | cleared: unchanged by this branch |

Primitive: file read and deserialization (the research doc's count script)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| research doc, `open(f, errors="replace")` | S6 | glob under `~/.claude/projects` | cleared: read only; prints counts, start times and paths, not transcript text |
| research doc, `json.loads(line)` | S6 | `except ValueError` | cleared: JSON only, no code execution |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | An empty-range drift check exits 0 and gets no "not done" line | Informational | B2 | `workflows/review-fix-loop.md:180` | High (mechanism) |
| 2 | The installed-script rule is read from the branch's workflow (part of A4) | Informational | B3, B2 | `workflows/review-fix-loop.md:177` | High (path) |
| 3 | Status of pass 1's security findings | Informational | B1, B2, B4 | `test/scripts/build-loop-dispatch.bats:116` | High |

### Overall Assessment

The change improves H1 compliance: the closing and severity rules, and the script that reads a loop's own fixes, now come from a copy the branch cannot edit, and a missing copy must be declared. I found nothing at Low or above. The most important thing left is A4, which is older than this branch and correctly deferred; its follow-up brief should name the drift-check step as well. No findings above Informational within the code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note

- **Success criterion:** a critique in the security-reviewer skill's format whose findings each quote verbatim evidence with path:line.
- **Answered:** the whole branch diff at f70833eb, pass 1's security findings, and A4's reasoning, which holds.
- **Out of scope:** hostile loops or branches (S1); the router skills (criterion 5); performance and API naming; the review records under `docs/reviews/`, apart from pass 1's rubric and the findings part of its security review.
- **Escalate:** nothing halts the review. For the cycle: add the drift-check step to the A4 follow-up brief. The worktree also has uncommitted changes that are not mine: a modified `docs/reviews/code-fact-check-report-2026-12-24-loop-prompt-installed-rubric.md` and three untracked replicate reports (`code-fact-check-report-r1`, `-r2` and `-r3`, same date and slug).
