Commit: 9bc367ce

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-loops-follow-installed-workflows (claude-workflows, branch fix/loops-follow-installed-workflows)
**Scope:** `git diff main...HEAD` (merge base 8e7cbff8) plus the two commit messages. Left out: the prose of the generated eval output, and the earlier-pass review files that shared.md excludes.
**Checked:** 2026-12-24 (runs at 2026-12-25 04:22–04:25 UTC)
**Total claims checked:** 28
**Summary:** 25 verified, 1 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

The hallucination pattern log was read. Only Claim 27 resembles an entry: a wrong count stated in a commit message.

**Provenance for "executed" claims.** S = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-loops-follow-installed-workflows/fc2-r1`.
- **E1, bats, 04:22:08–04:22Z.** `TMPDIR=$S timeout 100 bats -f PATTERN FILE`, cwd `$S/new` (`git archive HEAD`) and `$S/old` (`git archive main` with HEAD's three test files copied in). Exit 0 for all four cases in `new`, exit 1 for all four in `old`. Output: `$S/new.log`, `$S/old.log`.
- **E2, probes, 04:23:55Z.** `timeout 115 bash $S/probe.sh`, exit 0. The script changes to the worktree, then to copies under `$S`. Output: `$S/probe.out`.
- **E3, the research doc's own script, 04:22:44Z.** Extracted to `$S/check.py`, run as `timeout 110 python3 -I check.py`, cwd `$S`, exit 0. Output: `$S/counts.txt`. Its input is the live transcript folder, so the counts are true as of that time.
- **E4, the script's two regexes on three sample commands, 04:24:58Z.** `python3 -I $S/t.py`, exit 0. Output: `$S/t.out`.
- **E5, pr-prep step 1a's size command** (`git diff --numstat main...COMMIT -- <1a pathspec> | awk …`), cwd the worktree, at about 04:22Z. It printed `5f6bf457 73` and `9bc367ce 83`. The output was shown in the session and not saved to a file, and I did not record its exit code separately.

---

## Claim 1: "**FP-226** 2026-12-23 symptom:build-loops-briefed-their-reviewers-with-the-reviewed-worktrees-own-skill-files cause:boundary-too-wide fix:fix-the-path ref:…"

**Location:** `docs/failure-patterns.md:369`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the entry's form, number, vocabulary, ref and match with the draft; does not establish that the date meets the schema's meaning.
**Legibility-target:** for-orchestrator-synthesis

It equals the draft entry (`docs/working/research-2026-12-23-review-briefs-installed-skills.md:97`) with NNN filled in. FP-225 is main's last entry and FP-226 occurs once. Both categories are in the vocabulary tables (`:64`, `:97`). Caveat: the schema defines the date as "Date the pattern was recorded", and the entry was added on 2026-12-24. The first new override-log row already closes that as Won't-Fix.

**Evidence:** `docs/failure-patterns.md:64`, `docs/failure-patterns.md:97`, `docs/failure-patterns.md:369`, `docs/working/research-2026-12-23-review-briefs-installed-skills.md:95-97`

---

## Claim 2: "its date is the draft's, not the day it was recorded … The brief orders the entry as drafted, and its ref leads to the fault."

**Location:** `docs/reviews/override-log.md:1255`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row's facts; does not judge the disposition.
**Legibility-target:** for-orchestrator-synthesis

Brief criterion 6: "gets the entry drafted in … ("Draft entry"), under the next free number". The symptom field has no "workflow" in it.

**Evidence:** `docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md` (criterion 6), `docs/failure-patterns.md:369`

---

## Claim 3: "The build loop's prompt grows with each fix, 2.6 times its size of 2026-10-12"

**Location:** `docs/reviews/override-log.md:1256`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the size of the `loop_prompt` function's source; does not establish the size of a printed prompt with the constraints expanded, or that every single fix added text.
**Legibility-target:** for-orchestrator-synthesis

The function is 8,096 bytes at HEAD. On 2026-10-12 it was 3,115 bytes at the day's first commit (2.60 times) and 3,175 for most of the day (2.55 times). By words it is 1,345 against 503 or 513 (2.67 or 2.62 times).

**Evidence:** `scripts/build-loop.sh:2473`, `$S/probe.out` (E2, "prompt sizes")

---

## Claim 4: "The two now differ on purpose: a loop's workflow comes from the default branch's commit, never the checkout … the research doc suggests the same fallback for skill files."

**Location:** `docs/reviews/override-log.md:1257`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two rules' texts and the research doc's suggestion; does not establish which rule an agent obeys when both apply.
**Legibility-target:** for-orchestrator-synthesis

Skill rule: "and, in claude-workflows only, the checkout's" (`skills/code-review/SKILL.md:52`). Prompt: "never fall back to your worktree's copy: in claude-workflows, follow the default branch's" (`scripts/build-loop.sh:2480`).

**Evidence:** `skills/code-review/SKILL.md:50-57`, `scripts/build-loop.sh:2480`, `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:134`

---

## Claim 5: The two test rows: the prompt tests "pin whole sentences and repeat the `--start`/`--prompt` setup"; "`test/skills/workflow-routers.bats` holds the nine equal"

**Location:** `docs/reviews/override-log.md:1258-1259`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the which-copy clause of each router, and "Never follow a same-named file"; does not establish that the rest of each hand-off paragraph is equal (divergent-design's lead-in is worded differently, and "that belongs to another project" is not pinned).
**Legibility-target:** for-orchestrator-synthesis

On main's text the router test names all nine as offending (E1).

**Evidence:** `test/skills/workflow-routers.bats:104-129`, `test/scripts/build-loop-dispatch.bats:87-156`, `$S/old.log`

---

## Claim 6: The rows' pass and rubric labels ("api-consistency 6 of pass 1; rubric C8", "TD1 … C10", "TD2 … C11", "TD3 … C12", "TD4 … C13") and their severities

**Location:** `docs/reviews/override-log.md:1255-1259`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only the cross-references to the earlier pass; the rows' other facts are Claims 2 to 5.
**Legibility-target:** for-orchestrator-synthesis

The files that hold these IDs are the ones shared.md tells this reviewer not to read. The orchestrator can check them against the pass 1 rubric (paraphrased — no quote available because the sources are excluded from this review).

**Evidence:** `docs/reviews/override-log.md:1255-1259`

---

## Claim 7: "[the prompt] sends a loop to `research-plan-implement`, `pr-prep` and divergent design by name, and its `handoff: ready` line named `workflows/review-fix-loop.md` by a relative path. The prompt has a loop start every command in its worktree, so that path is the branch's file."

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the prompt text before and after the change; does not establish which file any past loop opened.
**Legibility-target:** for-orchestrator-synthesis

Main's ready line has "exit conditions in workflows/review-fix-loop.md". The prompt says "start every command with "cd $DIR &&"" (`scripts/build-loop.sh:2477`).

**Evidence:** `scripts/build-loop.sh:2477`, `scripts/build-loop.sh:2481`, `scripts/build-loop.sh:2492`

---

## Claim 8: "Nine router skills each say … `review-fix-loop` has no router: `pr-prep.md` links it."

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:11`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count, the old wording and the opt-out; does not cover skills that are not routers.
**Legibility-target:** for-orchestrator-synthesis

Nine skills carry "(router)" in their title and the same nine carry the new clause. The workflow's frontmatter has `router: "none — runs only inside pr-prep step 3…"`.

**Evidence:** `skills/pr-prep/SKILL.md:19-21`, `workflows/pr-prep.md:173`, `workflows/review-fix-loop.md:1-6`

---

## Claim 9: "Workflow files link each other, and skill, guide and pattern files, by relative path. From an installed file those links lead to installed files."

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:12`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers links to workflows, skills, guides and patterns, the kinds the sentence and the prompt name; does not establish anything for `docs/` links.
**Legibility-target:** for-orchestrator-synthesis

Every `../skills`, `../guides` and `../patterns` target exists under the installed tree, both through the symlink and as a textual path. Caveat: five links go to `../docs/…` (`docs/decisions/log.md` three times, record 007, one self-eval) and have no installed file. Neither this sentence nor the prompt line mentions them (paraphrased — no quote available because this comes from resolving the links across all installed workflow files).

**Evidence:** `workflows/pr-prep.md:9-20`, `scripts/build-loop.sh:2480`

---

## Claim 10: "`skills/code-review/SKILL.md` … has the "No installed copy" rule … In claude-workflows it can end at the checkout's copy."

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rule's text; does not establish how often the last fallback is reached.
**Legibility-target:** for-orchestrator-synthesis

"take the first that exists of … and, in claude-workflows only, the checkout's."

**Evidence:** `skills/code-review/SKILL.md:50-57`

---

## Claim 11: The count table (review-fix-loop 104/19, pr-prep 98/11, research-plan-implement 74/8, divergent-design 40/3), "over 30 days of build-loop transcripts"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:17-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the script counts as of 2026-12-25 04:22Z; does not establish which copy a loop followed (the doc says so), nor reads the script cannot see, such as `git show`.
**Legibility-target:** for-orchestrator-synthesis

The rerun gave all eight numbers exactly. The script also printed two rows the table leaves out without saying so: `parallel-worktrees.md` 2 and `branch-strategy.md` 1, both checkout.

**Evidence:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:19-26`, `$S/counts.txt` (E3)

---

## Claim 12: Invariants: the review line stays directly under the line naming the review-fix loop; each router names its installed path, keeps "Never follow a same-named file" on one line, and stays a stub

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:30-31`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the named tests assert and the present text; does not report a run of the review-line or stub cases.
**Legibility-target:** for-orchestrator-synthesis

The review-line test uses `grep -A 1 … | tail -n 1` (`build-loop-dispatch.bats:94`). The router test greps the unfolded body for "Never follow a same-named file", so the phrase must sit on one line. `MAX_BODY_LINES=45` limits the stub.

**Evidence:** `test/scripts/build-loop-dispatch.bats:93-94`, `test/skills/workflow-routers.bats:25`, `test/skills/workflow-routers.bats:104-129`

---

## Claim 13: "The merge gate's checks do not change. The new `Workflow file:` line changes nothing `scripts/lib/rubric-check.sh` prints: a rubric with and without it parses the same."

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `rubric_parse` on the example rubric, with the line directly under Scope; does not cover the line placed inside a table, or `rubric_lines` run end to end.
**Legibility-target:** for-orchestrator-synthesis

`rubric_parse` returned 0 on both files and the outputs were byte-identical. In `scripts/build-loop.sh` the diff touches only the prompt text and its comment.

**Evidence:** `scripts/lib/rubric-check.sh:99`, `test/skills/code-review/rubric-current-format.md`, `$S/probe.out` (E2, "rubric parse")

---

## Claim 14: Gotchas: the new line reaches loops when the copy of `build-loop.sh` the cycle runs has it; constraint H1 "asks for" following the last release's steps

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:42-43`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the prompt is printed and H1's text; does not establish which copy of the script the cycle runs.
**Legibility-target:** for-orchestrator-synthesis

H1: "Code that gates, reviews or bounds a change runs from a copy that change cannot edit".

**Evidence:** `docs/constraints.md:3`, `scripts/build-loop.sh:2296`, `scripts/build-loop.sh:2473`

---

## Claim 15: Choices: "the second line of a loop's prompt calls it "the build loop for" its brief … nothing else in the routers changes"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:47-49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the prompt's second line and the router diffs; does not establish that a loop applies the exception in practice, or that a subagent forked with the loop's own context lacks the prompt.
**Legibility-target:** for-orchestrator-synthesis

Line two of the heredoc is "You are the build loop for $a (dispatch …". The router diffs are that clause plus rewrapping.

**Evidence:** `scripts/build-loop.sh:2476-2477`, `skills/divergent-design/SKILL.md:39-45`

---

## Claim 16: "in claude-workflows the loop follows the default branch's copy at the commit it was dispatched from, which its branch cannot change, and says so. Anywhere else, or with no such file, it stops"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:50` (repeated in commit 9bc367ce's message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the prompt's rule and where the commit comes from; does not establish loop behaviour, or that this is the commit the prompt elsewhere calls "the commit you were dispatched at".
**Legibility-target:** for-orchestrator-synthesis

The prompt matches. Caveat on wording: on a `--prompt` re-dispatch, `$MAIN_SHA` is the default branch's commit at that moment, while the prompt's own "the commit you were dispatched at" is `$5`, the branch tip. The doc's phrase holds only as "the default branch's commit at dispatch". H2 ("a missing dependency … refuses and names what went unenforced") supports the stop.

**Evidence:** `scripts/build-loop.sh:2259-2260`, `scripts/build-loop.sh:2480`, `scripts/lib/dev-cycle-read.sh:575-600`, `docs/constraints.md:6`

---

## Claim 17: Plan and Failure modes: the tests "fail on the old text"; "The router change makes the five stored divergent-design eval reports stale"; the listed failures are each pinned; "no enforcement file"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:55-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pinned tests, the stamps and the enforcement patterns; does not judge whether the pre-mortem or architecture triggers were read correctly.
**Legibility-target:** for-orchestrator-synthesis

All four pinned cases fail on main's text and pass on HEAD's (E1). Main's five reports against the branch's skill each give "Stale report … changed since generation: skill"; HEAD's five stamps are fresh (E2). `scripts/build-loop.sh`, the routers and the rubric match neither pattern in `hooks/live-verify-gate.sh`.

**Evidence:** `test/skills/runner-contract.bash:230-282`, `hooks/live-verify-gate.sh:115-127`, `$S/old.log`, `$S/new.log`, `$S/probe.out`

---

## Claim 18: "No guide says which copy of a workflow a loop follows … Decision-log row 66 says each router names the installed copy, which stays true."

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:62`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the places the doc lists, plus `workflows/`, `skills/` and `docs/decisions/`; does not cover older working docs, which describe the past.
**Legibility-target:** for-orchestrator-synthesis

I found no text the change makes wrong. The nearest is `guides/skill-creation.md:89` ("whose body hands off to `~/.claude/workflows/<name>.md`"), which stays true. Row 66: "its body names the installed copy" (paraphrased for the absence — no quote available because it is a search with no hits).

**Evidence:** `guides/skill-creation.md:89`, `docs/decisions/log.md:89`

---

## Claim 19: "a `Workflow file:` line in its rubric explains a fallback" (as a reason for a loop that the script lists)

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:131`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the check script can list a loop that used the prompt's fallback; does not dispute that the rubric line records a fallback.
**Legibility-target:** for-author

The line does record a fallback, but the script will not list one done as the prompt says. The prompt's fallback is `git show $MAIN_SHA:workflows/NAME.md`, and the script reads paths only after these commands:

```python
SHOW = re.compile(r"\b(?:cat|sed -n|head|tail|awk)\b[^|;&\n]*")
```

(from the check script in the research doc; the Bash branch applies `PATH` only to `SHOW` matches.) On `git show SHA:workflows/pr-prep.md`, alone or piped to `sed -n`, it found nothing; on `sed -n 1,9p workflows/pr-prep.md` it found the path (E4).

So a listed checkout read is not explained by a compliant fallback, and "every other loop read only installed workflow files" cannot reveal one. Precise version: the script does not see a fallback read; look for the `Workflow file:` line in the research doc or rubric to find one.

**Evidence:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:84-132`, `scripts/build-loop.sh:2480`, `$S/t.out`

---

## Claim 20: The rest of "For the dev cycle": what the script prints, "The script does not count a loop's subagents", and that the code-review skill's fallback "can still end at the branch's own copy"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:84-134`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output's form and the first-message filter; does not establish that every read is classed rightly (a relative path after `cd ~/.claude` counts as a checkout's).
**Legibility-target:** for-orchestrator-synthesis

It ran with exit 0 and printed the counts, then one line per loop with start, files and transcript. A transcript counts only if its first user message opens as a build loop's.

**Evidence:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:84-134`, `skills/code-review/SKILL.md:50-57`, `$S/counts.txt`

---

## Claim 21: "It names the installed rubric.md, not the worktree's … The line above "Run research-plan-implement" does the same for the workflow files"

**Location:** `scripts/build-loop.sh:2467-2470`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line's position and subject; does not cover older sentences of the comment.
**Legibility-target:** for-orchestrator-synthesis

The new line is `:2480` and "Run research-plan-implement" is `:2481`. The new test takes that line by position and passes (E1).

**Evidence:** `scripts/build-loop.sh:2480-2481`, `test/scripts/build-loop-dispatch.bats:141`, `$S/new.log`

---

## Claim 22: Prompt line: "in claude-workflows, follow the default branch's ("git show $MAIN_SHA:workflows/NAME.md" …) … or when that commit has no such file, end with "handoff: stopped: REASON""

**Location:** `scripts/build-loop.sh:2480`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command, the expansion of `$MAIN_SHA` and agreement with the rest of the prompt; does not establish that a loop obeys it, or behaviour when the installed code-review skill is missing too (the next lines have their own rule).
**Legibility-target:** for-orchestrator-synthesis

- **Command:** `git show a9a6ebb9…:workflows/pr-prep.md` printed the file from the loop's own worktree (E2).
- **Commit:** `MAIN_SHA` is `git rev-parse --verify --quiet "$sha^{commit}"` of the default branch's ref, a full hash naming a fixed commit. The test compares with `git rev-parse main` in full and passes for both `--start` and `--prompt`.
- **Agreement:** the stop form is the one at `:2494`. That bullet's list of stop conditions does not name this case, as it does not name the prompt's existing merge-conflict and wait stops. The ready line names the installed file.

**Evidence:** `scripts/build-loop.sh:2259-2296`, `scripts/build-loop.sh:2480-2494`, `scripts/lib/dev-cycle-read.sh:575-600`, `$S/probe.out`, `$S/new.log`

---

## Claim 23: The nine routers: "the installed copy at `~/.claude/workflows/NAME.md`, or, except in a build loop, this repo's own file when working inside claude-workflows"

**Location:** `skills/pr-prep/SKILL.md:19-21` (and the eight other routers)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all nine texts, each naming its own workflow, and agreement with the prompt; does not cover a loop's subagent, which only the prompt's "tell each subagent" reaches.
**Legibility-target:** for-orchestrator-synthesis

The router test passes on HEAD and names all nine on main's text (E1).

**Evidence:** `skills/pr-prep/SKILL.md:19-21`, `skills/divergent-design/SKILL.md:39-45`, `$S/new.log`, `$S/old.log`

---

## Claim 24: "So does a build loop's `Workflow file: ...` line, after any `Skill file:` line, when its prompt calls for one."

**Location:** `skills/code-review/references/rubric.md:67`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the prompt's placement; does not establish an order between this line and a `Fix-commit drift check:` line, which neither text gives.
**Legibility-target:** for-orchestrator-synthesis

Prompt: "in your rubric, under its Scope line after any "Skill file:" line". The rubric's "there" is "directly under the template's `**Scope:**` line".

**Evidence:** `skills/code-review/references/rubric.md:61-67`, `scripts/build-loop.sh:2480`

---

## Claim 25: "This catches a bare, ./ or worktree path; not a name with _ or in a subfolder, nor a second path joined to a good one with no space." (with the test's name and its "One line, directly above …" comment)

**Location:** `test/scripts/build-loop-dispatch.bats:140-155`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two regexes on ten sample paths and the case on `--start` and `--prompt`; does not cover a path that starts `~/.claude/workflows/` and leaves it again with `..`, or one without `.md`.
**Legibility-target:** for-orchestrator-synthesis

Refused: bare, `./`, a worktree path, a backticked path and `main:`. Let through: `workflows/my_flow.md`, `workflows/sub/x.md` and `~/.claude/workflows/a.md,workflows/b.md`, as the comment says.

**Evidence:** `test/scripts/build-loop-dispatch.bats:134-156`, `$S/probe.out` (E2, "path regex")

---

## Claim 26: Test comments and names in the two skill test files: "Line breaks folded, since the sentence wraps"; "the rubric format places the build loop's Workflow file line"

**Location:** `test/skills/workflow-routers.bats:118-123`, `test/skills/review-fix-discipline.bats:164-167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both cases on old and new text; does not cover the other cases in those files.
**Legibility-target:** for-orchestrator-synthesis

Both pass on HEAD and fail on main's text (E1). The fold is `tr '\n' ' '`.

**Evidence:** `test/skills/workflow-routers.bats:118-123`, `test/skills/review-fix-discipline.bats:164-167`, `$S/new.log`, `$S/old.log`

---

## Claim 27: "Size: 71 code lines against main" (commit 5f6bf457)

**Location:** commit `5f6bf457` message
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count by pr-prep step 1a's command; the difference does not affect the 400-line gate.
**Legibility-target:** for-author

Step 1a's command gives 73 for that commit (E5). The next commit's message already corrects it: "The previous commit's message says 71 code lines; the count was 73." No new commit can edit this one, so nothing further needs fixing in the text; it is a candidate for an `Accepted-immutable` row in the override log. It is a miscount of the branch's own diff and not a fabricated symbol, so I propose no pattern-log entry.

**Evidence:** `workflows/pr-prep.md` (step 1a), commit `5f6bf457`, commit `9bc367ce`

---

## Claim 28: The rest of both commit messages

**Location:** commits `5f6bf457` and `9bc367ce`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the statements listed below; does not establish how many eval runs were tried before the stored ones.
**Legibility-target:** for-orchestrator-synthesis

- **5f6bf457, "Both changed tests and the new one fail on the old text":** with that commit's own test files on main's tree, all three fail (E2).
- **5f6bf457, "only the prompt's text and its comment change", and 9bc367ce, "only the prompt's text changes":** true of both diffs of `scripts/build-loop.sh`.
- **9bc367ce, "The first wording could end at the branch's copy":** the first wording said "choose another copy by the code-review skill's "No installed copy" rule … "; the branch could have edited it" when PATH is in your worktree".
- **9bc367ce, "Size: 83 code lines against main", and 73 for the earlier commit:** both match (E5).
- **9bc367ce, five reports generated again, "one run each":** five stamps are fresh, and each stored transcript holds one result record.
- **9bc367ce, "the brief asks only that the loop says so and does not fall back quietly":** criterion 3 says that.

**Evidence:** `scripts/build-loop.sh:2480`, `docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md` (criterion 3), `$S/probe.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 27** (commit `5f6bf457` message): says 71 code lines; the count is 73. The next commit's message already corrects it, and history cannot be edited.

### Stale
- None.

### Mostly Accurate
- **Claim 19** (`docs/working/research-2026-12-24-loops-follow-installed-workflows.md:131`): the check script cannot see a `git show` fallback, so the `Workflow file:` line does not explain a loop the script lists. Say that fallbacks are found by that line, not by the script.

### Unverifiable
- **Claim 6** (`docs/reviews/override-log.md:1255-1259`): the pass 1 finding IDs, rubric row numbers and severities; checking them needs the earlier pass's files, which this reviewer may not read.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a returned report in the code-fact-check skill's format, every claim with a verdict, confidence, evidence with path:line, and a Legibility-target."
- **Answered:** all seven items of the fact-check brief. The pinned tests fail on main's text and pass on HEAD's; the prompt's fallback command works in a loop's worktree; no guide or doc elsewhere is made wrong. Claims in commit messages cite the commit, since they have no file line.
- **Out of scope:** the generated eval reports' prose, the earlier pass's review files, code quality, and full test suites (only the four pinned cases were run).
- **Escalate:** nothing blocks. The author may want to fix the one sentence in Claim 19. The orchestrator should check Claim 6's labels against the pass 1 rubric and decide on an `Accepted-immutable` row for Claim 27. The repo was not changed, and no process I started is still running.
