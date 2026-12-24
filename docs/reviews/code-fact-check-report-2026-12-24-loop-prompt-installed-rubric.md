# Code Fact-Check Report

**Commit:** b0306366
**Replication:** k=1 (loop pass, decision 031)
**Repository:** /workspace/.worktrees/wt-2026-12-24-loop-prompt-installed-rubric (claude-workflows)
**Scope:** branch diff `4e7d61e5..b0306366` (8 files) and the HEAD commit message
**Checked:** 2026-12-24
**Total claims checked:** 21
**Summary:** 17 verified, 3 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

`docs/reviews/hallucination-patterns.md` was read first; no claim matches a logged pattern, and nothing here qualifies for a new entry. "FC" below is `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-loop-prompt-installed-rubric/fc1`, where all captured output is. "Research doc" is `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md`.

---

## Claim 1: "What exists" (four bullets: the prompt's relative path, the two workflows' checkout script, the skill's rule and the two formats, the `/opt/claude-workflows` links)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:10-13`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the old text at 4e7d61e5 and the links in this container; does not establish how the links look on a bare host.

- The old prompt read `"Fact-check runs:" line (skills/code-review/references/rubric.md)` (`scripts/build-loop.sh:2478` at 4e7d61e5). The prompt also says `start every command with "cd $DIR &&"` (`scripts/build-loop.sh:2475`).
- Old pr-prep: ``(In claude-workflows itself, `scripts/lite-review.py` is the same file.)``. Old review-fix-loop: ``in claude-workflows itself the script is `scripts/lite-review.py` ``. Both are removed lines of the diff.
- `skills/code-review/references/rubric.md:61-64` mentions the `Skill file: ...` line. The old chat format has 0 matches for `Skill file` (paraphrased — no quote available because the claim covers absence of text).
- `ls -la ~/.claude` shows `scripts -> /opt/claude-workflows/scripts`, and the same for `skills` and `workflows`.

**Evidence:** `scripts/build-loop.sh:2475-2479`, `skills/code-review/SKILL.md:39-58`, `skills/code-review/references/rubric.md:61-64`

---

## Claim 2a: "Read `rubric.md` | 83 | 66 … Ran the drift check | 61 | 11"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:19-24` (repeated in "For the dev cycle")
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what the doc's own script prints as of 2026-12-24T22:57:36Z; does not establish that each counted transcript is a build loop (Claim 2b), or that reads by other means (`git show REF:path`, the Grep tool) were counted.

The script printed `Counter({('rubric', 'checkout'): 84, ('rubric', 'installed'): 66, ('drift check', 'checkout'): 61, ('drift check', 'installed'): 11})`. The one extra rubric read is almost certainly this fact-check's own transcript. A listed row's first message is this task's opening, and that agent read the worktree's `rubric.md`. Without it the count is 83. "One transcript can be in both columns" also holds: some printed rows carry both kinds. The input varies with time, so the numbers will move.

Provenance: `timeout 500 python3 -I FC/probe.py` (the doc's heredoc body, extracted unedited); cwd the worktree; exit 0; 2026-12-24T22:57:36Z.

**Evidence:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:101`, `FC/probe.out`, `FC/probe.py`

---

## Claim 2b: "transcripts in this container that hold a loop prompt (some are a cycle's own session, not a loop)"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:17`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers who the non-loop transcripts are, judged by each transcript's first user message; does not establish what each one used the file for.

The filter is `if "You are the build loop for docs/working/briefs/" not in text` over the whole file. It therefore matches any transcript in which that sentence appears, such as a review agent that printed the prompt's source.

The non-loop transcripts are mostly review agents, not cycle sessions. By first message, the checkout rows that are not loops are:
- 8 rubric readers, all review or fact-check agents (one of them this run);
- 1 drift-check row, from a main session.

Counting loops only, the figures now are rubric 76 checkout and 64 installed, drift check 60 checkout and 11 installed. The conclusion stands.

**Precise version:** "some are a cycle's own session or a review agent that printed the prompt's text, not a loop". This matters for the later check. "It worked if every other loop used the installed copy" would show review agents as misses, because they read the checkout's `rubric.md` as reviewed material. "Read it so" excuses only loops whose brief changes the file.

Provenance: `python3 -I FC/cls.py FC/probe.out` (about 22:58:13Z), then an inline `python3 -I` pass over the same script's `loops` result (about 23:01Z); cwd the worktree; exit 0. The classifier output was displayed but not saved to a file; `FC/cls.py` reproduces it.

**Evidence:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:17`, `FC/cls.py`, `FC/probe.out`

---

## Claim 3: "6 of the 125 build-loop merges changed `rubric.md` and 5 changed `lite-review.py`"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers merges reachable from 4e7d61e5 in the 30 days before 2026-12-24T22:58Z; does not establish that the two copies differed during each of those loops.

Merges carrying a `Build-loop-gate:` trailer number 125 (66 approved, 59 self-merge). First-parent history has 6 build-loop merges that touch `skills/code-review/references/rubric.md` and 5 that touch `scripts/lite-review.py`.

Provenance: `git log --first-parent 4e7d61e5 --merges --since='30 days ago' --grep='Build-loop-gate:' --format=%H | wc -l`, and `git log 4e7d61e5 --since='30 days ago' --first-parent -m -- <path>`; cwd the worktree; exit 0; 2026-12-24T22:58:45Z. The per-path lists were displayed after the captured block. (`FC/merges.out` holds an earlier count of mine that missed self-merges; ignore its n=66 and lite=4.)

**Evidence:** `FC/merges2.out`

---

## Claim 4: "Invariants" (the review line's position; every one-line `lite-review.py --…` call names `--mode fix-drift`; the `Drift check:` line is not among the first lines `rubric-check.sh` reads)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:30-32`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two named tests at HEAD and the parser's handling of the line; does not establish anything about calls the test itself says it cannot match (continuation lines, variables, unlisted directories).

- Position: the test takes `grep -A 1 -F "pr-prep's failure-pattern advisory (its Step 0) and its review-fix loop" <<<"$p" | tail -n 1` (`test/scripts/build-loop-dispatch.bats:94`).
- Mode: `grep -vE -- '--mode[ =]fix-drift'` must leave nothing ("closeout A10" in `test/lite-review-fix-drift-prompt.bats`).
- `Drift check:` is not an attempt at the runs line, which must match `/^[\s>*_`#\x80-\xFF-]*fact-check runs[*_`]*\s*:/i` (`scripts/lib/rubric-check.sh`, `rubric_parse`, read whole). It is also not a table row or a heading. See Claim 17 for the run.

Provenance: `timeout 300 bats test/lite-review-fix-drift-prompt.bats` (15 tests, exit 0), and `timeout 580 bats -f '…' test/scripts/build-loop-dispatch.bats` (3 selected tests, exit 0); cwd the worktree; 2026-12-24T22:58Z.

**Evidence:** `FC/bats1.out`, `FC/bats2.out`, `FC/rub.out`, `test/scripts/build-loop-dispatch.bats:88-102`

---

## Claim 5: Prior art and failure patterns ("The merge at 20fe7a97: agents follow the installed skill file…"; "FP-211 … rows the drift script dropped without notice"; "same cause as the draft entry in docs/working/research-2026-12-23-review-briefs-installed-skills.md")

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:36-42`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the merge, FP-211's symptom and the draft entry's existence and cause; does not establish that the draft entry was ever added to `docs/failure-patterns.md`.

- 20fe7a97 is `Merge branch 'fix/review-briefs-installed-skills'` and changes both review skills.
- FP-211: `symptom:lite-review-dropped-numbered-finding-rows-it-could-not-parse-without-notice-and-printed-FINDINGS-NONE-over-replies-that-held-findings cause:fail-open fix:make-it-loud` (`docs/failure-patterns.md:354`). "A check that did not really run must say so" is the doc's lesson from it. FP-211's own check ran and hid rows.
- The draft entry is in the prior doc: `symptom:build-loops-briefed-their-reviewers-with-the-reviewed-worktrees-own-skill-files cause:boundary-too-wide fix:fix-the-path`. That doc also lists all four texts this branch deals with (items 1 to 4 of its search section).

**Evidence:** `docs/failure-patterns.md:354`, `docs/working/research-2026-12-23-review-briefs-installed-skills.md` ("Gotchas", "Search for other text")

---

## Claim 6: "its installed `rubric.md` lacked the `Skill file:` paragraph that main has"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:43-44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this container's installed copy today; does not establish which `build-loop.sh` copy a given cycle runs.

The diff between the installed and the branch's `rubric.md` is exactly one added block, `When an agent followed a skill file that is not the installed one, the line …` (`skills/code-review/references/rubric.md:61-64`). Main has it too. The H1 gloss matches `docs/constraints.md:3`: `Code that gates, reviews or bounds a change runs from a copy that change cannot edit`.

**Evidence:** `skills/code-review/references/rubric.md:61-64`, `docs/constraints.md:3`

---

## Claim 7: "Choices" (`~/.claude/skills/…` is the usual path; H2 "says a cost-saving pre-step falls through to the full step"; the prompt does not repeat the order of fallbacks)

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:48-51`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quoted constraint, the prompt's text and the documented install locations; does not judge the choices or probe a bare host.

`docs/constraints.md:6` says: `A cost-saving pre-step instead falls through to the full step`. The host install writes copies at `~/.claude/{CLAUDE.md,skills,workflows,guides,patterns,hooks,scripts}` (`README.md:124`), while the container links to `/opt/claude-workflows`. The prompt names the rule and gives no order (`scripts/build-loop.sh:2479`).

**Evidence:** `docs/constraints.md:6`, `README.md:124`, `scripts/build-loop.sh:2479`

---

## Claim 8: "Nine router skills, `pr-prep` among them, say to read the installed workflow 'or this repo's own file when working inside claude-workflows' … 9 of 125 build-loop merges changed one of those two"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count of router files, the merge count and the prompt's ready line; does not establish which copy loops actually followed.

Nine files match: branch-strategy, codebase-onboarding, divergent-design, parallel-worktrees, pr-prep, research-plan-implement, spike, task-decomposition and user-testing-workflow. For example, `` `~/.claude/workflows/pr-prep.md`, or this repo's own file when working inside `` (`skills/pr-prep/SKILL.md:20`). Nine build-loop merges touch `workflows/pr-prep.md` or `workflows/review-fix-loop.md`. The ready line says `one of the exit conditions in workflows/review-fix-loop.md`, a relative path (`loop_prompt`, `scripts/build-loop.sh`).

Provenance: a loop over the merge list with `git diff --name-only $h^1 $h` (wf=9), confirmed by `git log 4e7d61e5 --since='30 days ago' --first-parent -m -- workflows/pr-prep.md workflows/review-fix-loop.md` (9 lines, all build-loop merges); cwd the worktree; exit 0; 2026-12-24T22:58Z.

**Evidence:** `skills/pr-prep/SKILL.md:20`, `skills/divergent-design/SKILL.md:43`, `FC/merges.out`, `FC/merges2.out`

---

## Claim 9: "the relative path comes back (the prompt test refuses any relative `skills/` path)"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the grep's behaviour on four path spellings in the prompt; does not establish behaviour for skill names with digits or capitals.

The old spelling is caught. The test's pattern is `(^|[^/])skills/[a-z-]+/[A-Za-z/.-]+` (`test/scripts/build-loop-dispatch.bats:116`), so any `skills/` with a `/` before it passes. In a clone:
- putting `skills/code-review/references/rubric.md` back, or adding it a second time, failed the test;
- adding `./skills/code-review/references/rubric.md` passed.

**Precise version:** "refuses a bare `skills/…` path; `./skills/…` passes". The other half of the sentence holds: the drift-check test catches the old offers, and all three new tests pin their part of the missing-copy wording.

Provenance: `timeout 590 bash FC/mut.sh FC` (string replacement in the clone, then the three bats files); cwd `FC/clone` at b0306366; exit 0; 2026-12-24T22:59:27Z to 23:01:01Z.

**Evidence:** `test/scripts/build-loop-dispatch.bats:115-117`, `FC/mut.out`, `FC/mut.sh`

---

## Claim 10a: "with each of the four files put back to its old text, a test fails"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each file restored alone to its 4e7d61e5 text; does not establish which other rewordings would survive.

`FC/mut.out` shows `KILLED OLD` for all four:
- `scripts/build-loop.sh`: 2 tests fail;
- `skills/code-review/references/chat-synthesis.md`: 1 test fails;
- `workflows/pr-prep.md`: 1 test fails;
- `workflows/review-fix-loop.md`: 1 test fails.

At HEAD the same tests pass.

Provenance: as in Claim 9.

**Evidence:** `FC/mut.out`, `FC/bats1.out`, `FC/bats2.out`

---

## Claim 10b: "Eight single changes to the new wording were also tried (three in the prompt, three in `review-fix-loop.md`, one each in the other two), and each fails at least one test"

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:73`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers eight changes I chose in the same 3/3/1/1 split; does not establish which eight the author tried.

The doc gives the count and the split, not the changes, so the author's own run cannot be repeated. My eight all failed at least one test:
- prompt: relative path back, rule sentence dropped, "never use another copy without that line" dropped;
- review-fix-loop: "in claude-workflows too" dropped, "never replaces" loosened, missing case made quiet;
- pr-prep: sentence weakened;
- chat-synthesis: "Directly under the scope summary" dropped.

The result is consistent with the claim. To verify it, the list of changes would be needed.

Provenance: as in Claim 9.

**Evidence:** `FC/mut.out`, `FC/mut.sh`

---

## Claim 11: "No guide needs a matching line: none names the drift check's script as a step. `guides/cc-isolated-usage.md` mentions `scripts/lite-review.py` only for how it calls `claude`."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `guides/` only; does not cover other directories.

`lite-review` and `fix-drift` have one hit in `guides/`: `` harness's two keep project settings out by other means: `scripts/lite-review.py` `` … `runs in an empty temp directory` (`guides/cc-isolated-usage.md:237-238`). The only other "drift check" text is an unrelated heading, `## Drift check (machine-readable)` (`guides/sandbox-tool-map.md:48`).

**Evidence:** `guides/cc-isolated-usage.md:235-239`, `guides/sandbox-tool-map.md:48`

---

## Claim 12: "The script prints the counts, then one line for each transcript that used a checkout's copy: when it started, what it used, and its path."

**Location:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the script runs under `python3 -I` and prints what is described; does not establish that every row is a loop (Claim 2b), or that a relative path read from inside the installed directory is classed correctly.

It ran with exit 0 and printed one Counter line and 103 transcript lines, for example `2026-11-25T10:06 [('drift check', 'checkout'), ('rubric', 'checkout')] /home/node/.claude/projects/…`. The classifier is `"installed" if re.search(r"\.claude/(skills|scripts)/|/opt/claude-workflows/", p) else "checkout"`, so any relative path counts as a checkout's.

Provenance: as in Claim 2a.

**Evidence:** `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:101`, `FC/probe.out`

---

## Claim 13: "It names the installed rubric.md, not the worktree's" and "Take the rules that judge your work (severity, the words that close a row) from that installed file, never from a copy in your worktree, which your branch can change."

**Location:** `scripts/build-loop.sh:2467-2468`, `scripts/build-loop.sh:2479`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the printed path, that it resolves here, and that the file defines both things; does not establish that a loop obeys the text, or that every host has the file.

- The tests find the literal `~/.claude/skills/code-review/references/rubric.md` in the output of `--start` and `--prompt`; the heredoc does not expand `~`. The path resolves through `~/.claude/skills -> /opt/claude-workflows/skills`.
- The installed file has `### Unified Severity Mapping` (line 382) and `### Status words` (line 219). The branch's copy has them at 387 and 224, for example ``A 🔴 closed by anything but `Fixed`, `Split` or `Carried` needs the owner's `Q-NNN` `` (`skills/code-review/references/rubric.md:242`).

Provenance: `timeout 580 bats -f '…' test/scripts/build-loop-dispatch.bats`; cwd the worktree; exit 0; 2026-12-24T22:58:33Z.

**Evidence:** `scripts/build-loop.sh:2479`, `skills/code-review/references/rubric.md:224-245`, `skills/code-review/references/rubric.md:387`, `FC/bats2.out`

---

## Claim 14: "follow the code-review skill's "No installed copy" rule and put the "Skill file: ..." line it gives in your rubric"

**Location:** `scripts/build-loop.sh:2479`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the rule and line exist in the branch's and main's skill; does not establish that they are in the currently installed release, which lacks them.

The rule is `**No installed copy** (skills not installed on this host, or a skill the branch adds): take the first that exists of …`. It gives `` `Skill file: <name> from <path>, not installed` `` "directly under its `**Scope:**` line" (`skills/code-review/SKILL.md:50-58`). It covers `rubric.md` too: `Its own files then come from that same copy, and its line covers them.`

The skill installed in this container predates the section (no match for "No installed copy"). That matters only if `rubric.md` were missing while an old `SKILL.md` was present. A host with no installed skill at all can read the rule only from another copy.

**Evidence:** `skills/code-review/SKILL.md:39-58`

---

## Claim 15: "one `Skill file: ...` line for each skill file that is not the installed one, as SKILL.md's rule gives it"

**Location:** `skills/code-review/references/chat-synthesis.md:15-18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the rule and the link target; does not establish that a synthesis will carry the line.

The rule says `the plan summary, the chat synthesis and the rubric … each carry one line per file` (`skills/code-review/SKILL.md:54-56`). The link's anchor matches `### Which copy an agent follows` (`skills/code-review/SKILL.md:39`). The place named, `**Scope summary:**`, is directly above (`skills/code-review/references/chat-synthesis.md:13`).

**Evidence:** `skills/code-review/SKILL.md:39-58`, `skills/code-review/references/chat-synthesis.md:13-18`

---

## Claim 16: "Every path to a skill's file in the prompt is the installed one, none relative to the worktree."

**Location:** `test/scripts/build-loop-dispatch.bats:115`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what the assertion under the comment enforces; today's prompt does satisfy the sentence.

The sentence is true of the current prompt, but the assertion checks less. `grep -oE '(^|[^/])skills/[a-z-]+/[A-Za-z/.-]+'` finds only `skills/` with no `/` before it. In the clone, adding `$DIR/skills/code-review/references/rubric.md` (the worktree's copy by absolute path) or `./skills/…` left the test passing.

**Precise version:** "No path to a skill's file in the prompt is a bare `skills/…` one", or a check that every `skills/<name>/` path is preceded by `~/.claude/`.

Provenance: as in Claim 9.

**Evidence:** `test/scripts/build-loop-dispatch.bats:115-117`, `FC/mut.out` (two `SURVIVED` lines)

---

## Claim 17: "Which copy runs. The installed script, in claude-workflows too … With no installed script, skip the check, say so in the rubric under its `**Scope:**` line (`Drift check: not run, no installed lite-review.py`), and go on to the full pass." (with the sentence above it: "installed at `~/.claude/scripts/` by both install routes")

**Location:** `workflows/review-fix-loop.md:174-182`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both install routes on paper, the missing-script failure and the parser's reading of a rubric with the line; does not establish a real host install or that a loop writes the line.

- **Install routes:** `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh`) and `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh`). Both include `scripts`. Neither installer was run.
- **Missing script:** calling an absent `lite-review.py` by path gives `No such file or directory`, exit 127, so it is loud.
- **Rubric gate:** `rubric_parse` gave identical output with and without the line under Scope: `row red R1 fixed`, `row amber A1 open`, `runs ok 1, 1, 3`, exit 0. A `Skill file:` line was present in both.

Provenance: `bash -c 'source scripts/lib/rubric-check.sh; rubric_parse "$1"' _ FC/rub.md` (and `FC/rub0.md`), then the absent-path call; cwd the worktree; exits 0, 0 and 127; 2026-12-24T23:01:02Z.

**Evidence:** `workflows/review-fix-loop.md:174-182`, `scripts/lib/rubric-check.sh`, `devcontainer-config/link-claude-home.sh`, `FC/rub.out`

---

## Claim 18: "testing a change to it, and a host without it, are covered in the section linked below"

**Location:** `workflows/pr-prep.md:233`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the linked section holds both cases; does not judge their completeness.

The paragraph ends with a link to `review-fix-loop.md#fix-commit-drift-check-lite`, whose heading is `## Fix-commit drift check (lite)`. That section now has both cases: `To test a change to the script on purpose, also run the checkout's` … and `With no installed script, skip the check` (`workflows/review-fix-loop.md:177-182`), before the next `##` heading.

**Evidence:** `workflows/pr-prep.md:233`, `workflows/review-fix-loop.md:177-182`

---

## Claim 19: HEAD commit message ("The loop prompt named rubric.md by a relative path … It now names the installed file and says what to write when there is none … The router skills are unchanged (brief, criterion 5); the research doc says what each answer would cost.")

**Location:** commit `b0306366`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each statement against the diff and the brief; does not assess the "Confidence: high" line.

- The diff matches each sentence (paraphrased — no quote available because the statements span five files already quoted in Claims 1, 13, 15, 17 and 18).
- No `skills/*/SKILL.md` file is in the diff's file list, so the routers are unchanged. The brief's criterion 5 says the router skills are `NOT changed`.
- The costs table is at research doc lines 57-60.

**Evidence:** `docs/working/briefs/2026-12-24-loop-prompt-installed-rubric.md` (criterion 5), `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:55-62`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 2b** (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:17`): most non-loop transcripts in the count are review agents, not cycle sessions. Say so there and in "Read it so", or the later check will count reviewers as misses.
- **Claim 9** (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:71`): the test refuses a bare `skills/…` path, not "any relative" one; `./skills/…` passes.
- **Claim 16** (`test/scripts/build-loop-dispatch.bats:115`): the comment promises every skill path is the installed one, but `$DIR/skills/…` and `./skills/…` pass. Narrow the comment or tighten the check. Same cause as Claim 9.

### Unverifiable
- **Claim 10b** (`docs/working/research-2026-12-24-loop-prompt-installed-rubric.md:73`): the eight changes are not listed, so the author's run cannot be repeated. Eight of my own in the same split all failed a test.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check format that verdicts every checkable claim the diff adds or changes.
- **Answered:** all the claims you named, plus the rest of the research doc's factual claims, the `build-loop.sh` comment, the chat-synthesis text, the new test comment and the commit message. The three non-dispatch bats files passed whole (12, 9 and 15 tests).
- **Out of scope:** design rationale, the cost judgements in the router table, and whether loops will obey the text. I ran only the 3 relevant tests of `build-loop-dispatch.bats`, not the whole file or the full gate.
- **Escalate:** nothing blocking. The three wording fixes are small. For the synthesis: the installed release has no "No installed copy" section yet (Claim 14), so the prompt's reference resolves in the installed skill only after the next release.
- **State left behind:** nothing in the repo was edited. My scratch directory holds a shared clone (`FC/clone`), safe to delete. None of my test or script runs is still going.
