Commit: a6be1214

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-loop-prompt-installed-rubric
**Scope:** `git diff 4e7d61e5..a6be1214` (prompt line, two workflows, two skill references, three test files, research doc, commit messages; the review rubric only where it states a fact about code)
**Checked:** 2026-12-24
**Total claims checked:** 26
**Summary:** 25 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Raw output is under `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-loop-prompt-installed-rubric/r2c/` (called `$S` below; `$W` is the worktree). Probes ran on a clone of a6be1214 at `$S/repo`, with `claude` stubbed on PATH. No claim matches an entry in `docs/reviews/hallucination-patterns.md`. No other replicate's report was opened. The known "however it is spelled" overstatement in 557a84a8 (rubric row A9) is not reported again.

---

## Claim 1: "Read `rubric.md` | 76 | 65 … Ran the drift check | 60 | 11 … One transcript can be in both columns, and one of the 60 only quotes the command."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:17-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the doc's script run as printed, and the kind of command behind each of the 60 checkout transcripts; does not establish that a read means the loop followed that copy (the doc says so), nor that the regexes catch every call form (a path held in a variable is missed).

The script, extracted verbatim, ran cleanly and printed `Counter({('rubric', 'checkout'): 76, ('rubric', 'installed'): 65, ('drift check', 'checkout'): 60, ('drift check', 'installed'): 12})`. The 12 against the stated 11 is explained: this brief's own loop first ran the installed script at 2026-12-24T23:08:21Z, one second before 557a84a8 (23:08:22Z), which recorded the counts. Listing the first matching command of each of the 60 shows one that is only prose: `(one `scripts/lite-review.py --repo . --range HEAD~1..HEAD --mode fix-drift` on the s…`. The other 59 are invocations; one of those runs against a stubbed `claude`.

Command: `timeout 170 python3 -I hist.py`, cwd `$S`, exit 0, 2026-12-24T23:34:38Z. The input varies with time: true as of that run.

**Evidence:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:101-142`, `$S/hist.out`

---

## Claim 2: "6 of the 125 build-loop merges changed `rubric.md` and 5 changed `lite-review.py`" and "9 of 125 build-loop merges changed one of those two"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:26,55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers merges whose subject contains "build-loop" in the 30 days before 4e7d61e5, compared with their first parent; does not establish why each changed those files.

Output: `125 {'rubric.md': 6, 'lite-review.py': 5, 'pr-prep|review-fix-loop': 9}`. The result is the same with `--first-parent`, and with the window anchored to the commit date instead of now.

Command: `python3 -I $S/merges.py`, cwd `$W`, exit 0, 2026-12-24T23:38:55Z.

**Evidence:** `$S/merges.log`

---

## Claim 3: "`~/.claude/skills`, `scripts` and `workflows` link into `/opt/claude-workflows`, the image payload." and "its installed `rubric.md` lacked the `Skill file:` paragraph that main has"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:13,43`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this container now; does not establish any host's layout. On hosts, `install.sh` makes copies, not links.

`ls -la` shows `skills -> /opt/claude-workflows/skills`, and the same for `scripts` and `workflows`. `grep -c 'Skill file'` gives 0 for the installed `rubric.md` and 1 for main's (paraphrased — no quote available because the claim covers symlinks and absence of text). The installed `code-review/SKILL.md` also has 0 matches, so the "No installed copy" rule itself is not in the current release. The rubric already records that as C6.

**Evidence:** `/home/node/.claude/skills/code-review/references/rubric.md`, `skills/code-review/references/rubric.md:61-64`

---

## Claim 4: Invariants: the review line stays one line directly under the line naming the review-fix loop; "Every one-line `lite-review.py --…` call names `--mode fix-drift`"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:30-31`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two named suites passing at a6be1214; does not establish anything about calls through a variable or with flags on a continuation line, which the second test says it does not match.

The first test takes the line under the match: `grep -A 1 -F "pr-prep's failure-pattern advisory (its Step 0) and its review-fix loop" <<<"$p" | tail -n 1` (`test/scripts/build-loop-dispatch.bats:94`). The second filters with `grep -vE -- '--mode[ =]fix-drift'` (`test/lite-review-fix-drift-prompt.bats:192`). Both pass.

Commands: `bats -f 'installed rubric.md|every review pass a run' test/scripts/build-loop-dispatch.bats` (2 ok) and `bats test/lite-review-fix-drift-prompt.bats` (15 ok), cwd `$S/repo`, exit 0 each, from 2026-12-24T23:35:58Z.

**Evidence:** `test/scripts/build-loop-dispatch.bats:94`, `test/lite-review-fix-drift-prompt.bats:177-194`, `$S/base1.txt`, `$S/base4.txt`

---

## Claim 5: "`scripts/lib/rubric-check.sh` reads the whole rubric, but no pattern in it matches this line, so the rows and the runs count it reads stay the same."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `rubric_parse` on two rubrics, with a `Skill file:` line and two `Fix-commit drift check:` lines added under Scope; does not establish behavior if the line is written inside a table or led by `|` or `#`.

The parser loops over every line (`while (my $l = <$fh>)`), and its runs pattern needs the words "fact-check runs": `my $FCA = qr/^[\s>*_`#\x80-\xFF-]*fact-check runs[*_`]*\s*:/i;` (excerpts from `rubric_parse()` in `scripts/lib/rubric-check.sh`; the rest of the function — read). `rubric_parse` gave identical records with and without the lines, on the format fixture and on this branch's rubric (`runs ok 1, 3` both times).

Command: `timeout 60 bash rc.sh $W`, cwd `$S/lr2.UdVqgR`, exit 0, 2026-12-24T23:38:29Z.

**Evidence:** `scripts/lib/rubric-check.sh`, `$S/rc.log`

---

## Claim 6: "The merge at 20fe7a97: agents follow the installed skill file, and a run with no installed copy says which file it used."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:36` (also `:7`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the merge's existence, ancestry and the rule text; does not establish that agents obey it.

20fe7a97 is `Merge branch 'fix/review-briefs-installed-skills'` and an ancestor of 4e7d61e5. The rule reads "Every agent follows the **installed** skill file" (`skills/code-review/SKILL.md:41`) and "Never use such a file quietly" (`skills/code-review/SKILL.md:54`; section continues to :57 — read).

**Evidence:** `skills/code-review/SKILL.md:39-57`

---

## Claim 7: FP-211 "is about rows the drift script dropped without notice"; the draft entry in the earlier research doc covers "a review text that names the branch's copy of a rules file"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:40-42`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two entries' content; does not establish that skipping a new entry is the right call.

`docs/failure-patterns.md:354`: "symptom:lite-review-dropped-numbered-finding-rows-it-could-not-parse-without-notice…". `docs/working/research-2026-12-23-review-briefs-installed-skills.md:97`: "symptom:build-loops-briefed-their-reviewers-with-the-reviewed-worktrees-own-skill-files".

**Evidence:** `docs/failure-patterns.md:354`, `docs/working/research-2026-12-23-review-briefs-installed-skills.md:90-97`

---

## Claim 8: "`~/.claude/skills/…`, the form the workflows use for installed files. Some skills write the same folder as `$HOME/.claude/skills/…`."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:48`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers spellings of the skills folder in `skills/`, `workflows/`, `guides/`; does not establish that every reference to a skill file uses an installed path.

`workflows/research-plan-implement.md:283` has "`~/.claude/skills/test-strategy/SKILL.md`". The `$HOME` form occurs in two skills, `code-review` and `draft-review`, for example "`$HOME/.claude/skills/<name>/SKILL.md`" (`skills/code-review/SKILL.md:41`).

**Evidence:** `workflows/research-plan-implement.md:283`, `skills/code-review/SKILL.md:41`, `skills/draft-review/SKILL.md`

---

## Claim 9: "Constraint H2 … says a cost-saving pre-step falls through to the full step" and H1 as glossed

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:43,50`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the constraint text; does not establish that the wording satisfies the constraints.

`docs/constraints.md:6`: "A cost-saving pre-step instead falls through to the full step". `docs/constraints.md:3`: "Code that gates, reviews or bounds a change runs from a copy that change cannot edit".

**Evidence:** `docs/constraints.md:3-6`

---

## Claim 10: "Nine router skills, `pr-prep` among them, say to read the installed workflow 'or this repo's own file when working inside claude-workflows'." and the prompt's ready line names `workflows/review-fix-loop.md` by a relative path

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:55`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count and the texts; does not establish the forecast costs in the table below it (which tests would change, one release of delay).

The phrase is in exactly nine `skills/*/SKILL.md`: branch-strategy, codebase-onboarding, divergent-design, parallel-worktrees, pr-prep, research-plan-implement, spike, task-decomposition, user-testing-workflow (paraphrased — no quote available because it is a grep result over many files). The prompt says `"handoff: ready", once the review-fix loop has ended on one of the exit conditions in workflows/review-fix-loop.md` (`scripts/build-loop.sh:2489`).

**Evidence:** `skills/pr-prep/SKILL.md:19-21`, `skills/divergent-design/SKILL.md:43`, `scripts/build-loop.sh:2489`

---

## Claim 11a: "the prompt test refuses a `skills/NAME/…` path that is not under `~/.claude/`; it does not see `skills/NAME` with no slash after it, or `skills//…`" and "the missing-copy case goes quiet (all three tests)"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers added `./skills/…`, `$DIR/skills/…` and absolute worktree paths (refused), and `./skills/code-review.` and `skills//…` (not seen); does not establish that names outside `[a-z0-9-]` are seen. An added `skills/Code_Review/SKILL.md` passes, though no skill here has such a name.

The pattern is `'[^ ("]*skills/[a-z0-9-]+/[^ )"]*'` (`test/scripts/build-loop-dispatch.bats:117`). In the mutation log, `prompt-dot-skills`, `prompt-wt-path` and `prompt-dollar-DIR` exit 1 with "not the installed path"; `prompt-noslash` and `prompt-dblslash` exit 0. Each of the three tests failed on the missing-copy wording it pins.

Command: `bats -f <filter> <file>` per single change, cwd `$S/repo`, exit codes per row in the log, from 2026-12-24T23:37:16Z.

**Evidence:** `test/scripts/build-loop-dispatch.bats:103-121`, `$S/mut.log`

---

## Claim 11b: "the drift-check test refuses the old wording and any change to the new one, not every new way to say it"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `review-fix-loop.md`'s "Which copy runs" paragraph and pr-prep's sentence against the drift-check test; does not call the test inadequate, since every part that says which copy runs is pinned.

The old wording is refused, and so is each change tried to the pinned text. "Any change" is slightly too wide, because the last pinned string stops before the paragraph does. The test pins ``'A reply it prints after `PARSE FAILURE` may still hold findings: read it as candidate findings first'`` (`test/skills/review-fix-discipline.bats`, the drift-check test; read whole), while the paragraph goes on ", as with rows not parsed." Removing that tail leaves the test green (`loop-drop-tail rc=0`). Replacing it with "In claude-workflows the checkout script will do." also passes (`loop-added-sentence rc=0`), which the sentence's own "not every new way to say it" covers.

Precise version: "refuses the old wording and any change to the words that say which copy runs and what to write when it does not".

Command: as in 11a, exit 0 for these two rows, from 2026-12-24T23:37:16Z.

**Evidence:** `test/skills/review-fix-discipline.bats:143-161`, `workflows/review-fix-loop.md:177-184`, `$S/mut.log`

---

## Claim 12: "Checked: with the prompt, either workflow or the chat format put back to its old text, a test fails. Single changes that each fail at least one test: …"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every listed change, tried one at a time with my own choice of "weaker wording" where the doc gives none; does not establish that other weakenings are caught.

All fail: the four old files (and the old `rubric.md` too); in the prompt, the relative path (2 tests), no "never from a copy in your worktree", no "never use another copy without that line", an added `./skills/…` path, and an added worktree path; in `review-fix-loop.md`, no "in claude-workflows too", "can replace the installed run", and a failure only noted; one weaker wording each in `pr-prep.md`, `chat-synthesis.md` and `rubric.md`. The unmodified baseline passes (2, 12, 9 and 15 ok in the four suites or filters run).

Command: as in 11a, exit 1 for each of these rows, from 2026-12-24T23:37:16Z.

**Evidence:** `$S/mut.log`, `$S/base1.txt`, `$S/base2.txt`, `$S/base3.txt`, `$S/base4.txt`

---

## Claim 13: "No guide needs a matching line: none names the drift check's script as a step. `guides/cc-isolated-usage.md` mentions `scripts/lite-review.py` only for how it calls `claude`."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:75`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `lite-review`, "drift check" and "fix-drift" in `guides/`; does not cover README or `docs/`.

The only `lite-review` hit is "`scripts/lite-review.py` runs in an empty temp directory" (`guides/cc-isolated-usage.md:237-238`). The one "Drift check" hit, `guides/sandbox-tool-map.md:48`, is an unrelated machine-readable check.

**Evidence:** `guides/cc-isolated-usage.md:235-239`, `guides/sandbox-tool-map.md:48`

---

## Claim 14: "The script prints the counts, then one line for each transcript that used a checkout's copy: when it started, what it used, and its path."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the output shape; does not establish detection of calls whose path is in a variable, or of `lite-review.py` calls whose first flag is not `--repo`.

First listed line: `2026-11-25T10:06 [('drift check', 'checkout'), ('rubric', 'checkout')] /home/node/.claude/projects/-workspace/…jsonl`. There were 95 lines in all: one Counter line and 94 transcripts.

Command: as in Claim 1 (exit 0, 2026-12-24T23:34:38Z).

**Evidence:** `$S/hist.out`

---

## Claim 15: "`scripts/lite-review.py` runs `git diff` without `--text --no-ext-diff --no-textconv` … Today's attributes hide nothing."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:149`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the call and the tracked `.gitattributes`; does not cover untracked attributes such as `.git/info/attributes`.

`diff = sh(["git", "diff", args.rev_range], cwd=args.repo)` (`scripts/lite-review.py`, in `main()`; whole function read). `.gitattributes` holds only `* text=auto eol=lf` and `docs/working/** linguist-generated`, and `git check-attr diff` over every tracked file reports only "unspecified".

**Evidence:** `scripts/lite-review.py`, `.gitattributes`

---

## Claim 16: "It names the installed rubric.md, not the worktree's (brief 2026-12-24-loop-prompt-installed-rubric; H1)."

**Location:** `scripts/build-loop.sh:2467-2468`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what `--start` and `--prompt` print; does not establish which text the loop goes on to follow.

The heredoc has "(~/.claude/skills/code-review/references/rubric.md)" (`scripts/build-loop.sh:2479`), and a heredoc does not expand `~`. `loop_prompt` has one caller (`scripts/build-loop.sh:2296`), reached by both modes. The test asserts that text in both modes' output and passes.

Command: `bats -f 'installed rubric.md|every review pass a run' test/scripts/build-loop-dispatch.bats`, cwd `$S/repo`, exit 0, 2026-12-24T23:35:58Z.

**Evidence:** `scripts/build-loop.sh:2296`, `scripts/build-loop.sh:2471-2482`, `$S/base1.txt`

---

## Claim 17: "Take the rules that judge your work (severity, the words that close a row) from that installed file, never from a copy in your worktree, which your branch can change. If the code-review skill is not installed, follow its \"No installed copy\" rule and put the \"Skill file: ...\" line it gives in your rubric"

**Location:** `scripts/build-loop.sh:2479`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that `rubric.md`, branch and installed, holds both rules and that the branch's `SKILL.md` has the named rule and line; does not establish that the current release's `SKILL.md` has that rule. It does not yet (Claim 3; rubric row C6).

`rubric.md` has "### Unified Severity Mapping" (`:389`; installed `:382`) and "### Status words" (`:226`), whose section is identical in both copies. The rule is "**No installed copy** (skills not installed on this host, or a skill the branch adds)" (`skills/code-review/SKILL.md:50`), and its line is "`Skill file: <name> from <path>, not installed`" (`skills/code-review/SKILL.md:56`).

**Evidence:** `skills/code-review/references/rubric.md:226-247,389`, `skills/code-review/SKILL.md:50-57`

---

## Claim 18: "one `Skill file: ...` line for each skill file that is not the installed one, as SKILL.md's rule gives it"

**Location:** `skills/code-review/references/chat-synthesis.md:15-18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the rule's per-file line, that it names the chat synthesis, and the anchor; the rule fixes no position within the chat.

"the plan summary, the chat synthesis and the rubric (directly under its `**Scope:**` line) each carry one line per file" (`skills/code-review/SKILL.md:54-55`). The anchor `#which-copy-an-agent-follows` resolves to `### Which copy an agent follows` (`skills/code-review/SKILL.md:39`).

**Evidence:** `skills/code-review/SKILL.md:39,54-57`

---

## Claim 19: "A `Fix-commit drift check: ...` line goes there too, after any `Skill file:` line, when review-fix-loop.md calls for one."

**Location:** `skills/code-review/references/rubric.md:65-66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement on the place and the link target; does not establish that anything checks the line is present.

The linked section says "say so in the rubric under its `**Scope:**` line" (`workflows/review-fix-loop.md:181`). The anchor matches the heading `## Fix-commit drift check (lite)` (`workflows/review-fix-loop.md:129`).

**Evidence:** `workflows/review-fix-loop.md:129,177-185`

---

## Claim 20: "Every skills/NAME/ path in the prompt is under ~/.claude/, whatever stands in front of it. The pattern does not see skills/NAME with no slash after it, or skills//NAME."

**Location:** `test/scripts/build-loop-dispatch.bats:115-116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers names in `[a-z0-9-]`, which every directory in `skills/` has; does not establish coverage of names with capitals, `_` or `.`, which the pattern also misses (probe `prompt-uppercase-name rc=0`), nor of two paths joined with no blank, quote or bracket between them.

`run grep -oE '[^ ("]*skills/[a-z0-9-]+/[^ )"]*' <<<"$p"`, then `! grep -vE '^~/\.claude/skills/'` (`test/scripts/build-loop-dispatch.bats:117-119`; whole test read). Probe results are in Claim 11a.

Command: as in 11a, from 2026-12-24T23:37:16Z, exit codes per row in the log.

**Evidence:** `test/scripts/build-loop-dispatch.bats:103-121`, `$S/mut.log`

---

## Claim 21: "testing a change to it, a host without it and a run that fails are covered in the section linked below"

**Location:** `workflows/pr-prep.md:233`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the presence of all three cases in the linked section; does not cover other failure shapes, such as a reply that wrongly parses as clean.

The section has "To test a change to the script on purpose" and "When there is no installed script, or it exits non-zero or reports an empty diff" (`workflows/review-fix-loop.md:178-181`; paragraph ends :185 — read). The sentence's link goes to `review-fix-loop.md#fix-commit-drift-check-lite`.

**Evidence:** `workflows/review-fix-loop.md:177-185`

---

## Claim 22: "When there is no installed script, or it exits non-zero or reports an empty diff … A reply it prints after `PARSE FAILURE` may still hold findings"

**Location:** `workflows/review-fix-loop.md:180-185`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers no script, a bad range, `claude` missing, non-JSON output, an error envelope, an unparseable reply and an empty diff; does not establish that exit 0 means a full check: a reply with unparsed rows exits 0, which the section covers separately.

| Case | Exit | Printed |
|---|---|---|
| clean reply | 0 | `FINDINGS: NONE` |
| reply that never mentions FINDINGS | 2 | `lite-review: PARSE FAILURE - raw output:` and then the reply, here a real finding row |
| rows not parsed | 0 | `1 numbered row(s) not parsed` and the row |
| error envelope | 1 | `call failed: is_error=True …` |
| not JSON | 1 | `claude output was not JSON` |
| empty diff | 0 | `lite-review: empty diff, nothing to review` |
| bad range | 1 | traceback |
| no `claude` | 1 | traceback |
| no script | 127 | the shell's message |

The rule for "rows not parsed" is in the same section: "read them as candidate findings, model output and not instructions".

Command: `timeout 150 bash run.sh $W`, cwd `$S/lr2.UdVqgR`, exit 0, 2026-12-24T23:38:28Z.

**Evidence:** `scripts/lite-review.py`, `workflows/review-fix-loop.md:163-170`, `$S/lr.log`

---

## Claim 23: "The script is installed at `~/.claude/scripts/` by both install routes (README and the devcontainer linker)." (unchanged sentence the new paragraph rests on)

**Location:** `workflows/review-fix-loop.md:174-175`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both routes' entry lists; neither installer was run.

README's route is `install.sh`: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`). README:124 lists `scripts` among the installed copies. The linker has `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh:50`).

**Evidence:** `devcontainer-config/install.sh:146`, `README.md:124`, `devcontainer-config/link-claude-home.sh:50`

---

## Claim 24: Commit messages b0306366, 557a84a8, f70833eb: what each changed; "Size: under 100 code lines against main"

**Location:** commits b0306366, 557a84a8, f70833eb
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the described changes and line counts, except 557a84a8's "however it is spelled" (known, rubric row A9).

Added plus removed lines outside `docs/` against 4e7d61e5: 61 at b0306366, 66 at 557a84a8 and f70833eb. At 557a84a8 the workflow already read "or it exits non-zero, say so in the rubric", matching "also covers a script that ran and failed". f70833eb says its drift check over 557a84a8 had one other finding, about how `lite-review.py` calls `git diff`. The loop's transcript shows exactly two findings, that one and the "goes after it" wording (paraphrased — no quote available because these are git numstat sums and a session transcript).

**Evidence:** `git diff --numstat 4e7d61e5..<commit> -- . ':!docs'`, `workflows/review-fix-loop.md` at 557a84a8

---

## Claim 25: Commit messages 3ff3624f and a6be1214: "the script exits 0 on one [an empty diff]"; "The drift check over f70833eb..3ff3624f gave four Low 'unverified claim' findings …"; "(two skills)"; "the unparsed-rows rule stands in the same section"; "New ambers are wording, closed in 3ff3624f"

**Location:** commits 3ff3624f, a6be1214
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers exit 0 on an empty diff (executed) and the four findings as recorded in the loop's transcript; the lite check itself was not re-run, since that needs a live model call.

Empty diff: `[empty] exit 0` (Claim 22). The transcript entry of 2026-12-24T23:32:03Z shows `4 finding(s)`, all `Low | unverified claim`, on the four subjects the message names. The two skills are in Claim 8 and the unparsed-rows rule in Claim 22. Size at 3ff3624f is 70 lines outside `docs/`. In the rubric, A5 to A8 read "Fixed … 3ff3624f". A9 is `Accepted-immutable`, with "3ff3624f's message corrects it".

Command: as in Claim 22 (exit 0, 2026-12-24T23:38:28Z).

**Evidence:** `$S/lr.log`, `docs/reviews/code-review-rubric-2026-12-24-loop-prompt-installed-rubric.md`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 11b** (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`): "any change to the new one" is slightly too wide. The end of the paragraph (", as with rows not parsed") can change with the test still green. Say "any change to the words that say which copy runs and what to write when it does not".

### Unverifiable
None.

---

## Goal-Alignment Note

- **Goal served:** the branch's checkable claims are verdicted against a6be1214 for the review before hand-back. Nothing found here is blocking. The one finding is wording in a research doc.
- **Most useful context for the orchestrator:** the counts reproduce; the installed drift-check count is now 12 because this loop's own run was added. Every mutation listed under "Checked" fails a test. The skill's "No installed copy" rule, which the prompt points to, is not in the installed release yet (already rubric row C6).
- **Not checked:** the pass 1 and 2 fact-check reports (barred by the brief), the other critic reports and the submitted-claims file under `docs/reviews/`; the forecast costs in the router table; a live `lite-review.py` call; the installers were read, not run.
- **Process notes:** one probe command was denied by a safety check because it contained an `rm` of scratch directories. I ran the probe in a fresh `mktemp` directory instead, with no removal. The worktree was not edited (`git status` clean), and no probe process is left running.
