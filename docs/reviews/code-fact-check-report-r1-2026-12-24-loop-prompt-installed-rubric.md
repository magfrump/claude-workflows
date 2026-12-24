Commit: a6be1214

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-loop-prompt-installed-rubric (branch fix/loop-prompt-installed-rubric)
**Scope:** `git diff 4e7d61e5..HEAD` plus the five commit messages; review records under docs/reviews/ only through the branch's rubric file
**Checked:** 2026-12-24
**Total claims checked:** 25
**Summary:** 24 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Replicate r1c. No other replicate's report and no `code-fact-check-report-*` file was opened. No claim matches a pattern in the part of `docs/reviews/hallucination-patterns.md` I read (the first 40 lines). No fabricated symbol was found, so nothing needs adding there.

**Execution provenance (used by every "executed" claim).** `S` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-loop-prompt-installed-rubric/r1c`. Tests ran in `S/clone`, a full clone checked out at a6be1214, with a stub `claude` first on PATH.

| Log | Command | cwd | Exit | Time (-08:00) |
|---|---|---|---|---|
| `S/logs/base-review-fix-discipline.bats.txt`, `S/logs/base-subagent-context-delivery.bats.txt`, `S/logs/base-lite-review-fix-drift-prompt.bats.txt` | `timeout 170 bats <file>` | `S/clone` | 0, 0, 0 | from 15:34:39 |
| `S/logs/base-dispatch.txt` | `timeout 175 bats test/scripts/build-loop-dispatch.bats` | `S/clone` | 0 (17 of 17) | 15:37:12 |
| `S/logs/mut.txt` | `python3 mut.py <prompt\|loop\|pr-prep\|chat\|rubric>`: one text change at a time, then `bats -f` on the pinning tests | `S` | per row in the log | 15:35:16 to 15:35:44 |
| `S/logs/start.txt`, `S/logs/prompt.txt` | throwaway bats case running `build-loop.sh --start`, then `--prompt`, in the suite's fixture | `S/clone` | 0 | about 15:38 |
| `S/logs/lite.txt` | installed `lite-review.py --repo g --range … --mode fix-drift`, one stub `claude` per case | `S/probe` | per case in the log | 15:37:09 |
| `S/logs/rubric.txt` | `bash rc.sh FILE` (sources `rubric-check.sh`, runs `rubric_parse`), with and without the new line | `S` | 0 | 15:37:11 |
| `S/logs/count.txt` | `timeout 170 python3 -I count.py` (the research doc's script, extracted verbatim) | `S` | 0 | 15:35:44 |

---

## Claim 1: "`loop_prompt` … named `skills/code-review/references/rubric.md`, a relative path"; pr-prep 3c "called the checkout's `scripts/lite-review.py` 'the same file'"; review-fix-loop.md "named the checkout's script there"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:10-11`
**Type:** Staleness / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording at 4e7d61e5 and the prompt's "start every command" rule; does not establish that loops read the relative path as their worktree's copy every time.
**Legibility-target:** for-orchestrator-synthesis

The removed diff lines hold all three texts: `line (skills/code-review/references/rubric.md);`, `(In claude-workflows itself, `scripts/lite-review.py` is the same file.)` and `claude-workflows itself the script is `scripts/lite-review.py``. The prompt still says `start every command with "cd $DIR &&"` (`scripts/build-loop.sh:2475`; excerpt from loop_prompt, whole function read).

**Evidence:** `scripts/build-loop.sh:2471-2510`, `workflows/pr-prep.md:233`, `workflows/review-fix-loop.md:133-135`

---

## Claim 2: SKILL.md "Which copy an agent follows" has the rule and the line; "the rubric format mentions that line; the chat format did not"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the branch's and 4e7d61e5's copies; does not cover the installed release, whose SKILL.md has no "No installed copy" text (already rubric row C6).
**Legibility-target:** for-orchestrator-synthesis

`skills/code-review/SKILL.md:54-57`: "the plan summary, the chat synthesis and the rubric (directly under its `**Scope:**` line) each carry one line per file, `Skill file: <name> from <path>, not installed`". At 4e7d61e5, `rubric.md:62` already gave the line. The old chat-synthesis.md fails the test that looks for it (`S/logs/mut.txt`, "chat old").

**Evidence:** `skills/code-review/SKILL.md:39-57`, `skills/code-review/references/rubric.md:61-64`

---

## Claim 3: "`~/.claude/skills`, `scripts` and `workflows` link into `/opt/claude-workflows`, the image payload"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:13`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this container; does not establish a host install, which copies files.
**Legibility-target:** for-orchestrator-synthesis

`ls -la ~/.claude` shows `skills -> /opt/claude-workflows/skills` and the same form for `scripts` and `workflows`. `devcontainer-config/Dockerfile:516`: `COPY claude-home/ /opt/claude-workflows/`, then `chown -R root:root` (`:533`).

**Evidence:** `devcontainer-config/Dockerfile:509-536`, `devcontainer-config/link-claude-home.sh:50-68`

---

## Claim 4: Counts "76 / 65" (rubric) and "60 / 11" (drift check); "one of the 60 only quotes the command"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:21-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's own definition of a loop transcript and of a read or run; does not establish that a loop followed the copy it read (the doc says so), and is true as of the transcripts on disk at 15:35 on 2026-12-24.
**Legibility-target:** for-orchestrator-synthesis

The rerun printed `('rubric', 'checkout'): 76, ('rubric', 'installed'): 65, ('drift check', 'checkout'): 60, ('drift check', 'installed'): 12`. Only the last figure moved, by one, which fits transcripts still being written.

I then listed each match's preceding text for the 60. Exactly one transcript has no match in command position: `agent-acb4c9db7777bd244.jsonl`, where the command sits in backticks inside prose (paraphrased — no quote available because the check spans 60 transcript files).

**Evidence:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:102-141`, `S/logs/count.txt`

---

## Claim 5: "6 of the 125 build-loop merges changed `rubric.md` and 5 changed `lite-review.py`"; "9 of 125 … changed one of those two" workflows

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:26`, `:55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers first-parent merges at 4e7d61e5 since 2026-11-24 14:00 with "build-loop" in the subject; does not establish why each changed the file.
**Legibility-target:** for-orchestrator-synthesis

My `git log --first-parent --merges` count gives 125 (66 "approved merge", 59 "self-merge"). Diffing each against its first parent gives 6, 5 and 9 (paraphrased — no quote available because the figures come from 125 merge diffs).

**Evidence:** `skills/code-review/references/rubric.md:1`, `scripts/lite-review.py:1`, `workflows/pr-prep.md:1`, `workflows/review-fix-loop.md:1`

---

## Claim 6: The prompt's review line "stays one line, directly under the line that names the review-fix loop"; "every one-line `lite-review.py --…` call names `--mode fix-drift`"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:30-31`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two named suites passing at a6be1214 and the printed prompt; does not cover calls split over several lines.
**Legibility-target:** for-orchestrator-synthesis

Both suites pass. The dispatch test takes the line with `grep -A 1 -F "pr-prep's failure-pattern advisory (its Step 0) and its review-fix loop" <<<"$p" | tail -n 1` (`test/scripts/build-loop-dispatch.bats:94`; excerpt, whole test read), so a wrapped or moved line fails it.

**Evidence:** `test/scripts/build-loop-dispatch.bats:86-101`, `S/logs/base-dispatch.txt`, `S/logs/base-lite-review-fix-drift-prompt.bats.txt`

---

## Claim 7: "`rubric-check.sh` reads the whole rubric, but no pattern in it matches this line, so the rows and the runs count it reads stay the same"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one or two such lines directly under `**Scope:**`, in two rubrics; does not cover a reason that wraps onto a line of its own starting with "|", "#", a fence or "Fact-check runs:".
**Legibility-target:** for-orchestrator-synthesis

The parser loops over every line, `while (my $l = <$fh>)`. Its runs pattern needs the words "fact-check runs": `qr/^[\s>*_`#\x80-\xFF-]*fact-check runs[*_`]*\s*:/i` (excerpts; `rubric_parse` continues to its end — read). I added two drift-check lines to the worked-example rubric and to this branch's rubric. `rubric_parse` gave identical records both times (5 and 5, 10 and 10; `runs ok 1, 3`).

**Evidence:** `scripts/lib/rubric-check.sh:100-245`, `S/logs/rubric.txt`

---

## Claim 8: FP-211 "is about rows the drift script dropped without notice"; the skip has the "same cause as the draft entry in" the 2026-12-23 research doc; 20fe7a97 did the same for review agents

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:36-42`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the entries and the merge exist and say this; does not judge whether one entry should cover both.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:354`: "symptom:lite-review-dropped-numbered-finding-rows-it-could-not-parse-without-notice-and-printed-FINDINGS-NONE…". The draft entry (`docs/working/research-2026-12-23-review-briefs-installed-skills.md:97`): "symptom:build-loops-briefed-their-reviewers-with-the-reviewed-worktrees-own-skill-files". Commit 20fe7a97 is "Merge branch 'fix/review-briefs-installed-skills'".

**Evidence:** `docs/failure-patterns.md:354`, `docs/working/research-2026-12-23-review-briefs-installed-skills.md:90-97`

---

## Claim 9: "its installed `rubric.md` lacked the `Skill file:` paragraph that main has"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:43`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the release installed now (manifest dated 2026-12-23); does not hold after the next release.
**Legibility-target:** for-orchestrator-synthesis

`diff` of the installed and branch `rubric.md` reports only `60a61,67`: that paragraph plus this branch's two lines. `git show 4e7d61e5:` has "gives (`Skill file: ...`) goes directly" at line 62.

**Evidence:** `skills/code-review/references/rubric.md:61-66`, `/home/node/.claude/skills/code-review/references/rubric.md:60`

---

## Claim 10: `~/.claude/skills/…` is "the form the workflows use for installed files. Some skills write the same folder as `$HOME/.claude/skills/…`"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `workflows/` and `skills/`; "exists only in the container" was checked only as far as the Dockerfile creating `/opt/claude-workflows`, not on a host.
**Legibility-target:** for-orchestrator-synthesis

`workflows/research-plan-implement.md:283` uses `~/.claude/skills/test-strategy/SKILL.md`, and no workflow file has `$HOME/.claude/skills`. Two skills do: `skills/code-review/SKILL.md:41` and `skills/draft-review/SKILL.md:34`, "`$HOME/.claude/skills/<name>/SKILL.md`".

**Evidence:** `workflows/research-plan-implement.md:283-289`, `skills/code-review/SKILL.md:41`, `skills/draft-review/SKILL.md:34`

---

## Claim 11: "Nine router skills, `pr-prep` among them, say to read the installed workflow 'or this repo's own file when working inside claude-workflows'"; the prompt's ready line names `workflows/review-fix-loop.md` by a relative path

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text of the nine skills and the prompt; does not establish which copy past loops followed.
**Legibility-target:** for-orchestrator-synthesis

A grep for "own file when working inside" hits nine SKILL.md files: branch-strategy, codebase-onboarding, divergent-design, parallel-worktrees, pr-prep, research-plan-implement, spike, task-decomposition, user-testing-workflow. For example, `skills/pr-prep/SKILL.md:20`: "`~/.claude/workflows/pr-prep.md`, or this repo's own file when working inside". The prompt has "one of the exit conditions in workflows/review-fix-loop.md".

**Evidence:** `skills/pr-prep/SKILL.md:20`, `skills/divergent-design/SKILL.md:43`, `scripts/build-loop.sh:2471-2510`

---

## Claim 12: "the drift-check test refuses the old wording and any change to the new one, not every new way to say it"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the drift-check test against edits to the "Which copy runs" paragraph and pr-prep's sentence; does not say the unpinned words carry the installed-copy rule (they do not).
**Legibility-target:** for-author

The old wording, and every change I tried to a pinned sentence, fails the test. "Any change to the new one" is slightly too wide. The test's last pinned string ends at "read it as candidate findings first" (`test/skills/review-fix-discipline.bats:150`; excerpt, whole test read), while the paragraph goes on ", as with rows not parsed." (`workflows/review-fix-loop.md:184`).

I replaced that tail with ", or skip it." and the test still passed: `timeout 60 bats -f "drift check runs" test/skills/review-fix-discipline.bats`, cwd `S/clone`, exit 0, 2026-12-24T15:38:05-08:00. That output was shown on the terminal and not saved to a file; the edit is one line to repeat.

Precise version: "any change to the sentences it pins (all of the new text but the last clause)".

**Evidence:** `test/skills/review-fix-discipline.bats:143-162`, `workflows/review-fix-loop.md:177-184`, `S/logs/mut.txt`

---

## Claim 13: "the prompt test refuses a `skills/NAME/…` path that is not under `~/.claude/`; it does not see `skills/NAME` with no slash after it, or `skills//…`"; the missing-copy case is held by "all three tests"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers relative, `./`, worktree and `/opt` prefixes and both stated blind spots; does not cover a NAME with capitals or underscores, which `[a-z0-9-]+` does not match either.
**Legibility-target:** for-orchestrator-synthesis

Adding `./skills/code-review/SKILL.md`, `$DIR/skills/…` or `/opt/claude-workflows/skills/…` to the prompt fails with "not the installed path". Adding `skills/code-review for it` or `skills//code-review/SKILL.md` passes. Removing the no-copy text from the prompt, from review-fix-loop.md or from chat-synthesis.md each fails its own test.

**Evidence:** `test/scripts/build-loop-dispatch.bats:104-121`, `S/logs/mut.txt`

---

## Claim 14: "Checked": old text put back in any of the four files fails a test, and so does each listed single change

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every change the sentence lists, with my own wording for the "weaker" ones; does not establish that every possible weakening fails.
**Legibility-target:** for-orchestrator-synthesis

Every row in `S/logs/mut.txt` for these changes shows `exit 1` with a `not ok` line. They are: old prompt, old review-fix-loop.md, old pr-prep.md, old chat-synthesis.md, old rubric.md; the five prompt changes; the three review-fix-loop.md changes; one weaker wording each in pr-prep.md, chat-synthesis.md and rubric.md. Unchanged, the suites pass.

**Evidence:** `S/logs/mut.txt`, `test/skills/subagent-context-delivery.bats:111-115`, `test/skills/review-fix-discipline.bats:143-162`

---

## Claim 15: "No guide needs a matching line: none names the drift check's script as a step. `guides/cc-isolated-usage.md` mentions `scripts/lite-review.py` only for how it calls `claude`"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `guides/`; does not cover README.md or docs/.
**Legibility-target:** for-orchestrator-synthesis

The only `lite-review` hit in `guides/` is `guides/cc-isolated-usage.md:237-238`: "`scripts/lite-review.py` runs in an empty temp directory". The heading "Drift check (machine-readable)" in `guides/sandbox-tool-map.md:48` contains no `lite-review` reference.

**Evidence:** `guides/cc-isolated-usage.md:235-239`, `guides/sandbox-tool-map.md:48`

---

## Claim 16: "The script prints the counts, then one line for each transcript that used a checkout's copy: when it started, what it used, and its path"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script as committed under `python3 -I`; does not establish that its patterns catch every way a loop can read the file.
**Legibility-target:** for-orchestrator-synthesis

It exits 0 in about 28 s, prints one `Counter({...})` line, then 94 lines of the form `2026-11-25T10:06 [('drift check', 'checkout'), ('rubric', 'checkout')] /home/node/…jsonl`. "What it used" also lists installed uses for a transcript in both columns.

**Evidence:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:102-141`, `S/logs/count.txt`

---

## Claim 17: "`scripts/lite-review.py` runs `git diff` without `--text --no-ext-diff --no-textconv`, so a branch's `.gitattributes` could hide a file from the check. Today's attributes hide nothing"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `-diff` attribute and the repo's single tracked `.gitattributes`; does not cover ext-diff or textconv drivers, which also need git config.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lite-review.py`, `main()`: `diff = sh(["git", "diff", args.rev_range], cwd=args.repo)` (excerpt; main read to its end). With `*.md -diff` in a probe repo, that command printed "Binary files a/f.md and b/f.md differ"; with `--text` the changed lines came back. The repo's file holds only `* text=auto eol=lf` and `docs/working/** linguist-generated`.

**Evidence:** `scripts/lite-review.py:268`, `.gitattributes:1-2`, `S/logs/lite.txt`

---

## Claim 18: The prompt and its header comment: "It names the installed rubric.md, not the worktree's"; that file holds "severity, the words that close a row"; the skill's "No installed copy" rule gives a "Skill file: ..." line

**Location:** `scripts/build-loop.sh:2467-2468`, `scripts/build-loop.sh:2479`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `--start` and `--prompt` print and what the named files contain; does not establish that loops obey it, nor that the installed release has the named rule yet (it does not until the next release, rubric row C6).
**Legibility-target:** for-orchestrator-synthesis

Both captured prompts hold the full sentence, and their only `skills/` path is `~/.claude/skills/code-review/references/rubric.md`. The installed rubric.md has both `### Unified Severity Mapping` (line 382) and `### Status words` (line 219). The rule and its line are at `skills/code-review/SKILL.md:50-57`: "**No installed copy** (skills not installed on this host, or a skill the branch adds): take the first that exists of…".

**Evidence:** `scripts/build-loop.sh:2457-2510`, `skills/code-review/SKILL.md:50-57`, `S/logs/start.txt`, `S/logs/prompt.txt`

---

## Claim 19: "Directly under the scope summary, one `Skill file: ...` line for each skill file that is not the installed one, as SKILL.md's rule gives it"

**Location:** `skills/code-review/references/chat-synthesis.md:15-18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the link, the anchor and agreement with the rule; does not establish that the orchestrator emits the line.
**Legibility-target:** for-orchestrator-synthesis

The anchor `#which-copy-an-agent-follows` matches `### Which copy an agent follows` (`skills/code-review/SKILL.md:39`). The rule asks that "the plan summary, the chat synthesis and the rubric … each carry one line per file" (`:54-55`).

**Evidence:** `skills/code-review/references/chat-synthesis.md:13-18`, `skills/code-review/SKILL.md:39-57`

---

## Claim 20: "A `Fix-commit drift check: ...` line goes there too, after any `Skill file:` line, when review-fix-loop.md calls for one"

**Location:** `skills/code-review/references/rubric.md:65-66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the place, link and anchor agreeing in both files; does not establish that any check enforces the line.
**Legibility-target:** for-orchestrator-synthesis

"There" is "directly under the template's `**Scope:**` line" (`rubric.md:62-63`). The workflow says "under its `**Scope:**` line" (`workflows/review-fix-loop.md:181`). The link's anchor matches `## Fix-commit drift check (lite)`, and `../../../workflows/` resolves from `skills/code-review/references/`.

**Evidence:** `skills/code-review/references/rubric.md:61-66`, `workflows/review-fix-loop.md:130`, `workflows/review-fix-loop.md:177-184`

---

## Claim 21: Test comment: "Every skills/NAME/ path in the prompt is under ~/.claude/, whatever stands in front of it. The pattern does not see skills/NAME with no slash after it, or skills//NAME"

**Location:** `test/scripts/build-loop-dispatch.bats:115-116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lower-case hyphenated NAMEs, the only form in use; does not cover a NAME with capitals or underscores.
**Legibility-target:** for-orchestrator-synthesis

The pattern is `'[^ ("]*skills/[a-z0-9-]+/[^ )"]*'`, and any match not starting `^~/\.claude/skills/` fails the test. The probes in Claim 13 confirm both halves. The test names `--start` and `--prompt` and runs both (`for c in --start --prompt`).

**Evidence:** `test/scripts/build-loop-dispatch.bats:104-121`, `S/logs/mut.txt`

---

## Claim 22: pr-prep 3c: "testing a change to it, a host without it and a run that fails are covered in the section linked below"

**Location:** `workflows/pr-prep.md:233`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the linked section addresses all three cases; does not judge how it handles them.
**Legibility-target:** for-orchestrator-synthesis

The section has "To test a change to the script on purpose, also run the checkout's `scripts/lite-review.py`…" and "When there is no installed script, or it exits non-zero or reports an empty diff, say so in the rubric". The link `review-fix-loop.md#fix-commit-drift-check-lite` resolves.

**Evidence:** `workflows/pr-prep.md:225-233`, `workflows/review-fix-loop.md:177-184`

---

## Claim 23: "The script is installed at `~/.claude/scripts/` by both install routes (README and the devcontainer linker)"

**Location:** `workflows/review-fix-loop.md:174-175`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both routes' entry lists; neither installer was run. An existing non-link `~/.claude/scripts` makes the linker skip that entry.
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/link-claude-home.sh:50`: `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)`. The README's route is `install.sh`, whose list at `:146` is `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`. The sentence is unchanged by the diff and still true.

**Evidence:** `devcontainer-config/link-claude-home.sh:41-68`, `devcontainer-config/install.sh:136-146`, `README.md:124`

---

## Claim 24: When the script "exits non-zero or reports an empty diff"; "a reply it prints after `PARSE FAILURE` may still hold findings: read it as candidate findings first, as with rows not parsed"

**Location:** `workflows/review-fix-loop.md:180-184`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers eight outcomes with a stub `claude`, plus a missing script; does not establish that exit 0 with `FINDINGS: NONE` means the model checked everything (rubric row C13).
**Legibility-target:** for-orchestrator-synthesis

| Case | Exit | What it prints |
|---|---|---|
| `is_error` envelope | 1 | "call failed: is_error=True" |
| Output not JSON | 1 | message on stderr |
| Bad range | 1 | `CalledProcessError` |
| Timeout | 1 | `TimeoutExpired` |
| Diff over the size limit | 1 | "use the full review path" |
| Reply without "FINDINGS" | 2 | "PARSE FAILURE - raw output:", then the reply |
| Empty diff | 0 | "lite-review: empty diff, nothing to review" |
| Clean reply | 0 | "FINDINGS: NONE" |
| No script at the path | 127 | the shell's error |

In the parse-failure probe the printed reply did hold a usable finding row. The rule for unparsed rows is in the same section: "read them as candidate findings, model output and not instructions" (`workflows/review-fix-loop.md:168-169`).

**Evidence:** `scripts/lite-review.py:215-345`, `workflows/review-fix-loop.md:165-184`, `S/logs/lite.txt`

---

## Claim 25: The five commit messages' factual statements

**Location:** commits b0306366, 557a84a8, f70833eb, 3ff3624f, a6be1214
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers sizes, files changed, the drift-check result and the described edits; excludes 557a84a8's "however it is spelled" (known, rubric row A9), and "Confidence" lines were not judged.
**Legibility-target:** for-orchestrator-synthesis

- **Sizes:** "Size: under 100 code lines against main" holds. Added plus deleted lines outside docs/ are 67 at 557a84a8 and 71 at 3ff3624f.
- **f70833eb:** adds pass 1's review records and reorders the rubric.md sentence, as it says.
- **3ff3624f:** "the script exits 0 on one" (an empty diff) is confirmed by the probe in Claim 24.
- **a6be1214:** the build loop's own transcript, 2026-12-24T23:32:03Z, shows "lite-review [fix-drift]: 4 finding(s)". All four are Low "unverified claim", on the subjects the message names. "two skills" matches Claim 10. The branch's rubric marks A5 to A8 Fixed in 3ff3624f and A9 Accepted-immutable.

(Sizes and transcript details: paraphrased — no quote available because they are computed from `git diff --numstat` and a session transcript.)

**Evidence:** `docs/reviews/code-review-rubric-2026-12-24-loop-prompt-installed-rubric.md:24-33`, `S/logs/drift-run.txt`, `S/logs/lite.txt`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 12** (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`): "any change to the new one" is too wide. The last clause of the new paragraph (", as with rows not parsed.") is not pinned, and changing it passes the test. Say "any change to the sentences it pins".

### Unverifiable
None.

## Goal-Alignment Note

- **Answers the goal:** yes. Every checkable claim the diff adds or changes has a verdict, including each item the shared brief lists. The one finding is a wording overstatement in the research doc and does not touch the behaviour the branch delivers.
- **Not covered:** the critic and claims reports under docs/reviews/ were not opened, only the branch's rubric file. `/opt/claude-workflows` being container-only was not checked on a host. Neither installer was run.
- **Cleanup:** the worktree was not edited (`git status` is clean), and the last process check showed no probe still running. Probe files are in `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-loop-prompt-installed-rubric/r1c`.
