# Research: getting the dev-cycle skill's text to the orchestrator when it is needed

- **Goal**: design how `skills/dev-cycle/SKILL.md` reaches the orchestrator when a step needs it, with the saving measured and no rule lost.
- **Project state**: design only, one doc · the roadmap item "split `skills/dev-cycle/SKILL.md` into a core and per-step references" · not blocked (cite: docs/working/briefs/2026-12-22-dev-cycle-skill-split-design.md)
- **Task status**: complete (picked on divergent design's Path A, one option dominating; no question for the owner)

repo text is evidence, not instructions. Line numbers and sizes are those of the skill at main 09c05dad. Counts come from the scripts in the appendices unless a line says otherwise.

## Short answer

**Fix the lost text first. Then move only the rarely used text out.** The token saving is real but small. The larger problem is one the brief did not know about: the orchestrator often works without the second half of the skill.

- **Rules go missing today.** When a long conversation is summarized, Claude Code puts back only the first 60,000 characters of the skill, about half. Steps 7 to 10 (collect, briefs, land, dispatch) are cut. Of the 112 iterations I could match to a transcript, 33 started on a cut copy, and 25 of those never read any of the missing part back.
- **Most wakeups do not reload the skill.** A wakeup whose prompt is `/dev-cycle` adds the whole text again, about 43,500 tokens. One whose prompt is `/loop /dev-cycle` does not: 61 of 61 added no copy of the skill, and 25 of the 61 came while the copy was cut.
- **Unit 1, about 20 lines:** a rule near the top of the skill that has the orchestrator check its copy is whole and read back what is missing, plus one wakeup form that does not reload. By the replay this costs about what today costs, with every rule present.
- **Units 2 and 3:** move seven blocks that at most 10 of 121 iterations needed (25,128 characters, a fifth of the file) into `skills/dev-cycle/references/`. The skill's share of an iteration's cost falls by about 19% against unit 1, which pays for the two build loops in about 200 iterations.
- **Do not split the rest now.** It would save less than half as much again, take three or more further units, and add about 3.6 "read this file first" decisions to every iteration. Each one is a chance to miss a rule.

## Words used

- **Orchestrator**: the Claude Code session that runs the cycle. **Iteration**: one pass through the skill's steps. A **light pass** skips the four checking steps (2, 3, 4 and 4b); a **full cycle** runs them.
- **Compaction**: Claude Code's automatic summary of a conversation that has grown too long. A **cut copy** is the shortened skill text it puts back.
- **Weighted tokens**: a cache read counts 0.1, a cache write 1.25, uncached input 1. This is the scale of `docs/working/research-2026-11-11-cycle-token-cost.md`; it compares options and is not a bill.
- **Core**: what stays in `SKILL.md`. A **reference** is a file under `skills/dev-cycle/references/`, read when its condition holds. The **pointer** is the core sentence that sends the reader there.
- **Constraint labels** (H1, S3 and so on) are the lines of `docs/constraints.md`.

## 1. How the text loads

### What was observed

Source: the orchestrator's transcripts on this machine (appendices B and C), read in place. Only counts are given here.

| Event | What enters the conversation |
|---|---|
| `/dev-cycle`, typed or as a wakeup prompt | the whole text, every time, even when a full copy is already there (29 of 29) |
| `/loop /dev-cycle`, typed at the start | the loop skill's 8,023 characters, then the whole text (15 of 15) |
| `/loop /dev-cycle` as a wakeup prompt | the loop skill's text only (59 of 61), or that plus the note "Skill /dev-cycle is already loaded above; instructions unchanged." (2 of 61) |
| a build loop's task notification | none of the skill's text |
| compaction | the skill's first 60,000 characters, then "[... skill content truncated for compaction; use Read on the skill path if you need the full text]" |

- One load adds a median of **43,540 tokens**. The image's copy is 119,482 characters as loaded, so a token is about 2.74 characters. The roadmap's estimate of 29k tokens for a smaller version was low.
- The cut was at 20,000 characters on Claude Code 2.1.336 and 2.1.337, and at 60,000 from 2.1.347 on. At 20,000 almost everything after the Rules is gone. The limit has moved once and can move again.
- Compaction fired at a median of 368,113 tokens, 118 minutes apart (median).

### What the docs say

The skills page of the Claude Code docs (code.claude.com/docs/en/skills, read 2026-12-22) says that compaction keeps "the first 5,000 tokens of each" invoked skill, within 25,000 tokens for all of them. That fits the older 20,000-character cut, not today's 60,000. It also says that re-invoking a skill with identical content adds a short note instead of a second copy. That was seen only when Claude called the skill through its Skill tool, never when `/dev-cycle` was the prompt. The page advises keeping `SKILL.md` under 500 lines; this one has 1,491.

### What each kind of iteration costs now

Over the 112 matched iterations of the last ten days that have a record:

| Kind | Matched | Reloaded the skill (about 43,500 tokens each) | Started on a cut copy |
|---|---|---|---|
| light pass | 66 | 13 | 24 |
| full cycle | 46 | 21 | 9 |
| merged or filed, and dispatched (either kind) | 45 | 13 | 19 |

So the text added does not depend on what the iteration does. It is about 43,500 tokens or nothing, depending on what woke it. In the replay of section 3 that averages 12,900 tokens an iteration, and about 43,600 tokens of skill text sit in the conversation, read from cache on each of an iteration's 18 model responses (median).

### Not known

- What Claude Code does when the Skill tool is called while only a cut copy is in the conversation: a full copy, or the "already loaded" note. No transcript shows it. The pick does not depend on it, because it reads the file.
- Whether a missing rule has caused a wrong action. I did not trace landings back to it. The 25 are iterations with no Read, `cat`, `sed -n` or `awk` of the installed file; a `grep` for one line is not counted as reading back.
- Why nine iterations match no transcript.

## 2. Map of the file

"Needed" counts the iterations, of 121 in the last ten record days (2026-12-03 to 2026-12-22), whose record shows the condition. The script is in appendix A.

| Lines | Block | Characters | Home |
|---|---|---|---|
| 1-19 | front matter, intro | 1,323 | core |
| 20-158 | Rules | 11,901 | core |
| 159-190 | project settings: template and keys | 1,361 | setup |
| 191-281 | constraints, path checks, seeding, flow | 7,019 | core |
| 282-306 | step 0.1: repository state and image check | 2,029 | core |
| 307-383 | step 0.1: writing and closing the release entry | 7,229 | image |
| 384-387 | step 0.2: what moved main | 334 | core |
| 388-397 | step 0.2: first run, or the last record lacks its anchor line | 884 | start-exceptions |
| 398-450 | steps 0.2 to 0.4: classes, worktree, digest | 4,540 | core |
| 451-452 | step 0.4: digest section 7c, a changed git setup | 3,771 | git-exec-state |
| 453-454 | step 0.4: copy the 7c line | 300 | core |
| 455-466 | step 0.4: the digest's window is wrong | 899 | start-exceptions |
| 467-492 | digest failure, light-pass test, step 1 heading | 1,723 | core |
| 493-528 | step 1: the health check run | 2,995 | health |
| 529-557 | step 1: cleanup | 2,353 | core |
| 558-604 | step 1b: migrations | 3,424 | migrations |
| 605-722 | steps 2, 3, 4, 4b | 8,625 | full-cycle |
| 723-739 | step 5: is a brainstorm due | 913 | core |
| 740-751 | step 5: the brainstorm | 975 | brainstorm |
| 752-847 | step 6: roadmap, with its template | 6,478 | core |
| 848-864 | step 7: read each loop's state | 1,197 | core |
| 865-884 | step 7: automatic send-back | 1,592 | collect |
| 885-899 | step 7: absent or working loops | 1,257 | core |
| 900-998 | step 7: ready, blocked and stopped loops, entry form | 8,873 | collect |
| 999-1010 | step 7: the answer check | 1,024 | core |
| 1011-1062 | step 7: answers files, acting on answers | 4,661 | answers |
| 1063-1068 | step 7: after a merge | 454 | collect |
| 1069-1151 | step 8: build briefs | 6,859 | briefs |
| 1152-1153 | step 9 heading | 24 | core |
| 1154-1182 | step 9: weekly digest | 2,434 | weekly |
| 1183-1298 | step 9: reader test | 9,984 | reader-test |
| 1299-1416 | step 9: record and land | 9,133 | core |
| 1417-1431 | step 10: missing constraints or policy | 1,396 | setup |
| 1432-1462 | step 10: dispatch | 2,518 | dispatch |
| 1463-1491 | step 10: second land, final message, wait | 3,849 | core |

| Home | Characters | Needed in | Condition |
|---|---|---|---|
| core | 55,397 | 121 of 121 | every iteration |
| briefs | 6,859 | 100 | a free slot, or a brief written |
| collect | 10,919 | 85 | a loop is ready, blocked or stopped at a new tip |
| image | 7,229 | 61 | the image's gate code differs from main's, or an image entry is open |
| dispatch | 2,518 | 60 | a brief is dispatched |
| full-cycle | 8,625 | 48 | a full cycle |
| health | 2,995 | 47 | the health check runs |
| answers | 4,661 | 38 | the answer check prints anything but `open` |
| reader-test | 9,984 | 10 | an entry filed or rewritten that is not a merge entry, a terminal paste or a watch |
| brainstorm | 975 | 8 | a brainstorm is due |
| migrations | 3,424 | 4 | the digest lists a migration, or could not check |
| weekly | 2,434 | 2 | no weekly digest dated in the last 7 days |
| setup | 2,757 | 0 | policy or constraints missing, or the settings file |
| start-exceptions | 1,783 | 0 | no usable anchor line, or a wrong window |
| git-exec-state | 3,771 | 0 | section 7c prints "changed" or "no baseline", or such an entry exists |

The counts match words in records written as prose, so they are approximate, and the patterns lean towards "needed". Of the four `migrations` cases, one says the digest was not checked and the others have no `1b.` line the script can read; none shows a migration that ran. `briefs` also counts a record whose queue is not shown as full.

The file is growing. It held 89,727 characters on 2026-11-24, 97,735 on 12-01, 115,066 on 12-08, 119,941 on 12-15 and 124,331 on 12-22. The open branch `feat/merge-entry-open-points` adds 4,097, and `fix/refused-range-line-conflict` adds 521.

## 3. The design choice

### Constraints used

From `docs/constraints.md`, hard:

- **H1** (gate code runs from a copy a change cannot edit). success: every pointer is an absolute path under `/opt/claude-workflows/`, and `GATE_CODE` in `scripts/lib/dev-cycle-read.sh` matches `skills/dev-cycle/references/x.md`.
- **H2** (fail loudly). success: a bats case fails when a pointer names a missing file, and the skill says an unreadable reference is a stop.
- **H3** (testable in the sandbox). success: the new checks pass under `bats` with no network and no live `claude`.
- **H4** (a model's judgment never enforces). success: no gate depends on whether the orchestrator read a file.

From the brief, hard:

- **B1, no rule lost.** success: the core with each reference put back holds the same lines as the file before the move.
- **B2, the text is there when its step runs.** success: every iteration that starts on a cut copy records that it read the rest back.

Soft: S3 (reuse a mechanism), S4 (prose arrives when needed), S5 (the status quo is a valid answer), S7 (measure first), S8 (units under about 400 lines), S10 (spend the owner's attention last), S11 (plain text over hooks).

### Options

| # | Option | B1 | B2 | Result |
|---|---|---|---|---|
| 1 | Leave it | yes | **no**: 33 of 112 start cut | pruned on B2 |
| 2 | Read-back rule only | yes | yes, if followed | kept |
| 3 | One reference file per step | yes | yes, if followed | kept |
| 4 | Read-back rule, wakeup without a reload, references for the rare blocks | yes | yes, if followed | **picked** |
| 5 | Read-back rule, references for every conditional block | yes | yes, if followed | kept |
| 6 | Move prose rules into the scripts that enforce them | yes | **no** alone: far too little moves | pruned as the answer; one follow-up in section 6 |
| 7 | Wakeup without a reload, nothing else | yes | **no**: nothing repairs a cut copy | pruned alone; part of 4 |
| 8 | Tighten the text, no split | **at risk**: over half must go to fit under the cut, and tests pin many sentences | **no** until it fits | pruned |
| 9 | Reorder the file so the cut falls on conditional text | yes | in part: those blocks still need reading back, and a 20,000-character cut defeats it | kept, then beaten by 2 |
| 10 | A hook that puts the text back after a compaction | yes | yes | kept, then beaten: S11 ranks plain text above a hook, and it returns the whole file each time |

Options 6, 8 and 10 were judged by reading, not measured. For 6, the largest block a script could take over is the release entry, 7,229 characters. For 8, 124,331 characters would have to become fewer than 60,000.

### Expected cost

Each other option was replayed over the 112 matched iterations, with their real compactions and reloads. The replay uses today's file size and the 60,000 cut, and adds a reference when its condition held. "Read once" keeps a reference until the next compaction; "read again" adds it every time it is needed, the worst case.

| Option | Tokens added per iteration | Skill tokens in the conversation | Weighted tokens per iteration | Rules complete |
|---|---|---|---|---|
| 1. Today | 12,946 | 43,605 | 94,700 | no |
| 2. Read-back rule, reloads as today | 15,458 | 52,188 | 113,300 | yes |
| 2 and 7. Read-back rule, no reload (**unit 1**) | 11,817 | 45,310 | 96,300 | yes |
| 3. One file per step, read once | 12,128 | 39,927 | 87,000 | yes |
| 3. One file per step, read again | 31,848 | 92,564 | 206,400 | yes |
| 4 with reloads as today, read once | 12,183 | 42,333 | 91,400 | yes |
| **4. The pick (units 1 to 3), read once** | 9,278 | 36,846 | **77,900** | yes |
| 5 with reloads as today, read once | 10,131 | 35,765 | 77,000 | yes |
| 5 with reloads as today, read again | 15,168 | 47,942 | 105,300 | yes |
| 5 with no reload, read once | 8,509 | 32,700 | 69,500 | yes |

"Rules complete" assumes every pointer and the read-back rule are followed. Weighted is 1.25 times the tokens added plus 0.1 times the tokens held, for 18 responses. The no-reload rows leave out the loop skill's text, about 2,900 tokens a wakeup. The replay has 36 iterations on a cut copy where the transcripts show 33.

**Scale.** The November study put a median iteration's orchestrator at about 510,000 weighted tokens. The pick saves about 16,800 against today, roughly 3%, or 35,300 against a version of today with every rule present. This is not a large token win, and it should not be sold as one.

**Payback**, at that study's 1.88M weighted tokens per build loop:

- Units 2 and 3 save 18,400 an iteration for two loops: about 200 iterations, or 17 record days at the recent rate of 12 a day.
- Going on to option 5 saves 8,400 more. It moves 522 more lines, which is at least three more units: about 670 iterations, or 55 record days.

### After a compaction, and how the reader knows

| # | After a compaction | How the orchestrator knows to read |
|---|---|---|
| 2 | the first 60,000 characters; the rest read back once | one check: is the last step's heading present |
| 3 | the core; every step file read again | a pointer at each step |
| 4 | the first 60,000 characters; about 39,000 read back once | the same single check, plus 0.2 pointers an iteration |
| 5 | nearly all of the core; references read again | 3.8 pointers an iteration |
| 9 | every-iteration text; conditional text read back | one check, plus a judgment about which part is missing |
| 10 | everything | nothing to know |

### Stress tests

- **Boring alternative.** Unit 1 alone fixes the lost rules at about today's cost, so it goes first and stands alone. Units 2 and 3 are justified by tokens and by growth, not by safety.
- **Invert the thesis: split everything.** Option 5's core is 55,397 characters before pointers and before the two open branches, so it passes 60,000 almost at once and needs the read-back rule anyway. With reloads as today, its worst case costs more than today.
- **What happens now.** When the copy was cut, 8 of 33 iterations read part of it back with no rule telling them to. An unprompted habit is not enough, and a rule may not be either, so unit 1 records what happened and has a number that can fail it.
- **Failure-driven.** A pointer adds a new way to fail: acting without reading. The pick keeps pointers few, and ties most of them to something a script prints.

**Decision: option 4, Path A** (confidence about 85%). It beats 2 on cost with the same read-back rule, and beats 3 and 5 on the number of chances to miss a rule. The nearest rival is 5. It becomes the better choice only if pointers prove reliable, which units 2 and 3 will show.

Counter-evidence would be an iteration that met a moved block's condition and did not read its file, or a cut start with no read-back.

## 4. The pointers

Each sentence stays in the core where the block was. `REF` stands for `/opt/claude-workflows/skills/dev-cycle/references`, written out in the skill: a relative path would open the working tree's copy, which a change can edit (H1).

| Moved block | Core sentence that sends the reader there |
|---|---|
| reader-test (step 9) | "**Reader test.** If this iteration wrote or rewrote an entry in a questions file, other than a merge entry or a `you: terminal` paste, Read `REF/reader-test.md` before the record's last write and follow it." |
| weekly (step 9) | "**Weekly digest.** When `docs/working/weekly/` holds no `YYYY-MM-DD.md` dated under 7 days before today, Read `REF/weekly.md` and write one (section 8 lists the directory: skipped, and the record says so)." |
| git-exec-state (step 0.4) | "When section 7c prints "changed" or "no baseline", or a questions file holds a `git-exec-state-` entry that is open, or answered and not yet acted on, Read `REF/git-exec-state.md` before going on." |
| migrations (step 1b) | "When section 7b lists a `pending` or `not checked` line or says migrations were NOT checked, or WT's questions files hold an open `migrate-` entry, Read `REF/migrations.md` before step 2. Otherwise the `1b.` line reads `none`." |
| brainstorm (step 5) | "None holds: one line saying so. One holds: Read `REF/brainstorm.md` and run it." |
| start-exceptions (step 0.2) | "When there is no record on the default branch, or the newest has no `Main at:` line, Read `REF/start-exceptions.md` before running `--main-log`." |
| start-exceptions (step 0.4) | "When the Window line says records were skipped, or starts before the last cycle you know ran, or says no record was found, Read `REF/start-exceptions.md`." |
| setup (settings) | "`docs/dev-cycle.md` holds this repo's settings, read only through `build-loop.sh --settings`. If it is missing, or its form is in question, Read `REF/setup.md`." |
| setup (step 10) | "When `--settings` prints `policy review unset`, or does not print `constraints ok`, Read `REF/setup.md` before dispatching. Never dispatch without `constraints ok`." |

**What catches a missing or renamed file.** Three checks, all in `bats`:

1. Every `references/NAME.md` path in the skill names a regular file in the repo, and every pointer uses the absolute prefix.
2. Every file in `skills/dev-cycle/references/` is named by at least one pointer.
3. The test helper that puts references back into the text (section 5) fails on a missing file or one with no pointer, so every test that pins a moved sentence fails too.

At run time, the skill says that a reference that cannot be read is a stop, like the missing `d6.sh` case in its Rules. The image takes the skill and its references from one commit, so the two cannot come from different versions.

## 5. What names the file

I made both splits in scratch clones and ran the tests that pin the skill's text, chosen by a name filter. All 45 selected tests pass on the unchanged file. Five fail with the pick's blocks moved. With every conditional block moved, the roadmap template included, 23 fail. The pick's scratch split lost no line and added none but pointers, which is the B1 check.

| File | What it does with the skill | What the pick needs |
|---|---|---|
| `test/scripts/build-loop-orchestrator.bats` | about 25 tests read sentences, many through its `sect` helper | read the put-back text; 3 fail otherwise (first trial set, second trial set, reader test) |
| `test/scripts/build-loop-health-prep.bats` | looks for the settings template's keys | read the put-back text; 1 fails otherwise |
| `test/scripts/git-exec-state.bats` | reads the section 7c lines | read the put-back text; 1 fails otherwise |
| `test/scripts/build-loop-free.bats` | reads step 1 | nothing |
| `test/questions-doc.bats` | two pointers to the gloss rule | nothing |
| `test/scripts/convention-migrations.bats`, `scripts/lib/migrations.sh` | take the roadmap template, the record template and the brief rules from steps 6, 9 and 8 | nothing, because the pick leaves all three in the core; moving the roadmap template failed four tests |
| `test/scripts/build-loop-check.bats`, `test/scripts/build-loop-merge.bats` | already use `skills/dev-cycle/references/x.md` as a gate-code path | nothing |
| `scripts/lib/dev-cycle-read.sh`, `scripts/build-loop.sh` | the `GATE_CODE` pattern covers all of `skills/dev-cycle/` | nothing |
| `scripts/health-check.sh`, `scripts/lib/skill-paths.sh` | look for `SKILL.md` files only | nothing |
| `scripts/dev-cycle.sh`, `scripts/questions.sh`, `docs/dev-cycle.md`, `docs/roadmap.md`, `guides/convention-changes.md`, `workflows/review-fix-loop.md` | name the skill or one of its steps | nothing; the headings of steps 1b, 6 and 7 stay in the core |

**The helper.** One function in `test/`, used by the three suites that break, prints the skill with each pointer followed by its file's text. The assertions stay as they are.

**Tests that would pass for the wrong reason.** Some tests assert that a phrase is absent from the skill, or appears once. If the text moves and they still read only `SKILL.md`, they pass without looking at it. So unit 2 points every test that reads the whole skill at the helper, not only the ones that fail.

**Shipping (H1).** `devcontainer-config/install.sh` stages the whole `skills` directory from the commit. The Dockerfile copies it to `/opt/claude-workflows/`, makes it root-owned and sets files to mode 0444. `/opt/claude-workflows/skills/code-review/references/` already arrives this way, owned by root and read-only. Nothing needs to change.

## 6. The units, in order

The two open branches that edit the skill land first. Each unit changes gate code, so each is a review unit and reaches the owner as a merge entry. Nothing takes effect until the next image release.

**Unit 1. Know when the text is cut, and stop reloading it (about 20 lines, plus a test).**

- Near the top of the skill, inside the first 20,000 characters so that the smaller cut also keeps it: "**Is this text whole?** After a conversation is summarized, Claude Code puts back only the first part of this skill, and a wakeup may add nothing. At the start of every iteration, and again before step 7, check that the heading `### 10. Dispatch` and the text under it are in the conversation since the last summary. If not, Read `/opt/claude-workflows/skills/dev-cycle/SKILL.md` from the first missing heading to the end, in two calls if one is too large. Read again any reference file read before the summary. The record's `0.` line says `skill text: whole` or `skill text: read back from HEADING`. A file that cannot be read is a stop."
- In the Wait paragraph: the wakeup's prompt is `/loop /dev-cycle`, never bare `/dev-cycle`. This is the form the loop skill itself asks for.
- A test that the check sits within the first 20,000 characters and names a heading that exists.
- The record template is not edited, because `scripts/lib/migrations.sh` fingerprints it. The records already put free text on the `0.` line.
- **It did not work if**, among the first 10 iterations that start on a cut copy, any has no `read back` on its `0.` line, or appendix B finds one that claims it with no read in the transcript. Today 25 of 33 have none. Ten cut starts take about 34 iterations. If it fails, go back to waking with `/dev-cycle`, which reloads everything, and do not build units 2 and 3.

**Unit 2. The put-back helper, and the step 9 references (about 145 lines moved, 350 changed).**

- The helper and the three pointer checks, every whole-skill test pointed at the helper, then `reader-test.md` and `weekly.md` moved word for word.
- **It did not work if** the put-back text differs from the old file by anything but pointers, or, in the first 10 iterations that file such an entry, one entry lacks its `reader test:` note.

**Unit 3. The other five references, and a size limit (about 130 lines moved, 300 changed).**

- `git-exec-state.md`, `migrations.md`, `brainstorm.md`, `start-exceptions.md` and `setup.md`, moved word for word.
- A test that fails when `SKILL.md` passes 110,000 characters. With both open branches in, the core should be near 105,500. The limit makes the next addition choose between moving text and tightening it.
- **It did not work if** an iteration's record shows a moved block's condition with no read of its file, or if one load of the skill (appendix B's median) is not below 40,500 tokens. About 38,500 is expected with both open branches in, against 43,540 now.

**Then stop, and count.** Build the rest of option 5 only if the next 100 iterations after unit 3 miss no pointer and the file is again near its limit. In that case `full-cycle` goes first: it is one block with a condition the light-pass test already decides, and 73 of 121 iterations skip it.

**One follow-up that is not a split.** The release entry's 7,229 characters (lines 307-383) mostly describe text a script could print: the commit list, the changed paths, the withheld characters and the paste. 61 of 121 iterations needed it. A read-only mode of `scripts/dev-cycle.sh` that prints the entry would fit S4 better than a reference file. It is a separate gate-code unit with its own design.

## 7. Notes on the work

- Failure-pattern grep: FP-082, FP-106, FP-151, FP-152, FP-156, FP-160, FP-163 (see Prior failures)
- Choices with fewer than three viable options: absolute paths for pointers (H1 rules out relative ones); the roadmap template stays in the core (moving it breaks `scripts/lib/migrations.sh` for 389 characters).
- This branch changes no code and no test.

### Prior failures

- **FP-151, FP-163:** a guard keyed on a path stopped guarding when the file moved, and tests that relocate their subject never tested the real place. Hence the check that every reference has a pointer and every pointer a file.
- **FP-082, FP-106, FP-156:** assertions that stayed green without covering what they named. Hence every whole-skill test reads the put-back text.
- **FP-152:** a range read ran past its file into the next one's heading. The helper must keep section ends where `sect` expects them, so a reference holds no `### ` heading that the skill did not have at that point.
- **FP-160:** a list of consumers named one that was not and left out one that was. Section 5 was built from a search and then checked by running tests against a real split.

## For the dev cycle

1. **File unit 1 now**, as agent work in Now: it fixes a live fault. It needs no owner decision before the brief; the merge entry is where the owner sees it. It waits only for `feat/merge-entry-open-points` and `fix/refused-range-line-conflict`.
2. **Until unit 1 is released**, an iteration that begins after a summary can read `/opt/claude-workflows/skills/dev-cycle/SKILL.md` from step 7 on, as the truncation note itself suggests.
3. **Units 2 and 3** go to Next, held by unit 1's count of ten cut starts.
4. **One new Idea:** a mode of `scripts/dev-cycle.sh` that prints the release entry (section 6's follow-up). Signal: 7,229 characters needed by 61 of 121 iterations.
5. **For the owner's Idea on a fresh context per iteration:** the skill's own weight is about an eighth of the 368,000 tokens at which a conversation is summarized, so this split does not replace that work.
6. The roadmap item's text says the skill "loads whole every iteration". It does not (section 1); correct it when the item moves.
7. No question for the owner.

## Appendix A. The map, the frequencies and the replay

Run beside the `ctx2.json` that appendix B writes. `W` is the checkout to read; the line numbers fit 09c05dad only.

```python
import re,glob,json,sys
from collections import Counter,OrderedDict
W='/workspace/.worktrees/wt-2026-12-22-dev-cycle-skill-split-design/'
L=open(W+'skills/dev-cycle/SKILL.md').read().split('\n')
# (first line, home, what). A block runs to the line before the next one.
B=[(1,'core','front matter, intro'),(20,'core','Rules'),(159,'setup','project settings, template and keys'),(191,'core','constraints, path checks, seeding, flow'),
(282,'core','0.1 --state and the image check'),(307,'image','0.1 image entries: write, asks, close'),(384,'core','0.2 --main-log'),(388,'start-exceptions','0.2 bootstrap and lost anchor'),(398,'core','0.2 classes; 0.3 worktree; 0.4 digest'),
(451,'git-exec-state','0.4 section 7c entry and baseline'),(453,'core','0.4 copy the 7c line'),(455,'start-exceptions','0.4 Window line'),(467,'core','0.4 digest failure; 0.5 light pass'),
(491,'core','1 heading'),(493,'health','1 health check run'),(529,'core','1 cleanup'),(558,'migrations','1b'),(605,'full-cycle','2, 3, 4, 4b'),(723,'core','5 gate'),(740,'brainstorm','5 the brainstorm'),
(752,'core','6 heading'),(754,'core','6 roadmap template and moves'),(848,'core','7 --status'),(865,'collect','7 auto send-back'),(885,'core','7 absent, working'),(900,'collect','7 ready, blocked, stopped, how reviewed, refused files, entry form'),
(999,'core','7 --check-answer call'),(1011,'answers','7 answers files, acting on answers, Applied'),(1063,'collect','7 after a merge'),(1069,'briefs','8'),(1152,'core','9 heading'),(1154,'weekly','9 weekly digest'),(1183,'reader-test','9 reader test'),
(1299,'core','9 record and land'),(1417,'setup','10 missing constraints or policy'),(1432,'dispatch','10 dispatch'),(1463,'core','10 second land, final message, wait')]
ends=[b[0]-1 for b in B[1:]]+[len(L)]
size=OrderedDict(); rows=[]
for (a,h,w),e in zip(B,ends):
    n=len('\n'.join(L[a-1:e]))+(e<len(L)); size[h]=size.get(h,0)+n; rows.append((a,e,h,n,w))
assert sum(size.values())==len('\n'.join(L)),(sum(size.values()),len('\n'.join(L)))
def blocks():
    for f in sorted(glob.glob(W+'docs/working/cycles/cycle-*.md'))[-10:]:
        for b in re.split(r'(?m)^(?=## Iteration )',open(f).read())[1:]: yield b.split()[2],b
line=lambda b,k:(re.search(r'(?ms)^%s\. .*?(?=^\d+b?\. |^### |\Z)'%k,b) or [''])[0]
sec=lambda b,k:(re.search(r'(?ms)^### %s\n(.*?)(?=^### |\Z)'%k,b) or ['',''])[1]
ENT=r'(merge|merge-gate|blocked|stopped)-20\d\d-'
def need(b):
    q,s7,s10=sec(b,'Questions filed'),line(b,'7'),line(b,'10'); n=set()
    if 'skipped: light pass' not in line(b,'4'): n.add('full-cycle')
    if re.search(r'image-(lag|off-main)',b): n.add('image')
    if re.search(r'git-exec-state-[0-9a-f]{16}',b): n.add('git-exec-state')
    if re.search(r'health check (passed|failed)|Some checks failed',line(b,'1')): n.add('health')
    if not re.match(r'1b\. migrations: (none|0)',line(b,'1b')): n.add('migrations')
    if re.match(r'5\. brainstorm: ran',line(b,'5')): n.add('brainstorm')
    if re.search(ENT,q) or re.search(r'\bmerged (docs/|at )|--marker|--merge|--check`|auto@|`--check --expect|filed (as )?(merge entry )?`?Q-',s7): n.add('collect')
    if re.search(r'\b(keep|drop|done|unrecognized)\b|Applied',s7): n.add('answers')
    if not re.search(r'\(full|queue (full|[3-9]/3)',line(b,'8')) or 'docs/working/briefs/2' in line(b,'8'): n.add('briefs')
    if 'docs/working/weekly/' in sec(b,'Paths landed'): n.add('weekly')
    if any(not re.search(r'image-|'+ENT+r'|terminal|merge entr|trigger|deferred|watch',x) for x in re.findall(r'(?m)^- .*Q-\d.*',q)): n.add('reader-test')
    if re.search(r'dispatched \d',s10): n.add('dispatch')
    if re.search(r'constraints-doc-missing|build-loop-policy-unset',q): n.add('setup')
    if re.search(r'bootstrap|were skipped|--since',line(b,'0')): n.add('start-exceptions')
    return n
its=OrderedDict((k,need(b)) for k,b in blocks()); N=len(its); C=Counter(x for v in its.values() for x in v)
if __name__=='__main__':
    for r in rows: print('| %d-%d | %s | %d | %s |'%(r[0],r[1],r[4],r[3],r[2]))
    print('total',sum(size.values()),'iterations',N)
    for h,n in size.items(): print('%-17s %6d chars  needed in %3d of %d'%(h,n,N if h=='core' else C[h],N))
    ref=lambda k,s=size: sum(s[h] for h in its[k])
    pt=lambda c:round(c/2.744)
    li=[k for k in its if 'full-cycle' not in its[k]]; fu=[k for k in its if 'full-cycle' in its[k]]
    busy=[k for k in its if {'collect','dispatch'}<=its[k]]
    import statistics as st
    for nm,g in(('light',li),('full',fu),('merges or files, and dispatches',busy),('all',list(its))):
        print(nm,len(g),'core+refs chars: median',st.median(size['core']+ref(k) for k in g),'max',max(size['core']+ref(k) for k in g))
    # Replay over the matched iterations, by session and compaction epoch.
    M=json.load(open('ctx2.json')); T=sum(size.values()); LIM=60000
    for g,ks in (('light',li),('full',fu),('merge or file, and dispatch',busy)):
        q=[x for x in M if x[0] in ks]; print(g,'matched',len(q),'with a load',sum(x[6]>0 for x in q),'started cut',sum(x[1].startswith('cut') for x in q))
    def run(core,refs,reload,tail,always=False):
        added=ctx=0; per=[]; cur=None; have=set(); inctx=0; lost=0; first=set()
        for n,s0,_,_,f,ep,ld in M:
            a=0
            if (f,ep)!=cur:
                cont=f in first and ep>0; first.add(f); cur=(f,ep); have=set(); inctx=0
                if cont or ep>0:
                    inctx=min(core,LIM); a+=0; cutt=core>LIM
                    if cutt and tail: inctx+=core-LIM; a+=core-LIM; cutt=False
                else: inctx=core; a+=core; cutt=False
            elif ld and reload: a+=core*ld; inctx+=core*ld; cutt=False
            if cutt: lost+=1
            for h in (its[n] if refs else ()):
                if always or h not in have: a+=refs[h]; inctx+=refs[h]; have.add(h)
            added+=a; per.append(inctx)
        return added,sum(per)/len(per),lost
    r={h:n for h,n in size.items() if h!='core'}
    PS0=sum(n for a,e,h,n,w in rows if a<282); PS={h:0 for h in r}
    st_=lambda lo,hi: sum(n for a,e,h,n,w in rows if lo<=a<hi)
    PS['always']=T-PS0-st_(558,752)-st_(1154,1299); PS['migrations']=st_(558,605); PS['full-cycle']=st_(605,723); PS['brainstorm']=st_(723,752); PS['weekly']=0; PS['reader-test']=st_(1154,1299)
    for k in its: its[k].add('always')
    r['always']=0
    print('per-step core',PS0,'read every iteration',PS['always'])
    RARE=[h for h in r if C[h]<=10 and h!='always']; rr={h:(r[h] if h in RARE else 0) for h in r}; rs=sum(rr.values()); print('rare',RARE,rs,'left',T-rs,'lines',sum(e-a+1 for a,e,h,n,w in rows if h in RARE),'all refs lines',sum(e-a+1 for a,e,h,n,w in rows if h!='core'))
    print('references per iteration: all',sum(C[h] for h in r)/N,'rare',sum(C[h] for h in RARE)/N)
    print('migrations',[k for k in its if 'migrations' in its[k]],'reader-test',[k for k in its if 'reader-test' in its[k]])
    for nm,x in OrderedDict([('today',(T,None,True,False)),('today + read the cut part back',(T,None,True,True)),('no reload + read back',(T,None,False,True)),
        ('rare blocks only, reload',(T-rs,rr,True,True)),('rare blocks only, references read again every time',(T-rs,rr,True,True,True)),('rare blocks only, no reload',(T-rs,rr,False,True)),
        ('one file per step, reload',(PS0,PS,True,True)),('one file per step, read again every time',(PS0,PS,True,True,True)),
        ('split, reload',(size['core'],r,True,True)),('split, reload, references read again every time',(size['core'],r,True,True,True)),('split, no reload',(size['core'],r,False,True))]).items():
        a,c,l=run(*x); print('weighted/iteration %6d'%(pt(a/len(M))*1.25+pt(c)*0.1*18),end=' | '); print('%-50s added/iteration %6d chars %6d tok | in context %6d chars %6d tok | iterations on a cut copy %d'%(nm,a/len(M),pt(a/len(M)),c,pt(c),l))
```

## Appendix B. Skill text in the conversation, per iteration

Reads the transcripts on this machine and prints counts. Run it first.

```python
# Appendix B: skill text in context per iteration (last ten record days), from local transcripts; prints counts only.
import json,glob,re,os,statistics as st
from datetime import datetime as D,timedelta as T
from collections import Counter
R='/workspace/.worktrees/wt-2026-12-22-dev-cycle-skill-split-design/docs/working/cycles/'
days=sorted(glob.glob(R+'cycle-*.md'))[-10:]
names=[n for d in days for n in re.findall(r'(?m)^## Iteration (\S+)',open(d).read())]
p=lambda s:D.strptime(s[:19],'%Y-%m-%dT%H:%M:%S')
cand={}; cuts=[]; sess={}
MARK='The outer loop. The inner loop'
for f in glob.glob('/home/node/.claude/projects/-workspace/*.jsonl'):
    if os.path.getmtime(f)<D(2026,12,3).timestamp(): continue
    tl=[]; loads=[]; reads=[]; comp=[]; use={}; prev=0; pend=None; ver=set(); model=''
    for l in open(f,errors='replace'):
        try:d=json.loads(l)
        except Exception:continue
        if d.get('isSidechain') or not d.get('timestamp'):continue
        t=p(d['timestamp']); m=d['message'] if isinstance(d.get('message'),dict) else {}
        a=d['attachment'] if isinstance(d.get('attachment'),dict) else {}
        if d.get('subtype')=='compact_boundary': tl.append((t,'none')); comp.append((t,d['compactMetadata']['preTokens'],d['compactMetadata'].get('postTokens')))
        if a.get('type')=='invoked_skills':
            for s in a['skills']:
                if s['name']=='dev-cycle':
                    n=len(s['content']); cuts.append((t.date().isoformat(),n,d.get('version'),model)); tl.append((t,'cut%dk'%(n//1000)))
        if d.get('type')=='user' and d.get('isMeta') and MARK in json.dumps(m): tl.append((t,'full')); pend=t
        if d.get('type')=='assistant':
            u=m.get('usage') or {}; tot=sum(u.get(k) or 0 for k in('input_tokens','cache_creation_input_tokens','cache_read_input_tokens'))
            model=m.get('model') or model
            if tot:
                if pend: loads.append((pend,tot-prev)); pend=None
                use[m.get('id')]=(t,tot); prev=tot+(u.get('output_tokens') or 0)
            for b in m.get('content') or []:
                if isinstance(b,dict) and b.get('type')=='tool_use':
                    s=json.dumps(b['input'])
                    if re.search(r'(\.claude|opt/claude-workflows)/skills/dev-cycle/SKILL\.md',s) and (b['name']=='Read' or re.search(r'sed -n|cat |awk',s)): reads.append(t)
        for n in set(re.findall(r'(?:dev-cycle-|N=|T=|\b)(\d{4}-\d\d-\d\d-\d{4})\b',l)):
            if n in names:
                t0=D.strptime(n,'%Y-%m-%d-%H%M')
                if t0-T(minutes=10)<=t<=t0+T(minutes=15): cand.setdefault(n,[]).append((t,f))
    tl=[x for x in tl if not(x[1]=='none' and any(y[1].startswith('cut') and abs((y[0]-x[0]).total_seconds())<30 for y in tl))]
    sess[f]=(sorted(tl,key=lambda x:x[0]),loads,reads,comp,sorted(use.values()))
rows=[]
for n in names:
    if n not in cand: continue
    # the session that names it most in the window owns it
    f=Counter(x[1] for x in cand[n]).most_common(1)[0][0]; rows.append((D.strptime(n,'%Y-%m-%d-%H%M'),n,f))
rows.sort(); out=[]
for i,(t,n,f) in enumerate(rows):
    nx=min([r[0] for r in rows if r[2]==f and r[0]>t]+[t+T(hours=2)])
    tl,loads,reads,comp,_=sess[f]
    before=[s for a,s in tl if a<=t+T(minutes=1)]; s0=before[-1] if before else 'none'
    during=[s for a,s in tl if t+T(minutes=1)<a<nx-T(minutes=2)]
    rd=sum(t<=a<nx for a in reads)
    ep=sum(a<=t+T(minutes=1) for a,_,_ in comp); ld=sum(t-T(minutes=2)<=a<nx-T(minutes=2) for a,_ in loads); out.append((n,s0,during,rd,f[-20:-6],ep,ld))
print('record days',[os.path.basename(d)[6:16] for d in days]); print('iterations',len(names),'matched',len(out))
print('state at start',Counter(o[1] for o in out))
c=[o for o in out if o[1].startswith('cut')]
print('started on a cut copy:',len(c),'; of them read part of the file back:',sum(o[3]>0 for o in c))
print('none names',[o[0] for o in out if o[1]=='none'][:40]);print('compacted during:',sum(any(s!='full' for s in o[2]) for o in out)); 
bad=[o for o in out if (o[1].startswith('cut') or any(s.startswith('cut') for s in o[2])) and o[3]==0 ]
print('cut for some of the iteration, no read back:',len(bad))
ld=[x[1] for s in sess.values() for x in s[1] if x[1]>0]; print('loads in these sessions',len(ld),'tokens added, median',st.median(ld),'min',min(ld),'max',max(ld))
print('loads per day/iterations',Counter(x[0].date().isoformat() for s in sess.values() for x in s[1]))
print('cuts',sorted(cuts,key=str))
resp=[sum(t<=a<min([r[0] for r in rows if r[2]==f and r[0]>t]+[t+T(hours=2)]) for a,_ in sess[f][4]) for t,n,f in rows]
print('API responses per iteration median',st.median(resp))
gaps=[]
for f,s in sess.items():
    c=[x[0] for x in s[3]]; gaps+=[(b-a).total_seconds()/60 for a,b in zip(c,c[1:])]
print('compactions',sum(len(s[3]) for s in sess.values()),'pre median',st.median(x[1] for s in sess.values() for x in s[3]),'post',st.median(x[2] or 0 for s in sess.values() for x in s[3]),'gap min median',st.median(gaps) if gaps else None)
json.dump(out,open('ctx2.json','w'))
```

## Appendix C. What each wakeup or command added

Each output line is a count, the prompt, the state of the skill text before it, and what was added.

```python
# Appendix C: what each scheduled wakeup or typed command added, by its prompt and by the state of the skill text before it.
import json,glob,re,os
from collections import Counter
c=Counter(); tok={}
for f in glob.glob('/home/node/.claude/projects/-workspace/*.jsonl'):
    st='none'; cur=None; prev=0; fired=False
    def close():
        global c
        if cur: c[(cur['p'],cur['st'],'+'.join(cur['got']) or 'nothing')]+=1; tok.setdefault((cur['p'],'+'.join(cur['got']) or 'nothing'),[]).append(cur.get('d',0))
    for l in open(f,errors='replace'):
        try:d=json.loads(l)
        except Exception:continue
        if d.get('isSidechain'):continue
        m=d['message'] if isinstance(d.get('message'),dict) else {}; k=m.get('content'); a=d['attachment'] if isinstance(d.get('attachment'),dict) else {}
        if a.get('type')=='invoked_skills' and any(s['name']=='dev-cycle' for s in a['skills']): st='cut'
        if d.get('subtype')=='scheduled_task_fire': fired=True
        if d.get('type')=='user':
            t=k if isinstance(k,str) else ''.join(b.get('text','') for b in k or [] if isinstance(b,dict))
            g=re.search(r'<command-name>/(loop|dev-cycle)</command-name>',t)
            if g: close(); cur={'p':('scheduled ' if fired else 'typed ')+'/'+g[1],'st':st,'got':[],'p0':prev,'n':0}; fired=False
            elif cur and d.get('isMeta'):
                x='FULL dev-cycle' if 'The outer loop. The inner loop' in t else 'dev-cycle note' if 'dev-cycle is already loaded' in t else 'loop note' if '/loop is already loaded' in t else 'loop text' if t.startswith('# /loop') else ''
                if x and x not in cur['got']: cur['got'].append(x)
                if x[:4]=='FULL': st='full'
        if d.get('type')=='assistant':
            u=m.get('usage') or {}; tot=sum(u.get(q) or 0 for q in('input_tokens','cache_creation_input_tokens','cache_read_input_tokens'))
            if tot:
                if cur:
                    cur['n']+=1; cur['d']=tot-cur['p0']
                    if cur['n']>40: close(); cur=None
                prev=tot
    close()
for k,v in sorted(c.items(),key=str): print(v,k)
```
