Commit: f70833eb

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-loop-prompt-installed-rubric (branch fix/loop-prompt-installed-rubric)
**Scope:** `git diff 4e7d61e5..HEAD` (whole branch) and the commit messages in that range; replicate r3
**Checked:** 2026-12-24
**Total claims checked:** 29
**Summary:** 25 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Execution logs are in `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-loop-prompt-installed-rubric/r3/`, called `$R3` below. `$WT` is the worktree. No claim matches an entry in `docs/reviews/hallucination-patterns.md`. I did not open the branch's committed fact-check report (`docs/reviews/code-fact-check-report-2026-12-24-loop-prompt-installed-rubric.md`), as instructed, so its claims are not checked here. The pass 1 rubric quotes parts of it, and I did read that rubric.

---

## Claim 1: Pass 1 api-consistency review: its quoted evidence and locations

**Location:** `docs/reviews/api-consistency-review-2026-12-24-loop-prompt-installed-rubric.md:1`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited lines as they stood at b0306366, the commit the review is stamped with; does not establish that the line numbers hold at HEAD, or the review's judgements.
**Legibility-target:** for-orchestrator-synthesis

I read the cited lines with `git show b0306366:<path>`, and they match. Examples: `skills/draft-review/SKILL.md:387` "- For each skill file that is not the installed one: its `Skill file:` line"; `skills/dev-cycle/SKILL.md:712` "**Drift check** (D2). For each sampled merge a build loop made"; `skills/code-review/references/rubric.md:66` "**Use this exact format.**".

**Evidence:** `skills/draft-review/SKILL.md:387-389`, `skills/dev-cycle/SKILL.md:712`, `skills/code-review/references/rubric.md:61-66` (all at b0306366)

---

## Claim 2: Pass 1 rubric, code facts in its rows (A1, A3, A4, C2, C3, C5, C6; log rows L1242 and L1077)

**Location:** `docs/reviews/code-review-rubric-2026-12-24-loop-prompt-installed-rubric.md:25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the named fixes changed, the two override-log rows and the absent section in the installed skill; does not establish the "319 of 1165 rows" scan count, and A2's wording is Claim 14.
**Legibility-target:** for-orchestrator-synthesis

- 557a84a8 holds the listed fixes. For example, the prompt's "If it does not exist" became "If the code-review skill is not installed" (`scripts/build-loop.sh:2479`).
- `docs/reviews/override-log.md:1242` is the `fix/review-loop-exit-texts` row, and `:1077` is the `feat/code-review-every-pass` row.
- C6: the installed `code-review/SKILL.md` has no "No installed copy" text (paraphrased — no quote available because the claim covers absence: `grep -c` gives 0).

**Evidence:** `scripts/build-loop.sh:2479`, `docs/reviews/override-log.md:1077`, `docs/reviews/override-log.md:1242`

---

## Claim 3: Pass 1 security review, its executed facts

**Location:** `docs/reviews/security-review-2026-12-24-loop-prompt-installed-rubric.md:1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old test pattern on four spellings, the `-diff` attribute effect, the failing-`claude` exit, the two rewordings that pass the phrase check, the write test and the `cmp`; does not establish severity or reachability. One cited line is off by one (`git diff` is at `scripts/lite-review.py:303`, not `:302`).
**Legibility-target:** for-orchestrator-synthesis

I reran each item:

- The b0306366 pattern matched the bare `skills/…` path and missed `./`, `../` and an absolute path.
- With `*.md -diff`, `git diff` printed "Binary files a/a.md and b/a.md differ".
- A `claude` stub that exits 1 gave exit 1.
- Both rewordings passed the phrase check.
- `test -w` on the installed `rubric.md` failed.
- `cmp` found the two `lite-review.py` copies identical.

Provenance: inline shell in cwd `$R3/ex/repo`, 2026-12-24T23:12:26Z. The exit codes come from `bash $R3/ex.sh $R3`, exit 0, 2026-12-24T23:12:39Z.

**Evidence:** `$R3/lite-exits.log`, `$R3/lite-exits2.log`, `scripts/lite-review.py:303`

---

## Claim 4: "Its line "Each review pass of that loop" named `skills/code-review/references/rubric.md`, a relative path … `workflows/pr-prep.md` step 3c called the checkout's `scripts/lite-review.py` "the same file" … The rubric format mentions that line; the chat format did not … link into `/opt/claude-workflows`"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:10-13`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four "What exists" bullets against 4e7d61e5 and this container; does not establish host installs.
**Legibility-target:** for-orchestrator-synthesis

- The removed lines of the diff read `line (skills/code-review/references/rubric.md)` (old `scripts/build-loop.sh:2478`) and "(In claude-workflows itself, `scripts/lite-review.py` is the same file.)" (old `workflows/pr-prep.md:233`).
- The prompt says "start every command with "cd $DIR &&"" (`scripts/build-loop.sh:2475`).
- `ls -la ~/.claude` shows `skills`, `scripts` and `workflows` linked to `/opt/claude-workflows/…` (paraphrased — no quote available because the claim is about directory layout).

**Evidence:** `scripts/build-loop.sh:2475`, `workflows/pr-prep.md:233`, `skills/code-review/SKILL.md:39-57`

---

## Claim 5a: Counts "Read `rubric.md` | 76 | 65" and "Ran the drift check | 60 | 11", as the script's output (also "Before the change: rubric 76 checkout and 65 installed, drift check 60 checkout and 11 installed")

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:21-22`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the published script prints, as of 2026-12-24T23:10Z over a 30-day window that moves; does not establish that every match is a real use (Claim 5b), or uses the patterns miss.
**Legibility-target:** for-orchestrator-synthesis

The script, extracted unchanged, printed `Counter({('rubric', 'checkout'): 76, ('rubric', 'installed'): 65, ('drift check', 'checkout'): 60, ('drift check', 'installed'): 12})`. The one extra installed run is accounted for. A loop transcript's first installed drift run on `--range b0306366..HEAD` (this branch's fix range) is stamped 2026-12-24T23:08:21Z, about when the doc's last commit was made. The script also prints one line for each checkout-using transcript with its start, its uses and its path, as the doc says.

Provenance: `python3 -I $R3/count.py`, cwd `$R3/cwd`, exit 0, 2026-12-24T23:10:06Z.

**Evidence:** `$R3/count.out`

---

## Claim 5b: "Ran the drift check | 60" (as a count of transcripts that ran it)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:22`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 60 checkout transcripts, split by whether the matched text sits where a shell would run it; does not establish that each run completed, and the installed column was not audited.
**Legibility-target:** for-author

The script matches command text, not runs: `re.compile(r"(%sscripts/lite-review\.py)\s+--repo" % P)` (doc, script block). In 59 of the 60 transcripts at least one match is in command position. The other (`agent-acb4c9db7777bd244`) only quotes the command in prose: "**Live check still owed (not a gate):** the host run the sibling unit filed (one `scripts/lite-review.py --repo . --range HEAD~1..HEAD --mode fix-drift`". The precise version is 59, or "named the command in a shell call". The doc's caveat covers reads only, not this. The conclusion does not change.

Provenance: `python3 -I $R3/sample.py`, cwd `$R3/cwd`, 2026-12-24 about 23:11Z, no error. Its output was not saved to a file: "60 transcripts; with a command-position run: 59". The script is kept and can be rerun.

**Evidence:** `$R3/sample.py`, `$R3/count.out`

---

## Claim 6: "In the same 30 days, 6 of the 125 build-loop merges changed `rubric.md` and 5 changed `lite-review.py`" and "9 of 125 build-loop merges changed one of those two"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers first-parent merges with "(build-loop " in the subject, in the 30 days before 4e7d61e5; does not establish which copy those loops followed. The second figure is at `:55`.
**Legibility-target:** for-orchestrator-synthesis

I recounted from git. Of 508 first-parent merges in the window, 125 are build-loop merges. By `git diff --name-only <merge>^1 <merge>`, 6 changed `rubric.md`, 5 changed `lite-review.py`, and 9 changed `workflows/pr-prep.md` or `workflows/review-fix-loop.md`.

Provenance: `git log --first-parent --merges --format='%H %ct %s' 4e7d61e5`, filtered by date, then the per-merge diff loop; cwd `$WT`, exit 0, 2026-12-24T23:10Z.

**Evidence:** `$R3/m.txt` (the merge list)

---

## Claim 7: "The prompt's review line stays one line, directly under the line that names the review-fix loop" and "Every one-line `lite-review.py --…` call names `--mode fix-drift`"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:30-31`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two named tests passing at HEAD; does not establish calls split over several lines or outside the folders the test scans.
**Legibility-target:** for-orchestrator-synthesis

The first test takes the line with `grep -A 1 -F "pr-prep's failure-pattern advisory (its Step 0) and its review-fix loop"` … `tail -n 1` (`test/scripts/build-loop-dispatch.bats:94`). The second is `@test "closeout A10: every lite-review.py call the loop runs passes --mode fix-drift"` (`test/lite-review-fix-drift-prompt.bats:177`). Both pass.

Provenance: `bats test/lite-review-fix-drift-prompt.bats` and `bats -f "installed rubric.md|code-review skill" test/scripts/build-loop-dispatch.bats`; cwd `$WT`, exit 0 each, started 2026-12-24T23:09:55Z.

**Evidence:** `$R3/bats.log`, `test/lite-review-fix-drift-prompt.bats:177-193`

---

## Claim 8: "The new `Fix-commit drift check:` line goes under the rubric's Scope line, where the `Skill file:` line goes, not among the first lines that `scripts/lib/rubric-check.sh` reads."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:32`
**Type:** Invariant / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the placement and its effect on `rubric_parse`'s output for this branch's rubric; does not establish every wording a loop could put in `<reason>`.
**Legibility-target:** for-author

The placement is right and the parser's result does not change. I put a `Skill file:` line and a `Fix-commit drift check: not done, …` line under Scope, and `rubric_parse`'s output was byte-identical.

The phrase "the first lines that … reads" is imprecise. The parser reads the whole file, `while (my $l = <$fh>) {`, and tests every line outside a code fence with `if ($l =~ $FCA) { push @fcr, $n; … }` (`scripts/lib/rubric-check.sh`, `rubric_parse`; excerpts, whole function read). The line is safe because it is neither a table row, a heading nor a "fact-check runs:" attempt, not because of where it sits. A precise version: "and `rubric-check.sh`, which reads the whole file, does not match it".

Provenance: `bash -c '. scripts/lib/rubric-check.sh; rubric_parse "$1"' _ <file>` on both files, then `cmp`; cwd `$WT`, exit 0, 2026-12-24 about 23:11Z.

**Evidence:** `$R3/rp1`, `$R3/rp2`, `$R3/rub2.md`, `scripts/lib/rubric-check.sh:104`

---

## Claim 9: "FP-211 … is about rows the drift script dropped without notice" and "same cause as the draft entry in docs/working/research-2026-12-23-review-briefs-installed-skills.md"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:40-42`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both entries exist and say this; does not establish that one entry should cover both, which is a judgement.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:354`: "**FP-211** 2026-12-14 symptom:lite-review-dropped-numbered-finding-rows-it-could-not-parse-without-notice…". The draft is at `docs/working/research-2026-12-23-review-briefs-installed-skills.md:97`: "symptom:build-loops-briefed-their-reviewers-with-the-reviewed-worktrees-own-skill-files cause:boundary-too-wide".

**Evidence:** `docs/failure-patterns.md:354`, `docs/working/research-2026-12-23-review-briefs-installed-skills.md:95-97`

---

## Claim 10: "its installed `rubric.md` lacked the `Skill file:` paragraph that main has" and "The gate prints the prompt from the copy of `build-loop.sh` the cycle runs"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:43-44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the installed payload dated 2026-12-23 and where `loop_prompt` is defined; does not establish which copy a given cycle runs.
**Legibility-target:** for-orchestrator-synthesis

`grep -c "Skill file:"` gives 0 for the installed `rubric.md` and 1 for `main`'s (paraphrased — no quote available because the claim covers absence). The prompt is a heredoc inside the script itself, `cat <<PROMPT` in `loop_prompt()` (`scripts/build-loop.sh:2471`), called at `:2296`.

**Evidence:** `scripts/build-loop.sh:2296`, `scripts/build-loop.sh:2471`, `skills/code-review/references/rubric.md:61`

---

## Claim 11: "**Which path the prompt names:** `~/.claude/skills/…`, as the skills and workflows do."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:48`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how `skills/` and `workflows/` spell paths under the installed skills folder; does not establish whether a file tool expands `~`.
**Legibility-target:** for-author

The location is the same but the spelling differs for skills. Skills write `$HOME/.claude/skills/<name>/SKILL.md` "with `$HOME` expanded" (`skills/code-review/SKILL.md:41-42`). A grep of both folders finds the literal `~/.claude/skills/` in one workflow only, `workflows/research-plan-implement.md:283` and `:289`. The `~/.claude/…` form is common for the other folders, such as `~/.claude/workflows/pr-prep.md` (`skills/pr-prep/SKILL.md:20`). A precise version: "the installed folder the skills and workflows name; skills spell it `$HOME/.claude/skills/`".

**Evidence:** `skills/code-review/SKILL.md:41`, `skills/draft-review/SKILL.md:34`, `workflows/research-plan-implement.md:283`

---

## Claim 12: "Constraint H2 … says a cost-saving pre-step falls through to the full step", and the doc's statement of H1

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:50`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the constraint text; does not establish that the drift check should count as such a pre-step. H1 is cited at `:43` and `:62`.
**Legibility-target:** for-orchestrator-synthesis

`docs/constraints.md:6`: "A cost-saving pre-step instead falls through to the full step". `docs/constraints.md:3`: "Code that gates, reviews or bounds a change runs from a copy that change cannot edit".

**Evidence:** `docs/constraints.md:3`, `docs/constraints.md:6`

---

## Claim 13: "Nine router skills, `pr-prep` among them, say to read the installed workflow "or this repo's own file when working inside claude-workflows"" and "The prompt's `handoff: ready` line also names `workflows/review-fix-loop.md` by a relative path"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:55`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count and both texts at HEAD; does not establish which copy loops actually open.
**Legibility-target:** for-orchestrator-synthesis

A grep of `skills/` finds exactly nine: divergent-design, task-decomposition, branch-strategy, user-testing-workflow, pr-prep, research-plan-implement, codebase-onboarding, spike and parallel-worktrees. `skills/pr-prep/SKILL.md:20` reads "or this repo's own file when working inside". The ready line in `loop_prompt` reads "one of the exit conditions in workflows/review-fix-loop.md".

**Evidence:** `skills/pr-prep/SKILL.md:20`, `skills/divergent-design/SKILL.md:43`, `scripts/build-loop.sh:2489`

---

## Claim 14: "the prompt test refuses any `skills/` path not under `~/.claude/`"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test against six spellings added to or replacing the prompt's path; does not establish paths that omit `skills/` altogether. Rubric A2's "every skill path must be under `~/.claude/`" is the same claim.
**Legibility-target:** for-author

The pattern needs a name and a trailing slash: `grep -oE '[^ ("]*skills/[a-z0-9-]+/[^ )"]*'` (`test/scripts/build-loop-dispatch.bats:116`). In a scratch clone the test failed, as claimed, for the bare relative path, `./skills/…/rubric.md`, `$DIR/skills/…/rubric.md` and a backticked relative path. It passed for "your worktree's skills/code-review too" and "the rules under $DIR/skills too". A precise version: "any `skills/NAME/…` path", which is how the test's own comment puts it.

Provenance: `python3 $R3/mut.py $R3/clone` (each case runs `bats -f …` in the clone at f70833eb), cwd `$R3/clone`, exit 0, 2026-12-24T23:11:33Z to 23:11:55Z.

**Evidence:** `$R3/mut.log`, `test/scripts/build-loop-dispatch.bats:115-118`

---

## Claim 15: "with the prompt, either workflow or the chat format put back to its old text, a test fails. Single changes that each fail at least one test: …"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every reversion and single change the paragraph lists, with my own weaker wordings for `pr-prep.md`, `chat-synthesis.md` and `rubric.md` because the doc does not quote its own; does not establish that every other weakening is caught.
**Legibility-target:** for-orchestrator-synthesis

The three control runs passed. All of these then failed at least one test:

- **Old text put back:** prompt, `review-fix-loop.md`, `pr-prep.md`, `chat-synthesis.md`, and also `rubric.md`.
- **Prompt:** relative path; no "never from a copy in your worktree"; no "never use another copy without that line"; an added `./skills/…` path; an added worktree path.
- **`review-fix-loop.md`:** no "in claude-workflows too"; "can replace the installed run"; the failure only noted; the "exits non-zero" half dropped.
- **One weaker wording each:** `pr-prep.md`, `chat-synthesis.md`, `rubric.md`.

(Paraphrased — no quote available because the result spans 16 separate runs; each is a line in the log.)

Provenance: as Claim 14.

**Evidence:** `$R3/mut.log`

---

## Claim 16: "No guide needs a matching line: none names the drift check's script as a step. `guides/cc-isolated-usage.md` mentions `scripts/lite-review.py` only for how it calls `claude`."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `guides/` searched for "lite-review", "drift check" and "fix-drift"; does not establish other docs folders.
**Legibility-target:** for-orchestrator-synthesis

The only `lite-review` hit is `guides/cc-isolated-usage.md:237-238`: "`scripts/lite-review.py` / runs in an empty temp directory". The only "drift check" hit is a different one, `guides/sandbox-tool-map.md:48` "## Drift check (machine-readable)".

**Evidence:** `guides/cc-isolated-usage.md:236-239`, `guides/sandbox-tool-map.md:48`

---

## Claim 17: "`scripts/lite-review.py` runs `git diff` without `--text --no-ext-diff --no-textconv`, so a branch's `.gitattributes` could hide a file from the check. Today's attributes hide nothing."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the call, the `-diff` attribute's effect in a scratch repo and the tracked root `.gitattributes`; does not establish user-level or `info/attributes` settings.
**Legibility-target:** for-orchestrator-synthesis

`diff = sh(["git", "diff", args.rev_range], cwd=args.repo)` (`scripts/lite-review.py:303`). With `*.md -diff` in a scratch repo, the changed file showed only as "Binary files a/a.md and b/a.md differ". The repo's file holds `* text=auto eol=lf` and `docs/working/** linguist-generated`, and neither suppresses a diff.

Provenance: `git diff HEAD~1..HEAD`, cwd `$R3/ex/repo`, exit 0, 2026-12-24T23:12:26Z.

**Evidence:** `$R3/lite-exits.log`, `scripts/lite-review.py:303`, `.gitattributes`

---

## Claim 18: "It names the installed rubric.md, not the worktree's (brief 2026-12-24-loop-prompt-installed-rubric; H1)."

**Location:** `scripts/build-loop.sh:2467-2468`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the review line as printed by `--start` and `--prompt`; does not establish that a loop reads that file, and the ready line's relative workflow path is outside it (Claim 13).
**Legibility-target:** for-orchestrator-synthesis

The line prints `(~/.claude/skills/code-review/references/rubric.md)`. The heredoc is unquoted, but `~` is not expanded there and the added text has no `$`, backtick or backslash. Both dispatch tests, which check the output of both options, pass. The brief exists at `docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md`.

Provenance: the dispatch `bats` command of Claim 7.

**Evidence:** `$R3/bats.log`, `scripts/build-loop.sh:2479`, `scripts/build-loop.sh:2296`

---

## Claim 19: "Take the rules that judge your work (severity, the words that close a row) from that installed file, never from a copy in your worktree, which your branch can change."

**Location:** `scripts/build-loop.sh:2479`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `rubric.md`, installed and branch copies, holds both kinds of rule; does not establish that all rules judging a loop live there, since the exit conditions are in `workflows/review-fix-loop.md`.
**Legibility-target:** for-orchestrator-synthesis

The branch copy has `### Status words` (`:226`) and `### Unified Severity Mapping` (`:389`). The installed copy has the same headings at `:219` and `:382`.

**Evidence:** `skills/code-review/references/rubric.md:226`, `skills/code-review/references/rubric.md:389`

---

## Claim 20: "If the code-review skill is not installed, follow its "No installed copy" rule and put the "Skill file: ..." line it gives in your rubric"

**Location:** `scripts/build-loop.sh:2479`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rule and line in the branch's `code-review/SKILL.md`; does not establish that a loop with no installed skill can find the rule without opening another copy, and the skill installed here lacks the section until the next release.
**Legibility-target:** for-orchestrator-synthesis

`skills/code-review/SKILL.md:50`: "**No installed copy** (skills not installed on this host, or a skill the branch adds)". `:55-56`: "the rubric (directly under its `**Scope:**` line) each carry one line per file, / `Skill file: <name> from <path>, not installed`". `:53-54` covers `rubric.md` itself: "Its own files then come from that same copy, and its / line covers them."

**Evidence:** `skills/code-review/SKILL.md:50-57`

---

## Claim 21: "Directly under the scope summary, one `Skill file: ...` line for each skill file that is not the installed one, as [SKILL.md's rule](../SKILL.md#which-copy-an-agent-follows) gives it."

**Location:** `skills/code-review/references/chat-synthesis.md:15-18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rule's content, the link and the anchor; does not establish the plan-summary place the same rule names.
**Legibility-target:** for-orchestrator-synthesis

The rule asks for "the chat / synthesis and the rubric … each carry one line per file" (`skills/code-review/SKILL.md:54-55`). The anchor resolves to `### Which copy an agent follows` (`:39`). The field sits directly under `**Scope summary:**` (`chat-synthesis.md:13`).

**Evidence:** `skills/code-review/references/chat-synthesis.md:13-18`, `skills/code-review/SKILL.md:39-57`

---

## Claim 22: "A `Fix-commit drift check: ...` line goes there too, after any `Skill file:` line, when [review-fix-loop.md](…#fix-commit-drift-check-lite) calls for one."

**Location:** `skills/code-review/references/rubric.md:65-66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the link, the anchor and agreement on place and label; does not establish that anything checks the line.
**Legibility-target:** for-orchestrator-synthesis

The anchor resolves to `## Fix-commit drift check (lite)` (`workflows/review-fix-loop.md:130`). That section says "say so in the rubric under its `**Scope:**` line / (`Fix-commit drift check: not done, <reason>`)" (`:180-182`), the same label and place.

**Evidence:** `workflows/review-fix-loop.md:130`, `workflows/review-fix-loop.md:177-182`

---

## Claim 23: "Every skills/NAME/ path in the prompt is under ~/.claude/, so none is the worktree's, however it is spelled."

**Location:** `test/scripts/build-loop-dispatch.bats:115`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `skills/NAME/…` paths with a lower-case, digit or hyphen NAME and a trailing slash, in the prompt the test's fixture prints; does not establish spellings with no trailing slash (Claim 14), relative `workflows/` paths or constraints text quoted in a live prompt (today's `docs/constraints.md` holds no `skills/` path).
**Legibility-target:** for-orchestrator-synthesis

The check is `! grep -vE '^~/\.claude/skills/' <<<"$output"` over the matches (`:118`). It passes at HEAD and refused four different non-installed spellings.

Provenance: as Claims 7 and 14.

**Evidence:** `$R3/bats.log`, `$R3/mut.log`, `test/scripts/build-loop-dispatch.bats:101-120`

---

## Claim 24: The added tests check what their names say ("the drift check runs the installed lite-review.py in claude-workflows too"; "the rubric formats and plan steps carry the fallback line"; "… on --start and on --prompt")

**Location:** `test/skills/review-fix-discipline.bats:143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers wording pins on the texts and the printed prompt; does not establish that any loop or script runs the installed copy, since these tests read text and run no drift check. The other tests are at `test/skills/subagent-context-delivery.bats:111` and `test/scripts/build-loop-dispatch.bats:101`.
**Legibility-target:** for-orchestrator-synthesis

All pass at HEAD, and each fails on the old text (Claim 15). The `--start`/`--prompt` loop is real: `for c in --start --prompt; do` … `dsp "$c" "$B"` (`test/scripts/build-loop-dispatch.bats`, new test). I ran `review-fix-discipline.bats` (12 tests), `subagent-context-delivery.bats` (9) and `lite-review-fix-drift-prompt.bats` (15) whole, but only 2 filtered cases of the dispatch file.

Provenance: `bats <file>` for each, cwd `$WT`, exit 0 each, started 2026-12-24T23:09:55Z.

**Evidence:** `$R3/bats.log`, `$R3/mut.log`

---

## Claim 25: "In claude-workflows too, run this installed script, not the checkout's; testing a change to it, and a host without it, are covered in the section linked below."

**Location:** `workflows/pr-prep.md:233`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the linked section holds both topics and that the command block above names the installed path; does not establish which copy the reader's own `pr-prep.md` is.
**Legibility-target:** for-orchestrator-synthesis

The command is `~/.claude/scripts/lite-review.py --repo . …` (`workflows/pr-prep.md:230`). The linked section says "To test a change to the script on purpose, also run the / checkout's `scripts/lite-review.py`" and "When there is no installed script" (`workflows/review-fix-loop.md:178-181`).

**Evidence:** `workflows/pr-prep.md:229-233`, `workflows/review-fix-loop.md:177-182`

---

## Claim 26: "**Which copy runs.** The installed script, in claude-workflows too … When there is no installed script, or it exits non-zero, say so in the rubric … and go on to the full pass", with the sentence before it, "The script is installed at `~/.claude/scripts/` by both install routes"

**Location:** `workflows/review-fix-loop.md:174-182`
**Type:** Error-handling / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that failures give a non-zero exit, that both install routes carry `scripts`, and that the section's command names the installed path; does not establish a check that exits 0 without reading everything (unparsed rows, by design; a file hidden by attributes, Claim 17), and neither install route was run.
**Legibility-target:** for-orchestrator-synthesis

With a stub `claude`, these exited 1: `claude` failing, an `is_error` envelope, a timeout, a bad range and an oversized diff. A parse failure exited 2. An empty diff and a clean reply exited 0. So "exits non-zero" covers every failure I tried, including the "Not logged in" envelope when it is flagged `is_error`.

Install routes: `README.md:124` lists `~/.claude/{CLAUDE.md,skills,workflows,guides,patterns,hooks,scripts}` as written by `install.sh`, and `devcontainer-config/link-claude-home.sh:50` has `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)`.

Provenance: `bash $R3/ex.sh $R3`, cwd `$R3/ex/repo`, exit 0, 2026-12-24T23:12:39Z.

**Evidence:** `$R3/lite-exits2.log`, `scripts/lite-review.py:286-373`, `README.md:124`, `devcontainer-config/link-claude-home.sh:50`

---

## Claim 27: Commit b0306366, message body

**Location:** `scripts/build-loop.sh:2479`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against that commit's own diff; does not establish later wording, which 557a84a8 changed.
**Legibility-target:** for-orchestrator-synthesis

At that commit the prompt gained the installed path and "If it does not exist, follow the code-review skill's "No installed copy" rule". `review-fix-loop.md` gained "With no installed script, skip the check, say / so in the rubric … and go on to the full pass". `chat-synthesis.md` gained the "Skill files not installed" field. No router skill is in its file list.

**Evidence:** `scripts/build-loop.sh:2479`, `workflows/review-fix-loop.md:177-182`, `skills/code-review/references/chat-synthesis.md:15-18` (at b0306366)

---

## Claim 28: Commit 557a84a8, message body ("The prompt test refuses any skill path outside the installed folder, however it is spelled"; "Size: under 100 code lines against main")

**Location:** `test/scripts/build-loop-dispatch.bats:115-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the message read as "every path to a file in a skill folder", plus the size and the other listed changes; does not establish the broad reading of "however it is spelled", which fails for a path with no trailing slash (Claim 14). The message cannot be edited, so the doc wording in Claim 14 is the place to tighten.
**Legibility-target:** for-orchestrator-synthesis

Four non-installed spellings of a path into a skill folder were refused. By `git diff --numstat 4e7d61e5..557a84a8` outside `docs/`, there are 61 added and 6 removed lines, 67 in all, which is under 100. The commit's diff adds the rubric's drift-check sentence and the "or it exits non-zero" case. The research doc's script now has `continue  # only a loop's own transcript, not a cycle's or a reviewer's`.

Provenance: as Claim 14.

**Evidence:** `$R3/mut.log`, `test/scripts/build-loop-dispatch.bats:115-118`, `skills/code-review/references/rubric.md:65`

---

## Claim 29: Commit f70833eb, message body ("say where the drift-check line goes without a skill-file line"; "its other finding (how lite-review.py calls git diff) was checked against the script and holds. Adds pass 1's review records.")

**Location:** `skills/code-review/references/rubric.md:65`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording change, the `git diff` fact and the added files; does not establish the drift check's own output, which is not in the repo.
**Legibility-target:** for-orchestrator-synthesis

The commit changes "line goes after it, when" to "line goes there too, after any `Skill file:` line, when", updates the matching test string and adds four files under `docs/reviews/`. The other finding holds (Claim 17). A loop transcript shows the installed script started on `b0306366..HEAD` at 23:08:21Z, consistent with the check having run (paraphrased — no quote available because the source is a session transcript outside the repo).

**Evidence:** `skills/code-review/references/rubric.md:65`, `scripts/lite-review.py:303`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 5b** (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:22`): one of the 60 "ran the drift check" transcripts only quotes the command. Say 59, or note that the script counts mentions in shell calls.
- **Claim 8** (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:32`): `rubric-check.sh` reads the whole file, not "first lines". The new line is safe because the parser does not match it.
- **Claim 11** (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:48`): skills spell the path `$HOME/.claude/skills/…`; only one workflow uses `~/.claude/skills/…`.
- **Claim 14** (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`): the test refuses `skills/NAME/…` paths, not "any `skills/` path". `skills/code-review` with no trailing slash and `$DIR/skills` pass. Rubric A2 has the same wording.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check skill's format that verdicts every checkable claim the diff adds or changes.
- **Answered:** yes, with one gap: the committed pass 1 fact-check report was not opened. Related claims with the same verdict are grouped. I ran the tests, the listed single changes, the count script, the merge counts and the drift script's exit codes.
- **Out of scope:** the committed pass 1 fact-check report, on instruction; the rubric's "319 of 1165 rows" scan count, not recomputed; the rest of `build-loop-dispatch.bats`, where only the two relevant cases ran; code quality and design.
- **Escalate:** nothing blocking. No fabricated symbols, so there is nothing for the hallucination log. The "No installed copy" rule the prompt points to is not in the skill installed here until the next release (Claim 20); the pass 1 rubric already records this as C6.
