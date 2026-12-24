Commit: f70833eb

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-loop-prompt-installed-rubric (claude-workflows)
**Scope:** `git diff 4e7d61e5..HEAD` (whole branch, HEAD f70833eb), its three commit messages, and code-fact statements in the pass 1 rubric, API and security records
**Checked:** 2026-12-24
**Total claims checked:** 24
**Summary:** 21 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Notes for the reader:
- `R1` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-loop-prompt-installed-rubric/r1`. The executed logs and scripts are there. This scratch directory is not durable.
- Mutations ran in a throwaway clone, `R1/c`, at f70833eb. The worktree was not edited.
- The branch's pass 1 fact-check report was not opened. The pass 1 rubric and the two critiques were read last, after the main checks. They quote some pass 1 fact-check results.
- `docs/reviews/hallucination-patterns.md` was read. No claim matches a logged pattern, and no new entry is needed.

---

## Claim 1: "Size: under 100 code lines against main." / "The prompt test refuses any skill path outside the installed folder, however it is spelled." (commit 557a84a8)

Split, because the parts earn different verdicts.

## Claim 1a: "Size: under 100 code lines against main."

**Location:** commit `557a84a8` (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers added plus removed lines under `scripts/`, `skills/`, `test/` and `workflows/` at 557a84a8; does not establish the size with docs and review records counted.
**Legibility-target:** for-orchestrator-synthesis

The numstat rows are 3+2, 5+0, 2+0, 19+1, 20+0, 3+0, 1+1 and 8+2. That is 61 added and 6 removed (paraphrased — no quote available because this is git output, not source).

Command: `git diff --numstat 4e7d61e5 557a84a8 -- scripts skills test workflows`; cwd: the worktree; exit 0; 2026-12-24T15:13 -0800. This output was not saved to a file; the command is deterministic.

**Evidence:** commit `557a84a8`

## Claim 1b: "The prompt test refuses any skill path outside the installed folder, however it is spelled."

**Location:** commit `557a84a8` (message)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which path spellings, added to the prompt's review line, make the new test fail; does not establish anything about paths a loop opens at run time.
**Legibility-target:** for-author

The pattern needs a lower-case directory name and a trailing slash after `skills/`, and then checks only the prefix:

```bash
# test/scripts/build-loop-dispatch.bats:116-118 (excerpt; the enclosing @test starts at :104 and ends at :120 — read)
run grep -oE '[^ ("]*skills/[a-z0-9-]+/[^ )"]*' <<<"$p"
[ "$status" -eq 0 ] || { echo "no skill path found"; show; return 1; }
! grep -vE '^~/\.claude/skills/' <<<"$output" || { echo "not the installed path"; return 1; }
```

| Added to the prompt | Test result |
|---|---|
| `skills/code-review/references/rubric.md` | fails, as claimed |
| `./skills/code-review/references/rubric.md` | fails, as claimed |
| `$DIR/skills/code-review/references/rubric.md` | fails, as claimed |
| `skills/code-review` (no trailing slash) | passes |
| `./skills/SKILL.md` (no name directory) | passes |
| `~/.claude/skills/../../wt/skills/code-review/x.md` | passes |

Precise version: it refuses any `skills/NAME/…` path that does not start with `~/.claude/skills/`. The realistic slips, a relative, `./` or worktree path to a skill's file, are all caught.

Command: `bash R1/mut.sh`, then `bash R1/p2.sh R1`; cwd `R1/c`; exit 0 for both scripts; 2026-12-24T15:11:35 and 15:13:15 -0800. In p2.sh, the inner bats exits were 1, 0, 0, 0.

**Evidence:** `test/scripts/build-loop-dispatch.bats:104-120`, `R1/mut.txt`, `R1/p2.txt`

---

## Claim 2: "its other finding (how lite-review.py calls git diff) was checked against the script and holds. Adds pass 1's review records." (commit f70833eb)

**Location:** commit `f70833eb` (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how the script calls `git diff` and which files the commit adds; does not establish what the drift check actually printed, since its output is not in the repo.
**Legibility-target:** for-orchestrator-synthesis

`diff = sh(["git", "diff", args.rev_range], cwd=args.repo)` (`scripts/lite-review.py`, in `main()`; function read to its end). None of the three flags is present. The commit adds the API, security, fact-check and rubric records and changes one line each in `rubric.md` and `review-fix-discipline.bats` (paraphrased — no quote available because this is `git diff --stat` output).

**Evidence:** `scripts/lite-review.py` (`main`), commit `f70833eb`

---

## Claim 3: "The loop prompt named rubric.md by a relative path … It now names the installed file and says what to write when there is none. pr-prep and the review-fix loop run the installed lite-review.py in claude-workflows too … The chat synthesis has a place for the "Skill file:" line." (commit b0306366; also the research doc's "What exists")

**Location:** commit `b0306366`; `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:10-12`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old and new texts of the prompt, both workflows and the chat format; does not establish that a loop obeys them.
**Legibility-target:** for-orchestrator-synthesis

- Old prompt: `"Fact-check runs:" line (skills/code-review/references/rubric.md)`. New: `(~/.claude/skills/code-review/references/rubric.md)` (`scripts/build-loop.sh:2479`).
- The prompt does send every command to the worktree: `start every command with "cd $DIR &&"` (`scripts/build-loop.sh`, `loop_prompt`).
- Old pr-prep text: "(In claude-workflows itself, `scripts/lite-review.py` is the same file.)". Old review-fix-loop text: "in claude-workflows itself the script is `scripts/lite-review.py`". Both are removed lines of the diff.
- The old `chat-synthesis.md` had no `Skill file` text (paraphrased — no quote available because the claim is about absence; grep at 4e7d61e5 counted 0).

**Evidence:** `scripts/build-loop.sh:2471-2500`, `workflows/pr-prep.md:233`, `workflows/review-fix-loop.md:132-134`, `skills/code-review/references/chat-synthesis.md:15-18`

---

## Claim 4: "The script itself fails loudly" / "The installed and branch copies of `lite-review.py` are byte-identical" / "In this container, the installed rubric reference is not writable by the uid a build loop runs as."

**Location:** `docs/reviews/security-review-2026-12-24-loop-prompt-installed-rubric.md` (Finding 4, Endorsement Claims)
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's exit codes under seven stubbed inputs, `cmp` of the two copies, and `test -w` on the installed rubric in this container; does not establish other hosts, the next release, or that the `~/.claude/skills` link cannot be repointed.
**Legibility-target:** for-orchestrator-synthesis

- `cmp` found no difference between the copies.
- `test -w` on the installed `rubric.md` returned 1, so it is not writable.
- Exit codes are listed under Claim 21.

Command: `bash R1/lite.sh R1 <worktree>`; cwd `R1/x/repo`; exit 0; 2026-12-24T15:12:56 -0800. The `cmp` and `test -w` outputs were not saved to a file.

**Evidence:** `scripts/lite-review.py`, `R1/lite.txt`

---

## Claim 5: "Nothing is hidden today" / A2 "both spellings now fail the test" / A4 the exit conditions still come from the branch's workflow

**Location:** `docs/reviews/code-review-rubric-2026-12-24-loop-prompt-installed-rubric.md:23-25,37`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows A2, A4 and C4 where they state facts about the code; does not establish the tiering or the dispositions.
**Legibility-target:** for-orchestrator-synthesis

- **A2:** `./skills/…` and `$DIR/skills/…` each made one dispatch test fail.
- **A4:** `the exit conditions in workflows/review-fix-loop.md` (`scripts/build-loop.sh:2489`) is still relative, and `or this repo's own file when working inside` is at `skills/pr-prep/SKILL.md:20`.
- **C4:** `.gitattributes` holds only `* text=auto eol=lf` and `docs/working/** linguist-generated`.

Command: `bash R1/mut.sh`; cwd `R1/c`; exit 0; 2026-12-24T15:11:35 -0800.

**Evidence:** `scripts/build-loop.sh:2489`, `skills/pr-prep/SKILL.md:20`, `.gitattributes`, `R1/mut.txt`

---

## Claim 6: "`~/.claude/skills`, `scripts` and `workflows` link into `/opt/claude-workflows`, the image payload."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:13`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this container; does not establish a bare host, where `install.sh` makes copies.
**Legibility-target:** for-orchestrator-synthesis

`ls -la` shows all three as symlinks into `/opt/claude-workflows/` (paraphrased — no quote available because this is directory state, not source). The linker makes them: `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh`).

**Evidence:** `devcontainer-config/link-claude-home.sh:38-65`

---

## Claim 7: Transcript counts: rubric 76 checkout / 65 installed; drift check 60 checkout / 11 installed; "a transcript counts when its first message starts a loop"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:17-24,99`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the document's own script prints on this container's transcripts; does not establish that a counted loop followed the copy it read (the doc says so itself), or that every shell form of reading the file is matched.
**Legibility-target:** for-orchestrator-synthesis

The script printed rubric 76 / 65 and drift check 60 / 12. The one extra installed drift check is consistent with transcripts still growing, and the other three figures match exactly. The script filters as described: `if not re.search(r"You are (?:the build loop for docs/working/briefs/|a build loop\b)", first): continue` (the script block in the research doc; quoted with its line break joined; whole script read).

Command: `python3 -I s.py` (the doc's block, extracted unchanged); cwd `R1`; exit 0; 2026-12-24T15:09:54 -0800. The input varies with time: true as of that run.

**Evidence:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:101-142`, `R1/counts.txt`

---

## Claim 8: "6 of the 125 build-loop merges changed `rubric.md` and 5 changed `lite-review.py`" / "9 of 125 build-loop merges changed one of those two"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:26,55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers first-parent merges of the last 30 days at 4e7d61e5, taking a build-loop merge to be a non-dev-cycle merge that also changes a file in `docs/working/briefs/`; does not establish that each one was made by a loop.
**Legibility-target:** for-orchestrator-synthesis

Of 508 merges, 132 are not `chore/dev-cycle…`, and 125 of those change a brief. The merges that touch the files number 6 (`rubric.md`), 5 (`lite-review.py`) and 9 (either workflow) (paraphrased — no quote available because these are counts over git history).

Command: `git log --first-parent --merges --since='30 days ago' … 4e7d61e5`, then `git diff --name-only <merge>^1 <merge>` for each; cwd: the worktree; exit 0; 2026-12-24T15:10 -0800.

**Evidence:** `R1/merges.txt`, `R1/merges.csv`

---

## Claim 9: "The prompt's review line stays one line, directly under the line that names the review-fix loop" / "Every one-line `lite-review.py --…` call names `--mode fix-drift`"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:30-31`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two named tests on HEAD; does not establish calls split over lines or made through a variable, which the second test says it does not match.
**Legibility-target:** for-orchestrator-synthesis

The first is pinned by `l="$(grep -A 1 -F "pr-prep's failure-pattern advisory (its Step 0) and its review-fix loop" <<<"$p" | tail -n 1)"` (`test/scripts/build-loop-dispatch.bats:94`). The second is pinned by `grep -vE -- '--mode[ =]fix-drift'` (`test/lite-review-fix-drift-prompt.bats`, "closeout A10"). Both tests pass.

Command: `bash R1/base.sh R1`; cwd `R1/c`; every bats exit 0; 2026-12-24T15:12:56 -0800.

**Evidence:** `test/scripts/build-loop-dispatch.bats:83-102`, `test/lite-review-fix-drift-prompt.bats:177-195`, `R1/base.txt`

---

## Claim 10: "The new `Fix-commit drift check:` line goes under the rubric's Scope line … not among the first lines that `scripts/lib/rubric-check.sh` reads."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:32`
**Type:** Invariant / Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers what `rubric_parse` prints for a rubric with and without the line; does not establish how code-review's Step 1 or any reader other than `rubric-check.sh` treats it.
**Legibility-target:** for-author

The placement and the conclusion are right: the line does not disturb the check. The wording suggests the parser reads only the top of the file. It reads every line outside a code fence, wherever it stands:

```perl
# scripts/lib/rubric-check.sh, rubric_parse (excerpt; the enclosing loop and function continue — read)
while (my $l = <$fh>) {
  ...
  if ($l =~ $FCA) { push @fcr, $n; $fct = $l if @fcr == 1; }
```

The line is harmless because it matches neither the `fact-check runs` pattern nor a table row, not because of where it sits. Parser output was identical with the line under Scope and with it among the first lines.

Precise version: "`rubric-check.sh` reads the whole file, and this line matches nothing it looks for."

Command: `bash -c 'source "$1"; for f in a b d; do rubric_parse $f.md > $f.out; done' _ <worktree>/scripts/lib/rubric-check.sh`, then `cmp`; cwd `R1`; exit 0; 2026-12-24T15:12:36 -0800.

**Evidence:** `scripts/lib/rubric-check.sh` (`rubric_parse`), `R1/a.out`, `R1/b.out`, `R1/d.out`

---

## Claim 11: FP-211 "is about rows the drift script dropped without notice"; the draft entry in the earlier research doc has the same cause

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:40-42`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both references exist and say this; does not establish that one entry is the right call.
**Legibility-target:** for-orchestrator-synthesis

- `docs/failure-patterns.md:354`: `symptom:lite-review-dropped-numbered-finding-rows-it-could-not-parse-without-notice…`
- `docs/working/research-2026-12-23-review-briefs-installed-skills.md:97`: `symptom:build-loops-briefed-their-reviewers-with-the-reviewed-worktrees-own-skill-files`

**Evidence:** `docs/failure-patterns.md:354`, `docs/working/research-2026-12-23-review-briefs-installed-skills.md:92-97`

---

## Claim 12: "its installed `rubric.md` lacked the `Skill file:` paragraph that main has"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:43`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the installed payload in this container today; does not establish the state after the next release.
**Legibility-target:** for-orchestrator-synthesis

Main's copy has ``gives (`Skill file: ...`) goes directly`` at `:62`. A grep of the installed copy finds no match (paraphrased — no quote available because the claim is about absence). The installed `code-review/SKILL.md` also has no "No installed copy" text yet.

**Evidence:** `skills/code-review/references/rubric.md:61-64`

---

## Claim 13: "Nine router skills, `pr-prep` among them, say to read the installed workflow "or this repo's own file when working inside claude-workflows"" and the `handoff: ready` line names the workflow by a relative path

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count and the wording; does not establish which copy loops follow in practice.
**Legibility-target:** for-orchestrator-synthesis

The text `or this repo's own file when working inside` appears in branch-strategy, codebase-onboarding, divergent-design, parallel-worktrees, pr-prep, research-plan-implement, spike, task-decomposition and user-testing-workflow: nine. The ready line reads `one of the exit conditions in workflows/review-fix-loop.md` (`scripts/build-loop.sh:2489`, excerpt; the line and heredoc continue — read).

**Evidence:** `skills/pr-prep/SKILL.md:20`, `skills/divergent-design/SKILL.md:43`, `scripts/build-loop.sh:2489`

---

## Claim 14: "Failure modes considered: the relative path comes back (the prompt test refuses any `skills/` path not under `~/.claude/`); a workflow offers the checkout's script again (the drift-check test); the missing-copy case goes quiet (all three tests)."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which reintroduced texts the three tests catch; does not establish run-time behavior of a loop.
**Legibility-target:** for-author

The tests catch the old wordings and the realistic path slips. Two parts are broader than the tests:

- **"any `skills/` path":** `skills/code-review` and `./skills/SKILL.md` pass (see Claim 1b).
- **"offers the checkout's script again":** the refusal matches only the two old phrasings, `'claude-workflows itself,? (the script is )?`scripts/lite-review\.py`'` (`test/skills/review-fix-discipline.bats`; whole test read). I added "In claude-workflows, run `scripts/lite-review.py` for the drift check." to `pr-prep.md`, and the test still passed. The positive pins do catch removing or replacing the current sentences.

Precise version: "refuses any `skills/NAME/…` path not under `~/.claude/`" and "refuses the old wording, or a change to the new one".

Command: `bash R1/p2.sh R1`; cwd `R1/c`; exit 0 (inner bats exits 1, 0, 0, 0, 0); 2026-12-24T15:13:15 -0800.

**Evidence:** `test/scripts/build-loop-dispatch.bats:115-118`, `test/skills/review-fix-discipline.bats:143-161`, `R1/p2.txt`

---

## Claim 15: "Checked: with the prompt, either workflow or the chat format put back to its old text, a test fails. Single changes that each fail at least one test: …"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every old text and every single change the paragraph names; for the "one weaker wording each", covers wordings I chose, since the doc does not quote its own.
**Legibility-target:** for-orchestrator-synthesis

The unmodified tests pass. Each of these made at least one test fail:

- **Old file restored:** `build-loop.sh` (2 tests), `review-fix-loop.md`, `pr-prep.md`, `chat-synthesis.md`, and also `rubric.md`.
- **Prompt:** relative path, no "never from a copy in your worktree", no "never use another copy without that line", added `./skills/…`, added worktree path.
- **`review-fix-loop.md`:** no "in claude-workflows too", "can replace the installed run", a missing or failed script only noted.
- **One weaker wording each:** `pr-prep.md`, `chat-synthesis.md`, `rubric.md`.

(Paraphrased — no quote available because these are test results, not source.)

Command: `bash R1/mut.sh`; cwd `R1/c`; exit 0; 2026-12-24T15:11:35 to 15:12:35 -0800. Read the "N failing" counts in the log. Its per-file `exit=` field is not the bats exit code.

**Evidence:** `R1/mut.txt`, `R1/base.txt`

---

## Claim 16: "No guide needs a matching line: none names the drift check's script as a step. `guides/cc-isolated-usage.md` mentions `scripts/lite-review.py` only for how it calls `claude`."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a grep of `guides/`, `README.md` and `global-instructions/` for `lite-review`, `drift check` and `fix-drift`; does not establish a guide that describes the step in other words.
**Legibility-target:** for-orchestrator-synthesis

The only hit is in the guide named: "harness's two keep project settings out by other means: `scripts/lite-review.py`" / "runs in an empty temp directory" (`guides/cc-isolated-usage.md:237-238`).

**Evidence:** `guides/cc-isolated-usage.md:230-240`

---

## Claim 17: "`scripts/lite-review.py` runs `git diff` without `--text --no-ext-diff --no-textconv`, so a branch's `.gitattributes` could hide a file from the check. Today's attributes hide nothing."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `-diff` attribute and the tracked root `.gitattributes`; does not establish external diff drivers or attributes set outside the repo.
**Legibility-target:** for-orchestrator-synthesis

The call is `sh(["git", "diff", args.rev_range], cwd=args.repo)` (`scripts/lite-review.py`, `main`). In a scratch repo, `*.py -diff` reduced a changed file to `Binary files a/f.py and b/f.py differ`. The repo's attributes set only `text`, `eol` and `linguist-generated`, and `git check-attr diff` reports `unspecified` for the two paths sampled.

Command: `echo '*.py -diff' > .gitattributes; git diff HEAD~1..HEAD`; cwd `R1/x/repo`; exit code not recorded separately; 2026-12-24T15:12:36 -0800. The captured log was overwritten by the later exit-code run, so rerun the command to see the output.

**Evidence:** `scripts/lite-review.py` (`main`), `.gitattributes`

---

## Claim 18: "It names the installed rubric.md, not the worktree's (brief 2026-12-24-loop-prompt-installed-rubric; H1)." and the prompt line it describes

**Location:** `scripts/build-loop.sh:2467-2468,2479`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text `--start` and `--prompt` print, that `rubric.md` holds severity and closing words, and that the named rule exists in this branch's skill; does not establish that the installed release has the rule (it does not yet), or that a loop obeys the line.
**Legibility-target:** for-orchestrator-synthesis

- **Printed text:** both modes print the path and the two new sentences. The tests loop over `--start --prompt` and pass.
- **Severity:** `### Unified Severity Mapping` (`skills/code-review/references/rubric.md:389`).
- **Closing words:** `### Status words` (`:226`), with a table of what each word means.
- **The rule:** `**No installed copy** (skills not installed on this host, or a skill the branch adds): take the` … ``the rubric (directly under its `**Scope:**` line) each carry one line per file`` (`skills/code-review/SKILL.md:50-57`, two excerpts; section read whole).
- **H1:** `Code that gates, reviews or bounds a change runs from a copy that change cannot edit` (`docs/constraints.md:3`).

Command: `bash R1/base.sh R1`; cwd `R1/c`; bats exit 0; 2026-12-24T15:12:56 -0800.

**Evidence:** `scripts/build-loop.sh:2457-2500`, `skills/code-review/SKILL.md:39-57`, `skills/code-review/references/rubric.md:226-240,389-396`, `docs/constraints.md:3`, `R1/base.txt`

---

## Claim 19: chat-synthesis.md: "one `Skill file: ...` line for each skill file that is not the installed one, as SKILL.md's rule gives it"; rubric.md: "A `Fix-commit drift check: ...` line goes there too, after any `Skill file:` line, when review-fix-loop.md calls for one."

**Location:** `skills/code-review/references/chat-synthesis.md:15-18`; `skills/code-review/references/rubric.md:65-66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the places named, the link targets and their anchors, in the checkout and in the installed layout; does not establish that the worked example rubric shows either line.
**Legibility-target:** for-orchestrator-synthesis

- `../SKILL.md#which-copy-an-agent-follows` resolves to `### Which copy an agent follows` (`skills/code-review/SKILL.md:39`). That rule asks for the line in the chat synthesis: "the plan summary, the chat" / "synthesis and the rubric" (`:54-55`).
- `../../../workflows/review-fix-loop.md#fix-commit-drift-check-lite` resolves to `## Fix-commit drift check (lite)`. That section calls for the line "under its `**Scope:**` line".
- `skills/` and `workflows/` are siblings in both the checkout and `/opt/claude-workflows` (paraphrased — no quote available because the claim is about directory layout).

**Evidence:** `skills/code-review/SKILL.md:39-57`, `workflows/review-fix-loop.md:131,177-182`

---

## Claim 20: "Every skills/NAME/ path in the prompt is under ~/.claude/, so none is the worktree's, however it is spelled."

**Location:** `test/scripts/build-loop-dispatch.bats:115`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers lower-case `skills/NAME/…` paths by their prefix, in the prompt the test fixture prints; does not establish paths without a slash after NAME, paths that climb out with `..`, or `workflows/` paths.
**Legibility-target:** for-orchestrator-synthesis

The comment limits itself to `skills/NAME/`, which is what the pattern `[^ ("]*skills/[a-z0-9-]+/[^ )"]*` matches (`:116`). Bare, `./` and worktree-absolute spellings are refused. `~/.claude/skills/../../wt/skills/code-review/x.md` passes, so "however it is spelled" holds only for paths without `..`; that is not a likely honest slip. The project's `docs/constraints.md`, which the real prompt quotes, has no `skills/` path (paraphrased — no quote available because the claim is about absence).

Command: `bash R1/mut.sh` and `bash R1/p2.sh R1`; cwd `R1/c`; exit 0; 2026-12-24T15:11:35 and 15:13:15 -0800.

**Evidence:** `test/scripts/build-loop-dispatch.bats:104-120`, `R1/mut.txt`, `R1/p2.txt`

---

## Claim 21: "When there is no installed script, or it exits non-zero, say so in the rubric … and go on to the full pass."

**Location:** `workflows/review-fix-loop.md:180-182`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that a failed run does exit non-zero, so the condition catches it; does not establish a live `claude` failure, a timeout, or that unparsed rows (exit 0 by design) get a line.
**Legibility-target:** for-orchestrator-synthesis

| Case (stub `claude`) | Exit |
|---|---|
| Envelope with `is_error: true` ("Not logged in") | 1 |
| Reply that never mentions FINDINGS (parse failure) | 2 |
| Output that is not JSON | 1 |
| Bad `--range` | 1 |
| `claude` not on PATH | 1 |
| Clean `FINDINGS: NONE` | 0 |

This fits the code: `if env.get("is_error") or env.get("subtype") != "success": sys.exit(…)` and `if not parse_ok: … return 2` (`scripts/lite-review.py`, `main`; read to its end). It also matches H2: "A cost-saving pre-step instead falls through to the full step" (`docs/constraints.md:6`).

Command: `bash R1/lite.sh R1 <worktree>`; cwd `R1/x/repo`; exit 0; 2026-12-24T15:12:56 -0800.

**Evidence:** `scripts/lite-review.py` (`run_claude`, `result_of`, `main`), `docs/constraints.md:6`, `R1/lite.txt`

---

## Claim 22: "(`--range` is required)" and "The script is installed at `~/.claude/scripts/` by both install routes (README and the devcontainer linker)."

**Location:** `workflows/review-fix-loop.md:134,174-175`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the argument parser and both routes' lists of entries; does not establish an actual host install, which was read and not run.
**Legibility-target:** for-orchestrator-synthesis

- `ap.add_argument("--range", dest="rev_range", required=True,` (`scripts/lite-review.py`, `main`). Leaving it out exits 2 with "the following arguments are required: --range".
- README: "`skills`, `workflows`, `guides`, `patterns`, `hooks` and `scripts` into" / "`~/.claude`" (`README.md:18-19`).
- Linker: `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh`).

Command: `bash R1/lite.sh R1 <worktree>`; cwd `R1/x/repo`; exit 0; 2026-12-24T15:12:56 -0800.

**Evidence:** `README.md:16-20`, `devcontainer-config/link-claude-home.sh:38-65`, `devcontainer-config/install.sh:136-140`, `R1/lite.txt`

---

## Claim 23: "testing a change to it, and a host without it, are covered in the section linked below"

**Location:** `workflows/pr-prep.md:233`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the linked section exists and holds both cases; does not establish that a reader follows the link.
**Legibility-target:** for-orchestrator-synthesis

The paragraph's link goes to `review-fix-loop.md#fix-commit-drift-check-lite`. That section says "To test a change to the script on purpose, also run the" / "checkout's `scripts/lite-review.py` with the same arguments" and "When there is no installed script, or it" / "exits non-zero, say so in the rubric" (`workflows/review-fix-loop.md:177-182`).

**Evidence:** `workflows/pr-prep.md:233`, `workflows/review-fix-loop.md:131-182`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 1b** (commit `557a84a8`): "any skill path … however it is spelled" is broader than the pattern, which needs `skills/NAME/`; `skills/code-review` and `./skills/SKILL.md` pass. It is a landed commit message, so tightening Claim 14's sentence covers it.
- **Claim 10** (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:32`): `rubric-check.sh` reads the whole file, not its first lines; the new line is safe because it matches nothing the parser looks for.
- **Claim 14** (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`): say "any `skills/NAME/…` path", and "the old wording, or a change to the new one" for the drift-check test; a reworded offer of the checkout's script passes it.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check skill's format that verdicts every checkable claim the diff adds or changes.
- **Answered:** yes. All the claims the shared brief lists were checked, along with the commit messages. The counts, test mutations, exit codes and rubric parsing were executed. The review records were covered only for selected statements of fact about the code.
- **Out of scope:** the branch's pass 1 fact-check report was not opened, so its own claims about the code are unchecked. Also not covered: the full test suite, a live `claude` drift check, a real host install, and whether loops obey the prompt.
- **Escalate:** nothing blocks. One fact for the orchestrator: the installed `code-review/SKILL.md` in this container has no "No installed copy" section yet, so the prompt's pointer resolves in the installed skill only after the next release.
