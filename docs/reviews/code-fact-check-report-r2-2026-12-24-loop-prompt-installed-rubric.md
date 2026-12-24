Commit: f70833eb

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-loop-prompt-installed-rubric (claude-workflows)
**Scope:** `git diff 4e7d61e5..HEAD`, branch fix/loop-prompt-installed-rubric, plus its three commit messages; replicate 2 of 3
**Checked:** 2026-12-24
**Total claims checked:** 27
**Summary:** 23 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

The hallucination pattern log was read; no claim matches a logged pattern. No Incorrect verdict, so nothing qualifies for the log. The other replicates' report files appeared in `docs/reviews/` during this run. I did not open them.

**Provenance for executed claims.** All logs are under `D` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-loop-prompt-installed-rubric/r2`. They are in scratch because the brief allows no other files, so copy them if they must last. The branch worktree was not edited; changed-text runs used a clone at f70833eb in `D/mut`.

- **[BASE]** `bats <file>` for four files, cwd `D/mut`, 2026-12-24T15:10:45-08:00, exit 0 each. `build-loop-dispatch` 17 ok, `review-fix-discipline` 12 ok, `subagent-context-delivery` 9 ok, `lite-review-fix-drift-prompt` 15 ok. Logs: `D/base-*.log`.
- **[MUT]** `timeout 590 python3 -I D/mutate.py D/mut`, cwd `D/mut`, 2026-12-24T15:11:53-08:00, exit 124 (my time limit, after 20 of 21 cases). The six short cases, including the one cut off, ran again with `timeout 100 python3 -I mutate2.py D/mut`, cwd `D`, 15:22:09-08:00, exit 0. Logs: `D/mut.log`, `D/mut2.log`.
- **[COUNT]** `timeout 500 python3 -I count.py` (the research doc's script, extracted unchanged), cwd `D`, 2026-12-24T15:09:44-08:00, exit 0. Log: `D/count.out`. The input is the container's transcripts and moves with time.
- **[EXIT]** `timeout 60 bash ex.sh`, cwd `D/p`, 2026-12-24T15:15:43-08:00, exit 0. It runs the installed `lite-review.py` with a stub `claude`. Log: `D/p/ex.log`.
- **[PARSE]** inline zsh probe that sources `scripts/lib/rubric-check.sh` and runs `rubric_parse` on made-up rubrics, plus one `git diff` under a `-diff` attribute. cwd `D/p`, 2026-12-24T15:15:01-08:00, exit 0. Log: `D/p/probe.log`.

---

## Claim 1: "every skill path must be under `~/.claude/`; both spellings now fail the test" (A2) and "The skill's 'No installed copy' rule is not in the installed release yet" (C6)

**Location:** `docs/reviews/code-review-rubric-2026-12-24-loop-prompt-installed-rubric.md:24`
**Type:** Behavioral / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two spellings the row names and today's installed copy; does not establish that every possible spelling fails (Claim 20) or check the pass-1 critics' judgements.
**Legibility-target:** for-orchestrator-synthesis

[MUT] cases "BL added ./skills path" and "BL added worktree path" each fail test 6. For C6, a grep for `Skill file` in the installed `SKILL.md` and `rubric.md` of code-review gives no hit (paraphrased — no quote available because the claim covers absence of text).

**Evidence:** `D/mut.log`, `test/scripts/build-loop-dispatch.bats:116-118`

---

## Claim 2: "Its line … named `skills/code-review/references/rubric.md`, a relative path … `pr-prep.md` step 3c called the checkout's `scripts/lite-review.py` 'the same file' … `~/.claude/skills`, `scripts` and `workflows` link into `/opt/claude-workflows`"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:10-13`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "What exists" bullets and the "Two texts" framing on line 4, read as the prompt and the drift-check step; does not establish that no other text names a branch copy (the routers do, Claim 9).
**Legibility-target:** for-orchestrator-synthesis

At 4e7d61e5, `workflows/pr-prep.md:233` read "(In claude-workflows itself, `scripts/lite-review.py` is the same file.)", and `workflows/review-fix-loop.md:135` read "claude-workflows itself the script is `scripts/lite-review.py`". The prompt says `start every command with "cd $DIR &&"` (`scripts/build-loop.sh:2475`; excerpt ends inside `loop_prompt()`, which continues to its closing brace — read). `ls -la` shows all three links pointing into `/opt/claude-workflows`.

"Two texts" counts the drift-check step once although it sits in two workflow files. The earlier research doc counts it the same way, as its item 2.

**Evidence:** `scripts/build-loop.sh:2471-2499`, `skills/code-review/SKILL.md:39-57`, `docs/working/research-2026-12-23-review-briefs-installed-skills.md:82-85`

---

## Claim 3: "Read `rubric.md` | 76 | 65 … Ran the drift check | 60 | 11"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:17-24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the doc's script counts, as of 2026-12-24T15:09 -0800; does not establish that a loop followed the copy it read (the doc says so), or count drift-check calls where `--repo` is not the first flag.
**Legibility-target:** for-orchestrator-synthesis

[COUNT] printed: `('rubric', 'checkout'): 76, ('rubric', 'installed'): 65, ('drift check', 'checkout'): 60, ('drift check', 'installed'): 12`. The one extra installed run is this branch's own loop. Its only matching call is timed 2026-12-24T23:08:21Z, in the same command that committed 557a84a8, so the doc's 11 was written before it. The figures are also in the "For the dev cycle" section and agree. Counts will move as transcripts age out or are added.

**Evidence:** `D/count.out`, `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:97-142`

---

## Claim 4: "6 of the 125 build-loop merges changed `rubric.md` and 5 changed `lite-review.py`" and "9 of 125 build-loop merges changed one of those two"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers first-parent merges reachable from 4e7d61e5 in the 30 days before its commit time, with "(build-loop" in the subject; does not cover merges with other subjects or another window.
**Legibility-target:** for-orchestrator-synthesis

Counting from git history gave 125 merges. Comparing each merge with its first parent gave 6 for `rubric.md`, 5 for `scripts/lite-review.py`, and 9 for either `pr-prep.md` or `review-fix-loop.md` (paraphrased — no quote available because the result spans 125 commits).

**Evidence:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:26`, `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:55`; git history to 4e7d61e5

---

## Claim 5: "The prompt's review line stays one line, directly under the line that names the review-fix loop … Every one-line `lite-review.py --…` call names `--mode fix-drift`"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:30-31`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two tests named, on the branch tip; does not cover calls through a variable or with flags on a continuation line, which the second test says it does not match.
**Legibility-target:** for-orchestrator-synthesis

The first test takes `grep -A 1 -F "pr-prep's failure-pattern advisory (its Step 0) and its review-fix loop" <<<"$p" | tail -n 1` and looks for the review text there. The second lists `lite-review\.py +--` calls and fails on any without `--mode[ =]fix-drift`. Both pass in [BASE].

**Evidence:** `test/scripts/build-loop-dispatch.bats:85-103`, `test/lite-review-fix-drift-prompt.bats:177-194`, `D/base-build-loop-dispatch.bats.log`, `D/base-lite-review-fix-drift-prompt.bats.log`

---

## Claim 6: "goes under the rubric's Scope line, where the `Skill file:` line goes, not among the first lines that `scripts/lib/rubric-check.sh` reads"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:32`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers where the line goes and whether it changes the parser's output; does not cover `rubric_lines`' git-side checks, which do not depend on it.
**Legibility-target:** for-author

The placement is right and the line is harmless, but the script does not read only the first lines. `rubric_parse` reads the whole file: `while (my $l = <$fh>) {`. It tests every line outside a fence for the runs line: `if ($l =~ $FCA) { push @fcr, $n; $fct = $l if @fcr == 1; }` (excerpts end inside `rubric_parse()` — whole function read).

[PARSE] confirms both points. Adding a `Skill file:` line and a `Fix-commit drift check:` line under Scope left the output byte-identical, and a `Fact-check runs:` line at the end of the file was still read as `runs ok 1, 3`. The new line is safe because it matches none of the parser's patterns, not because of its position.

Precise version: "the parser reads the whole file and does not match this line". If the intended reading was "the first lines, which the script also reads", the sentence is true but unclear.

**Evidence:** `scripts/lib/rubric-check.sh:15-60`, `D/p/probe.log`

---

## Claim 7: "FP-211 … is about rows the drift script dropped without notice"; "same cause as the draft entry in …review-briefs-installed-skills.md"; "its installed `rubric.md` lacked the `Skill file:` paragraph that main has"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:40-44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the entry, the draft entry and the two rubric copies; does not judge whether one entry should cover both.
**Legibility-target:** for-orchestrator-synthesis

FP-211 reads "symptom:lite-review-dropped-numbered-finding-rows-it-could-not-parse-without-notice" (`docs/failure-patterns.md:354`). The draft entry reads "symptom:build-loops-briefed-their-reviewers-with-the-reviewed-worktrees-own-skill-files" (`docs/working/research-2026-12-23-review-briefs-installed-skills.md:97`). Main's `rubric.md` has the `Skill file` text once and the installed copy has none (paraphrased — no quote available because the claim covers absence of text). The gate prints the prompt from its own `loop_prompt`, so the last bullet holds too.

**Evidence:** `docs/failure-patterns.md:354`, `docs/working/research-2026-12-23-review-briefs-installed-skills.md:92-97`, `skills/code-review/references/rubric.md:61-66`

---

## Claim 8: "Constraint H2 … says a cost-saving pre-step falls through to the full step" and "[H1] a change cannot edit the code that reviews it"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:48-51`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paraphrases of the two constraints and what the prompt and workflow say for each choice; does not judge the choices.
**Legibility-target:** for-orchestrator-synthesis

H2: "A cost-saving pre-step instead falls through to the full step" (`docs/constraints.md:6`). H1: "Code that gates, reviews or bounds a change runs from a copy that change cannot edit" (`docs/constraints.md:3`). The prompt points to the "No installed copy" rule without repeating the fallback order, as line 49 says.

**Evidence:** `docs/constraints.md:3-6`, `scripts/build-loop.sh:2479`, `workflows/review-fix-loop.md:177-182`

---

## Claim 9: "Nine router skills, `pr-prep` among them, say to read the installed workflow 'or this repo's own file when working inside claude-workflows'" and "The prompt's `handoff: ready` line also names `workflows/review-fix-loop.md` by a relative path"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:53-62`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count, the quoted wording and the ready line; does not establish the predicted costs in the answers table.
**Legibility-target:** for-orchestrator-synthesis

With line wraps collapsed, exactly nine `skills/*/SKILL.md` files hold the phrase: branch-strategy, codebase-onboarding, divergent-design, parallel-worktrees, pr-prep, research-plan-implement, spike, task-decomposition and user-testing-workflow (paraphrased — no quote available because the wording is wrapped across nine files). The ready line reads "one of the exit conditions in workflows/review-fix-loop.md" (`scripts/build-loop.sh:2489`).

**Evidence:** `skills/pr-prep/SKILL.md:20`, `scripts/build-loop.sh:2489`

---

## Claim 10: "the prompt test refuses any `skills/` path not under `~/.claude/`"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the test's pattern matches; does not dispute that the original relative path is refused, which it is.
**Legibility-target:** for-author

The test extracts paths with `grep -oE '[^ ("]*skills/[a-z0-9-]+/[^ )"]*'`, so it sees only `skills/NAME/` with one slash and a trailing slash. In [MUT], adding "See skills/code-review." or "See skills//code-review/SKILL.md." to the prompt left all 17 tests passing. `./skills/…`, `../wt/skills/…`, `$DIR/skills/…` and a quoted path were all refused.

Precise version: "refuses any `skills/NAME/…` path not under `~/.claude/`". The failure mode the sentence is about ("the relative path comes back") is covered. The sentence's other two parts hold: the drift-check test and the three missing-copy tests exist and fail as described (Claim 11).

**Evidence:** `test/scripts/build-loop-dispatch.bats:116-118`, `D/mut.log`

---

## Claim 11: "with the prompt, either workflow or the chat format put back to its old text, a test fails. Single changes that each fail at least one test: …"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each old text and each listed single change; the doc does not quote its "weaker wordings", so I used my own for `pr-prep.md`, `chat-synthesis.md` and `rubric.md`.
**Legibility-target:** for-orchestrator-synthesis

[MUT] results, each with at least one `not ok`:

- **Old text from 4e7d61e5:** `build-loop.sh` (tests 5 and 6), `review-fix-loop.md`, `pr-prep.md`, `chat-synthesis.md`, and also `rubric.md`.
- **Prompt:** relative path; no "never from a copy in your worktree"; no "never use another copy without that line"; added `./skills/…`; added worktree path.
- **`review-fix-loop.md`:** no "in claude-workflows too"; "can replace the installed run"; missing or failed script only noted.
- **Weaker wording:** one each in the other three files.

The unchanged branch passes the same files ([BASE]).

**Evidence:** `D/mut.log`, `D/mut2.log`, `D/base-review-fix-discipline.bats.log`, `D/base-subagent-context-delivery.bats.log`

---

## Claim 12: "No guide needs a matching line: none names the drift check's script as a step. `guides/cc-isolated-usage.md` mentions `scripts/lite-review.py` only for how it calls `claude`."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:75`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `guides/`, searched for "lite-review", "drift check" and "fix-drift"; does not cover `README.md` or `devcontainer-config/`.
**Legibility-target:** for-orchestrator-synthesis

The only hit is `guides/cc-isolated-usage.md:237`: "harness's two keep project settings out by other means: `scripts/lite-review.py`", continuing "runs in an empty temp directory".

**Evidence:** `guides/cc-isolated-usage.md:235-239`

---

## Claim 13: "The script prints the counts, then one line for each transcript that used a checkout's copy: when it started, what it used, and its path."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:99-142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's output shape and its loop filter; does not establish that it catches every way to read the file or order the flags.
**Legibility-target:** for-orchestrator-synthesis

[COUNT] printed one `Counter(...)` line, then 94 lines sorted by start time, such as `2026-11-25T10:06 [('drift check', 'checkout'), ('rubric', 'checkout')] …agent-adc8ab75d63b5779f.jsonl`. The filter is `if not re.search(r"You are (?:the build loop for docs/working/briefs/|a build loop\b)", first): continue`, which matches "a transcript counts when its first message starts a loop".

**Evidence:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:101-142`, `D/count.out`

---

## Claim 14: "`scripts/lite-review.py` runs `git diff` without `--text --no-ext-diff --no-textconv`, so a branch's `.gitattributes` could hide a file from the check. Today's attributes hide nothing."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the call, the `-diff` route and the tracked attributes today; does not cover ext-diff or textconv drivers, which also need git config.
**Legibility-target:** for-orchestrator-synthesis

The call is `diff = sh(["git", "diff", args.rev_range], cwd=args.repo)` in `main()` (excerpt ends inside `main()` — whole function read). In [PARSE], a `f -diff` attribute turned the change into "Binary files a/f and b/f differ". The repo's `.gitattributes` holds only `* text=auto eol=lf` and `docs/working/** linguist-generated`, and `git check-attr diff filter` over all tracked files reports nothing set.

**Evidence:** `scripts/lite-review.py:1`, `.gitattributes:1-2`, `D/p/probe.log`

---

## Claim 15: "It names the installed rubric.md, not the worktree's (brief 2026-12-24-loop-prompt-installed-rubric; H1)."

**Location:** `scripts/build-loop.sh:2467-2468`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the review line and the brief and constraint cited; does not cover the ready line, which still names a workflow by relative path (Claim 9).
**Legibility-target:** for-orchestrator-synthesis

The review line holds `(~/.claude/skills/code-review/references/rubric.md)` (`scripts/build-loop.sh:2479`; excerpt ends inside `loop_prompt()` — read to its end). The brief exists, and its motive cites H1.

**Evidence:** `scripts/build-loop.sh:2457-2499`, `docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md`

---

## Claim 16: "Take the rules that judge your work (severity, the words that close a row) from that installed file, never from a copy in your worktree, which your branch can change."

**Location:** `scripts/build-loop.sh:2479`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that `rubric.md` holds both rule sets and that `--start` and `--prompt` print the sentence with a literal `~/.claude/` path; does not establish that the installed copy matches main (the research doc says it can be older).
**Legibility-target:** for-orchestrator-synthesis

`rubric.md` has "### Unified Severity Mapping" and "### Status words", the second opening "A Status cell in a new rubric starts with one of these words". Test 6 runs both commands in a throwaway repo and finds the sentence each time ([BASE], ok). The path does not depend on the project having a `skills/` folder.

**Evidence:** `skills/code-review/references/rubric.md:226-247`, `skills/code-review/references/rubric.md:389`, `test/scripts/build-loop-dispatch.bats:105-120`, `D/base-build-loop-dispatch.bats.log`

---

## Claim 17: "If the code-review skill is not installed, follow its 'No installed copy' rule and put the 'Skill file: ...' line it gives in your rubric"

**Location:** `scripts/build-loop.sh:2479`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the rule and line exist in the branch's `SKILL.md` as described; does not establish that a loop with no installed skill can find the rule outside claude-workflows, or that the current installed release has it (it does not, Claim 1).
**Legibility-target:** for-orchestrator-synthesis

`skills/code-review/SKILL.md:50-57` has "**No installed copy** (skills not installed on this host, or a skill the branch adds)" and "the rubric (directly under its `**Scope:**` line) each carry one line per file, `Skill file: <name> from <path>, not installed`". The prompt's "never use another copy without that line" matches the rule's "Never use such a file quietly".

**Evidence:** `skills/code-review/SKILL.md:39-57`

---

## Claim 18: "Directly under the scope summary, one `Skill file: ...` line for each skill file that is not the installed one, as [SKILL.md's rule](../SKILL.md#which-copy-an-agent-follows) gives it."

**Location:** `skills/code-review/references/chat-synthesis.md:15-18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the link, its anchor and agreement with the rule; does not establish that runs write the line.
**Legibility-target:** for-orchestrator-synthesis

The target heading is "### Which copy an agent follows" (`skills/code-review/SKILL.md:39`). The rule names "the chat synthesis" as a carrier with "one line per file". The new paragraph follows the "**Scope summary:**" paragraph.

**Evidence:** `skills/code-review/references/chat-synthesis.md:13-18`, `skills/code-review/SKILL.md:39-57`

---

## Claim 19: "A `Fix-commit drift check: ...` line goes there too, after any `Skill file:` line, when [review-fix-loop.md](../../../workflows/review-fix-loop.md#fix-commit-drift-check-lite) calls for one."

**Location:** `skills/code-review/references/rubric.md:65-66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the place, link, anchor and that the linked section calls for the line; its effect on the parser is Claim 23.
**Legibility-target:** for-orchestrator-synthesis

The path resolves, and the heading "## Fix-commit drift check (lite)" gives that anchor. "There" is "directly under the template's `**Scope:**` line" (`rubric.md:62-63`), and the linked section says "under its `**Scope:**` line".

**Evidence:** `skills/code-review/references/rubric.md:61-66`, `workflows/review-fix-loop.md:128`, `workflows/review-fix-loop.md:177-182`

---

## Claim 20: "Every skills/NAME/ path in the prompt is under ~/.claude/, so none is the worktree's, however it is spelled."

**Location:** `test/scripts/build-loop-dispatch.bats:115`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comment against the check beneath it; does not dispute that today's prompt has no worktree skill path.
**Legibility-target:** for-author

The first half is what the check enforces. "However it is spelled" is wider than the pattern `[^ ("]*skills/[a-z0-9-]+/[^ )"]*`: `skills/code-review` with no trailing slash and `skills//code-review/SKILL.md` both passed the test ([MUT], exit 0, no `not ok`). Precise version: "…so no `skills/NAME/` path is the worktree's, whatever stands in front of it".

**Evidence:** `test/scripts/build-loop-dispatch.bats:105-120`, `D/mut.log`

---

## Claim 21: "testing a change to it, and a host without it, are covered in the section linked below"

**Location:** `workflows/pr-prep.md:233`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the linked section treats both cases; does not cover the unchanged rest of the paragraph.
**Legibility-target:** for-orchestrator-synthesis

The paragraph ends with a link to `review-fix-loop.md#fix-commit-drift-check-lite`. That section says "To test a change to the script on purpose, also run the checkout's `scripts/lite-review.py`" and "When there is no installed script, or it exits non-zero, say so in the rubric".

**Evidence:** `workflows/pr-prep.md:227-233`, `workflows/review-fix-loop.md:177-182`

---

## Claim 22: "Which copy runs. The installed script, in claude-workflows too" and "The script is installed at `~/.claude/scripts/` by both install routes (README and the devcontainer linker)"

**Location:** `workflows/review-fix-loop.md:174-180`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both routes' file lists and that the command shown is the installed path; I did not run `install.sh` or the linker, and the README's per-project symlink route for other tools does not include `scripts`.
**Legibility-target:** for-orchestrator-synthesis

The README's route copies "`skills`, `workflows`, `guides`, `patterns`, `hooks` and `scripts` into `~/.claude`" (`README.md:18-19`), and `install.sh` stages `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`. The linker has `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh:50`). In this container the link is in place.

**Evidence:** `README.md:16-20`, `devcontainer-config/install.sh:130-146`, `devcontainer-config/link-claude-home.sh:50`

---

## Claim 23: "When there is no installed script, or it exits non-zero, say so in the rubric under its `**Scope:**` line (`Fix-commit drift check: not done, <reason>`) and go on to the full pass."

**Location:** `workflows/review-fix-loop.md:180-182`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that a non-zero exit marks the failures tried and that the line does not change the gate's reading; does not cover a reply with unparsed rows, which exits 0 by design and is described earlier in the section.
**Legibility-target:** for-orchestrator-synthesis

[EXIT] on the installed script, which is identical to the branch's:

| Case | Exit |
|---|---|
| `claude` missing | 1 |
| `is_error` envelope ("Not logged in") while `claude` itself exits 0 | 1 |
| Output not JSON | 1 |
| Reply with no FINDINGS | 2 |
| Bad range | 1 |
| Script path absent | 127 |
| Clean reply | 0 |
| Empty diff | 0 |

In [PARSE], `rubric_parse` gave byte-identical output with and without the line under Scope.

**Evidence:** `scripts/lite-review.py:1`, `scripts/lib/rubric-check.sh:15-60`, `D/p/ex.log`, `D/p/probe.log`

---

## Claim 24: commit b0306366: "The loop prompt named rubric.md by a relative path, which in a worktree is the branch's own copy. It now names the installed file … The router skills are unchanged"

**Location:** commit b0306366
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against the branch diff; its "with no installed lite-review.py" note is checked in Claim 23.
**Legibility-target:** for-orchestrator-synthesis

The diff replaces `(skills/code-review/references/rubric.md)` with `(~/.claude/skills/code-review/references/rubric.md)`. The only `skills/` files changed on the branch are the two code-review references (paraphrased — no quote available because the claim covers absence of changes).

**Evidence:** `scripts/build-loop.sh:2479`, `skills/code-review/references/chat-synthesis.md:15-18`

---

## Claim 25a: commit 557a84a8: "The prompt test refuses any skill path outside the installed folder, however it is spelled."

**Location:** commit 557a84a8
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sentence against the test at the branch tip; same residue as Claim 20.
**Legibility-target:** for-author

Two spellings pass the test: `skills/code-review` with no trailing slash, and `skills//code-review/SKILL.md` ([MUT]). A pushed or kept commit message cannot be edited here without a rewrite, so correcting Claims 10 and 20 is the practical fix.

**Evidence:** `test/scripts/build-loop-dispatch.bats:116-118`, `D/mut.log`

---

## Claim 25b: commit 557a84a8: "The rubric format now names the 'Fix-commit drift check:' line, which also covers a script that ran and failed … counts cover build loops only … Size: under 100 code lines against main."

**Location:** commit 557a84a8
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the remaining statements of the message; "(rubric A4)" exists and matches.
**Legibility-target:** for-orchestrator-synthesis

The section says "or it exits non-zero" (`workflows/review-fix-loop.md:180-181`), and the count script skips any transcript whose first message is not a loop's (Claim 13). At 557a84a8 the non-`docs/` numstat is 61 added and 6 removed lines, 67 in all.

**Evidence:** `workflows/review-fix-loop.md:177-182`, `docs/reviews/code-review-rubric-2026-12-24-loop-prompt-installed-rubric.md:25`

---

## Claim 26: commit f70833eb: "From the drift check over 557a84a8; its other finding (how lite-review.py calls git diff) was checked against the script and holds. Adds pass 1's review records."

**Location:** commit f70833eb
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the check's recorded output and the claim it questioned; the range run was b0306366..HEAD, which is 557a84a8 alone.
**Legibility-target:** for-orchestrator-synthesis

The loop's transcript shows the installed script printing `lite-review [fix-drift]: 2 finding(s)`: one on the `git diff` note, one titled `"goes after it" has no clear antecedent`, which this commit fixes. The `git diff` note is true (Claim 14). The branch adds four review files under `docs/reviews/`.

**Evidence:** `skills/code-review/references/rubric.md:65-66`, `scripts/lite-review.py:1`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:32`): `rubric-check.sh` reads the whole rubric, not its first lines; the new line is safe because no pattern matches it.
- **Claim 10** (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`): the test refuses `skills/NAME/…` paths, not "any `skills/` path".
- **Claim 20** (`test/scripts/build-loop-dispatch.bats:115`): "however it is spelled" is too wide; no trailing slash and a double slash both pass.
- **Claim 25a** (commit 557a84a8): the same overstatement in the commit message, which cannot be corrected in place.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion restated:** a report in the code-fact-check skill's format that verdicts every checkable claim the diff adds or changes.
- **Answered:** yes. 27 verdicts cover the prompt, both workflows, both references, the tests, the research doc and the three commit messages. For the pass-1 review records I checked only the statements about code in rubric rows A2 and C6. I did not verdict the pass-1 critic and fact-check reports line by line.
- **Out of scope:** the choices themselves, the router question, and the predicted costs in the research doc's answers table.
- **Escalate:** Claims 10, 20 and 25a are one defect in three places, so count them once. The execution logs are only in the scratch directory named above.
