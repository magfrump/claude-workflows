# Research: guide examples that fail when pasted, and two missing sentences

- **Goal**: Make every example command in `guides/` that carries a trailing `# note` safe to copy and paste into an interactive zsh, by moving each note off its command line, and add the two one-sentence corrections the brief names (the git variables `si_commit_child_work` drops; the cycle picks up a brief written by hand).
- **Problem framing**: 17 fenced shell blocks in five guides end command lines in `# note`, which an interactive zsh without `interactive_comments` passes to the command as arguments, so a pasted example is refused or runs with extra words. Considered and discarded: the readers' shells are the problem and the guides should tell them to `setopt interactive_comments` (constraint S10 of `docs/constraints.md` rules out safety that depends on the reader remembering a setting, and the usage guide already tried a warning sentence instead of a fix).
- **Project state**: Moves 33 trailing notes in 17 blocks, rewords one sentence and adds three, all under `guides/` · the guides half of the roadmap Idea "cc-push refuses a `#` word, and the remaining guide notes go"; the cc-push guard stays an Idea · not blocked (cite: docs/working/briefs/2026-11-25-guides-pasted-examples.md)
- **Task status**: complete (implemented, tested and reviewed in three passes; the brief's Status line is set to done in the branch's last change)

Brief: `docs/working/briefs/2026-11-25-guides-pasted-examples.md` at 914cec89 · Branch: `docs/guides-pasted-examples` (dispatched at 914cec89) · Date: 2026-11-25

## What exists

- `guides/` holds 29 files and 70 fenced blocks. 41 of them are shell blocks a reader would paste (tagged `bash` or `sh`, or untagged blocks whose lines are `board.sh` or `harness-feedback.py` commands). [observed: scratch script over every fence, then each block read]
- 33 command lines in 17 of those blocks end in a `# note` (list under "Blocks changed"). 11 more lines match the brief's `rg -n ' # ' guides/` (44 lines at 914cec89) and are not trailing notes on a command to paste (list under "Blocks left"). No trailing note sits outside a fence or in an indented block. [observed]
- `guides/cc-isolated-usage.md:44-48` (at 914cec89) says "Copy the command, not a `# …` note after it (other blocks in these guides still carry them)". Commit a54bb3b0 (2026-10-15) added the advice when `cc-isolated` began to refuse a second workspace and any word starting with `#` (exit 2), and its review round (5a821383, same day) gave it this wording; a54bb3b0 also moved the notes in `install.sh`'s "Next steps" to a line above each command. [observed: `git show a54bb3b0`, `devcontainer-config/install.sh:625-636`]
- What an interactive zsh does with `#` when `interactive_comments` is off (its default), observed with `zsh -f -i` 5.9 reading a block on stdin:
  - a note after a command becomes arguments (`cc-isolated --list   # who has what` runs `cc-isolated` with four extra words);
  - a `#` line on its own runs a command named `#`: "command not found: #", and the next line still runs. With `setopt extendedglob` it is instead an error, "bad pattern: #", and when the block arrives as one pasted buffer (a terminal's bracketed paste) that error stops the lines after it (pty probe: `alpha one`, `# the old per-repo manifest`, `beta two` ran all three without the option and only `alpha one` with it). A trailing note is refused under that option too, but the damage differs: the line that carries it errors and is lost, and the lines after it still run (`alpha one` / `beta two   # a note` / `gamma three` ran `alpha one` and `gamma three`). So under this option the base ran every line without a note, with a step missing wherever a line had one, and the tip stops at the first `#` line;
  - but the words of that line are still parsed as shell. An apostrophe opens a quote that swallows the following lines up to the next apostrophe; backticks run the command inside them; `;` starts a new command (`# validates; exit 1 names each problem` runs `exit 1 names each problem`, which zsh's `exit` refuses with "too many arguments"; a shorter note would have closed the shell); `>` creates a file; parentheses and `?` are read as glob syntax and print an error. [observed]
- So "move the note to its own comment line" is safe only for a note whose words hold nothing zsh acts on. 12 of the 33 notes hold such a character (`'`, `` ` ``, `;`, `(`, `?`, `$`). [observed]
- `scripts/lib/si-commit.sh:88-89` builds the array `g` as `env -u GIT_INDEX_FILE -u GIT_OBJECT_DIRECTORY -u GIT_ALTERNATE_OBJECT_DIRECTORIES git --git-dir=… --work-tree=… -c core.hooksPath=/dev/null -c core.fsmonitor=false`. The helper's `add` (l. 99), `diff --cached --quiet` (l. 105) and `commit` (l. 120) run through `g`; the one earlier call, `git -C "$repo" rev-parse --path-format=absolute --git-common-dir` (l. 55), does not. The code comment: "Operator env that could redirect the index or objects is dropped too." The "Who commits" paragraph (`guides/validation-gates.md:33`) names the pinned git dir, the hooks, `core.fsmonitor` and the literal-pathspec guard, not these three variables. [observed]
- `skills/dev-cycle/SKILL.md:202-204` (the Rules): "A brief the glob prints `ok` for, or this cycle wrote, whose path no In flight line names (compared as text) gets one, whatever its state". The glob is `--check-path 'docs/working/briefs/*.md'`, and a brief's state is read from the default branch's commit (`scripts/lib/dev-cycle-read.sh`: `git ls-tree`/`git cat-file` on `MAIN_SHA`; a brief is a file named `docs/working/briefs/YYYY-MM-DD-<slug>.md`, `isbrief`, l. 226). Step 7 reads `build-loop.sh --status` for every such brief, and step 10 fills free loop slots with open briefs whose loop is absent (`--start BRIEF`). Step 8 lists the lines a brief needs. [observed]
- It happened once: effb8587 (2026-11-23, an owner session) added `docs/working/briefs/2026-11-23-board-split.md` and a roadmap Now line but no In flight line; the cycle record for 2026-11-24 (`docs/working/cycles/cycle-2026-11-24.md`, its `6.` line) says the iteration moved it to In flight, "the owner's brief, which had no In flight line", and dispatched it. No guide mentions `docs/working/briefs/` (`rg 'briefs/' guides/*.md` prints nothing). [observed]

## Invariants

- No command changes: each command's text before its note stays byte for byte, and each note's words stay (brief criterion 2). Checked by the diff script under "Tests".
- `test/guide-index-sync.bats` requires every guide to be linked from `guides/README.md`; no guide is added or renamed. `test/cross-reference-integrity.bats` requires each markdown link `[text](path)` into `workflows/`, `skills/`, `guides/` or `patterns/` to resolve; the new sentences use code spans, not links. [observed]
- `test/scripts/harness-feedback.bats:62` extracts the ```` ```markdown ```` block of `guides/harness-feedback.md` and runs the checker on it. The block this unit edits in that guide is the untagged command block at l. 24, not that one. [observed]
- `test/install-host.bats:1041,1147` and `test/sandbox-tool-map-drift.bats` read `guides/bare-host-hook-wiring.md` and `guides/sandbox-tool-map.md`, which this unit does not touch. [observed]
- Every change stays under `guides/` (the brief's `Paths:` line), plus this doc, this unit's review file and the brief's Status line.

## Prior art

- `devcontainer-config/install.sh:625-636` (a54bb3b0): "Next steps (copy the command lines only):", each command on its own line with its note on the line above. That is the shape this unit follows inside a fence: the note on a `#` line above its command.
- The guides already use `#` lines of their own in pasted blocks (`# inside the container:` in four toolchain blocks of the usage guide; `# append the entry at the end of the file, then:` in `harness-feedback.md`).
- The roadmap Idea this unit comes from names the form: "converting the guides' notes to own-line comments" (`docs/roadmap.md`, Ideas, "cc-push refuses a `#` word, and the remaining guide notes go").

## Design choice 1: where each trailing note goes (divergent design)

Prior pruning grep: no matches found for [trailing, interactive_comments, pasted, own-line, comment line, guide example] (`docs/decisions/*.md` "Pruned candidates" sections; the decision log has no row on note placement). Candidate 0 is the one adjacent prior choice, a54bb3b0's `install.sh` shape.

Candidates:

0. As `install.sh` did: the note on the line above its command (inside a fence that line is a `#` comment, so this is candidate 2).
1. Do nothing: keep the notes and the usage guide's warning sentence.
2. Every note becomes a `#` line above its command, words verbatim.
3. Every note moves into the prose around its block; blocks hold commands only.
4. Hybrid: a `#` line above the command when the note's words hold only letters, digits, spaces and `. , : / + -`; any other note moves into the prose next to its block.
5. A `#` line for every note, reworded to drop the characters zsh acts on.
6. One fence per command, each preceded by its note as a line of prose (the printed shape of `install.sh`'s "Next steps").
7. Replace the blocks with command/meaning tables, like the first table of the usage guide.
8. Keep the notes and tell readers, in each guide, to run `setopt interactive_comments`.
9. A `#` line below each command instead of above it.
10. Delete the notes.
11. Candidate 4 plus a committed test that pastes every guide block into zsh (ideal if effort and scope were free).
12. Replace each note by a no-op command line, `: 'note'`, which every shell accepts.

Health check: candidates 2, 4, 5, 9 cluster on "a comment line inside the fence"; 3, 6, 7 leave the fence; 8 moves the fix to the reader; 1 and 10 are the do-nothing and naive ends; 11 changes verification, not text. No gap added.

Constraints (hard ones with their observable):

- C1 hard (brief criterion 2): no command line in a block a reader would paste carries a trailing note. success: `rg -n '\S\s+#(\s|$)' guides/` prints only lines listed under "Blocks left".
- C2 hard (brief criterion 2): each note's words are kept and no command changes. success: the diff script under "Tests" finds each removed line's command text on an added line, unchanged, and each note word on an added line of the same file.
- C3 hard (brief Goal; the hazard observed above): a changed block pasted whole into zsh with `interactive_comments` off runs the same commands with the same arguments, and leaves the same files, as with the option on. success: the paste oracle under "Tests" prints PASS for each of the 17 blocks.
- C4 hard (dispatch rules): every change is under `guides/` or is one of this unit's own docs. success: `scripts/build-loop.sh --check` prints no refused path.
- C5 hard (repo H3): checkable in the sandbox with no network. success: the oracle and the bats suites run here.
- soft a (repo S3; the Idea's wording): follow the existing shape (`install.sh`, the guides' own `#` lines).
- soft b (brief, out of scope): no rewriting of guide prose beyond moving notes; smallest diff.
- soft c: a note stays next to the command it describes.
- soft d (repo S10): nothing depends on the reader setting an option.
- soft e (repo S5): doing nothing is valid if the motive is weak. It is not: 19 of 41 shell blocks fail the oracle at 914cec89, 17 of them through trailing notes.

| # | Candidate | C1 | C2 | C3 | C4 | C5 | a | b | c | d |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | do nothing | ✗ | ✓ | ✗ | ✓ | ✓ | ~ | ✓ | ✓ | ✗ |
| 2 (0) | every note a `#` line | ✓ | ✓ | ⚠ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 3 | every note in prose | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✗ | ✗ | ✓ |
| 4 | hybrid by characters | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ |
| 5 | reword into `#` lines | ✓ | ✗ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ✓ |
| 6 | one fence per command | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✗ | ✓ | ✓ |
| 7 | tables | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✗ | ✓ | ✓ |
| 8 | tell readers to setopt | ✗ | ✓ | ✗ | ✓ | ✓ | ✗ | ✓ | ✓ | ⚠ |
| 9 | `#` line below | ✓ | ✓ | ⚠ | ✓ | ✓ | ✗ | ✓ | ~ | ✓ |
| 10 | delete the notes | ✓ | ✗ | ✓ | ✓ | ✓ | ✗ | ✓ | ✗ | ✓ |
| 11 | hybrid plus a committed test | ✓ | ✓ | ✓ | ✗ | ✓ | ✓ | ✓ | ~ | ✓ |
| 12 | `: 'note'` lines | ✓ | ~ | ✓ | ✓ | ✓ | ✗ | ~ | ✓ | ✓ |

Survivors: 4, 3, 6.

| Approach | Effort | Risk | Hard constraints met | Key downside |
|---|---|---|---|---|
| 4 hybrid | about 1 hour, about 60 changed lines | low | 5/5 | 12 notes (13 after review) sit in prose, apart from their command; a whole-block paste still prints "command not found: #" per comment line, and under `extendedglob` stops at the first one |
| 3 all prose | about 2 hours, about 100 changed lines | medium: 33 notes become sentences, which is the prose rewriting the brief rules out | 5/5 | multi-command blocks lose the note beside each line |
| 6 one fence per command | about 2 hours, 17 blocks become about 45 | medium: sequences (register, launch, then commands inside the container) are cut apart | 5/5 | the guides get much longer and the sequences are harder to follow |

Hypotheses:

- 4: if chosen, the oracle passes all 17 changed blocks at this branch's tip and the roadmap gets no new report of a guide example refused for a note within 30 days; counter-evidence: an oracle FAIL on a changed block, or such a report.
- 3: if chosen, the oracle passes and no `#` is left in the 17 blocks; counter-evidence: a reviewer or reader who cannot tell which sentence belongs to which command in a 4-command block.
- 6: if chosen, the oracle passes; counter-evidence: a reader running the inside-the-container commands on the host because the sequence is no longer one block.

Stress tests:

- Boring alternative (on 4): is the simpler candidate 2 enough? No: the oracle's own log shows `# validates; exit 1 names each problem` running `exit 1`, and `the session's container` swallowing three commands. The character rule is what makes own-line comments safe; it is one line long.
- Invert the thesis (for 3 against 4): prose is the only form with no `#` at all, so no "command not found" line. What survives: for a note with an active character, prose is right, and 4 already sends those there. For the other 21 (20 after review), the residue is a harmless error line, which the guides' existing `#` lines (26 of them in the 41 shell blocks at 914cec89) already produce, and the usage guide's sentence tells readers to copy the command lines.
- Revealed preferences: the repo chose "note above the command" once (a54bb3b0) and the Idea asks for "own-line comments"; nothing in the guides uses one fence per command.
- Push to extreme (on 4): a note whose words pass the character rule but still act? Words starting with `=` or `~` expand in zsh; none of the 20 notes left on `#` lines has one, and the oracle checks the result, not the rule.

```
┌─ DECISION: where each trailing `# note` in the guides' pasted blocks goes ─┐
│ 3 candidates survived step-3 pruning · scored on the step-4 axes           │
└────────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                effort        risk     coverage     key downside
  ───  ──────────────────────  ────────────  ───────  ───────────  ─────────────────────────────
   4 ★ hybrid by characters    ● ~1 h        ● low    ● 5/5 hard   ◐ 12 notes in prose (mitig.)
   3    every note in prose     ◐ ~2 h        ◐ med    ● 5/5 hard   ○ notes leave their commands
   6    one fence per command   ◐ ~2 h        ◐ med    ● 5/5 hard   ○ 17 blocks become about 45

╭─ [4] hybrid by characters   ★ recommended ────────────────────────────────╮
│ effort    ~1 h (about 60 changed lines)        risk   low                 │
│ coverage  5/5 hard · 3/4 soft (c partial)                                 │
│ hypothesis  If chosen, the oracle passes all 17 changed blocks at this    │
│             branch's tip and no new report of a refused guide example     │
│             within 30 days; counter-evidence = an oracle FAIL or a report.│
│ stress-tests applied                                                      │
│   · Boring alternative → candidate 2 stays pruned (exit 1 would run)      │
│   · Invert the thesis → prose kept for the 12 notes that need it          │
│   · Push to extreme → the oracle, not the rule, is the check              │
│ key downside  12 notes sit in prose; each is put directly before or       │
│               after its block and names its command (mitigated)           │
╰───────────────────────────────────────────────────────────────────────────╯
  expand another card by naming its #

▶ recommend [4] hybrid by characters · confidence 85%
```

Decision (Path A, one option dominates): candidate 4. It is the only survivor that also meets soft a and soft b, and the brief offers exactly its two forms ("its own comment line above the command, or into the prose around the block"). See alternatives considered → next paragraph.

After review pass 1: the security critic's pty probe added a downside to candidate 4 that this section did not have when the pick was made: under `extendedglob` a whole-block paste stops at the first `#` line (see "What exists"). The pick stands. The axis of disagreement between 4 and 3 is a note beside its command against a block that pastes whole under every zsh option, and the project has a stated preference on it: the roadmap Idea asks for "own-line comments" and the brief's criterion 2 names that form first. In that configuration neither tree pastes whole, and they fail differently. The base dropped each noted line and ran the rest, so later steps ran without the earlier ones (in the security critic's final-pass probes: `cc-isolated ~/code/app` without the `--register` line before it, and `board.sh answer-file` without the line that saves the listing). The tip stops at the first `#` line: it runs fewer commands (in the reviewers' probes of `test-hermeticity.md` none, where the base ran one), and in the eight blocks the critic probed never a step without the one before it. Candidate 3 for every pasted block, old `#` lines included, is item 3 under "For the dev cycle".

Pruned candidates and why. Each entry is `[candidate]: one-line reason`; a later decision on guide examples can grep this. [1]: fails C1 and C3 (the 17 blocks fail the oracle). [2], [0]: ⚠ on C3; 12 notes hold a character zsh acts on. [5]: fails C2, the words change. [7]: the usage guide's command reference is already such a table ("A table rather than a code block with `# …` notes", l. 19-20), but turning 17 blocks into tables restructures five guides, which the brief rules out, and a sequence of commands (register, launch, then inside the container) does not fit rows. [8]: fails C1 and C3, and S10. [9]: ⚠ on C3 as [2], and unlike any existing block. [10]: fails C2. [11]: fails C4, `test/` is outside `Paths:`; kept as a note for the dev cycle below. [12]: an idiom no guide uses, and a reader would copy it. [3], [6]: survive the hard constraints, lose on soft b and c or on length.

Stress-test mitigation. How to read: *Invert the thesis* mitigation: each note that goes to prose is placed directly before or after its block and names the command it belongs to, so the "notes leave their commands" downside of prose applies to 12 notes, not 33.

Revisit triggers. Each entry is a condition that should reopen this choice: if the oracle fails on any guide block after a later edit; if a reader reports a pasted block stopping at "bad pattern: #" (zsh with `extendedglob` and without `interactive_comments`: then candidate 3, no `#` line in any pasted block, is the form that works, for the 26 older `#` lines as well as these 20); if a guide gains a 5th block whose notes all need prose (then one fence per command may read better there); if `cc-isolated` or `cc-push` stops refusing a `#` word.

The rule, as applied: a note whose words use only letters, digits, spaces and `. , : / + -` becomes a `#` line directly above its command; any other note moves, words kept, into a sentence directly before or after the block. One note that passes the rule went to prose all the same (review pass 1, C3): "or an explicit repo" is the second half of "the repo containing $PWD", which had to move, and as a `#` line under the first command it read as that command's note. So 20 notes are `#` lines and 13 are in sentences.

## Design choice 2: which guide gets the sentence on hand-written briefs (divergent design)

Prior pruning grep: no matches found for [In flight, hand-written brief, which guide].

Candidates: 1. no sentence (status quo). 2. `parallel-sessions.md`, at the end of "Writing good task prompts". 3. `convention-changes.md`, beside its `brief` row. 4. `sub-agent-briefing.md`. 5. `workflow-selection.md`. 6. `cross-project-board.md`, beside "When the cycle sees it". 7. the index, `guides/README.md`. 8. a new guide, `guides/build-briefs.md` (ideal if effort were free). 9. `harness-feedback.md`. 10. every guide that mentions the dev cycle. 11. `cc-isolated-usage.md`. Health check: the candidates differ on who reads the guide and when, which is the one dimension the choice has; 1, 8 and 10 cover do-nothing, ideal and naive.

Constraints: D1 hard (brief criterion 5): one or two sentences, in one guide. success: `rg -n 'docs/working/briefs/' guides/` prints one line. D2 hard (brief criterion 5): the claim matches the dev-cycle skill. success: the fact-check in the review finds it accurate against `skills/dev-cycle/SKILL.md` l. 202-204 and step 10. Soft: D3, something an owner or an owner session already reads points at the guide when work is handed to another session. D4 (repo S3), said once. D5, the sentence fits a section the guide already has. D6 (repo S2), nothing added to always-loaded context.

| # | Candidate | D1 | D2 | D3 | D4 | D5 | D6 |
|---|---|---|---|---|---|---|---|
| 1 | no sentence | ✗ | ✓ | ✗ | ✓ | ✓ | ✓ |
| 2 | parallel-sessions.md | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 3 | convention-changes.md | ✓ | ✓ | ✗ | ✓ | ~ | ✓ |
| 4 | sub-agent-briefing.md | ✓ | ✓ | ✓ | ✓ | ~ | ✓ |
| 5 | workflow-selection.md | ✓ | ✓ | ~ | ✓ | ✗ | ✓ |
| 6 | cross-project-board.md | ✓ | ✓ | ✗ | ✓ | ✗ | ✓ |
| 7 | guides/README.md | ✓ | ✓ | ~ | ✓ | ✗ | ✓ |
| 8 | a new guide | ✗ | ✓ | ✗ | ✓ | ✓ | ✓ |
| 9 | harness-feedback.md | ✓ | ✓ | ✗ | ✓ | ✗ | ✓ |
| 10 | every guide naming the cycle | ✗ | ✓ | ✓ | ⚠ | ✗ | ✓ |
| 11 | cc-isolated-usage.md | ✓ | ✓ | ✗ | ✓ | ✗ | ✓ |

Survivors: 2, 4, 3.

| Approach | Effort | Risk | Hard constraints met | Key downside |
|---|---|---|---|---|
| 2 parallel-sessions.md | 2 lines | low | 2/2 | the guide calls itself human-facing; a session reaches it through the pointers below |
| 4 sub-agent-briefing.md | 2 lines | low | 2/2 | its subject is a prompt for a sub-agent inside one session; nothing in it is about branches, the roadmap or the cycle |
| 3 convention-changes.md | 2 lines | low | 2/2 | its reader is changing the shape of a brief, not writing one |

Hypotheses: 2: if chosen, the next owner-written brief lands without an In flight edit by the owner session, or with one made knowingly, by 2026-12-31; counter-evidence: an owner session reports it found no guidance and edited In flight to be safe. 4 and 3: the same outcome; counter-evidence: the same report, more likely because the sentence would sit among advice on another subject.

Stress tests: Revealed preferences: the always-loaded global instructions point at one guide for handing work to other sessions, `guides/parallel-sessions.md` (`global-instructions/CLAUDE.md:9`), and so does `workflows/parallel-worktrees.md:11`. The same workflow points at `sub-agent-briefing.md` (l. 34) for the prompt of a sub-agent it dispatches, which is why that guide meets D3 too; what separates the two is D5: `parallel-sessions.md` is about work handed to a session with its own worktree, branch and merge, as a build loop is, and has a section on writing that task down, while `sub-agent-briefing.md` is about the five parts of a prompt for a research or review sub-agent. `convention-changes.md` is reached from the skill's migration step and the migration registry's header (`skills/dev-cycle/SKILL.md:486`, `scripts/lib/migrations.sh:13`). Invert the thesis (for 4): a session that greps `guides/` for "brief" finds `sub-agent-briefing.md` first; true, and the new sentence makes `rg briefs/ guides/` find `parallel-sessions.md` too. Boring alternative: none simpler than two lines in an existing section.

```
┌─ DECISION: which guide says the cycle picks up a brief written by hand ─────┐
│ 3 candidates survived step-3 pruning · scored on the step-4 axes            │
└─────────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                  effort       risk     coverage     key downside
  ───  ────────────────────────  ───────────  ───────  ───────────  ──────────────────────────────
   2 ★ parallel-sessions.md      ● 2 lines    ● low    ● 2/2 hard   ◐ called human-facing (mitig.)
   4    sub-agent-briefing.md     ● 2 lines    ● low    ● 2/2 hard   ○ about sub-agent prompts
   3    convention-changes.md     ● 2 lines    ● low    ● 2/2 hard   ○ wrong reader

╭─ [2] parallel-sessions.md   ★ recommended ────────────────────────────────╮
│ effort    2 lines                              risk   low                 │
│ coverage  2/2 hard · 4/4 soft ([4]: 3/4, partial on D5)                   │
│ hypothesis  If chosen, the next owner-written brief lands with no In      │
│             flight edit made out of doubt by 2026-12-31; counter-evidence │
│             = an owner session reports it found no guidance.              │
│ stress-tests applied                                                      │
│   · Revealed preferences → the two pointers both lead here                │
│   · Invert the thesis → a grep for briefs/ now finds this guide too       │
│ key downside  the guide calls itself human-facing; the owner is that      │
│               human, and a session follows the same pointers (mitigated)  │
╰───────────────────────────────────────────────────────────────────────────╯
  expand another card by naming its #

▶ recommend [2] parallel-sessions.md · confidence 80% · runner-up [4], axis = whose hand-off the guide is about
```

Decision (Path A): `guides/parallel-sessions.md`, at the end of "Writing good task prompts". One-line reason: it is the guide the always-loaded instructions and the parallel-worktrees workflow point at for handing independent work to another session, and a build brief is that section's task prompt kept as a file. The project states no preference between the two closest guides; the tiebreaker was topic fit (D5). Pruned: [1], [8], [10] fail D1; [5], [6], [7], [9], [11] have no section the sentence fits; [3] survives and loses on D3; [4] survives and loses on D5. Revisit triggers: if a guide for the dev cycle or for build briefs is written, the sentence moves there; if `parallel-sessions.md` is retired.

## Other choices (fewer than three viable options)

- The usage guide's sentence (brief criterion 3): reword, not remove, because the blocks now carry `#` lines above commands and the reader should know not to paste those either. Options were remove the parenthesis or reword it.
- The sentence for "Who commits" names the three calls that run with the variables dropped (the add, the staged-changes check, the commit), since the helper's first `rev-parse` does not; saying "its git calls" would be slightly wrong.
- `guides/skill-trigger-guide.md:190` (`: # exists`) is left: see "Blocks left".
- The two blocks whose existing own-line comments fail the oracle are reported, not changed: see "For the dev cycle".
- No separate plan or checkpoint doc: the plan is the section below, as the last two build-loop units did.

## Blocks changed

`c` = the note becomes a `#` line above its command; `p` = the note moves into a sentence beside the block. Line numbers are 914cec89's.

| Block | Notes | Form |
|---|---|---|
| `cc-isolated-usage.md:242` (`cc-push`) | 4 | 1 c ("first time: names the real remote"), 3 p (`'`, `(`) |
| `cc-isolated-usage.md:640` (uv) | 2 | 2 p (`'`, `` ` ``) |
| `cc-isolated-usage.md:660` (android) | 1 | c |
| `cc-isolated-usage.md:688` (rust) | 2 | 1 c, 1 p (`(`) |
| `cc-isolated-usage.md:722` (dotnet) | 1 | c |
| `cc-isolated-usage.md:762` (lean) | 1 | p (`'`, `(`) |
| `cc-isolated-usage.md:890` (paper queue) | 2 | 2 c |
| `cross-project-board.md:111` (`answer-file`) | 1 | c |
| `devcontainer-setup.md:46` (starting a session) | 2 | 2 p (`$`; "or an explicit repo" passes the rule and follows its partner, see below) |
| `devcontainer-setup.md:78` (egress profiles) | 3 | 3 c |
| `devcontainer-setup.md:113` (register python) | 1 | c |
| `devcontainer-setup.md:120` (uv) | 2 | 2 p (`'`, `` ` ``) |
| `devcontainer-setup.md:152` (android) | 1 | c |
| `devcontainer-setup.md:173` (dotnet) | 1 | c |
| `devcontainer-setup.md:354` (legacy cleanup) | 1 | c |
| `harness-feedback.md:24` (how to file) | 3 | 2 c, 1 p (`;`) |
| `test-hermeticity.md:128` (running it) | 5 | 4 c, 1 p (`?`) |
| Total: 17 blocks | 33 | 20 c, 13 p |

## Blocks left

The 11 lines that match `rg -n ' # ' guides/` and stay, because the block is not a command to paste, or the `#` cannot change what runs:

| Line | What it is | Why left |
|---|---|---|
| `cross-project-board.md:12` | the registry file's contents | a file excerpt; the `#` line is that file's own comment syntax |
| `skill-creation.md:15` | YAML frontmatter (`requires:  # optional …`) | a file excerpt; a YAML comment |
| `skill-format-audit.md:76-79`, `137-139` | directory trees | listings, not commands |
| `skill-trigger-guide.md:190` | `: # exists`, the empty branch of an `if` in a script | `:` ignores its arguments, so the line does the same whether or not the shell reads `# exists` as a comment; a `#` line of its own there would run a command named `#` once per skill. The oracle passes the block. |
| `parallel-sessions.md:75` (l. 73 at 914cec89) | `# resolve any conflicts`, a comment line of its own in a fence indented under a list item | not a trailing note; it matches the search only through its indentation. The oracle passes the block. |

## Plan

Approach: apply the rule of design choice 1 block by block, reword the usage guide's sentence, then add the two sentences, each guide in its own commit; verify with the paste oracle (a scratch script, since `test/` is outside `Paths:`), the diff script and the suites that read guides.

Steps (each one commit, `docs(guides):` prefix):

1. `guides/cc-isolated-usage.md`: the 7 blocks, and the sentence at l. 44-48 (criterion 3). About 30 lines.
2. `guides/devcontainer-setup.md`: the 7 blocks. About 25 lines.
3. `guides/cross-project-board.md`, `guides/harness-feedback.md`, `guides/test-hermeticity.md`: one block each. About 15 lines.
4. `guides/validation-gates.md`: one sentence in "Who commits" (criterion 4).
5. `guides/parallel-sessions.md`: the sentence on hand-written briefs (criterion 5).
6. Tests; record them here.
7. pr-prep's Step 0 advisory and review-fix loop; then the brief's Status line to done.

Implementation order: `[1, 2, 3, 4, 5] → 6 → 7` (the five edits touch different files).

Estimated context cost: Research ~60k, Implementation ~25k, Review ~40k.
Actual context cost (post-implementation): Research ~110k, Implementation ~40k, Review ~250k in this session, plus about 1.7M in the ten reviewer agents (the review estimate did not count them).

Test specification (the `test-strategy` skill was not run: the change is prose and example blocks under `guides/`, no code path changes, and `test/` is outside this brief's `Paths:`, so no test file can be added; manual specification follows):

| Test case | Expected | Level |
|---|---|---|
| Paste oracle over `guides/` (41 shell blocks) | PASS for the 17 changed blocks; the only FAILs are the 2 blocks under "For the dev cycle", as before | behaviour, real zsh, lines on stdin |
| Diff script, 914cec89..tip | 33 notes: each command text unchanged on an added line, each note word on an added line of the same file | data check |
| `rg -n ' # ' guides/` | only the 11 lines under "Blocks left" | search (criterion 6) |
| `rg -n '\S\s+#(\s|$)' guides/` | 10 of those lines (all but the indented comment line), and nothing else | search, stricter: a `#` after other text on the line |
| `scripts/run-tests.sh` on the 12 suites `rg -l 'guides/' test/` lists | all ok | suite |
| `scripts/hermeticity-lint --root .` | exit 0 | lint |

Failure modes considered: (1) a command is altered while its note moves: the diff script. (2) a new `#` line holds a character zsh acts on: the oracle, which runs the block rather than trusting the rule. (3) a new sentence states something the code does not do: the review's fact-check against `scripts/lib/si-commit.sh` and `skills/dev-cycle/SKILL.md`. (4) an edit breaks a suite that reads a guide: the 12 suites. `/pre-mortem`: not triggered (prose under `guides/`, no trust boundary, no enforcement file: `hooks/live-verify-gate.sh` names no guide as one). `/architecture-review`: not triggered (one directory, no structure change).

Risks: the oracle is a scratch script, so nothing stops a later edit from adding a trailing note again (see "For the dev cycle"). The sentence on briefs describes the dev-cycle skill's rules; if step 8 or the Rules change, it can go stale.

Rollback: `git revert` of this branch's merge commit on main restores the 33 trailing notes and removes the three sentences. Guides reach other repos through `install.sh` at the next release, so a revert before that release undoes everything, and after it the next release carries the revert. Nothing else to undo: no code, schema or state changes.

## Tests

All re-run in the worktree at 42499847 (plan steps 1-5 and the fixes of review passes 1 and 2), 2026-11-25.

- `scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the suites ran through `scripts/run-tests.sh`, plus the hermeticity lint (brief criterion 6).
- The stated search (criterion 6): `rg -n ' # ' guides/` prints 11 lines, the 11 under "Blocks left" (44 lines at 914cec89). The stricter `rg -n '\S\s+#(\s|$)' guides/` prints 10 of them (all but `parallel-sessions.md:75`) and nothing else.
- Paste oracle (the appendix's copy, extracted from this doc), `python3 oracle.py guides`:

  | Tree | Shell blocks | PASS | FAIL |
  |---|---|---|---|
  | 914cec89 | 41 | 22 | 19: the 17 blocks under "Blocks changed", plus `bare-host-hook-wiring.md:138` and `claude-config-security-checkup.md:60` |
  | 42499847 | 41 | 39 | 2: `bare-host-hook-wiring.md:138` and `claude-config-security-checkup.md:60`, untouched (see "For the dev cycle") |

  What the 914cec89 run logged for three of the blocks, with `interactive_comments` off: `harness-feedback.md:24` ran `harness-feedback.py check # validates` and then `exit 1 names each problem` (the oracle logs `exit` instead of running it; zsh's own `exit` refuses those four arguments); `cc-isolated-usage.md:242` ran `docker stop` with the next three lines swallowed into one quoted argument (the apostrophes of "session's" and "HEAD's"), so no `cc-push` ran; `devcontainer-setup.md:46` ran `cc-isolated # the repo containing <cwd>`; `devcontainer-setup.md:354` ran `rm -f <manifest> # the old per-repo manifest`, so `rm` was also handed the names `the`, `old`, `per-repo` and `manifest`. A fact-check replicate saw the first copy of the oracle, which compared the two logs in order, report a 20th FAIL in one of five base runs, on `cc-isolated-usage.md:838`: its `curl … | jq …` pipeline logs both members at once, so their order can differ between runs. The appendix's copy compares the logs sorted; six base runs of it each gave 19.
- What the oracle does not cover: it feeds lines on stdin, and a terminal pastes a block as one buffer. A pty probe (a scratch script: `zsh -f -i` on a pty, `interactive_comments` off, three lines sent as one bracketed paste, commands logged by `command_not_found_handler`) ran all three lines of `alpha one` / `# the old per-repo manifest` / `beta two` by default, and only `alpha one` with `setopt extendedglob` ("bad pattern: #"). The same probe with a trailing note instead of the `#` line: only that line is lost. `setopt correct` offers no spelling prompt for `#` (security critic, final pass, with one-letter commands on `PATH`), and neither does `correctall` (the re-review's probe). Not tested: a reader's own alias or function named `#` or global alias on a note's word, and `kshglob`/`shglob`.
- Diff check (a scratch script: for each line 914cec89 has and the tip lacks that ends in a `# note`, the command text must be a line of the new file and each word of the note must be on an added line of the same file): `33 notes moved: 20 to a # line above, 13 to prose; 0 problems`. The other removed lines are the five lines of the usage guide's reworded sentence, the two lines after it in that paragraph (re-wrapped) and the one long line of the "Who commits" paragraph, which came back with the sentence inserted (33 + 5 + 2 + 1 = 41). `git diff --shortstat 914cec89 151ea644 -- guides/`: 7 files, 85 insertions, 41 deletions (the body of 151ea644 says 82 and 39; that was a miscount). At 42499847: 86 insertions, 41 deletions.
- `scripts/run-tests.sh --all --jobs 3` on the 12 suites `rg -l 'guides/' test/` lists (`test/cc-isolated-functions.bats`, `cross-reference-integrity.bats`, `fixture-hermeticity.bats`, `guide-index-sync.bats`, `init-firewall-rules.bats`, `install-host.bats`, `sandbox-tool-map-drift.bats`, `scripts/board.bats`, `scripts/dev-cycle.bats`, `scripts/harness-feedback.bats`, `skills/frontmatter-fields.bats`, `skills/subagent-context-delivery.bats`): exit 0, 664 `ok`, 0 `not ok`, at a6a21185, at 151ea644 and at 42499847.
- `scripts/hermeticity-lint --root .`: exit 0, at all three commits.
- `scripts/build-loop.sh --check docs/working/briefs/2026-11-25-guides-pasted-examples.md` from this branch at a6a21185 (advisory): the expected refusal for the checkout, then 8 path lines (this doc and 7 guides) and no gap line.
- `rg -n 'docs/working/briefs/' guides/`: one line, `parallel-sessions.md:49` (constraint D1).

## Review

Rubric: `docs/reviews/code-review-rubric-2026-11-25-guides-pasted-examples.md`. Reviewers return their reports as messages on a build-loop branch (their files would be reviews that are not this unit's own), so the rubric is the record.

- Pass 1 (loop pass, whole branch at f706a75f): one fact-check agent, then the security and api-consistency critics; the performance critic was skipped (prose and example blocks only). No red. The fact-check found 1 Incorrect and 6 Mostly accurate statements in this doc and 2 Mostly accurate sentences in the guides; the critics found 2 Inconsistent, 1 Low, 3 Minor and 6 Informational points. Fixed in 151ea644 (guides) and the commit after it (this doc): the brief sentence now names the `Branch:` line and the slug's characters; "from inside it" names the checkout on the host; the usage guide's sentence says "a `cc-isolated` line that carries a note" and "tries to run"; the uv and starting-a-session sentences name their commands. The security critic's pty finding (`extendedglob`) is recorded under "What exists" and "Tests".
- Pass 2 (full pass, whole branch at 1f5232a1): three fact-check replicates on identical briefs, the security and api-consistency critics, and a check of five claims the critics submitted (all five Verified by execution). No red. Merged, the fact-check found 3 Incorrect (two statements in this doc: what the base did under `extendedglob`, and the removed-line census; and the line counts in the body of 151ea644, which no commit can edit), 3 Mostly accurate (the brief sentence's dispatch conditions, `--help` before a note, a shortened quote of `si-commit.sh:55`) and 1 Unverifiable (the rubric this section cites, not yet committed). The critics found 1 Minor and 6 Informational points. Fixed in 42499847 (guides) and the commit after it (this doc and the rubric).
- Pass 3 (the pass 2 fixes only, 1f5232a1..82bf1144): one fact-check agent, 24 claims. It marked all eight pass 2 findings it was given resolved, and found nothing Incorrect, one Mostly accurate statement in this doc (what bash does with `[OUT]`, fixed in the commit after 82bf1144) and three Unverifiable ones (a replicate's observation of the oracle's order race, which eight in-order runs of its own did not reproduce, and the suite counts it was told it could take on record). The loop ends here, at its cap of three passes: that last one-clause fix was read by the fix-drift check only, and no second full three-replicate pass ran after the pass 2 fixes.

## For the dev cycle

Six things this unit found and did not do. None needs the owner.

1. Two blocks still fail a whole-block paste into zsh with `interactive_comments` off, through comment lines of their own that were there before, not trailing notes, so criterion 2 does not cover them and rewriting them is outside this brief. The same character rule would fix both (a guides-only unit); the security-checkup block first, since a reader who pastes it line by line sees one audit run and may take the sweep for done.
   - `guides/bare-host-hook-wiring.md:138` ("4. Verify"): `#   echo canary > ~/.claude/hooks/CANARY-delete-me.txt` creates or empties that file (the `>` is live); `# … -> permissionDecision "ask":` creates a file named `permissionDecision` in the current directory; and the apostrophe in "doesn't flag itself" swallows the `T=` line and the start of the next `printf`, so the config-audit check and the `rm` after it never run.
   - `guides/claude-config-security-checkup.md:60`: the apostrophe in "`~/.claude`'s backing store" swallows the second and third audit commands; only the first runs. (Pasted as one buffer, zsh stops at a `quote>` prompt and runs nothing.)
2. Nothing stops a later edit from adding a trailing note or an unsafe `#` line: the oracle is a scratch script because `test/` is outside this brief's `Paths:`. A committed check could be the oracle itself as a bats case (it needs only zsh and python3, and runs no external command; it would be stronger if it also compared what builtins print and what files hold, and had a one-buffer case with `extendedglob`), or a cheaper text rule: in a `bash` or `sh` fence under `guides/`, no `#` after other text on a line, and no `#` line holding a character outside letters, digits, spaces and `. , : / + -`. The oracle is in the appendix.
3. Under `extendedglob` without `interactive_comments`, a whole-block paste stops at the first `#` line ("bad pattern: #"), for the 20 lines this unit made and the 26 that were there. The base did not paste whole there either: it dropped each noted line and ran the rest, so later steps ran without earlier ones, and stopping at the first `#` line is the safer of the two failures. It still runs fewer commands than the base did, and the only form that pastes whole under every zsh option is a block with no `#` line at all (design choice 1, candidate 3). That would be its own unit over every pasted block.
4. `guides/devcontainer-setup.md` (android and dotnet blocks): `# inside: ./gradlew assembleDebug` and `# inside: dotnet test …` give the in-container command only as a comment, while the usage guide gives `# inside the container:` and then the command on its own line. With the usage guide now saying not to copy `#` lines, the setup guide's form hides the one command the reader wants there (api-consistency critic, Informational; older than this branch). The setup guide also has no copy rule of its own: the usage guide's sentence used to speak for "these guides" and now speaks for itself.
5. `cc-push --help` prints its header (`devcontainer-config/cc-push.sh:7-10`), whose four examples still end in `# note`, one with an apostrophe. It belongs with the other half of the roadmap Idea, cc-push's own refusal of a `#` word (a host tool; out of scope here).

6. Three blocks read as a sequence but are not one to paste whole, in any shell (security critic and the submitted-claims check, final pass; all older than this branch, except that the first now behaves in default zsh as it always did in bash). `guides/cc-isolated-usage.md` (the `cc-push` block): the three `cc-push` lines are alternatives, and a whole paste runs them one after another; each prints a preview and asks `Push these? [y/N]` before it pushes (`devcontainer-config/cc-push.sh:570-575`, read by the critic, not run), so nothing is pushed unasked. `guides/cross-project-board.md` (`answer-file`): a whole paste runs the real `answer-file` straight after saving the listing, skipping the edit the first line asks for. `guides/cross-project-board.md:60`: `board.sh html [OUT]` shows an optional argument in brackets, which bash passes on as the word `[OUT]` (unless the current directory holds a file named `O`, `U` or `T`, which the pattern then matches) and zsh refuses as a pattern with no match.

## Gotchas

- Failure-pattern grep: FP-025, FP-030, FP-091, FP-178, FP-179, FP-190 (see Prior failures section)
- A `#` line of its own is not inert in an interactive zsh: see "What exists". The brief's own wording ("move a trailing `# note` to its own comment line above the command") is safe only under the character rule.
- `zsh -f -i` reading stdin is interactive enough to show the behaviour (prompts go to stderr); a non-interactive `zsh -c` always honours comments and shows nothing.
- The scratch scripts' `rg`-style search `\S\s+#\s` does not match a backticked `` `# …` `` in prose, which is what keeps the usage guide's sentence out of the results.

## Appendix: the paste oracle

The scratch script behind the "Paste oracle" rows. It runs no external command: `PATH` is `/nonexistent`, so every command name reaches zsh's `command_not_found_handler`, which logs the arguments, and commands given by path are stub files that log theirs. Shell builtins (`printf`, `echo`, assignments, redirections) do run, inside the run's temp dirs. A PASS means the two runs logged the same commands with the same arguments, in any order (every command but a builtin is logged, and `cd` and `exit`, which are replaced by logging functions), and left files of the same names; it does not compare what a builtin printed or what a file holds. It feeds the block to zsh line by line on stdin, which is not how a terminal delivers a paste (one buffer): see the `extendedglob` case under "What exists". Run it as `python3 oracle.py guides` (add `-v` for zsh's error lines).

```python
#!/usr/bin/env python3
"""Paste oracle for guides/*.md shell blocks (scratch probe, not committed).

For each shell block, paste it whole into an interactive zsh twice: once with
interactive_comments off (zsh's default for an interactive shell) and once with
it on (how bash, and a zsh with the option, read the block). No external command
runs: PATH is /nonexistent, every command name reaches command_not_found_handler,
which logs its argv; path commands (./x, ~/x, scripts/x) are stub files that
log theirs. Builtins and redirections do run, inside the temp dirs. A block passes when both runs log the same commands with the same arguments,
in any order (ignoring the '#' pseudo-command the first run logs for a comment
line), and leave files of the same names behind; builtin output and file
contents are not compared.

Usage: oracle.py GUIDES_DIR   (run from anywhere; makes its own temp dir)
"""
import os, re, shutil, subprocess, sys, tempfile

GUIDES = os.path.abspath(sys.argv[1])
# Untagged fences that hold commands to paste (file, line of the opening fence
# is not stable across edits, so match on the first body line instead).
UNTAGGED_CMD_FIRST = (
    '~/.claude/scripts/board.sh',
    '~/.claude/scripts/harness-feedback.py',
    'scripts/harness-feedback.py',
    '# save the listing',
    '# creates docs/harness-feedback.md',
)
SHELL_LANGS = {'bash', 'sh', 'zsh', 'shell', 'console'}

PREAMBLE = r'''
PATH=/nonexistent
command_not_found_handler() { local a; local s="CMD $1"; shift; for a in "$@"; do s+=" [$a]"; done; print -r -- "$s" >> "$ORACLE_LOG"; return 0 }
cd() { local a; local s="CMD cd"; for a in "$@"; do s+=" [$a]"; done; print -r -- "$s" >> "$ORACLE_LOG"; return 0 }
exit() { local a; local s="CMD exit"; for a in "$@"; do s+=" [$a]"; done; print -r -- "$s" >> "$ORACLE_LOG"; return 0 }
'''
STUB = '#!/bin/sh\ns="CMD $0"\nfor a in "$@"; do s="$s [$a]"; done\nprintf \'%s\\n\' "$s" >> "$ORACLE_LOG"\n'


def blocks(path):
    out = []; infence = False; lang = ''; start = 0; body = []
    for i, line in enumerate(open(path, encoding='utf-8'), 1):
        s = line.rstrip('\n')
        m = re.match(r'^(\s*)(```+|~~~+)(.*)$', s)
        if m:
            if not infence:
                infence = True; lang = m.group(3).strip(); start = i; body = []; indent = len(m.group(1))
            else:
                infence = False
                out.append((start, lang, [b[indent:] if b[:indent].strip() == '' else b for b in body]))
            continue
        if infence:
            body.append(s)
    return out


def is_shell(lang, body):
    if lang in SHELL_LANGS:
        return True
    if lang == '' and body:
        return any(body[0].startswith(p) for p in UNTAGGED_CMD_FIRST)
    return False


def run(body, comments_on, root):
    home = os.path.join(root, 'home'); cwd = os.path.join(root, 'cwd'); tmp = os.path.join(root, 'tmp')
    for d in (home, cwd, tmp):
        os.makedirs(d)
    log = os.path.join(root, 'log'); open(log, 'w').close()
    text = '\n'.join(body)
    # A <placeholder> is a redirect to zsh ("docker stop <container>" is a parse
    # error in either mode); stand a plain word in for it, as a reader would.
    text = re.sub(r'<([A-Za-z0-9_-]+)>', r'\1-placeholder', text)
    # Stubs for path commands.
    toks = set(re.findall(r'(?:(?<=\s)|^)((?:~/|\./|\.venv/|scripts/)[A-Za-z0-9_./-]+)', text, re.M))
    for tok in sorted(toks, key=len, reverse=True):  # deepest first, so a parent is a directory
        p = os.path.normpath(os.path.join(home, tok[2:]) if tok.startswith('~/') else os.path.join(cwd, tok))
        if os.path.isdir(p):
            continue
        os.makedirs(os.path.dirname(p), exist_ok=True)
        if not os.path.exists(p):
            with open(p, 'w') as f:
                f.write(STUB)
            os.chmod(p, 0o755)
    before = set()
    for base in (home, cwd, tmp):
        for dp, dn, fn in os.walk(base):
            for f in fn + dn:
                before.add(os.path.join(dp, f))
    opt = 'setopt interactivecomments' if comments_on else 'unsetopt interactivecomments'
    script = PREAMBLE + opt + '\n' + text + '\n'
    env = {'HOME': home, 'TMPDIR': tmp, 'ORACLE_LOG': log, 'PATH': '/nonexistent', 'TERM': 'dumb', 'LC_ALL': 'C.UTF-8'}
    try:
        r = subprocess.run(['/usr/bin/zsh', '-f', '-i'], input=script.encode(), cwd=cwd, env=env,
                           stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=30)
        err = r.stderr.decode(errors='replace')
    except subprocess.TimeoutExpired:
        err = 'TIMEOUT'
    after = set()
    for base in (home, cwd, tmp):
        for dp, dn, fn in os.walk(base):
            for f in fn + dn:
                after.add(os.path.join(dp, f))
    new = sorted(os.path.relpath(p, root) for p in after - before)
    cmds = [l.replace(root, 'ROOT') for l in open(log, encoding='utf-8', errors='replace').read().splitlines()]
    errs = [re.sub(r'^.*?zsh: ', 'zsh: ', l) for l in err.replace(root, 'ROOT').splitlines() if 'zsh: ' in l or 'quote>' in l or l == 'TIMEOUT']
    return cmds, new, errs


def main():
    fails = 0; total = 0
    for name in sorted(os.listdir(GUIDES)):
        if not name.endswith('.md'):
            continue
        for start, lang, body in blocks(os.path.join(GUIDES, name)):
            if not is_shell(lang, body):
                continue
            if any(re.match(r'^\s*/', b) for b in body):
                print(f'SKIP guides/{name}:{start} (a line starts with an absolute path)'); continue
            total += 1
            res = []
            for on in (False, True):
                root = tempfile.mkdtemp(prefix='oracle.')
                try:
                    res.append(run(body, on, root))
                finally:
                    shutil.rmtree(root, ignore_errors=True)
            (c0, f0, e0), (c1, f1, e1) = res
            hash_lines = [c for c in c0 if c == 'CMD #' or c.startswith('CMD # ')]
            c0n = [c for c in c0 if not (c == 'CMD #' or c.startswith('CMD # '))]
            # Compared as sorted lists: the members of a pipeline log concurrently,
            # so their order in the log can differ between two runs of one block.
            ok = sorted(c0n) == sorted(c1) and f0 == f1
            trailing = sum(1 for c in c0n if ' [#]' in c)
            print(f'{"PASS" if ok else "FAIL"} guides/{name}:{start} [{lang or "-"}] commands={len(c1)} hash-lines={len(hash_lines)}'
                  + (f' errors-off={len(e0)}' if e0 else ''))
            if not ok:
                fails += 1
                for c in c1:
                    if c not in c0n: print(f'    comments on only:  {c}')
                for c in c0n:
                    if c not in c1: print(f'    comments off only: {c}')
                if f0 != f1: print(f'    files off={f0} on={f1}')
            if '-v' in sys.argv:
                for e in e0: print(f'    stderr(off): {e}')
    print(f'{total} shell blocks, {fails} fail')
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())
```

## Prior failures

The grep was `grep -inE 'paste|zsh|interactive.comments|hash-word|trailing-note|comment|cc-isolated-usage|devcontainer-setup|validation-gates|guides/|launcher-takes|usage-error|last-word|as-the-workspace|note' docs/failure-patterns.md`. It matched on the words "paste", "comment" and "note"; no entry is about a guide example or a trailing note.

- FP-179 (2026-11-10, a one-line host paste broken into lines printed its refusal and then ran the installer): the one entry that bears. In a pasted block a line that fails does not stop the lines after it, so a block must be right line by line. That is why the oracle compares every command a whole-block paste runs, and why a `#` line that swallows or adds a command counts as a failure even when its own error looks harmless.
- FP-178 (the release paste pinned a commit the cycle's own land moved past): another paste for the owner, a different fault. Nothing to carry over.
- FP-025 (a `#` inside a shell parameter expansion read as a comment) and FP-030 (help output spliced in internal comments): parsers that misread `#`. They are a reminder that the scratch search here reads `#` by pattern too, so each hit was read in its block.
- FP-091 (a stale pricing note) and FP-190 (a helper's failure swallowed inside a command substitution, under a comment that claimed otherwise): matched on "note" and "comment" only.

## Files read

Last verified: 2026-11-25
docs/working/briefs/2026-11-25-guides-pasted-examples.md
docs/working/research-2026-11-25-roadmap-ideas-audit.md
docs/working/research-2026-11-25-restamp-test-strategy-reports.md
docs/working/cycles/cycle-2026-11-24.md
docs/working/idea-log.md
docs/roadmap.md
docs/constraints.md
docs/failure-patterns.md
docs/decisions/
guides/
scripts/lib/si-commit.sh
scripts/lib/dev-cycle-read.sh
scripts/build-loop.sh
skills/dev-cycle/SKILL.md
devcontainer-config/install.sh
devcontainer-config/cc-isolated.sh
test/cross-reference-integrity.bats
test/guide-index-sync.bats
test/scripts/harness-feedback.bats
test/install-host.bats
test/cc-isolated-functions.bats
hooks/live-verify-gate.sh
global-instructions/CLAUDE.md
workflows/research-plan-implement.md
workflows/divergent-design.md
workflows/pr-prep.md
workflows/parallel-worktrees.md
