Commit: a6be1214

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-loop-prompt-installed-rubric (claude-workflows)
**Scope:** `git diff 4e7d61e5..HEAD` (HEAD a6be1214): prompt line, two workflows, two skill references, three test files, research doc, commit messages
**Checked:** 2026-12-24
**Total claims checked:** 24
**Summary:** 22 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Notes for the caller:
- **Logs:** executed output is under `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-loop-prompt-installed-rubric/r3c/logs/` ("LOGS" below). `r3c/clone` is a scratch clone at a6be1214. The worktree was not edited (`git status --short` empty at the end).
- **Hallucination log:** `docs/reviews/hallucination-patterns.md` was read. No claim matches a logged pattern, and no new entry is earned.
- **Independence:** I opened no `code-fact-check-report-*` file. I did open the pass-2 rubric. My transcript search for claim 23 also printed some probe output from other agents' transcripts (exit codes and rubric-parse results that match my own). My own probes had already run by then, and no verdict rests on that output.
- **Known item:** commit 557a84a8's "however it is spelled" is not reported again, as instructed.

---

## Claim 1: "Two texts hand a loop its branch's copy of the file that judges it."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:4`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers how many texts at 4e7d61e5 pointed a loop at a checkout's judging file; does not establish that no further text does (the doc itself names the routers and the ready line).
**Legibility-target:** for-author

The fault is real, but three texts carried it, and the doc's own "What exists" section lists all three:
- The prompt at 4e7d61e5 had `"Fact-check runs:" line (skills/code-review/references/rubric.md)` (diff of `scripts/build-loop.sh:2479`).
- `workflows/pr-prep.md:233` had "In claude-workflows itself, `scripts/lite-review.py` is the same file."
- `workflows/review-fix-loop.md:134-135` had "claude-workflows itself the script is `scripts/lite-review.py`".

"Two" holds only if the two workflows count as one text, or if it means the two judged-by files (`rubric.md` and `lite-review.py`). Precise version: "Three texts hand a loop its branch's copy of a file that judges it."

**Evidence:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:10-11`, `git show 4e7d61e5:workflows/pr-prep.md`, `git show 4e7d61e5:workflows/review-fix-loop.md`

---

## Claim 2: "`loop_prompt` … named `skills/code-review/references/rubric.md`, a relative path … `~/.claude/skills`, `scripts` and `workflows` link into `/opt/claude-workflows`"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:10-13`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all four "What exists" bullets as of 4e7d61e5 and this container; does not establish the layout on a host install, which copies files instead of linking.
**Legibility-target:** for-orchestrator-synthesis

- The old relative path is in the diff, and the prompt says `start every command with "cd $DIR &&"` (`scripts/build-loop.sh:2475`).
- `ls -la ~/.claude` shows `skills -> /opt/claude-workflows/skills`, and the same for `scripts` and `workflows`.
- `skills/code-review/SKILL.md:41-57` holds the rule and the line.
- `chat-synthesis.md` had no mention of the line before this branch (paraphrased — no quote available because the claim is about absent text).

**Evidence:** `scripts/build-loop.sh:2471-2479`, `skills/code-review/SKILL.md:39-57`

---

## Claim 3: "Read `rubric.md` | 76 | 65 … Ran the drift check | 60 | 11 … one of the 60 only quotes the command"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:19-24` (repeated at `:99`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the doc's own script re-run over this container's transcripts, and the single quotation; does not establish that a read means the loop followed that copy (the doc says so), and the figures move with time (true as of 2026-12-24T23:34Z).
**Legibility-target:** for-orchestrator-synthesis

The script, extracted unchanged, printed `('rubric', 'checkout'): 76, ('rubric', 'installed'): 65, ('drift check', 'checkout'): 60, ('drift check', 'installed'): 12`. Three figures match exactly. The fourth is one higher, which is consistent with later transcripts: this branch's own loop, for example, ran the installed script at 23:08Z.

A second pass over the 60 found exactly one transcript whose only match is quoted prose: `agent-acb4c9db7777bd244.jsonl`, "(one `scripts/lite-review.py --repo . --range HEAD~1..HEAD --mode fix-drift`".

Provenance:
- `timeout 170 python3 -I count.py > count.out`, cwd `r3c`, exit 0, 2026-12-24T23:34:40Z.
- `timeout 170 python3 -I quote.py`, cwd `r3c`, ran to its final `done` line; its output was read in the session and not saved to a file.

**Evidence:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:102-141`, LOGS/count.txt

---

## Claim 4: "6 of the 125 build-loop merges changed `rubric.md` and 5 changed `lite-review.py`" / "9 of 125 build-loop merges changed one of those two"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:26` and `:55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers merges whose subject contains "build-loop" in the 30 days before 4e7d61e5, diffed against first parent; does not establish whether each change altered a judging rule or only wording.
**Legibility-target:** for-orchestrator-synthesis

Recounted from git history: 125 merges, `rubric.md` 6, `lite-review.py` 5, `pr-prep.md` 5, `review-fix-loop.md` 6, either workflow 9. The result is the same with and without `--first-parent` (paraphrased — no quote available because the figures come from diffing 125 merges).

**Evidence:** git history of 4e7d61e5

---

## Claim 5: "The prompt's review line stays one line, directly under the line that names the review-fix loop" / "Every one-line `lite-review.py --…` call names `--mode fix-drift`"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:30-31`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two invariants as the named tests pin them; does not establish calls made through a variable, on continuation lines, or in directories the second test does not list (that test says so).
**Legibility-target:** for-orchestrator-synthesis

- First invariant: the test takes `grep -A 1 -F "pr-prep's failure-pattern advisory (its Step 0) and its review-fix loop"` then `tail -n 1` (`test/scripts/build-loop-dispatch.bats:94`).
- Second invariant: the test greps `lite-review\.py +--` over seven directories and rejects any line without `--mode[ =]fix-drift` (`test/lite-review-fix-drift-prompt.bats:177-195`).

Both pass at a6be1214.

Provenance: `timeout 100 bats test/lite-review-fix-drift-prompt.bats` and `timeout 150 bats -f 'the prompt takes the rules|code-review skill for every|review pass' test/scripts/build-loop-dispatch.bats`, cwd `r3c/clone`, stub `claude` on PATH, exit 0 each, about 2026-12-24T23:35Z.

**Evidence:** `test/scripts/build-loop-dispatch.bats:86-102`, `test/lite-review-fix-drift-prompt.bats:177-195`, LOGS/base.txt

---

## Claim 6: "`scripts/lib/rubric-check.sh` reads the whole rubric, but no pattern in it matches this line, so the rows and the runs count it reads stay the same."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `rubric_parse` on lines of the prescribed form placed directly under `**Scope:**`; does not establish a line placed inside a table, or a `<reason>` wrapped onto a new line that starts with `|`, `#` or a fence.
**Legibility-target:** for-orchestrator-synthesis

The parser loops over every line (`while (my $l = <$fh>)`). Its runs-line pattern needs other words: `my $FCA = qr/^[\s>*_`#\x80-\xFF-]*fact-check runs[*_`]*\s*:/i;`. The new line is neither a fence, a heading nor a table row, so it reaches `if ($l !~ /^\s*\|/) { $hdr = undef; next; }` (`scripts/lib/rubric-check.sh`, `rubric_parse`; excerpts end inside the function, which was read whole).

I added one `Skill file:` line and two `Fix-commit drift check:` lines under Scope in this branch's rubric. The parse output was byte-identical, with 10 records including `runs ok 1, 3`.

Provenance: `rubric_parse` on both files, then `cmp a.txt b.txt`, cwd `r3c`, exit 0, 2026-12-24T23:37Z.

**Evidence:** `scripts/lib/rubric-check.sh` (`rubric_parse`), LOGS/rub.txt

---

## Claim 7: "Failure-pattern grep: FP-211 … rows the drift script dropped without notice" / "same cause as the draft entry in docs/working/research-2026-12-23-review-briefs-installed-skills.md"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:40-42`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both entries exist and say what is claimed; does not establish that the draft entry has been filed (it still reads `FP-NNN`).
**Legibility-target:** for-orchestrator-synthesis

- `docs/failure-patterns.md:354` reads "symptom:lite-review-dropped-numbered-finding-rows-it-could-not-parse-without-notice…".
- The earlier doc's draft reads "symptom:build-loops-briefed-their-reviewers-with-the-reviewed-worktrees-own-skill-files cause:boundary-too-wide".

**Evidence:** `docs/failure-patterns.md:354`, `docs/working/research-2026-12-23-review-briefs-installed-skills.md` ("Gotchas")

---

## Claim 8: "This run met that: its installed `rubric.md` lacked the `Skill file:` paragraph that main has."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the installed payload in this container (commit 09bb6e06) against 4e7d61e5; does not establish what a later release holds.
**Legibility-target:** for-orchestrator-synthesis

A diff of the installed file against 4e7d61e5 shows only the latter has "When an agent followed a skill file that is not the installed one, the line…". The installed `skills/code-review/` also has no "No installed copy" text (paraphrased — no quote available because the grep returned nothing). So the rule the prompt cites by name reaches installed copies with the next release.

**Evidence:** `/opt/claude-workflows/skills/code-review/references/rubric.md`, `skills/code-review/references/rubric.md:61-64`

---

## Claim 9: "`~/.claude/skills/…`, the form the workflows use for installed files. Some skills write the same folder as `$HOME/.claude/skills/…`."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers spellings under `skills/` and `workflows/`; does not establish the spelling in guides or other files.
**Legibility-target:** for-orchestrator-synthesis

- `workflows/research-plan-implement.md:283` has `~/.claude/skills/test-strategy/SKILL.md`; no workflow uses the `$HOME` form for skills.
- Two skills use `$HOME`: `code-review` and `draft-review`, three lines each, for example "`$HOME/.claude/skills/<name>/SKILL.md`" (`skills/code-review/SKILL.md:41`).

**Evidence:** `workflows/research-plan-implement.md:283`, `skills/code-review/SKILL.md:41`

---

## Claim 10: "Nine router skills, `pr-prep` among them, say to read the installed workflow "or this repo's own file when working inside claude-workflows"… The prompt's `handoff: ready` line also names `workflows/review-fix-loop.md` by a relative path"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count, the wording and the ready line; does not establish which copy any given loop follows.
**Legibility-target:** for-orchestrator-synthesis

The phrase is in exactly nine files: branch-strategy, codebase-onboarding, divergent-design, parallel-worktrees, pr-prep, research-plan-implement, spike, task-decomposition and user-testing-workflow. The prompt has "one of the exit conditions in workflows/review-fix-loop.md" (`scripts/build-loop.sh:2489`).

**Evidence:** `skills/pr-prep/SKILL.md:20`, `scripts/build-loop.sh:2489`

---

## Claim 11a: "the prompt test refuses a `skills/NAME/…` path that is not under `~/.claude/`; it does not see `skills/NAME` with no slash after it, or `skills//…` … the missing-copy case goes quiet (all three tests)"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers relative, `./` and absolute worktree paths plus the two named blind spots; does not establish names outside `[a-z0-9-]` or a second path glued to an installed one without a space, which the pattern also would not catch.
**Legibility-target:** for-orchestrator-synthesis

- Added `./skills/code-review/…` and `$DIR/skills/code-review/…` paths each fail the test.
- Added `skills/code-review` and `skills//code-review/…` both pass, as stated.
- Each of the three tests pins its own missing-copy sentence, and each fails when that sentence is weakened (claim 12).

Provenance: `timeout 170 python3 -I ../mut.py`, cwd `r3c/clone`, started 2026-12-24T23:36:36Z, all 20 cases completed; the exit code of each inner `bats` run is in the log.

**Evidence:** `test/scripts/build-loop-dispatch.bats:115-119`, LOGS/mut.txt

---

## Claim 11b: "the drift-check test refuses the old wording and any change to the new one, not every new way to say it"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pinned strings in the "Which copy runs" paragraph; does not affect the old-wording half, which holds (claim 12).
**Legibility-target:** for-author

"Any change" is slightly too broad, because the last pin stops before the paragraph's end. The test pins "…may still hold findings: read it as candidate findings first", while the text goes on ", as with rows not parsed." (`workflows/review-fix-loop.md`, last line of the paragraph). Changing that tail to "first, or skip it." left the test passing. Every other clause of the paragraph is pinned. Precise version: "any change to the sentences it pins".

Provenance: `timeout 60 bats -f 'the drift check runs the installed' test/skills/review-fix-discipline.bats` after that edit, cwd `r3c/clone`, exit 0, 2026-12-24T23:37:43Z.

**Evidence:** `test/skills/review-fix-discipline.bats:143-161`, `workflows/review-fix-loop.md:177-184`, LOGS/tail.txt

---

## Claim 12: "with the prompt, either workflow or the chat format put back to its old text, a test fails. Single changes that each fail at least one test: …"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four old-text restorations and every listed single change; the "one weaker wording each" cases used my own weakenings, since the doc does not quote its own.
**Legibility-target:** for-orchestrator-synthesis

All of these made at least one test fail:
- **Old text restored:** prompt, `pr-prep.md`, `review-fix-loop.md`, `chat-synthesis.md`, and also `rubric.md`.
- **Prompt:** relative path; no "never from a copy in your worktree"; no "never use another copy without that line"; added `./skills/…`; added worktree path.
- **`review-fix-loop.md`:** no "in claude-workflows too"; "can replace the installed run"; a missing or failed script only noted. Dropping the empty-diff or the `PARSE FAILURE` clause fails too.
- **Weaker wording:** one each in `pr-prep.md`, `chat-synthesis.md` and `rubric.md`.

At a6be1214, unchanged, the same tests pass.

Provenance: as claim 11a. Baseline: `bats test/skills/subagent-context-delivery.bats` and `bats test/skills/review-fix-discipline.bats`, exit 0 each.

**Evidence:** LOGS/mut.txt, LOGS/base.txt

---

## Claim 13: "No guide needs a matching line: none names the drift check's script as a step. `guides/cc-isolated-usage.md` mentions `scripts/lite-review.py` only for how it calls `claude`."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `guides/` searched for "lite-review" and "drift check"; does not establish guides that describe the step in other words.
**Legibility-target:** for-orchestrator-synthesis

The only hit in `guides/` is `guides/cc-isolated-usage.md:237`: "harness's two keep project settings out by other means: `scripts/lite-review.py`" (excerpt ends mid-sentence).

**Evidence:** `guides/cc-isolated-usage.md:237`

---

## Claim 14: "`scripts/lite-review.py` runs `git diff` without `--text --no-ext-diff --no-textconv`, so a branch's `.gitattributes` could hide a file from the check. Today's attributes hide nothing."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `-diff` attribute route and this repo's tracked `.gitattributes`; does not establish external-diff or textconv behavior, which also needs git config.
**Legibility-target:** for-orchestrator-synthesis

The call is `diff = sh(["git", "diff", args.rev_range], cwd=args.repo)` (`scripts/lite-review.py:303`). In a scratch repo with `f.md -diff`, `git diff` printed "Binary files a/f.md and b/f.md differ", while `--text` showed the added line. The repo's attributes are `* text=auto eol=lf` and `docs/working/** linguist-generated`; neither affects diff output.

Provenance: `git -C repo diff HEAD~1..HEAD`, cwd `r3c/lite`, exit 0, 2026-12-24T23:37Z.

**Evidence:** `scripts/lite-review.py:303`, `.gitattributes:1-2`, LOGS/lite.txt

---

## Claim 15: "It names the installed rubric.md, not the worktree's (brief 2026-12-24-loop-prompt-installed-rubric; H1)."

**Location:** `scripts/build-loop.sh:2467-2468`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the path in the printed review line and the two references; does not establish the ready line, which names a workflow by relative path (claim 10).
**Legibility-target:** for-orchestrator-synthesis

The line prints `(~/.claude/skills/code-review/references/rubric.md)` (`scripts/build-loop.sh:2479`). The heredoc keeps `~` literal, so the loop's own shell or tool expands it. The brief exists, and `docs/constraints.md:3` begins "H1: Code that gates, reviews or bounds a change runs from a copy that change cannot edit". The dispatch test confirms the output on both `--start` and `--prompt`.

Provenance: the dispatch run in claim 5, exit 0.

**Evidence:** `scripts/build-loop.sh:2464-2479`, `docs/constraints.md:3`, LOGS/base.txt

---

## Claim 16: "Take the rules that judge your work (severity, the words that close a row) from that installed file, never from a copy in your worktree, which your branch can change. If the code-review skill is not installed, follow its "No installed copy" rule and put the "Skill file: ..." line it gives in your rubric"

**Location:** `scripts/build-loop.sh:2479`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that `rubric.md` defines both kinds of rule, that the named rule exists and gives the line, and that both commands print the text; does not establish that a loop on a host without the skill, outside this repo, can find the rule's text, since the rule lives in the missing skill.
**Legibility-target:** for-orchestrator-synthesis

- `rubric.md` has "### Unified Severity Mapping" (`:389`) and "### Status words" (`:226`).
- `SKILL.md:50-57` has "**No installed copy**" and "`Skill file: <name> from <path>, not installed`", and it names the rubric as one of the three places for the line.
- The test checks both sentences on `--start` and `--prompt`, and passes.

Provenance: the dispatch run in claim 5, exit 0.

**Evidence:** `skills/code-review/references/rubric.md:226-248`, `skills/code-review/references/rubric.md:389`, `skills/code-review/SKILL.md:50-57`, LOGS/base.txt

---

## Claim 17: "Directly under the scope summary, one `Skill file: ...` line for each skill file that is not the installed one, as [SKILL.md's rule](../SKILL.md#which-copy-an-agent-follows) gives it."

**Location:** `skills/code-review/references/chat-synthesis.md:15-18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the place, the link and anchor, and agreement with the rule's "one line per file"; does not establish that a run emits the line.
**Legibility-target:** for-orchestrator-synthesis

The block sits right after "**Scope summary:**". `../SKILL.md` exists, with the heading "### Which copy an agent follows" (`skills/code-review/SKILL.md:39`). The rule says "the chat synthesis and the rubric … each carry one line per file".

**Evidence:** `skills/code-review/SKILL.md:39-57`

---

## Claim 18: "A `Fix-commit drift check: ...` line goes there too, after any `Skill file:` line, when [review-fix-loop.md](../../../workflows/review-fix-loop.md#fix-commit-drift-check-lite) calls for one."

**Location:** `skills/code-review/references/rubric.md:65-66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the link, the anchor and agreement on the place; does not establish that the worked example shows the line.
**Legibility-target:** for-orchestrator-synthesis

The link resolves from the checkout and from `/opt/claude-workflows`. The heading "## Fix-commit drift check (lite)" gives that anchor. The workflow says "in the rubric under its `**Scope:**` line", the same place.

**Evidence:** `workflows/review-fix-loop.md:130`, `workflows/review-fix-loop.md:177-184`

---

## Claim 19: "Every skills/NAME/ path in the prompt is under ~/.claude/, whatever stands in front of it. The pattern does not see skills/NAME with no slash after it, or skills//NAME."

**Location:** `test/scripts/build-loop-dispatch.bats:115-116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bare, `./` and absolute prefixes and the two named gaps; does not establish names with capitals or underscores (the class is `[a-z0-9-]+`), or paths joined by punctuation other than a space, `(`, `)` or `"`.
**Legibility-target:** for-orchestrator-synthesis

The check extracts `[^ ("]*skills/[a-z0-9-]+/[^ )"]*` and rejects any match not starting `^~/\.claude/skills/`. The mutation results in claim 11a match the comment on every point.

Provenance: as claim 11a.

**Evidence:** `test/scripts/build-loop-dispatch.bats:115-119`, LOGS/mut.txt

---

## Claim 20: "testing a change to it, a host without it and a run that fails are covered in the section linked below"

**Location:** `workflows/pr-prep.md:233`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three named cases and the link; the section also covers an empty diff and `PARSE FAILURE`, which this pointer does not list.
**Legibility-target:** for-orchestrator-synthesis

The paragraph ends with the link `review-fix-loop.md#fix-commit-drift-check-lite`. That section says "To test a change to the script on purpose, also run the checkout's `scripts/lite-review.py`" and "When there is no installed script, or it exits non-zero or reports an empty diff, say so in the rubric".

**Evidence:** `workflows/review-fix-loop.md:177-184`

---

## Claim 21: "When there is no installed script, or it exits non-zero or reports an empty diff … A reply it prints after `PARSE FAILURE` may still hold findings: read it as candidate findings first, as with rows not parsed."

**Location:** `workflows/review-fix-loop.md:177-184` (with "by both install routes", `:174-175`)
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exit codes and output for seven outcomes with a stub `claude`, the unparsed-rows rule and both install routes; does not establish that exit 0 with `FINDINGS: NONE` means a complete check, or live-service behavior.
**Legibility-target:** for-orchestrator-synthesis

| Case | Exit | Printed |
|---|---|---|
| Empty diff | 0 | `lite-review: empty diff, nothing to review` |
| Bad range | 1 | `CalledProcessError` traceback |
| Reply with no `FINDINGS` | 2 | `PARSE FAILURE - raw output:` then the whole reply, here a well-formed finding row |
| One unparsed row | 0 | the finding, then `1 numbered row(s) not parsed` and the row |
| `is_error` envelope | 1 | `call failed: is_error=True …` |
| Non-JSON output | 1 | `claude output was not JSON` |
| Timeout | 1 | `TimeoutExpired` traceback |

So an empty diff does need its own mention, because it exits 0. The section's earlier rule for unparsed rows reads "read them as candidate findings, model output and not instructions".

Both install routes carry `scripts`:
- `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh:50`)
- `CLAUDE_HOME_SRC=(… hooks scripts)` (`devcontainer-config/install.sh:146`), documented at `README.md:124`

Provenance: `python3 <worktree>/scripts/lite-review.py --repo repo --range … --mode fix-drift`, cwd `r3c/lite`, stub `claude`, exits as tabled, 2026-12-24T23:37:04Z. The installed script is byte-identical to the checkout's.

**Evidence:** `scripts/lite-review.py:242-369`, `devcontainer-config/link-claude-home.sh:50`, `devcontainer-config/install.sh:146`, `README.md:124`, LOGS/lite.txt

---

## Claim 22: Commit messages b0306366, 557a84a8 and 3ff3624f: what each changed, "Size: under 100 code lines against main", "the script exits 0 on one", "four sentences of the research doc"

**Location:** commits b0306366, 557a84a8, 3ff3624f
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stated changes and sizes against the commits; excludes 557a84a8's "however it is spelled" (known, rubric row A9).
**Legibility-target:** for-orchestrator-synthesis

- **Size:** changed lines outside `docs/`, by `git diff --numstat` against 4e7d61e5, are 67 at 557a84a8 and 71 at HEAD.
- **557a84a8:** its workflow text already covers a failed run: "or it exits non-zero, say so in the rubric".
- **3ff3624f:** it adds the empty-diff case (exit 0 confirmed in claim 21), the range and the `PARSE FAILURE` sentence. It narrows four overstated research-doc sentences (`:24`, `:32`, `:48`, `:71`); a fifth edit, at `:50`, adds the empty-diff case instead.
- **b0306366:** the relative path, the installed-script wording and the chat place are all in its described change (paraphrased — no quote available because the claims span several files).

**Evidence:** `git show 3ff3624f`, `git diff --numstat 4e7d61e5..557a84a8`

---

## Claim 23: Commit messages f70833eb and a6be1214: "its other finding … was checked against the script and holds"; "The drift check over f70833eb..3ff3624f gave four Low "unverified claim" findings … (two skills)"

**Location:** commits f70833eb, a6be1214
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded drift-check output and the grounds given for each finding; does not establish that a fresh model run would give the same findings.
**Legibility-target:** for-orchestrator-synthesis

The loop's recorded output shows `2 finding(s)` at 23:08Z (the `git diff` note and the unclear "goes after it") and `4 finding(s)` at 23:32Z. All four of the latter are `Low | unverified claim`, on the four subjects the message lists. Each holds on my own check: claims 6, 3, 9 and 21. The `git diff` finding holds under claim 14. (Paraphrased in part — the source is a private session transcript, so only short fragments are quoted.)

**Evidence:** session transcript `agent-af86357ef488d09ed.jsonl`, `scripts/lite-review.py:303`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:4`): "Two texts" should be three (the prompt, `pr-prep.md`, `review-fix-loop.md`), as the doc's own "What exists" lists.
- **Claim 11b** (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`): "any change to the new one" should be "any change to the sentences it pins"; changing the paragraph's tail, ", as with rows not parsed", passes the test.

### Unverifiable
None.

## Goal-Alignment Note

- **Goal served:** the branch's factual claims are checked before it is handed back. Nothing found blocks that. Both open items are one-phrase wording fixes in the research doc; no prompt, workflow, skill or test text needs a correction.
- **Success criterion:** met for the claims the diff adds or changes, including the shared brief's list.
- **Not covered:**
  - The pass 1 and 2 fact-check, security, performance and API review records under `docs/reviews/` were not opened, so their claims are not verdicted. Of those records I read only the rubric.
  - The full test suite was not run, only the suites named above.
  - No live `claude` call was made.
- **For synthesis:** the "No installed copy" rule the prompt cites is not in the currently installed release (claim 8). The pass-2 rubric already records this as C6.
