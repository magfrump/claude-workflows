Commit: b0306366

# Security Review — fix/loop-prompt-installed-rubric

**Scope:** `git diff 4e7d61e5..HEAD`, whole branch (8 files), in `/workspace/.worktrees/wt-2026-12-24-loop-prompt-installed-rubric`
**Date:** 2026-12-24
**Based on:** the pass 1 fact-check summary in shared.md (0 Incorrect, 0 Stale, 3 Mostly Accurate)

### Trust Boundary Map

```
B1 (moved):     [branch's skills/code-review/references/rubric.md] → [loop prompt line, build-loop.sh:2479]        → [loop's severity and row-closing decisions]
B2 (moved):     [branch's scripts/lite-review.py]                  → [workflow text, drift check step]             → [verdict on the loop's own fix commits]
B3 (unchanged): [branch's workflows/*.md]                          → [router skill, "handoff: ready" prompt line]  → [loop's exit decision]
B4 (unchanged): [branch's diff, .gitattributes, git config]        → [git diff in installed lite-review.py]        → [text the drift model reads]
```

```
S1: branch's rubric.md, workflows, scripts      — runtime-mutable (the loop edits them) — UNTRUSTED as rules or code that judge the branch; trusted as review subject
S2: installed payload under ~/.claude            — deploy-time — trusted for rules and exec. In this container it links to /opt/claude-workflows, root-owned; a write test on rubric.md failed for this uid
S3: heredoc values ($a, $DIR, $MAIN_SHA, …)      — request-time — not changed by the diff; printed as text by cat
S4: branch's .gitattributes / checkout git config — runtime-mutable — UNTRUSTED as a source of check logic (H1)
```

The diff moves two inputs (the rubric rules and the drift script) from the branch to the installed copy, as H1 asks. It adds no parser, privilege or network access. It assumes the loop obeys the prompt text; nothing verifies which copy was read. S1 (honest slips) accepts that.

### Findings

#### 1. The loop's exit rules, and the rubric links beside them, still resolve to the branch's copy

**Severity:** Medium
**Location:** `scripts/build-loop.sh:2489`; also `workflows/review-fix-loop.md:67`, `skills/pr-prep/SKILL.md:19-21`
**Boundary:** B3 (and B1 through the links)
**Move:** 1 (trace trust boundaries), 5 (invert the control)
**Confidence:** Medium. The path is certain. Harm needs a branch that edits these workflows and a loop that follows its own edit.
**Legibility-target:** for-author

**Evidence:**

`scripts/build-loop.sh:2489`
> - "handoff: ready", once the review-fix loop has ended on one of the exit conditions in workflows/review-fix-loop.md and your final change sets your brief's Status line from open to done;

(excerpt; the line continues)

`skills/pr-prep/SKILL.md:20-21`
> `~/.claude/workflows/pr-prep.md`, or this repo's own file when working inside
> claude-workflows. Never follow a same-named file that belongs to another project.

`workflows/review-fix-loop.md:67` (excerpt)
> none is open (the [status words](../skills/code-review/references/rubric.md#status-words) say what closes a row)

The prompt now says which rubric to use, but the exit conditions also decide when a loop may call its own work reviewed. They are named by a path that resolves in the worktree. From that branch file, the relative "status words" link leads to the branch's `rubric.md`, the copy the new line forbids. An honest slip is enough: a loop whose brief edits an exit condition can end under its unreviewed wording, with no `Skill file:`-style line to show it. The author's count is that 9 of 125 build-loop merges changed one of the two workflows.

This is pre-existing. The research doc discloses it (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:55` and `:60`), and the brief's criterion 5 excludes the router skills. The new prompt line reduces the B1 part. Policy is `review`, so the owner still judges this branch.

**Recommendation:** Do not widen this branch. File the follow-up brief the research doc proposes, for build loops only, and cite that as the row's closure. It should cover line 2489 and the routers together, because changing one alone leaves the loop with two sources.

#### 2. The prompt test's comment promises more than its pattern refuses

**Severity:** Low
**Location:** `test/scripts/build-loop-dispatch.bats:115-116`
**Boundary:** B1
**Move:** 11 (enumerate bypasses)
**Confidence:** High (executed)
**Legibility-target:** for-author

**Evidence:**
> `    # Every path to a skill's file in the prompt is the installed one, none relative to the worktree.`
> `    run grep -oE '(^|[^/])skills/[a-z-]+/[A-Za-z/.-]+' <<<"$p"`

I ran the pattern on six forms. It refuses bare `skills/code-review/…`. It passes `./skills/…`, `../skills/…` and `$DIR/skills/…`, all of which would name a worktree copy, and any `workflows/…` path. This confirms fact-check claims 9 and 16. The exact-wording pins in the same test still catch a change to the current sentence, so the gap is only a second, differently spelled path added later. It is a regression test, not a runtime control, so no security property is broken today.

**Recommendation:** Either match every `skills/…` path and refuse any not preceded by `~/.claude/`, or narrow the comment and research doc line 71 to "bare `skills/` path".

#### 3. The installed drift script still takes its view of the diff from the branch's git attributes

**Severity:** Informational
**Location:** `scripts/lite-review.py:302` (`main`; file unchanged by this diff); the claim is at `workflows/review-fix-loop.md:177-178`
**Boundary:** B4
**Move:** 2 (implicit assumption), 12 (primitive sweep)
**Confidence:** High on the mechanism (executed); not reachable with today's attributes
**Legibility-target:** for-author

**Evidence:**

`workflows/review-fix-loop.md:177-178`
> **Which copy runs.** The installed script, in claude-workflows too: a branch must not change
> the check that reads its own fixes.

`scripts/lite-review.py`, `main`
> `    diff = sh(["git", "diff", args.rev_range], cwd=args.repo)`

The call has no `--text`, `--no-ext-diff` or `--no-textconv`. In a scratch repo, a commit adding `*.md -diff` to `.gitattributes` reduced a changed Markdown file to "Binary files a/a.md and b/a.md differ", so the model would never see that prose. The repo's current `.gitattributes` sets only `text=auto eol=lf` and `linguist-generated`, so nothing is hidden now. The full pass follows this check in any case. Deliberately planted attributes are out of scope (constraints S1); what remains is a future honest attributes change.

**Recommendation:** Nothing on this branch. If the script is next opened for other work, add `--text --no-ext-diff --no-textconv`.

#### 4. The drift-check text covers a missing script but not one that ran and failed

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:180-182`
**Boundary:** B2
**Move:** 3 (error path)
**Confidence:** High on the text; Low that it causes a silent skip
**Legibility-target:** for-author

**Evidence** (sentence starts mid-line 180):
> With no installed script, skip the check, say
> so in the rubric under its `**Scope:**` line (`Drift check: not run, no installed lite-review.py`),
> and go on to the full pass.

The script itself fails loudly. With a stub `claude` that exits 1, the installed copy printed "claude output was not JSON (exit 1)" and exited 1. By reading, it also exits non-zero on an oversized diff, a bad envelope or a parse failure. The text gives no rubric line for those cases, so a check that did not complete could go unrecorded. The full pass still follows, which meets H2's rule for a cost-saving pre-step.

**Recommendation:** Optional: word it as "with no installed script, or when it exits non-zero", with the reason in the same line.

#### 5. Coverage note: the pointer to "No installed copy" depends on the next release

**Severity:** Informational
**Location:** `scripts/build-loop.sh:2479`
**Boundary:** B1
**Move:** 3 (error path)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence** (excerpt):
> If it does not exist, follow the code-review skill's "No installed copy" rule and put the "Skill file: ..." line it gives in your rubric; never use another copy without that line.

The skill installed here has no such section; a grep finds it only in the branch's `SKILL.md:50`. The clause fires only when the installed `rubric.md` is absent, and it exists here with both sections the prompt relies on ("Status words", "Unified Severity Mapping"). The prompt also carries the essential rule itself ("never use another copy without that line"), so a missing section does not make the fallback silent. No action.

## Untested bypass candidates

- **Loop obedience:** a loop that reads its worktree's `rubric.md` despite the prompt. Not tested: it needs a live loop. The research doc's one-month check is the planned detector.
- **Context compaction:** the prompt line lost from a long run's context while the branch's workflow links remain. Not tested, same reason.
- **`~` in a tool path:** a file tool that does not expand `~` could make the loop report the installed file as missing. That would fail loudly, through the `Skill file:` line. Not tested.

The phrase check at `test/skills/review-fix-discipline.bats:155` was tested. It refuses both old wordings. It passes two rewordings: "in claude-workflows, run `scripts/lite-review.py`" and "in claude-workflows itself, use `./scripts/lite-review.py`". The positive pins in the same test are the stronger guard, so I file no separate finding.

### Endorsement Claims

- **Claim:** In this container, the installed rubric reference is not writable by the uid a build loop runs as.
  **Location:** `scripts/build-loop.sh:2479` (the path it names)
  **Evidence:** executed
  **Verified:** `test -w` on `/opt/claude-workflows/skills/code-review/references/rubric.md` failed; `/opt/claude-workflows` and the `references` directory are root-owned, mode `dr-xr-xr-x`.
  **Not verified:** the `~/.claude/skills` link is owned by `node`, so it can be repointed (deliberate repointing is out of scope, S1). Host installs were not checked.
  **route: code-fact-check**
- **Claim:** The new prompt sentences add no shell expansion to the unquoted heredoc in `loop_prompt`.
  **Location:** `scripts/build-loop.sh:2479`
  **Evidence:** read-static
  **Verified:** I read the whole function; the changed line contains no `$`, backtick or backslash.
  **Not verified:** the rendered output of `--start` and `--prompt`; I did not run the bats files.
- **Claim:** The installed and branch copies of `lite-review.py` are byte-identical, so this branch does not change which drift-check code runs today.
  **Location:** `workflows/review-fix-loop.md:177-182`
  **Evidence:** executed
  **Verified:** `cmp` reported no difference.
  **Not verified:** the copy in the next release payload.

### Primitive sweep

```
Primitive: process exec of the drift script, as directed by the changed texts
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| workflows/pr-prep.md, step 3c command block | S2 | installed path | cleared — installed copy |
| workflows/review-fix-loop.md, drift check command | S2 | installed path | cleared — installed copy |
| workflows/review-fix-loop.md:178-180, checkout script "as a test" | S1 | recorded as a test; "never replaces the installed run" | cleared — the loop already runs branch code in its tests |
```

```
Primitive: git diff inside the drift script
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| scripts/lite-review.py, main | S4 | none (no --text / --no-ext-diff / --no-textconv) | Finding 3 |
```

The research doc's Python snippet opens the user's own transcripts and prints counts, timestamps, categories and file paths, not transcript contents. It has no exec or network call.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Exit rules and their rubric links still resolve to the branch's copy | Medium | B3, B1 | `scripts/build-loop.sh:2489` | Medium |
| 2 | Prompt test's comment promises more than its pattern refuses | Low | B1 | `test/scripts/build-loop-dispatch.bats:115-116` | High |
| 3 | Installed drift script honours the branch's git attributes | Informational | B4 | `scripts/lite-review.py:302` | High |
| 4 | Drift-check text omits the "ran and failed" case | Informational | B2 | `workflows/review-fix-loop.md:180-182` | High / Low |
| 5 | "No installed copy" pointer resolves only after the next release | Informational | B1 | `scripts/build-loop.sh:2479` | High |

### Overall Assessment

The change improves the security posture: two inputs that judge a branch now come from a copy the branch cannot edit, and a missing copy is reported rather than silently replaced. I found no regression introduced by the diff, and no escalation pattern matched. The most important item is Finding 1, the same H1 gap one file over. It is pre-existing, disclosed and outside the brief, so it needs a filed follow-up, not a wider branch. Finding 2 is a small in-place fix. Beyond these findings: no findings within the code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note

- **Success criterion:** a critique in the security-reviewer skill's format whose findings each quote verbatim evidence with path:line.
- **Answered:** yes. There are five findings (one Medium, one Low, three Informational), each with quoted evidence and a location. I executed the two test patterns, the git-attributes case, the failing-`claude` case and the write test on the installed copy.
- **Out of scope:** hostile loops or planted git config (S1), the router skills (brief criterion 5), and running the bats suites.
- **Escalate:** nothing needs a halt. For the orchestrator: Finding 1 needs a tracked follow-up reference to close its row. The research doc offers one under "To file, if wanted", but I did not check whether a brief has been filed.
