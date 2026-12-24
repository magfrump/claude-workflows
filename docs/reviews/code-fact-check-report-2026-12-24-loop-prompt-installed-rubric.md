# Code Fact-Check Report

**Commit:** f70833eb
**Replication:** k=3
**Repository:** claude-workflows, branch fix/loop-prompt-installed-rubric
**Scope:** `git diff 4e7d61e5..f70833eb` (whole branch) and its commit messages
**Checked:** 2026-12-24
**Total claims checked:** 34
**Summary:** 0 incorrect, 0 stale, 6 mostly accurate, 0 unverifiable, 28 verified

Merged from the three replicate reports, most severe verdict first. Log paths in the claims point to the replicates' scratch folders.

---

## Claim 1: Pass 1 api-consistency review: its quoted evidence and locations

(from r3, its claim 1)

**Location:** `docs/reviews/api-consistency-review-2026-12-24-loop-prompt-installed-rubric.md:1`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited lines as they stood at b0306366, the commit the review is stamped with; does not establish that the line numbers hold at HEAD, or the review's judgements.
**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

I read the cited lines with `git show b0306366:<path>`, and they match. Examples: `skills/draft-review/SKILL.md:387` "- For each skill file that is not the installed one: its `Skill file:` line"; `skills/dev-cycle/SKILL.md:712` "**Drift check** (D2). For each sampled merge a build loop made"; `skills/code-review/references/rubric.md:66` "**Use this exact format.**".

**Evidence:** `skills/draft-review/SKILL.md:387-389`, `skills/dev-cycle/SKILL.md:712`, `skills/code-review/references/rubric.md:61-66` (all at b0306366)

---

## Claim 2: "Nothing is hidden today" / A2 "both spellings now fail the test" / A4 the exit conditions still come from the branch's workflow

(from r1, its claim 5)

**Location:** `docs/reviews/code-review-rubric-2026-12-24-loop-prompt-installed-rubric.md:23-25,37`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows A2, A4 and C4 where they state facts about the code; does not establish the tiering or the dispositions.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the two spellings the row names and today's installed copy; does not establish that every possible spelling fails (Claim 20) or check the pass-1 critics' judgements." · r3: "Covers what the named fixes changed, the two override-log rows and the absent section in the installed skill; does not establish the "319 of 1165 rows" scan count, and A2's wording is Claim 14."
**Legibility-target:** for-orchestrator-synthesis

- **A2:** `./skills/…` and `$DIR/skills/…` each made one dispatch test fail.
- **A4:** `the exit conditions in workflows/review-fix-loop.md` (`scripts/build-loop.sh:2489`) is still relative, and `or this repo's own file when working inside` is at `skills/pr-prep/SKILL.md:20`.
- **C4:** `.gitattributes` holds only `* text=auto eol=lf` and `docs/working/** linguist-generated`.

Command: `bash R1/mut.sh`; cwd `R1/c`; exit 0; 2026-12-24T15:11:35 -0800.

**Evidence:** `scripts/build-loop.sh:2489`, `skills/pr-prep/SKILL.md:20`, `.gitattributes`, `R1/mut.txt`

---

## Claim 3: "The script itself fails loudly" / "The installed and branch copies of `lite-review.py` are byte-identical" / "In this container, the installed rubric reference is not writable by the uid a build loop runs as."

(from r1, its claim 4)

**Location:** `docs/reviews/security-review-2026-12-24-loop-prompt-installed-rubric.md` (Finding 4, Endorsement Claims)
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's exit codes under seven stubbed inputs, `cmp` of the two copies, and `test -w` on the installed rubric in this container; does not establish other hosts, the next release, or that the `~/.claude/skills` link cannot be repointed.
**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** r3: "Covers the old test pattern on four spellings, the `-diff` attribute effect, the failing-`claude` exit, the two rewordings that pass the phrase check, the write test and the `cmp`; does not establish severity or reachability. One cited line is off by one (`git diff` is at `scripts/lite-review.py:303`, not `:302`)."
**Legibility-target:** for-orchestrator-synthesis

- `cmp` found no difference between the copies.
- `test -w` on the installed `rubric.md` returned 1, so it is not writable.
- Exit codes are listed under Claim 21.

Command: `bash R1/lite.sh R1 <worktree>`; cwd `R1/x/repo`; exit 0; 2026-12-24T15:12:56 -0800. The `cmp` and `test -w` outputs were not saved to a file.

**Evidence:** `scripts/lite-review.py`, `R1/lite.txt`

---

## Claim 4: "The loop prompt named rubric.md by a relative path … It now names the installed file and says what to write when there is none. pr-prep and the review-fix loop run the installed lite-review.py in claude-workflows too … The chat synthesis has a place for the "Skill file:" line." (commit b0306366; also the research doc's "What exists")

(from r1, its claim 3)

**Location:** commit `b0306366`; `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:10-12`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old and new texts of the prompt, both workflows and the chat format; does not establish that a loop obeys them.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the "What exists" bullets and the "Two texts" framing on line 4, read as the prompt and the drift-check step; does not establish that no other text names a branch copy (the routers do, Claim 9)." · r3: "Covers the four "What exists" bullets against 4e7d61e5 and this container; does not establish host installs."
**Legibility-target:** for-orchestrator-synthesis

- Old prompt: `"Fact-check runs:" line (skills/code-review/references/rubric.md)`. New: `(~/.claude/skills/code-review/references/rubric.md)` (`scripts/build-loop.sh:2479`).
- The prompt does send every command to the worktree: `start every command with "cd $DIR &&"` (`scripts/build-loop.sh`, `loop_prompt`).
- Old pr-prep text: "(In claude-workflows itself, `scripts/lite-review.py` is the same file.)". Old review-fix-loop text: "in claude-workflows itself the script is `scripts/lite-review.py`". Both are removed lines of the diff.
- The old `chat-synthesis.md` had no `Skill file` text (paraphrased — no quote available because the claim is about absence; grep at 4e7d61e5 counted 0).

**Evidence:** `scripts/build-loop.sh:2471-2500`, `workflows/pr-prep.md:233`, `workflows/review-fix-loop.md:132-134`, `skills/code-review/references/chat-synthesis.md:15-18`

---

## Claim 5: "`~/.claude/skills`, `scripts` and `workflows` link into `/opt/claude-workflows`, the image payload."

(from r1, its claim 6)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:13`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this container; does not establish a bare host, where `install.sh` makes copies.
**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** r3: "Covers the four "What exists" bullets against 4e7d61e5 and this container; does not establish host installs."
**Legibility-target:** for-orchestrator-synthesis

`ls -la` shows all three as symlinks into `/opt/claude-workflows/` (paraphrased — no quote available because this is directory state, not source). The linker makes them: `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh`).

**Evidence:** `devcontainer-config/link-claude-home.sh:38-65`

---

## Claim 6: Transcript counts: rubric 76 checkout / 65 installed; drift check 60 checkout / 11 installed; "a transcript counts when its first message starts a loop"

(from r1, its claim 7)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:17-24,99`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the document's own script prints on this container's transcripts; does not establish that a counted loop followed the copy it read (the doc says so itself), or that every shell form of reading the file is matched.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers what the doc's script counts, as of 2026-12-24T15:09 -0800; does not establish that a loop followed the copy it read (the doc says so), or count drift-check calls where `--repo` is not the first flag." · r3: "Covers what the published script prints, as of 2026-12-24T23:10Z over a 30-day window that moves; does not establish that every match is a real use (Claim 5b), or uses the patterns miss."
**Legibility-target:** for-orchestrator-synthesis

The script printed rubric 76 / 65 and drift check 60 / 12. The one extra installed drift check is consistent with transcripts still growing, and the other three figures match exactly. The script filters as described: `if not re.search(r"You are (?:the build loop for docs/working/briefs/|a build loop\b)", first): continue` (the script block in the research doc; quoted with its line break joined; whole script read).

Command: `python3 -I s.py` (the doc's block, extracted unchanged); cwd `R1`; exit 0; 2026-12-24T15:09:54 -0800. The input varies with time: true as of that run.

**Evidence:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:101-142`, `R1/counts.txt`

---

## Claim 7: "Ran the drift check | 60" (as a count of transcripts that ran it)

(from r3, its claim 5b)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:22`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 60 checkout transcripts, split by whether the matched text sits where a shell would run it; does not establish that each run completed, and the installed column was not audited.
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** none
**Legibility-target:** for-author

The script matches command text, not runs: `re.compile(r"(%sscripts/lite-review\.py)\s+--repo" % P)` (doc, script block). In 59 of the 60 transcripts at least one match is in command position. The other (`agent-acb4c9db7777bd244`) only quotes the command in prose: "**Live check still owed (not a gate):** the host run the sibling unit filed (one `scripts/lite-review.py --repo . --range HEAD~1..HEAD --mode fix-drift`". The precise version is 59, or "named the command in a shell call". The doc's caveat covers reads only, not this. The conclusion does not change.

Provenance: `python3 -I $R3/sample.py`, cwd `$R3/cwd`, 2026-12-24 about 23:11Z, no error. Its output was not saved to a file: "60 transcripts; with a command-position run: 59". The script is kept and can be rerun.

**Evidence:** `$R3/sample.py`, `$R3/count.out`

---

## Claim 8: "6 of the 125 build-loop merges changed `rubric.md` and 5 changed `lite-review.py`" / "9 of 125 build-loop merges changed one of those two"

(from r1, its claim 8)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:26,55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers first-parent merges of the last 30 days at 4e7d61e5, taking a build-loop merge to be a non-dev-cycle merge that also changes a file in `docs/working/briefs/`; does not establish that each one was made by a loop.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers first-parent merges reachable from 4e7d61e5 in the 30 days before its commit time, with "(build-loop" in the subject; does not cover merges with other subjects or another window." · r3: "Covers first-parent merges with "(build-loop " in the subject, in the 30 days before 4e7d61e5; does not establish which copy those loops followed. The second figure is at `:55`."
**Legibility-target:** for-orchestrator-synthesis

Of 508 merges, 132 are not `chore/dev-cycle…`, and 125 of those change a brief. The merges that touch the files number 6 (`rubric.md`), 5 (`lite-review.py`) and 9 (either workflow) (paraphrased — no quote available because these are counts over git history).

Command: `git log --first-parent --merges --since='30 days ago' … 4e7d61e5`, then `git diff --name-only <merge>^1 <merge>` for each; cwd: the worktree; exit 0; 2026-12-24T15:10 -0800.

**Evidence:** `R1/merges.txt`, `R1/merges.csv`

---

## Claim 9: "The prompt's review line stays one line, directly under the line that names the review-fix loop" / "Every one-line `lite-review.py --…` call names `--mode fix-drift`"

(from r1, its claim 9)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:30-31`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two named tests on HEAD; does not establish calls split over lines or made through a variable, which the second test says it does not match.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the two tests named, on the branch tip; does not cover calls through a variable or with flags on a continuation line, which the second test says it does not match." · r3: "Covers the two named tests passing at HEAD; does not establish calls split over several lines or outside the folders the test scans."
**Legibility-target:** for-orchestrator-synthesis

The first is pinned by `l="$(grep -A 1 -F "pr-prep's failure-pattern advisory (its Step 0) and its review-fix loop" <<<"$p" | tail -n 1)"` (`test/scripts/build-loop-dispatch.bats:94`). The second is pinned by `grep -vE -- '--mode[ =]fix-drift'` (`test/lite-review-fix-drift-prompt.bats`, "closeout A10"). Both tests pass.

Command: `bash R1/base.sh R1`; cwd `R1/c`; every bats exit 0; 2026-12-24T15:12:56 -0800.

**Evidence:** `test/scripts/build-loop-dispatch.bats:83-102`, `test/lite-review-fix-drift-prompt.bats:177-195`, `R1/base.txt`

---

## Claim 10: "The new `Fix-commit drift check:` line goes under the rubric's Scope line … not among the first lines that `scripts/lib/rubric-check.sh` reads."

(from r1, its claim 10)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:32`
**Type:** Invariant / Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers what `rubric_parse` prints for a rubric with and without the line; does not establish how code-review's Step 1 or any reader other than `rubric-check.sh` treats it.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers where the line goes and whether it changes the parser's output; does not cover `rubric_lines`' git-side checks, which do not depend on it." · r3: "Covers the placement and its effect on `rubric_parse`'s output for this branch's rubric; does not establish every wording a loop could put in `<reason>`."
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

(from r1, its claim 11)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:40-42`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both references exist and say this; does not establish that one entry is the right call.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the entry, the draft entry and the two rubric copies; does not judge whether one entry should cover both." · r3: "Covers that both entries exist and say this; does not establish that one entry should cover both, which is a judgement."
**Legibility-target:** for-orchestrator-synthesis

- `docs/failure-patterns.md:354`: `symptom:lite-review-dropped-numbered-finding-rows-it-could-not-parse-without-notice…`
- `docs/working/research-2026-12-23-review-briefs-installed-skills.md:97`: `symptom:build-loops-briefed-their-reviewers-with-the-reviewed-worktrees-own-skill-files`

**Evidence:** `docs/failure-patterns.md:354`, `docs/working/research-2026-12-23-review-briefs-installed-skills.md:92-97`

---

## Claim 12: "its installed `rubric.md` lacked the `Skill file:` paragraph that main has"

(from r1, its claim 12)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:43`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the installed payload in this container today; does not establish the state after the next release.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the entry, the draft entry and the two rubric copies; does not judge whether one entry should cover both." · r3: "Covers the installed payload dated 2026-12-23 and where `loop_prompt` is defined; does not establish which copy a given cycle runs."
**Legibility-target:** for-orchestrator-synthesis

Main's copy has ``gives (`Skill file: ...`) goes directly`` at `:62`. A grep of the installed copy finds no match (paraphrased — no quote available because the claim is about absence). The installed `code-review/SKILL.md` also has no "No installed copy" text yet.

**Evidence:** `skills/code-review/references/rubric.md:61-64`

---

## Claim 13: "**Which path the prompt names:** `~/.claude/skills/…`, as the skills and workflows do."

(from r3, its claim 11)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:48`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how `skills/` and `workflows/` spell paths under the installed skills folder; does not establish whether a file tool expands `~`.
**Replicate verdicts:** r1=— · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r2: "Covers the paraphrases of the two constraints and what the prompt and workflow say for each choice; does not judge the choices."
**Legibility-target:** for-author

The location is the same but the spelling differs for skills. Skills write `$HOME/.claude/skills/<name>/SKILL.md` "with `$HOME` expanded" (`skills/code-review/SKILL.md:41-42`). A grep of both folders finds the literal `~/.claude/skills/` in one workflow only, `workflows/research-plan-implement.md:283` and `:289`. The `~/.claude/…` form is common for the other folders, such as `~/.claude/workflows/pr-prep.md` (`skills/pr-prep/SKILL.md:20`). A precise version: "the installed folder the skills and workflows name; skills spell it `$HOME/.claude/skills/`".

**Evidence:** `skills/code-review/SKILL.md:41`, `skills/draft-review/SKILL.md:34`, `workflows/research-plan-implement.md:283`

---

## Claim 14: "Constraint H2 … says a cost-saving pre-step falls through to the full step" and "[H1] a change cannot edit the code that reviews it"

(from r2, its claim 8)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:48-51`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paraphrases of the two constraints and what the prompt and workflow say for each choice; does not judge the choices.
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** r3: "Covers the constraint text; does not establish that the drift check should count as such a pre-step. H1 is cited at `:43` and `:62`."
**Legibility-target:** for-orchestrator-synthesis

H2: "A cost-saving pre-step instead falls through to the full step" (`docs/constraints.md:6`). H1: "Code that gates, reviews or bounds a change runs from a copy that change cannot edit" (`docs/constraints.md:3`). The prompt points to the "No installed copy" rule without repeating the fallback order, as line 49 says.

**Evidence:** `docs/constraints.md:3-6`, `scripts/build-loop.sh:2479`, `workflows/review-fix-loop.md:177-182`

---

## Claim 15: "Nine router skills, `pr-prep` among them, say to read the installed workflow "or this repo's own file when working inside claude-workflows"" and the `handoff: ready` line names the workflow by a relative path

(from r1, its claim 13)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count and the wording; does not establish which copy loops follow in practice.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the count, the quoted wording and the ready line; does not establish the predicted costs in the answers table." · r3: "Covers the count and both texts at HEAD; does not establish which copy loops actually open."
**Legibility-target:** for-orchestrator-synthesis

The text `or this repo's own file when working inside` appears in branch-strategy, codebase-onboarding, divergent-design, parallel-worktrees, pr-prep, research-plan-implement, spike, task-decomposition and user-testing-workflow: nine. The ready line reads `one of the exit conditions in workflows/review-fix-loop.md` (`scripts/build-loop.sh:2489`, excerpt; the line and heredoc continue — read).

**Evidence:** `skills/pr-prep/SKILL.md:20`, `skills/divergent-design/SKILL.md:43`, `scripts/build-loop.sh:2489`

---

## Claim 16: "Failure modes considered: the relative path comes back (the prompt test refuses any `skills/` path not under `~/.claude/`); a workflow offers the checkout's script again (the drift-check test); the missing-copy case goes quiet (all three tests)."

(from r1, its claim 14)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which reintroduced texts the three tests catch; does not establish run-time behavior of a loop.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers what the test's pattern matches; does not dispute that the original relative path is refused, which it is." · r3: "Covers the test against six spellings added to or replacing the prompt's path; does not establish paths that omit `skills/` altogether. Rubric A2's "every skill path must be under `~/.claude/`" is the same claim."
**Legibility-target:** for-author

The tests catch the old wordings and the realistic path slips. Two parts are broader than the tests:

- **"any `skills/` path":** `skills/code-review` and `./skills/SKILL.md` pass (see Claim 1b).
- **"offers the checkout's script again":** the refusal matches only the two old phrasings, `'claude-workflows itself,? (the script is )?`scripts/lite-review\.py`'` (`test/skills/review-fix-discipline.bats`; whole test read). I added "In claude-workflows, run `scripts/lite-review.py` for the drift check." to `pr-prep.md`, and the test still passed. The positive pins do catch removing or replacing the current sentences.

Precise version: "refuses any `skills/NAME/…` path not under `~/.claude/`" and "refuses the old wording, or a change to the new one".

Command: `bash R1/p2.sh R1`; cwd `R1/c`; exit 0 (inner bats exits 1, 0, 0, 0, 0); 2026-12-24T15:13:15 -0800.

**Evidence:** `test/scripts/build-loop-dispatch.bats:115-118`, `test/skills/review-fix-discipline.bats:143-161`, `R1/p2.txt`

---

## Claim 17: "Checked: with the prompt, either workflow or the chat format put back to its old text, a test fails. Single changes that each fail at least one test: …"

(from r1, its claim 15)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every old text and every single change the paragraph names; for the "one weaker wording each", covers wordings I chose, since the doc does not quote its own.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers each old text and each listed single change; the doc does not quote its "weaker wordings", so I used my own for `pr-prep.md`, `chat-synthesis.md` and `rubric.md`." · r3: "Covers every reversion and single change the paragraph lists, with my own weaker wordings for `pr-prep.md`, `chat-synthesis.md` and `rubric.md` because the doc does not quote its own; does not establish that every other weakening is caught."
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

## Claim 18: "No guide needs a matching line: none names the drift check's script as a step. `guides/cc-isolated-usage.md` mentions `scripts/lite-review.py` only for how it calls `claude`."

(from r1, its claim 16)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a grep of `guides/`, `README.md` and `global-instructions/` for `lite-review`, `drift check` and `fix-drift`; does not establish a guide that describes the step in other words.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers `guides/`, searched for "lite-review", "drift check" and "fix-drift"; does not cover `README.md` or `devcontainer-config/`." · r3: "Covers `guides/` searched for "lite-review", "drift check" and "fix-drift"; does not establish other docs folders."
**Legibility-target:** for-orchestrator-synthesis

The only hit is in the guide named: "harness's two keep project settings out by other means: `scripts/lite-review.py`" / "runs in an empty temp directory" (`guides/cc-isolated-usage.md:237-238`).

**Evidence:** `guides/cc-isolated-usage.md:230-240`

---

## Claim 19: "The script prints the counts, then one line for each transcript that used a checkout's copy: when it started, what it used, and its path."

(from r2, its claim 13)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:99-142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's output shape and its loop filter; does not establish that it catches every way to read the file or order the flags.
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** r3: "Covers what the published script prints, as of 2026-12-24T23:10Z over a 30-day window that moves; does not establish that every match is a real use (Claim 5b), or uses the patterns miss."
**Legibility-target:** for-orchestrator-synthesis

[COUNT] printed one `Counter(...)` line, then 94 lines sorted by start time, such as `2026-11-25T10:06 [('drift check', 'checkout'), ('rubric', 'checkout')] …agent-adc8ab75d63b5779f.jsonl`. The filter is `if not re.search(r"You are (?:the build loop for docs/working/briefs/|a build loop\b)", first): continue`, which matches "a transcript counts when its first message starts a loop".

**Evidence:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:101-142`, `D/count.out`

---

## Claim 20: "`scripts/lite-review.py` runs `git diff` without `--text --no-ext-diff --no-textconv`, so a branch's `.gitattributes` could hide a file from the check. Today's attributes hide nothing."

(from r1, its claim 17)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `-diff` attribute and the tracked root `.gitattributes`; does not establish external diff drivers or attributes set outside the repo.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the call, the `-diff` route and the tracked attributes today; does not cover ext-diff or textconv drivers, which also need git config." · r3: "Covers the call, the `-diff` attribute's effect in a scratch repo and the tracked root `.gitattributes`; does not establish user-level or `info/attributes` settings."
**Legibility-target:** for-orchestrator-synthesis

The call is `sh(["git", "diff", args.rev_range], cwd=args.repo)` (`scripts/lite-review.py`, `main`). In a scratch repo, `*.py -diff` reduced a changed file to `Binary files a/f.py and b/f.py differ`. The repo's attributes set only `text`, `eol` and `linguist-generated`, and `git check-attr diff` reports `unspecified` for the two paths sampled.

Command: `echo '*.py -diff' > .gitattributes; git diff HEAD~1..HEAD`; cwd `R1/x/repo`; exit code not recorded separately; 2026-12-24T15:12:36 -0800. The captured log was overwritten by the later exit-code run, so rerun the command to see the output.

**Evidence:** `scripts/lite-review.py` (`main`), `.gitattributes`

---

## Claim 21: "It names the installed rubric.md, not the worktree's (brief 2026-12-24-loop-prompt-installed-rubric; H1)." and the prompt line it describes

(from r1, its claim 18)

**Location:** `scripts/build-loop.sh:2467-2468,2479`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text `--start` and `--prompt` print, that `rubric.md` holds severity and closing words, and that the named rule exists in this branch's skill; does not establish that the installed release has the rule (it does not yet), or that a loop obeys the line.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the review line and the brief and constraint cited; does not cover the ready line, which still names a workflow by relative path (Claim 9)." · r3: "Covers the review line as printed by `--start` and `--prompt`; does not establish that a loop reads that file, and the ready line's relative workflow path is outside it (Claim 13)."
**Legibility-target:** for-orchestrator-synthesis

- **Printed text:** both modes print the path and the two new sentences. The tests loop over `--start --prompt` and pass.
- **Severity:** `### Unified Severity Mapping` (`skills/code-review/references/rubric.md:389`).
- **Closing words:** `### Status words` (`:226`), with a table of what each word means.
- **The rule:** `**No installed copy** (skills not installed on this host, or a skill the branch adds): take the` … ``the rubric (directly under its `**Scope:**` line) each carry one line per file`` (`skills/code-review/SKILL.md:50-57`, two excerpts; section read whole).
- **H1:** `Code that gates, reviews or bounds a change runs from a copy that change cannot edit` (`docs/constraints.md:3`).

Command: `bash R1/base.sh R1`; cwd `R1/c`; bats exit 0; 2026-12-24T15:12:56 -0800.

**Evidence:** `scripts/build-loop.sh:2457-2500`, `skills/code-review/SKILL.md:39-57`, `skills/code-review/references/rubric.md:226-240,389-396`, `docs/constraints.md:3`, `R1/base.txt`

---

## Claim 22: "It names the installed rubric.md, not the worktree's (brief 2026-12-24-loop-prompt-installed-rubric; H1)." and the prompt line it describes

(from r1, its claim 18)

**Location:** `scripts/build-loop.sh:2467-2468,2479`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text `--start` and `--prompt` print, that `rubric.md` holds severity and closing words, and that the named rule exists in this branch's skill; does not establish that the installed release has the rule (it does not yet), or that a loop obeys the line.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers that `rubric.md` holds both rule sets and that `--start` and `--prompt` print the sentence with a literal `~/.claude/` path; does not establish that the installed copy matches main (the research doc says it can be older)." · r3: "Covers that `rubric.md`, installed and branch copies, holds both kinds of rule; does not establish that all rules judging a loop live there, since the exit conditions are in `workflows/review-fix-loop.md`."
**Legibility-target:** for-orchestrator-synthesis

- **Printed text:** both modes print the path and the two new sentences. The tests loop over `--start --prompt` and pass.
- **Severity:** `### Unified Severity Mapping` (`skills/code-review/references/rubric.md:389`).
- **Closing words:** `### Status words` (`:226`), with a table of what each word means.
- **The rule:** `**No installed copy** (skills not installed on this host, or a skill the branch adds): take the` … ``the rubric (directly under its `**Scope:**` line) each carry one line per file`` (`skills/code-review/SKILL.md:50-57`, two excerpts; section read whole).
- **H1:** `Code that gates, reviews or bounds a change runs from a copy that change cannot edit` (`docs/constraints.md:3`).

Command: `bash R1/base.sh R1`; cwd `R1/c`; bats exit 0; 2026-12-24T15:12:56 -0800.

**Evidence:** `scripts/build-loop.sh:2457-2500`, `skills/code-review/SKILL.md:39-57`, `skills/code-review/references/rubric.md:226-240,389-396`, `docs/constraints.md:3`, `R1/base.txt`

---

## Claim 23: "It names the installed rubric.md, not the worktree's (brief 2026-12-24-loop-prompt-installed-rubric; H1)." and the prompt line it describes

(from r1, its claim 18)

**Location:** `scripts/build-loop.sh:2467-2468,2479`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text `--start` and `--prompt` print, that `rubric.md` holds severity and closing words, and that the named rule exists in this branch's skill; does not establish that the installed release has the rule (it does not yet), or that a loop obeys the line.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers that the rule and line exist in the branch's `SKILL.md` as described; does not establish that a loop with no installed skill can find the rule outside claude-workflows, or that the current installed release has it (it does not, Claim 1)." · r3: "Covers the rule and line in the branch's `code-review/SKILL.md`; does not establish that a loop with no installed skill can find the rule without opening another copy, and the skill installed here lacks the section until the next release."
**Legibility-target:** for-orchestrator-synthesis

- **Printed text:** both modes print the path and the two new sentences. The tests loop over `--start --prompt` and pass.
- **Severity:** `### Unified Severity Mapping` (`skills/code-review/references/rubric.md:389`).
- **Closing words:** `### Status words` (`:226`), with a table of what each word means.
- **The rule:** `**No installed copy** (skills not installed on this host, or a skill the branch adds): take the` … ``the rubric (directly under its `**Scope:**` line) each carry one line per file`` (`skills/code-review/SKILL.md:50-57`, two excerpts; section read whole).
- **H1:** `Code that gates, reviews or bounds a change runs from a copy that change cannot edit` (`docs/constraints.md:3`).

Command: `bash R1/base.sh R1`; cwd `R1/c`; bats exit 0; 2026-12-24T15:12:56 -0800.

**Evidence:** `scripts/build-loop.sh:2457-2500`, `skills/code-review/SKILL.md:39-57`, `skills/code-review/references/rubric.md:226-240,389-396`, `docs/constraints.md:3`, `R1/base.txt`

---

## Claim 24: chat-synthesis.md: "one `Skill file: ...` line for each skill file that is not the installed one, as SKILL.md's rule gives it"; rubric.md: "A `Fix-commit drift check: ...` line goes there too, after any `Skill file:` line, when review-fix-loop.md calls for one."

(from r1, its claim 19)

**Location:** `skills/code-review/references/chat-synthesis.md:15-18`; `skills/code-review/references/rubric.md:65-66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the places named, the link targets and their anchors, in the checkout and in the installed layout; does not establish that the worked example rubric shows either line.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the link, its anchor and agreement with the rule; does not establish that runs write the line." · r3: "Covers the rule's content, the link and the anchor; does not establish the plan-summary place the same rule names."
**Legibility-target:** for-orchestrator-synthesis

- `../SKILL.md#which-copy-an-agent-follows` resolves to `### Which copy an agent follows` (`skills/code-review/SKILL.md:39`). That rule asks for the line in the chat synthesis: "the plan summary, the chat" / "synthesis and the rubric" (`:54-55`).
- `../../../workflows/review-fix-loop.md#fix-commit-drift-check-lite` resolves to `## Fix-commit drift check (lite)`. That section calls for the line "under its `**Scope:**` line".
- `skills/` and `workflows/` are siblings in both the checkout and `/opt/claude-workflows` (paraphrased — no quote available because the claim is about directory layout).

**Evidence:** `skills/code-review/SKILL.md:39-57`, `workflows/review-fix-loop.md:131,177-182`

---

## Claim 25: chat-synthesis.md: "one `Skill file: ...` line for each skill file that is not the installed one, as SKILL.md's rule gives it"; rubric.md: "A `Fix-commit drift check: ...` line goes there too, after any `Skill file:` line, when review-fix-loop.md calls for one."

(from r1, its claim 19)

**Location:** `skills/code-review/references/chat-synthesis.md:15-18`; `skills/code-review/references/rubric.md:65-66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the places named, the link targets and their anchors, in the checkout and in the installed layout; does not establish that the worked example rubric shows either line.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the place, link, anchor and that the linked section calls for the line; its effect on the parser is Claim 23." · r3: "Covers the link, the anchor and agreement on place and label; does not establish that anything checks the line."
**Legibility-target:** for-orchestrator-synthesis

- `../SKILL.md#which-copy-an-agent-follows` resolves to `### Which copy an agent follows` (`skills/code-review/SKILL.md:39`). That rule asks for the line in the chat synthesis: "the plan summary, the chat" / "synthesis and the rubric" (`:54-55`).
- `../../../workflows/review-fix-loop.md#fix-commit-drift-check-lite` resolves to `## Fix-commit drift check (lite)`. That section calls for the line "under its `**Scope:**` line".
- `skills/` and `workflows/` are siblings in both the checkout and `/opt/claude-workflows` (paraphrased — no quote available because the claim is about directory layout).

**Evidence:** `skills/code-review/SKILL.md:39-57`, `workflows/review-fix-loop.md:131,177-182`

---

## Claim 26: "Every skills/NAME/ path in the prompt is under ~/.claude/, so none is the worktree's, however it is spelled."

(from r2, its claim 20)

**Location:** `test/scripts/build-loop-dispatch.bats:115`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comment against the check beneath it; does not dispute that today's prompt has no worktree skill path.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "Covers lower-case `skills/NAME/…` paths by their prefix, in the prompt the test fixture prints; does not establish paths without a slash after NAME, paths that climb out with `..`, or `workflows/` paths." · r3: "Covers `skills/NAME/…` paths with a lower-case, digit or hyphen NAME and a trailing slash, in the prompt the test's fixture prints; does not establish spellings with no trailing slash (Claim 14), relative `workflows/` paths or constraints text quoted in a live prompt (today's `docs/constraints.md` holds no `skills/` path)."
**Legibility-target:** for-author

The first half is what the check enforces. "However it is spelled" is wider than the pattern `[^ ("]*skills/[a-z0-9-]+/[^ )"]*`: `skills/code-review` with no trailing slash and `skills//code-review/SKILL.md` both passed the test ([MUT], exit 0, no `not ok`). Precise version: "…so no `skills/NAME/` path is the worktree's, whatever stands in front of it".

**Evidence:** `test/scripts/build-loop-dispatch.bats:105-120`, `D/mut.log`

---

## Claim 27: The added tests check what their names say ("the drift check runs the installed lite-review.py in claude-workflows too"; "the rubric formats and plan steps carry the fallback line"; "… on --start and on --prompt")

(from r3, its claim 24)

**Location:** `test/skills/review-fix-discipline.bats:143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers wording pins on the texts and the printed prompt; does not establish that any loop or script runs the installed copy, since these tests read text and run no drift check. The other tests are at `test/skills/subagent-context-delivery.bats:111` and `test/scripts/build-loop-dispatch.bats:101`.
**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

All pass at HEAD, and each fails on the old text (Claim 15). The `--start`/`--prompt` loop is real: `for c in --start --prompt; do` … `dsp "$c" "$B"` (`test/scripts/build-loop-dispatch.bats`, new test). I ran `review-fix-discipline.bats` (12 tests), `subagent-context-delivery.bats` (9) and `lite-review-fix-drift-prompt.bats` (15) whole, but only 2 filtered cases of the dispatch file.

Provenance: `bats <file>` for each, cwd `$WT`, exit 0 each, started 2026-12-24T23:09:55Z.

**Evidence:** `$R3/bats.log`, `$R3/mut.log`

---

## Claim 28: "(`--range` is required)" and "The script is installed at `~/.claude/scripts/` by both install routes (README and the devcontainer linker)."

(from r1, its claim 22)

**Location:** `workflows/review-fix-loop.md:134,174-175`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the argument parser and both routes' lists of entries; does not establish an actual host install, which was read and not run.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers both routes' file lists and that the command shown is the installed path; I did not run `install.sh` or the linker, and the README's per-project symlink route for other tools does not include `scripts`." · r3: "Covers that failures give a non-zero exit, that both install routes carry `scripts`, and that the section's command names the installed path; does not establish a check that exits 0 without reading everything (unparsed rows, by design; a file hidden by attributes, Claim 17), and neither install route was run."
**Legibility-target:** for-orchestrator-synthesis

- `ap.add_argument("--range", dest="rev_range", required=True,` (`scripts/lite-review.py`, `main`). Leaving it out exits 2 with "the following arguments are required: --range".
- README: "`skills`, `workflows`, `guides`, `patterns`, `hooks` and `scripts` into" / "`~/.claude`" (`README.md:18-19`).
- Linker: `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh`).

Command: `bash R1/lite.sh R1 <worktree>`; cwd `R1/x/repo`; exit 0; 2026-12-24T15:12:56 -0800.

**Evidence:** `README.md:16-20`, `devcontainer-config/link-claude-home.sh:38-65`, `devcontainer-config/install.sh:136-140`, `R1/lite.txt`

---

## Claim 29: "When there is no installed script, or it exits non-zero, say so in the rubric … and go on to the full pass."

(from r1, its claim 21)

**Location:** `workflows/review-fix-loop.md:180-182`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that a failed run does exit non-zero, so the condition catches it; does not establish a live `claude` failure, a timeout, or that unparsed rows (exit 0 by design) get a line.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers that a non-zero exit marks the failures tried and that the line does not change the gate's reading; does not cover a reply with unparsed rows, which exits 0 by design and is described earlier in the section." · r3: "Covers that failures give a non-zero exit, that both install routes carry `scripts`, and that the section's command names the installed path; does not establish a check that exits 0 without reading everything (unparsed rows, by design; a file hidden by attributes, Claim 17), and neither install route was run."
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

## Claim 30: "testing a change to it, and a host without it, are covered in the section linked below"

(from r1, its claim 23)

**Location:** `workflows/pr-prep.md:233`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the linked section exists and holds both cases; does not establish that a reader follows the link.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers that the linked section treats both cases; does not cover the unchanged rest of the paragraph." · r3: "Covers that the linked section holds both topics and that the command block above names the installed path; does not establish which copy the reader's own `pr-prep.md` is."
**Legibility-target:** for-orchestrator-synthesis

The paragraph's link goes to `review-fix-loop.md#fix-commit-drift-check-lite`. That section says "To test a change to the script on purpose, also run the" / "checkout's `scripts/lite-review.py` with the same arguments" and "When there is no installed script, or it" / "exits non-zero, say so in the rubric" (`workflows/review-fix-loop.md:177-182`).

**Evidence:** `workflows/pr-prep.md:233`, `workflows/review-fix-loop.md:131-182`

---

## Claim 31: "The loop prompt named rubric.md by a relative path … It now names the installed file and says what to write when there is none. pr-prep and the review-fix loop run the installed lite-review.py in claude-workflows too … The chat synthesis has a place for the "Skill file:" line." (commit b0306366; also the research doc's "What exists")

(from r1, its claim 3)

**Location:** commit `b0306366`; `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:10-12`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old and new texts of the prompt, both workflows and the chat format; does not establish that a loop obeys them.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the message against the branch diff; its "with no installed lite-review.py" note is checked in Claim 23." · r3: "Covers the message against that commit's own diff; does not establish later wording, which 557a84a8 changed."
**Legibility-target:** for-orchestrator-synthesis

- Old prompt: `"Fact-check runs:" line (skills/code-review/references/rubric.md)`. New: `(~/.claude/skills/code-review/references/rubric.md)` (`scripts/build-loop.sh:2479`).
- The prompt does send every command to the worktree: `start every command with "cd $DIR &&"` (`scripts/build-loop.sh`, `loop_prompt`).
- Old pr-prep text: "(In claude-workflows itself, `scripts/lite-review.py` is the same file.)". Old review-fix-loop text: "in claude-workflows itself the script is `scripts/lite-review.py`". Both are removed lines of the diff.
- The old `chat-synthesis.md` had no `Skill file` text (paraphrased — no quote available because the claim is about absence; grep at 4e7d61e5 counted 0).

**Evidence:** `scripts/build-loop.sh:2471-2500`, `workflows/pr-prep.md:233`, `workflows/review-fix-loop.md:132-134`, `skills/code-review/references/chat-synthesis.md:15-18`

---

## Claim 32: "The prompt test refuses any skill path outside the installed folder, however it is spelled."

(from r1, its claim 1b)

**Location:** commit `557a84a8` (message)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which path spellings, added to the prompt's review line, make the new test fail; does not establish anything about paths a loop opens at run time.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "Covers the sentence against the test at the branch tip; same residue as Claim 20." · r3: "Covers the message read as "every path to a file in a skill folder", plus the size and the other listed changes; does not establish the broad reading of "however it is spelled", which fails for a path with no trailing slash (Claim 14). The message cannot be edited, so the doc wording in Claim 14 is the place to tighten."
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

## Claim 33: "Size: under 100 code lines against main."

(from r1, its claim 1a)

**Location:** commit `557a84a8` (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers added plus removed lines under `scripts/`, `skills/`, `test/` and `workflows/` at 557a84a8; does not establish the size with docs and review records counted.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the remaining statements of the message; "(rubric A4)" exists and matches." · r3: "Covers the message read as "every path to a file in a skill folder", plus the size and the other listed changes; does not establish the broad reading of "however it is spelled", which fails for a path with no trailing slash (Claim 14). The message cannot be edited, so the doc wording in Claim 14 is the place to tighten."
**Legibility-target:** for-orchestrator-synthesis

The numstat rows are 3+2, 5+0, 2+0, 19+1, 20+0, 3+0, 1+1 and 8+2. That is 61 added and 6 removed (paraphrased — no quote available because this is git output, not source).

Command: `git diff --numstat 4e7d61e5 557a84a8 -- scripts skills test workflows`; cwd: the worktree; exit 0; 2026-12-24T15:13 -0800. This output was not saved to a file; the command is deterministic.

**Evidence:** commit `557a84a8`

---

## Claim 34: "its other finding (how lite-review.py calls git diff) was checked against the script and holds. Adds pass 1's review records." (commit f70833eb)

(from r1, its claim 2)

**Location:** commit `f70833eb` (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how the script calls `git diff` and which files the commit adds; does not establish what the drift check actually printed, since its output is not in the repo.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the check's recorded output and the claim it questioned; the range run was b0306366..HEAD, which is 557a84a8 alone." · r3: "Covers the wording change, the `git diff` fact and the added files; does not establish the drift check's own output, which is not in the repo."
**Legibility-target:** for-orchestrator-synthesis

`diff = sh(["git", "diff", args.rev_range], cwd=args.repo)` (`scripts/lite-review.py`, in `main()`; function read to its end). None of the three flags is present. The commit adds the API, security, fact-check and rubric records and changes one line each in `rubric.md` and `review-fix-discipline.bats` (paraphrased — no quote available because this is `git diff --stat` output).

**Evidence:** `scripts/lite-review.py` (`main`), commit `f70833eb`

---

## Claims Requiring Attention

- **Claim 7**: "Ran the drift check | 60" (as a count of transcripts that ran it) (Mostly accurate, `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:22`)
- **Claim 10**: "The new `Fix-commit drift check:` line goes under the rubric's Scope line … not among the first lines that `scripts/lib/rubric-check.sh` reads." (Mostly accurate, `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:32`)
- **Claim 13**: "**Which path the prompt names:** `~/.claude/skills/…`, as the skills and workflows do." (Mostly accurate, `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:48`)
- **Claim 16**: "Failure modes considered: the relative path comes back (the prompt test refuses any `skills/` path not under `~/.claude/`); a workflow offers the checkout's script again (the drift-check test); the missing-copy case goes quiet (all three tests)." (Mostly accurate, `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`)
- **Claim 26**: "Every skills/NAME/ path in the prompt is under ~/.claude/, so none is the worktree's, however it is spelled." (Mostly accurate, `test/scripts/build-loop-dispatch.bats:115`)
- **Claim 32**: "The prompt test refuses any skill path outside the installed folder, however it is spelled." (Mostly accurate, commit `557a84a8` (message))

## Escalations

- The installed `code-review` skill has no "No installed copy" section until the next release (`scripts/build-loop.sh`, `loop_prompt`; r1, r3). Addressee: orchestrator. In the rubric as C6.
- Three clusters (the test comment, the research doc's sentence and commit 557a84a8's message) are one defect (r2). Addressee: orchestrator. In the rubric as one row.

## Verdict stability

34 clusters. All reporting replicates agreed on 31; they disagreed on 3: claim 13 (r2 Verified, r3 Mostly accurate); claim 26 (r1 Verified, r2 Mostly accurate, r3 Verified); claim 32 (r1 Mostly accurate, r2 Mostly accurate, r3 Verified). Agreement 91%.

## Submitted Claims

## Claim 35: "The installed lite-review.py exits non-zero on failed calls."

**Submitted by:** security-reviewer
**Location:** `scripts/lite-review.py:245-330`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers failures of the call or its envelope (`is_error`, non-`success` or missing subtype, non-JSON or empty output, timeout, missing `claude`, unreadable list or null envelope), plus an oversized diff, a bad range and a reply that never mentions FINDINGS; does not establish that exit 0 means the diff was checked (four exit-0 cases below), nor how the real `claude` shapes its failures, since only a stub was run.
**Legibility-target:** for-orchestrator-synthesis

The installed file is `/opt/claude-workflows/scripts/lite-review.py`. Its sha256 equals the branch copy's, so the line numbers apply to both.

The verdict on a call is read here:

```python
# scripts/lite-review.py:317-319
    if env.get("is_error") or env.get("subtype") != "success":
        sys.exit(f"lite-review: call failed: is_error={env.get('is_error')} "
                 f"subtype={env.get('subtype')} result={str(env.get('result'))[:500]}")
```
(excerpt ends :319; enclosing `main()` continues to :369 — read)

Observed exits (paraphrased — no quote available because the results come from 21 separate runs, all in the log):

| Case | Exit |
|---|---|
| `is_error` true; subtype `error_max_turns`; subtype missing | 1 |
| Non-JSON output with `claude` exit 0; empty output with `claude` exit 1 | 1 |
| **Timeout** (not tried by the critic): uncaught `TimeoutExpired` traceback | 1 |
| **List envelope with no result element** (not tried by the critic); list with two; list whose one result is an error; JSON `null` | 1 |
| **Oversized diff** (not tried by the critic): `sys.exit` before any call | 1 |
| Bad git range; `claude` not on PATH; `result` null: uncaught tracebacks | 1 |
| Reply with no FINDINGS; empty `result`; no `result` key | 2 |

Four cases exit 0 without being contrary to the claim:
- **Success envelope while `claude` itself exits 1:** exit 0. The code says this is deliberate: `# judge by the envelope, not the exit code` (`scripts/lite-review.py:316`).
- **A refusal that contains the word "FINDINGS":** exit 0, printed as `FINDINGS: NONE`. The cause is `return rows, bool(rows) or "FINDINGS" in text, kept` (`scripts/lite-review.py:208`).
- **Empty diff:** `print("lite-review: empty diff, nothing to review")` then `return 0` (`scripts/lite-review.py:305-306`); no call is made.
- **Unparsed rows:** `# Exit 0 all the same (Q-022); the rows are printed so they are read.` (`scripts/lite-review.py:365`). Read, not run.

Provenance: command `bash p35.sh`; cwd `SUB2` (the script changes to `SUB2/p35`); exit 0; 2026-12-24T23:27:32Z. Each case's own exit code is in the log.

**Evidence:** `scripts/lite-review.py:157-159`, `scripts/lite-review.py:168-208`, `scripts/lite-review.py:242-283`, `scripts/lite-review.py:286-373`, `SUB2/p35.log`, `SUB2/p35.sh`

---

## Claim 36: "Adding a `Skill file:` line and a `Fix-commit drift check:` line under Scope leaves rubric_parse's output unchanged."

**Submitted by:** security-reviewer
**Location:** `skills/code-review/references/rubric.md:61-66`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two lines, each written as one line directly under `**Scope:**`, on 231 rubrics (the worked example and those in `docs/reviews/` with a line-initial `**Scope:**`); does not establish the same for a reason that spans lines (three multi-line shapes change the output, below) or for the other output of `rubric_lines`.
**Legibility-target:** for-author

**Precise version:** the rows, their classes and the fact-check-runs value are unchanged; line numbers in records that carry one move down by the number of lines added.

With both lines added, output was byte-identical for 222 of 231 rubrics. For the other 9, the only difference was the line number in `bad` records, for example `bad 63 row A14 has 11 cells…` became `bad 65 …` (paraphrased — no quote available because this is run output, in the log). The new numbers are the correct ones for the edited file. The cause is that the parser counts every line and prints the count:

```perl
# scripts/lib/rubric-check.sh:179
      if (@c != $hdr) { push @bad, "$n\trow $c[0] has " . scalar(@c) . " cells where its header has $hdr"; next; }
```
(excerpt ends :179; enclosing `rubric_parse` continues to :231 — read)

Neither line can become a record itself. Outside a fence, a line that is not a heading or a table line only resets the table state, and neither line matches the start-anchored fact-check-runs pattern:

```perl
# scripts/lib/rubric-check.sh:161
      if ($l !~ /^\s*\|/) { $hdr = undef; next; }
# scripts/lib/rubric-check.sh:111
    my $FCA = qr/^[\s>*_`#\x80-\xFF-]*fact-check runs[*_`]*\s*:/i;   # an attempt at the Fact-check runs line
```
(excerpts are single lines; enclosing `rubric_parse` :99-231 — read)

The critic's untried cases, each run on all 231 rubrics (paraphrased — no quote available because these are aggregated run results):

| Reason text | Effect on the output |
|---|---|
| Names row IDs, a Q-ID or "Fact-check runs:" mid-line; holds a `\|`; wraps to a plain second line | None beyond line numbers |
| Followed by a **closed** code fence, or by a stray table row | None beyond line numbers |
| Followed by an **unclosed** code fence | Changes all 231: the lines after it are not read, and a `bad` record says so |
| A second line that **starts** with "fact-check runs:" | Changes all 231: the runs record reads repeated or malformed |
| Followed by a "Must Fix" heading and a table | Changes all 231: an extra `bad` record |

The form the branch prescribes is a single line, `Fix-commit drift check: not done, <reason>` (`workflows/review-fix-loop.md`, "Which copy runs"), so the three changing shapes need a departure from it. In the inspected example of each, the change added a visible `bad` or `runs malformed` record.

Provenance: command `timeout 500 python3 -I p36.py`; cwd `SUB2` (the script changes to `SUB2/p36`); exit 0; 2026-12-24T23:27:37Z. Input: `docs/reviews/` in the worktree at that time.

**Evidence:** `scripts/lib/rubric-check.sh:99-231`, `skills/code-review/references/rubric.md:61-66`, `SUB2/p36.log`, `SUB2/p36.py`

---

## Claim 37: "The new prompt sentences appear on both --start and --prompt, and the new test for them passes."

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:2479`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed text of both modes at f70833eb and all 17 tests of `test/scripts/build-loop-dispatch.bats`; does not establish that a loop obeys the sentences, that the installed skill has the "No installed copy" section they point to, that the copy of `build-loop.sh` a dev cycle runs already has them, or that other suites pass.
**Legibility-target:** for-orchestrator-synthesis

Both modes go through one function, `dispatch`, whose last line prints the prompt with no branch on the mode:

```bash
# scripts/build-loop.sh:2296
  loop_prompt "$a" "$stem" "$ct" "$n" "$tip"
```
(last statement of `dispatch()`, which was read)

The sentences are in that prompt's review line:

```text
# scripts/build-loop.sh:2479 (part of the line)
Take the rules that judge your work (severity, the words that close a row) from that installed file, never from a copy in your worktree, which your branch can change. If the code-review skill is not installed, follow its "No installed copy" rule and put the "Skill file: ..." line it gives in your rubric; never use another copy without that line.
```
(excerpt ends inside :2479; enclosing `loop_prompt()` read to its end)

Runs (paraphrased — no quote available because these are run results, in the logs):
- **Whole test file, including the 16 tests the critic did not try:** 17 of 17 pass; the new test is number 6.
- **Direct print:** in a fixture repo, the real `--start` and then `--prompt` output each hold both sentences, verbatim, on line 9.
- **Control:** with `scripts/build-loop.sh` from 4e7d61e5 in an archive copy, the new test fails with `missing: Take the rules that judge your work…`, so it does detect their absence.

Provenance:
- `timeout 500 bats test/scripts/build-loop-dispatch.bats`; cwd the worktree; exit 0; 2026-12-24T23:29:15Z to 23:29:56Z.
- `OUTD=$S timeout 60 bats test/scripts/zz.bats` (a print-only probe, `$S` being `SUB2`); cwd `SUB2/copy`, an archive of f70833eb; exit 0; 2026-12-24T23:30:06Z.
- `timeout 100 bats -f 'takes the rules that judge' test/scripts/build-loop-dispatch.bats` (control); cwd `SUB2/copy`; exit 1, as expected; between 23:29:56Z and 23:30:06Z.

**Evidence:** `scripts/build-loop.sh:2471-2500`, `scripts/build-loop.sh:2296`, `test/scripts/build-loop-dispatch.bats:104-120`, `SUB2/p37.log`, `SUB2/p37-dump.log`, `SUB2/p37-control.log`, `SUB2/start.txt`, `SUB2/prompt.txt`
