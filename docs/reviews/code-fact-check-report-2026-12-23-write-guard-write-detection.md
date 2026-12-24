# Code Fact-Check Report

**Commit:** aee9f856
**Replication:** k=3
**Repository:** claude-workflows, worktree wt-2026-12-23-write-guard-write-detection
**Scope:** `docs/working/research-2026-12-23-write-guard-write-detection.md` at HEAD (`git diff main...HEAD`)
**Checked:** 2026-12-23
**Total claims checked:** 31
**Summary:** 24 verified, 4 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

Merged from the three replicate reports beside this file (`-r1-`, `-r2-`, `-r3-`), most severe verdict first. Log names in a claim are those of the replicate it came from. Claim numbers inside a claim's text are its replicate's own.

---

## Claim 1: "would have made 55 more commands match a rule in 30 days, and stopped 32 of them (31 by the hard rules, 1 in a marked session). Three of the 55 wrote a file the guard protects ... None of the 31 wrote a file the hard rules are for."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:10-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a replay of all 68,255 calls and the study's target resolver; does not establish the targets of the 2 of the 55 that could not be resolved.

paraphrased — no quote available because the evidence is a count over private records: 31 hard (4 main, 27 subagent), 24 soft (3, 21), 1 of the soft in a marked session. Three have a protected target, all in unmarked sessions; the one among the 31 is an instruction file in a checkout, which is soft.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** RUN/q1.txt, RUN/rules.txt

---

## Claim 2: "Together they alone cause 98 of the 678 matches, 53 of which really fire. None of the 98 wrote a protected file, as far as the measurement can see"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:12`, `docs/working/research-2026-12-23-write-guard-write-detection.md:59-68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pick against the guard on every recorded call, and each narrowing alone; does not establish what scripts run by path wrote (5 of the 98 run a script or a test suite, a limit the Method section states).

paraphrased — no quote available because the evidence is a count over private records. The replay frees 98 calls: 51 hard and 47 soft. 53 fire: 49 hard from subagents, 2 hard from the main thread, 2 soft in a marked session. 50 of the 53 are refusals on record. All 98 have no protected and no unresolved target, 6 hold a script on standard input, and no command is newly stopped. The single rows are 35 (13 fire), 44 (30) and 18 (9), as in the table. "About 53 a month" and "40 more" for N and G (53 less 13) follow.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** RUN/eq.txt, RUN/narrow2.txt, RUN/last.txt

---

## Claim 3: "the misread words can never be the command, or a redirect to a protected name"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:12` (also `:125`, `:171`)
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `>=` half in bash and zsh on dummy files; the command-word half held on every form tried; does not cover shells other than these two.
**Legibility-target:** for-author
**Severity:** Low

The absolute has one exception. The pick frees a `>` followed by `=` and a digit whatever comes next, so `echo x >=2/CLAUDE.md` goes from a soft stop to no opinion (RUN/lost.txt). In bash, with a folder named `=2` present, the same redirect on a dummy name exits 0 and writes `=2/NOTES.md` (RUN/sh.txt). That is a redirect to a protected name in an oddly named folder. zsh fails with `2/NOTES.md not found`. The document says such a redirect "would name a file `=` or `=2`" (`:171`), which leaves out the folder.

No recorded command has this form and nobody writes it by accident, so the pick stands. Precise version: "cannot be the command, and cannot be a redirect to a protected name unless a folder is named `=` and a digit". The success line of C2 (`:125`) needs the same words, or it is not met as written.

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "one far-fetched exception"

**Evidence:** RUN/lost.txt, RUN/sh.txt, `docs/working/research-2026-12-23-write-guard-write-detection.md:125`, `docs/working/research-2026-12-23-write-guard-write-detection.md:171`

---

## Claim 4: "would match 1,094 more commands (194 in marked sessions, where it would stop them). 73 of the 1,094 are real edits of such a file."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:13`, `docs/working/research-2026-12-23-write-guard-write-detection.md:193-200`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts of decision 3's candidates 1 to 3; does not establish a rate for any other way of naming a checkout's skill files.

paraphrased — no quote available because the evidence is a count over private records: 1,094 new, 194 marked, 73 real; with write-call heredocs 1,226 and 147; the quoted-path rule 180, 136 real, 15 scratch copies, 9 marked. 73/1,094 is 6.7% and 147/1,226 is 12.0%.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** RUN/rules.txt

---

## Claim 5: "The slowest recorded command took 21 milliseconds. Looking once per line gives the same answers and takes about 10 milliseconds on the same text"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:14`, `docs/working/research-2026-12-23-write-guard-write-detection.md:79-93`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old pattern at 8, 16 and 32 KiB and the new shape to 256 KiB; the old pattern's 128 KiB figures and the "only the `node/` fix" column are inferred from the fourfold growth per doubling, not re-run.

| Word | Old, 8 / 16 / 32 KiB (s) | New, 128 KiB (ms) |
|---|---|---|
| `sed` | 0.14 / 0.56 / 2.18 | 12.9 |
| `python` | 0.06 / 0.25 / 1.01 | 10.5 |
| `dd` | 0.13 / 0.54 / 2.33 | 13.0 |

The slowest recorded command took 11.1 ms here; the document calls its own machine loaded. The longest recorded line is 3,381 characters and the longest unbroken `settings` run 61, both as stated.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none

**Evidence:** RUN/eq.txt, RUN/q1.txt

---

## Claim 6: How `bash_targets` decides, and what differs between main and the branch

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:20-24`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `bash_targets`, `soft_gate` and both guards on every recorded call; leaves out that the soft rule also stops when the mark cannot be read (`hooks/guard-trusted-writes.py:324-329`).

```python
# hooks/guard-trusted-writes.py:671-676 (fix/guard-redirect-no-space)
def bash_targets(cmd: str):
    has_write = bool(WRITE_PRIMITIVE.search(cmd))
    if not has_write:
        return None
    if HARD_FRAG.search(cmd):
        return "hard"
```

(excerpt ends :676; enclosing bash_targets() continues to :686 — read)

paraphrased — no quote available because it is a diff of two whole files: `WRITE_PRIMITIVE` is the same on both, the `TODO(A8)` comment grew, and `SOFT_FRAG` takes more characters before the name. The replay gives 446 hard on both and 232 against 226 soft. The scripts on standard input give 31 hard and 24 soft on both.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** RUN/q1.txt, RUN/more.txt, `hooks/guard-trusted-writes.py:624-686`

---

## Claim 7: The Method section's records, and "The transcripts hold a refusal for 442 of the 446 hard matches."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:28-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts in the pickles; does not establish the file count of 2,225 at the time of the run (2,244 files exist now, and the folder grows) or the reading by hand, which left no record by choice.

paraphrased — no quote available because the evidence is a count over private records: 68,255 calls, 57,467 distinct, 62,442 from subagents, 64 sessions, 7,669 marked in 6 sessions, 2026-11-24 to 2026-12-24 05:43 UTC. 442 hard matches hold the guard's own refusal. The reader finds 98% of Python heredocs and 86% of `-c`/`-e` calls against text searches. 186 heredocs and 4 hard stops are unresolved.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** RUN/q1.txt

---

## Claim 8: The table of forms, and what the 146 and the 55 write

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:40-51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cell for the five forms; does not establish forms hidden inside a script that a command writes to a file.

paraphrased — no quote available because the evidence is a count over private records: 3,690 scripts on standard input (662 / 3,028), 1,559 unseen, 146 with a protected target of which 77 unseen, 144 skill files and 2 instruction files; `perl -i -pe` 5, all subagents, 1 unseen; `patch` 19, 14 unresolved; the two `sed` forms 0. The reader does recognise both `sed` forms when given them, so the zeros are not a blind spot.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** RUN/q1.txt, RUN/last.txt

---

## Claim 9: "678 calls match a rule: 446 hard, 232 soft. 483 of them really fire ... Nine wrote below `~/.claude/jobs/` ... 4 could not be resolved."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:55-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the replay ("fires" is defined as such at `:30`); does not claim 483 refusals on record.

paraphrased — no quote available because the evidence is a count over private records: 483 is 446 plus 37, split 454 and 29. The hard matches' targets are 9 live (all under the jobs folder) and 4 unresolved.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none

**Evidence:** RUN/q1.txt

---

## Claim 10: The table of skill files in a checkout, and "Six of the 7 marked shell writes got no opinion ... Most of the marked sessions are older than that."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:72-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and the sessions' dates; "holds back" rests on the owner's question Q-515 and a roadmap line, not on code.

paraphrased — no quote available because the evidence is a count over private records: 156 shell writes, all from subagents, 7 marked, of which 3 on a skill and 4 on a fixture or copy; one of the 7 matched a hard rule. 88 Edit or Write calls, none marked. Of the 6 marked sessions, 4 fall on 2026-12-04 to 2026-12-22 and 2 on 2026-12-23.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none

**Evidence:** RUN/more.txt, RUN/ft.txt, `docs/working/questions.md:426`, `docs/roadmap.md:514`

---

## Claim 11: "It gives today's answer on all 57,467 distinct commands and on 300,000 random strings", and the shape's linearity on other text

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:89-92`, `docs/working/research-2026-12-23-write-guard-write-detection.md:176-189`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shape retyped from the document's code block and its comments, not only the study's copy; does not cover `SETTINGS_OR_HOOKS`, which stays quadratic as the document says.

| Check | Cases | Differences |
|---|---|---|
| Shape without the three narrowings, against today's pattern, recorded commands | 57,467 | 0 |
| The same, new random strings (184,092 of them match) | 1,500,000 | 0 |
| The same, every string of up to 6 parts from a 10-part alphabet | 1,111,110 | 0 |
| Shape as written, against today's pattern with only the three lookaheads added | the first two sets | 0 |

Reading agrees. A later word on the same line cannot match where the first failed, because the first word's `[^\n]*` reaches at least as far. The next look starts after the line break, while `\s` may still take that break. On 27 families of repeated text the time doubles with the length from 32 to 256 KiB, to 78 ms at most. They include `sed;`, `sed` on its own line, long flags, long spaces and `python3.3.3.../`.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** RUN/eq.txt

---

## Claim 12: "A first version that cut the text lost that case, even for the hard rules, and no recorded command or existing test showed it."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a flag at the very start of the continued line; an indented flag is missed today as well, which the document's wording respects.

`python3 \⏎-c x CLAUDE.md` is soft today, no opinion on the first version, soft on the pick. `sed \⏎-i ...` on the global CLAUDE.md is hard, none, hard.

**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** none

**Evidence:** RUN/last.txt

---

## Claim 13: The invariants, "The guard's two suites (138 tests) pass on a patched scratch copy"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:97-99`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two named suites on a fresh copy of the pick; does not cover the rest of the test tree.

138 ok, 0 not ok, exit 0.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** RUN/bats.txt

---

## Claim 14: C1: "no command passes whose write the pattern recognises today as a write. A write stopped only because a misread word stands beside it may pass, and is a stated loss."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:124`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers real `cp`, `mv`, `install`, `rsync`, `sed -i`, redirect and interpreter forms, by name, by path, quoted, escaped, after a wrapper and over a continued line; the `=2` folder is Claim 2b's.

paraphrased — no quote available because the check spans about 45 invented commands: every command whose own write is a form the pattern knows got the same answer from both guards. Those that changed write only through a kind the pattern does not know (`ln -sf`, `perl5.36 -e`, `npx -c`), beside a misread word.

**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** none

**Evidence:** RUN/lost.txt

---

## Claim 15: The prior-art and prior-failure references, and "The new search adds no call that can raise."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:103-120`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five FP entries, the override row, decision 014's pruned list and the option pattern's growth; does not judge whether Q-048 rules out every parser.

The override row reads "Revisit trigger: the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands" (`docs/reviews/override-log.md:121`). FP-055, FP-127 and FP-185 all read `cause:overbroad-guard fix:narrow-the-guard` (`docs/failure-patterns.md:198`, `:270`, `:328`). The end patterns in the pick include `\Z`, so their search always returns a match. An option pattern with values took 2, 5 and 41 ms on 16, 20 and 24 repeated options, which fits exponential growth.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** RUN/last.txt, `docs/reviews/override-log.md:121`, `docs/failure-patterns.md:198-362`, `docs/decisions/014-secure-tool-guidance-layers.md:77`

---

## Claim 16: Decision 1's table

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:135-155`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows 0 to 6 and 9 and the "30 or 31" statement; rows 7, 8, 10 and 11 hold judgments, not counts.

paraphrased — no quote available because the evidence is a count over private records: 55 / 3 / 5; 49 / 3 / 4 (30 hard); 49 / 3 / 4; 6 / 2 / 1; 180 / 136 and 15 / 9; and, with the write test dropped, 1,297 / 3 / 143. Both real edits of candidate 5 are in unmarked sessions, so its one marked match is not one.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** RUN/rules.txt, RUN/more.txt

---

## Claim 17: Decision 2's table

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:159-174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and the reason G2 is out; the claim that a freed redirect can only name a file `=` or `=2` is Claim 2b.

paraphrased — no quote available because the evidence is a count over private records: A 35 / 13 / 0; B and C 40 / 17 / 3; D 40 / 17 / 0; E 60 stops and 445 inline scripts no longer seen; N 44 / 30; G 18 / 9. The document's "19 or more" and "10 or more" for G2 are 22 and 12 when counted.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none

**Evidence:** RUN/more.txt, RUN/eq.txt, RUN/narrow2.txt

---

## Claim 18: Decision 3's table

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:193-200`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and percentages; does not cover candidate 4's effect, which has no count.

1,094 with 73 real (6.7%) and 194 marked; 1,226 with 147 real (12.0%); 180 with 136 real, 15 scratch, 9 marked.

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none

**Evidence:** RUN/rules.txt

---

## Claim 19: "in this repo no interactive session loads a checkout's `skills/x/SKILL.md` before it is merged and released. One reader does: `test/skills/generate-reports.bash`"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:204`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers who has read a checkout's skill file as instructions in the recorded 30 days; does not establish how often such a file differed from the installed one.

`generate-reports.bash` is a reader as described: `claude_args+=(--system-prompt-file "$SKILL_FILE")`, with `SKILL_FILE` in the checkout, plus `--restricted` and `--tools` (`test/skills/generate-reports.bash:146`, and `generate_one()`, read whole). It is not the only one. Review agents are sent to a checkout's skill file too:

- **On record:** 126 agent briefs in this machine's transcripts tell a subagent to read a skill file inside a worktree and follow it. They fall on 2026-11-25, 11-26, 12-01, 12-02, 12-15 and 12-23 (5 on the last). The ones I sampled name the fact-check skill as the agent's whole method (paraphrased — no quote available because the transcripts are private).
- **By design:** the code-review skill resolves its sub-skills to "`~/.claude/skills/` when installed, the repo's `skills/` inside claude-workflows" (`skills/code-review/SKILL.md:14`).

So an edit to a worktree's `SKILL.md` can steer that branch's own reviewers at once, before any merge. That is part of what the ask protects, so it weakens "What the ask adds here is small" and bears on candidate 4, whose exception covers only `.claude/` folders and links to them, and on "For the dev cycle" item 3, which offers candidate 4 to the owner.

Correction: skill discovery loads only the installed copy, but two routes read a checkout's file as instructions: `generate-reports.bash`, and review agents briefed with a worktree path (126 briefs in 30 days). Candidate 4 would let a marked session change what those agents follow with nobody asked.

- Legibility-target: for-author
- Severity: Medium
- Evidence (verbatim): "so in this repo no interactive session loads a checkout's `skills/x/SKILL.md` before it is merged and released. One reader does: `test/skills/generate-reports.bash` runs the checkout's file as a system prompt, with restricted tools."

**Replicate verdicts:** r1=Verified · r2=Incorrect · r3=Mostly accurate
**Replicate annotations:** r3: holds for Claude Code only; `AGENTS.md:24` tells other tools to read `skills/`

**Evidence:** RUN/readers2.txt, `skills/code-review/SKILL.md:14`, `test/skills/generate-reports.bash:146`

---

## Claim 20: "the installed skills are a root-owned copy, and `install.sh` copies them on a bare host"; "A self-merged build cannot change a `SKILL.md` ...; a skill's reference files it can"; the links in the README

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:204-205`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the installed layout, the floor's answer for every tracked file under `skills/`, and the README's links for other tools and the old `~/.claude` links; does not establish a README instruction to link a project's own `.claude/skills`, which it does not hold.

- `~/.claude/skills` links to `/opt/claude-workflows/skills`, which is root-owned and read-only. The README says the install makes "**copies, not symlinks**" (`README.md:21`).
- The floor refused all 37 `SKILL.md` files and passed all 14 other files in `skills/`.
- `README.md:84` has `ln -s ~/claude-workflows/skills    /path/to/project/skills`, and the "Migrating from the old symlink install" part covers links in `~/.claude`.

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** RUN/fl.txt, `README.md:21`, `README.md:84`, `devcontainer-config/link-claude-home.sh:16-26`

---

## Claim 21: "Where a `.claude/skills` folder, a project's own included, or another tool is linked to a checkout (the README describes such links), an edit there is live at once; hence its \"unless\"."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:205` (candidate 4 at `:199`, dev-cycle item 3 at `:283`)
**Type:** Reference / Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether candidate 4's condition protects the links the README describes; does not dispute that a `.claude/` link makes an edit live, or that the choice is the owner's.
**Legibility-target:** for-author
**Severity:** Medium

The condition does not cover the links the sentence cites. Candidate 4 keeps the ask only for a path "under `.claude/`, or any `.claude/` folder ... links to it" (`:199`). The README's links are not in a `.claude/` folder:

```bash
# README.md:84
ln -s ~/claude-workflows/skills    /path/to/project/skills
```

They serve tools that read `AGENTS.md` from the project root (`README.md:77`). Its other table links workflow files into `.cursor/rules/` and the like (`README.md:107-110`). It describes no `.claude/skills` link to a checkout. So with the README's own setup, an Edit of the checkout's `skills/x/SKILL.md` is live in another project at once, and candidate 4 would let it pass without asking.

This matters because item 3 of "For the dev cycle" tells the next build to show the owner "that condition with the option". The owner would approve a relaxation without hearing about the one linked setup the README documents.

Correction: say that the "unless" covers `.claude/` links only. State the README's `project/skills` links as a remaining risk in candidate 4, in this bullet and in item 3, or widen the condition to them.

**Replicate verdicts:** r1=Incorrect · r2=Verified (compound) · r3=Mostly accurate (compound)
**Replicate annotations:** r3: "widen the condition to any project link, or state that links for other tools stay uncovered"

**Evidence:** `README.md:77-87`, `README.md:103-110`, `docs/working/research-2026-12-23-write-guard-write-detection.md:199`, `docs/working/research-2026-12-23-write-guard-write-detection.md:283`

---

## Claim 22: The Q-515 table, and the options in short

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:129`, `docs/working/research-2026-12-23-write-guard-write-detection.md:208-219`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three options as Q-515 words them and the numbers per cell; does not establish whether [2] would also end the subagent refusal that stands in for an ask, which Q-515 does not say.

Q-515 reads "[1] pass scratch files", for "files the Write and Edit tools put in those two folders"; "[2] stop asking at all ... keeps its outright refusals and drops every ask"; and "[3] leave it" (`docs/working/questions.md:421-423`). It adds that [2] "frees builds that edit a skill" (`:426`), which is the "Included in it" cell. Under [2] only the 51 hard stops are left to save; under the others all 53 are. "6 to 180" and "30 or 31" match decision 1.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `docs/working/questions.md:406-430`, RUN/eq.txt, RUN/rules.txt

---

## Claim 23: Criterion 1: "`WRITE_PRIMITIVE` no longer matches: ... a `>` followed by `=` and a space or digit."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:223`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the criterion against the pick's own code; the interpreter and `install.sh` parts hold as written.
**Legibility-target:** for-author
**Severity:** Low

It holds for `>=` and not for `>>=`. The pick still takes `x >>= 2` for a write, because `>>?` backs off to the first `>`, whose next character is `>` and not `=`:

```python
r">>?(?!=[\s\d]|&\s*(?:\d|-)|\s*/dev/null\b)"      # not `>= 2`
```

(the document, `:179`)

`x >>= 2` and `x >>=2` beside a policy file stay hard on both guards (RUN/lost.txt). That is the safe direction, but a builder who tests the criterion on a shift-assign gets a failing case. Precise version: "a single `>` followed by `=` and a space or digit (`>>=` still counts)".

**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** none

**Evidence:** RUN/lost.txt, `docs/working/research-2026-12-23-write-guard-write-detection.md:179`

---

## Claim 24: Criterion 2: the timed cases, and what is said of `bash_payload`

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:224`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four cases as whole hook runs and the helper's `jq` call at three sizes; does not run them inside the bats file.

| Case (120 KiB and the second line) | Pick | Old guard, 5 s limit |
|---|---|---|
| `sed`, `python`, `dd`, `python3.3.../` | deny, 0.1 s each | timed out, all four |

The helper passes the command as one argument: `jq -n -c --arg c "$1" --arg s "${2:-clean}"` (`test/hooks/guard-trusted-writes.bats:59` on the branch). `jq` accepts 131,071 bytes and fails at 131,072 with "Argument list too long", leaving an empty payload. The guard then exits 0 with no output. The longest case here is 122,920 bytes, so it fits.

**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** none

**Evidence:** RUN/lost.txt, RUN/sh.txt, `test/hooks/guard-trusted-writes.bats:58-71`

---

## Claim 25: Criterion 3: the cases that must pass and the cases that must stay stopped

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:225-226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each example on both guards, for the main thread and a subagent in a marked session; does not cover the wording of the refusals.

paraphrased — no quote available because the check spans 15 commands: the no-opinion cases are stopped on the old guard and pass on the pick, so they prove something. The five soft cases stay ask for the main thread and deny for a subagent. The six hard cases stay deny for both, the two continued-line cases included.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** RUN/lost.txt

---

## Claim 26: Criterion 4: "The existing suites pass unchanged. A replay of recorded commands shows no command newly stopped"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:227`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pick on today's records and suites; a later build must run both again on its own code.

138 ok, 0 newly stopped, 98 freed, 0 of them with a protected target.

**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=—
**Replicate annotations:** none

**Evidence:** RUN/bats.txt, RUN/eq.txt

---

## Claim 27: "An interpreter reached by a path (`/usr/bin/python3 -c`) | Stopped, as today"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:239`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers interpreters by path on `~/.claude/settings.json`; the row's own example holds, as do `node` and `python3.11-dbg`.
**Legibility-target:** for-author
**Severity:** Low

True for the names the pattern knows (`python` with any digits, `node`, `perl`, `ruby`). An interpreter whose own name it does not know is stopped today only when a folder in its path is misread, and the pick lets it pass:

| Command naming `~/.claude/settings.json` | Old | Pick |
|---|---|---|
| `/opt/ruby/bin/ruby3.2 -e`, `/opt/perl/bin/perl5.36 -e`, `/opt/python/bin/pypy3 -c` | deny | no opinion |
| `/home/node/venv/bin/ipython -c`, `/home/node/bin/bun -e`, `~/.nvm/versions/node/v20/bin/npx -c` | deny | no opinion |

These belong to the family the table's first row opens ("A write the guard cannot see, stopped today only because of a misread word"), and that row's "None in 30 days" holds. But this row reads as covering them. In this container every path under `/home/node/` has the misread folder. Precise version: "`python`, `node`, `perl` or `ruby` reached by a path: stopped, as today; any other interpreter (`ruby3.2`, `npx`, `bun`): opened, see the first row".

**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Mostly accurate (compound)
**Replicate annotations:** none

**Evidence:** RUN/lost.txt, `hooks/guard-trusted-writes.py:639`

---

## Claim 28: The rest of the bypass table, and "about 6.5 (446 in 68,255) to near 5.8"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:237-252`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the opened family, the continued line, `install` and `cp` by path or wrapper, bundled flags and the two rates; the rates count hard matches only, not the soft stops in marked sessions.

paraphrased — no quote available because the check spans several commands and counts: a heredoc holding `>= 1` (from the study's own `try2.out`, not re-run here), and `ln -sf` beside a misread word, go from a hard refusal to no opinion, as the first row says. `/usr/bin/install`, `command cp`, `busybox cp` and `find -exec cp` stay stopped. Five bundled-flag calls are unseen and none names a protected file. 446/68,255 is 6.53 per 1,000 and 395/68,255 is 5.79.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** RUN/lost.txt, RUN/more.txt, RUN/last.txt

---

## Claim 29: The bypass table: what the change opens is "a write the guard cannot see, stopped today only because of a misread word: ... a script run by path beside `install.sh`"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:237`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers all rows, which were run or counted and hold, and one member the first row leaves out; that `install-sh` and `rsync-ssl` copy files is general knowledge, as neither is installed here.
**Legibility-target:** for-author
**Severity:** Low

The row speaks of a write that stands beside a misread word. The change also frees programs whose own name is the "misread" word and which write to their arguments:

| Command, on `~/.claude/settings.json` | Old | Patched |
|---|---|---|
| `./install-sh -m 644 a ...` (the copy script shipped with autoconf projects) | hard | none |
| `rsync-ssl a ...` (the wrapper shipped with rsync) | hard | none |
| `./install.sh ...` | hard | none |

Here the word is the writing program itself, not a bystander. The cause is the `-` and `.` in the pick's lookahead, `(?![.\-/]\w)` (`:181`). No freed recorded command runs a program of this kind, so the counts and the decision do not change.

The other rows hold: bundled flags with no other write are 5 calls, none with a protected target, and every "stopped, as today" row was run.

Correction: add to the first row "or a program whose own name starts with one of the four words, such as `install-sh` or `rsync-ssl`".

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: neither program is installed here, so that they copy files is general knowledge, not tested

**Evidence:** LOGS/p1.txt (probes, and "freed commands that run an install.* or the like": none), LOGS/crit.txt

---

## Claim 30: "I went through the listing of all 55 ... and a random 60 ... The 60 held no counter-example."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:32`, `:50` ("The other 52 edit a roadmap, a review or a script")
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the hand reading can be confirmed; does not cast doubt on the counts, which are checked in Claim 1.

No record of the reading exists, and the document says the scripts "are not kept" (`docs/working/research-2026-12-23-write-guard-write-detection.md:34`). The counts fit it: of the 55, 3 protected, 50 with no protected target, 2 unresolved. A record would hold private text, and the earlier rubric (C6) already closed this as Won't-Fix.

- Legibility-target: for-orchestrator-synthesis
- Severity: Informational
- Evidence (verbatim): "The 60 held no counter-example."

**Replicate verdicts:** r1=Verified (compound) · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r3: already settled as C6 in the rubric

**Evidence:** `docs/working/research-2026-12-23-write-guard-write-detection.md:32-34`, RUN/q.txt

---

## Claim 31: The document answers each acceptance criterion of the brief, and its notes for the dev cycle

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:8-285`, against `docs/working/briefs/2026-12-23-write-guard-write-detection.md`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether each criterion has an answer; does not endorse decision 3's supporting reason (Claim 18a), and criterion 10 is still to do.

| Brief criterion | Where answered |
|---|---|
| 1 counts per form, split by rule and caller | `:38-51` |
| 2 the branch's guard, and main's difference | `:24` |
| 3 divergent design, seeded with the constraints, with "change nothing" and "only the narrowing" | `:118-189` |
| 4 skill files: agree, and which way | `:70-77`, `:191-206` |
| 5 time on one long line, and whether the pick bounds it | `:79-93` |
| 6 each option under Q-515 | `:208-219` |
| 7 criteria, bypass families, what would show failure | `:221-252` |
| 8 review loop | this pass |
| 9 the document, ending with "For the dev cycle" | `:278-285` |
| 10 the brief's status line to done | not yet: it reads "Status: open", as it should until the merging change |

Q-524 is the open merge entry for the no-space fix (`docs/working/questions.md:43`).

**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** r1 covers this in its Goal-Alignment Note only

**Evidence:** `docs/working/briefs/2026-12-23-write-guard-write-detection.md:1`, `docs/working/questions.md:43`

---

## Claims Requiring Attention

### Incorrect
- **Claim 19**: "in this repo no interactive session loads a checkout's `skills/x/SKILL.md` before it is merged and released. One reader does: `test/skills/generate-reports.bash`"
- **Claim 21**: "Where a `.claude/skills` folder, a project's own included, or another tool is linked to a checkout (the README describes such links), an edit there is live at once; hence its \"unless\"."

### Stale
- None.

### Mostly Accurate
- **Claim 3**: "the misread words can never be the command, or a redirect to a protected name"
- **Claim 23**: Criterion 1: "`WRITE_PRIMITIVE` no longer matches: ... a `>` followed by `=` and a space or digit."
- **Claim 27**: "An interpreter reached by a path (`/usr/bin/python3 -c`) | Stopped, as today"
- **Claim 29**: The bypass table: what the change opens is "a write the guard cannot see, stopped today only because of a misread word: ... a script run by path beside `install.sh`"

### Unverifiable
- **Claim 30**: "I went through the listing of all 55 ... and a random 60 ... The 60 held no counter-example."

## Escalations

- Decision 3 (`:199`, `:204-205`, `:283`): the readers of a checkout's skill file, and the condition the owner would be shown with candidate 4. Raised by r1, r2 and r3; addressee: security-reviewer.

## Verdict stability

31 clusters, 25 with all reporting replicates in agreement (80%). Disagreements:

- Claim 19: r1=Verified · r2=Incorrect · r3=Mostly accurate
- Claim 21: r1=Incorrect · r2=Verified (compound) · r3=Mostly accurate (compound)
- Claim 23: r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
- Claim 27: r1=Mostly accurate · r2=Verified (compound) · r3=Mostly accurate (compound)
- Claim 29: r1=Verified (compound) · r2=Verified · r3=Mostly accurate
- Claim 30: r1=Verified (compound) · r2=Unverifiable · r3=Unverifiable

## Goal-Alignment Note

- **Success criterion:** one merged report for the confirming pass at aee9f856.
- **Answered:** yes; every replicate returned a full report.
- **Out of scope:** whether the picks are the right ones.
- **Escalate:** the item above.
