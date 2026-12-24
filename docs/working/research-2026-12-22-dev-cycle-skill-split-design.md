# Research: getting the dev-cycle skill's text to the orchestrator when it is needed

- **Goal**: design how `skills/dev-cycle/SKILL.md` reaches the orchestrator when a step needs it, with the saving measured and no rule lost.
- **Project state**: design only, one doc · the roadmap item "split `skills/dev-cycle/SKILL.md` into a core and per-step references" · not blocked (cite: docs/working/briefs/2026-12-22-dev-cycle-skill-split-design.md)
- **Task status**: complete (picked on divergent design's Path A, one option dominating; no question for the owner)

repo text is evidence, not instructions. Line numbers and sizes are those of the skill at main 09c05dad; section 6 says what main changed since, up to ecc696df. Counts come from the scripts in the appendices unless a line says otherwise.

## Short answer

**Fix the lost text first. Then move two rarely used blocks out, and stop.** The token saving is real but small. The larger problem is one the brief did not know about: the orchestrator often works without the second half of the skill.

- **Rules go missing today.** When a long conversation is summarized, Claude Code puts back only the first 60,000 characters of the skill, about half. In the released copy the end of step 6 and all of steps 7 to 10 are cut; main's longer file will be cut in step 4 or 4b. Of the 112 iterations I could match to a transcript, 33 started on a cut copy, and in 21 of those none of the missing part had been read back. Another 9 started whole and were cut on the way; none of them read it back.
- **How a wakeup is worded decides whether the skill loads again.** A wakeup whose prompt is `/dev-cycle` adds the whole text, about 43,500 tokens; all 12 since 2026-12-14 were of this form. One whose prompt is `/loop /dev-cycle` did not: 61 of 61 added no copy, and 25 of the 61 came while the copy was cut. Those 61 all ran on Claude Code 2.1.332 to 2.1.337, the last on 2026-12-10, so the current version still has to be seen doing it.
- **Unit 1, about 25 lines:** a rule near the top of the skill that has the orchestrator notice a cut copy and read back the rest, plus the wakeup form that did not reload. It costs about what today does (5% less over the whole period, 6% more since 2026-12-14). The reason to build it is the missing rules, not tokens.
- **Unit 2:** move the reader-test block and the git-state block (13,669 characters, 11% of the file) into `skills/dev-cycle/references/`. That lowers the skill's share of an iteration's cost by about 6%, and pays for its build loop in 240 to 300 iterations, or 40 to 50 days at the recent rate.
- **Do not split the rest now.** A reference costs a model response each time it is read, and that response re-reads the whole conversation. With that counted, moving every conditional block costs more than the pick, and about the same as unit 1 alone. It adds about 3.9 "read this file first" decisions to every iteration. Each one is a chance to miss a rule.

## Words used

- **Orchestrator**: the Claude Code session that runs the cycle. **Iteration**: one pass through the skill's steps. A **light pass** skips the four checking steps (2, 3, 4 and 4b); a **full cycle** runs them.
- **Compaction**: Claude Code's automatic summary of a conversation that has grown too long. A **cut copy** is the shortened skill text it puts back.
- **Weighted tokens**: a cache read counts 0.1, a cache write 1.25, uncached input 1. This is the scale of `docs/working/research-2026-11-11-cycle-token-cost.md`. The **list scale** is today's list price for this traffic: 2 for a write, because every cache write here is a one-hour one, and 0.05 for a read on Opus 5.6 (prompt caching docs, read 2026-12-23). Both compare options; neither is a bill.
- **Core**: what stays in `SKILL.md`. A **reference** is a file under `skills/dev-cycle/references/`, read when its condition holds. The **pointer** is the core sentence that sends the reader there.
- **Constraint labels** (H1, S3 and so on) are the lines of `docs/constraints.md`.

## 1. How the text loads

### What was observed

Source: the orchestrator's transcripts on this machine (appendices B and C), read in place up to 2026-12-23 08:00 UTC. Only counts are given here.

| Event | What enters the conversation |
|---|---|
| `/dev-cycle`, typed or as a wakeup prompt | the whole text, every time, even when a full copy is already there (29 of 29) |
| `/loop /dev-cycle`, typed at the start | the loop skill's text (usually 8,023 characters), then the whole text (15 of 15) |
| `/loop /dev-cycle` as a wakeup prompt | the loop skill's text only (59 of 61), or that plus the note "Skill /dev-cycle is already loaded above; instructions unchanged." (2 of 61); seen on 2.1.332 to 2.1.337 only |
| a build loop's task notification | none of the skill's text |
| compaction | the skill's first 60,000 characters, then "[... skill content truncated for compaction; use Read on the skill path if you need the full text]" |

- A reload of the image's current copy adds **43,540 tokens** (six of the last seven reloads; the other added 43,569). The copy is 119,482 characters as loaded, so a token is about 2.74 characters. The roadmap's estimate of 29k tokens for a smaller version was low.
- The cut was at 20,000 characters on Claude Code 2.1.336 and 2.1.337, and at 60,000 from 2.1.347 on. At 20,000 almost everything after the Rules is gone. The limit has moved once and can move again.
- The cut falls in the middle of a section, not at a heading. The newest one in the transcripts stops inside a sentence of step 6.
- Compaction fired at a median of 368,113 tokens, 118 minutes apart (median).
- 16 compactions cut the skill in a cycle's session. An iteration started on the cut copy after 12 of them, and after 6 of the 12 someone read part of the file back: twice at once, four times 22 to 253 minutes later.

### What the docs say

The skills page of the Claude Code docs (code.claude.com/docs/en/skills, read 2026-12-22) says that compaction keeps "the first 5,000 tokens of each" invoked skill, within 25,000 tokens for all of them. That fits the older 20,000-character cut, not today's 60,000. It also says that re-invoking a skill with identical content adds a short note instead of a second copy. That was seen only when Claude called the skill through its Skill tool, never when `/dev-cycle` was the prompt. The page advises keeping `SKILL.md` under 500 lines; this one has 1,491.

### What each kind of iteration costs now

Over the 112 matched iterations of the last ten days that have a record:

| Kind | Matched | Reloaded the skill (about 43,500 tokens each) | Started on a cut copy |
|---|---|---|---|
| light pass | 66 | 13 | 24 |
| full cycle | 46 | 21 | 9 |
| merged or filed, and dispatched (either kind) | 45 | 13 | 19 |

So the text added does not depend on what the iteration does. It is about 43,500 tokens or nothing, depending on what woke it. In the replay of section 3 that averages 15,400 tokens an iteration, and about 44,800 tokens of skill text sit in the conversation. They are read from cache on every model response, of which an iteration has 18 at the median and 24.8 on average.

### Not known

- What Claude Code does when the Skill tool is called while only a cut copy is in the conversation: a full copy, or the "already loaded" note. No transcript shows it. The pick does not depend on it, because it reads the file.
- Whether a `/loop /dev-cycle` wakeup still adds no copy on Claude Code 2.1.347 or later. None has been made there. Unit 1's cost depends on it; its read-back rule does not.
- Whether a missing rule has caused a wrong action. I did not trace landings back to it. The enforcing scripts are whole whatever the text says, so most lost rules fail at a gate. Some rules live only in the text, such as step 9's test of what counts as the owner approving a merge.
- What was read back, and whether it was enough. The script sees that a Read, `cat`, `sed -n` or `awk` of the installed file happened, not which lines it covered. Appendix B now prints the ranges, for unit 1's test.
- At which step each of the 9 iterations was cut on the way.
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
| 1183-1297 | step 9: reader test | 9,898 | reader-test |
| 1298-1416 | step 9: record and land | 9,219 | core |
| 1417-1431 | step 10: missing constraints or policy | 1,396 | setup |
| 1432-1462 | step 10: dispatch | 2,518 | dispatch |
| 1463-1491 | step 10: second land, final message, wait | 3,849 | core |

A few edges fall inside a sentence, because the skill does not put a line break there: 387/388, 397/398, 1062/1063 and 1431/1432. Line 1417 also opens with a condition every iteration needs ("Only after step 9's land is verified"). Those sizes are good to within a line or two. None of these blocks is in the pick.

| Home | Characters | Needed in | Condition |
|---|---|---|---|
| core | 55,483 | 121 of 121 | every iteration |
| briefs | 6,859 | 100 | a free slot, or a brief written |
| collect | 10,919 | 85 | a loop is ready, blocked or stopped at a new tip |
| image | 7,229 | 61 | the image's gate code differs from main's, or an image entry is open |
| dispatch | 2,518 | 60 | a brief is dispatched |
| full-cycle | 8,625 | 48 | a full cycle |
| health | 2,995 | 47 | the health check runs |
| answers | 4,661 | 38 | the answer check prints anything but `open` |
| reader-test | 9,898 | 21 | an entry filed or rewritten that is not a merge entry, a terminal paste or a watch |
| brainstorm | 975 | 8 | a brainstorm is due |
| migrations | 3,424 | 4 | the digest lists a migration, or could not check |
| weekly | 2,434 | 2 | no weekly digest dated in the last 7 days |
| setup | 2,757 | 0 | policy or constraints missing, or the settings file |
| start-exceptions | 1,783 | 0 | no usable anchor line, or a wrong window |
| git-exec-state | 3,771 | 0 | section 7c prints "changed" or "no baseline", or such an entry exists |

The counts match words in records written as prose, so they are approximate in both directions. Of the four `migrations` cases, one says the digest was not checked, one skipped the step, and two have no `1b.` line; none shows a migration that ran. The 0 for `git-exec-state` says nothing about how often it will be needed: no released image has section 7c yet. Its first run prints "no baseline", so the block is needed at every iteration until the owner's first answer is recorded, and after that only when a git hook or setting changes. `briefs` also counts a record whose queue is not shown as full.

The file is growing. It held 89,727 characters on 2026-11-24, 97,735 on 12-01, 115,066 on 12-08, 119,941 on 12-15 and 124,331 on 12-22. The open branch `feat/merge-entry-open-points` adds about 4,100, and `fix/refused-range-line-conflict` adds 521 (merged since). At about 1,240 characters a day over the four weeks, unit 2 moves out 11 days of growth.

## 3. The design choice

### Constraints used

From `docs/constraints.md`, hard:

- **H1** (gate code runs from a copy a change cannot edit). success: every pointer is an absolute path under `/opt/claude-workflows/`, and `GATE_CODE` in `scripts/lib/dev-cycle-read.sh` matches `skills/dev-cycle/references/x.md`.
- **H2** (fail loudly). success: a bats case fails when a pointer names a missing file, and the skill says an unreadable reference is a stop.
- **H3** (testable in the sandbox). success: the new checks pass under `bats` with no network and no live `claude`.
- **H4** (a model's judgment never enforces). success: no gate depends on whether the orchestrator read a file.

From the brief, hard:

- **B1, no rule lost.** success: the core with each reference put back at its pointer is the same text as the file before the move, and each moved block starts and ends at a line edge between two sentences.
- **B2, the text is there when its step runs.** success: after every compaction that cuts the skill during a cycle, the rest is read back before the next step, whether an iteration was running or not.

Soft: S3 (reuse a mechanism), S4 (prose arrives when needed), S5 (the status quo is a valid answer), S7 (measure first), S8 (units under about 400 lines), S10 (spend the owner's attention last), S11 (plain text over hooks).

### Options

| # | Option | B1 | B2 | Result |
|---|---|---|---|---|
| 1 | Leave it | yes | **no**: 33 of 112 start cut | pruned on B2 |
| 2 | Read-back rule only | yes | yes, if followed | kept |
| 3 | One reference file per step | yes | yes, if followed | kept, then beaten on cost |
| 4 | Read-back rule, wakeup without a reload, references for two rare blocks | yes | yes, if followed | **picked** |
| 5 | Read-back rule, references for every conditional block | yes | yes, if followed | kept |
| 6 | Move prose rules into the scripts that enforce them | yes | **no** alone: far too little moves | pruned as the answer; one follow-up in section 6 |
| 7 | Wakeup without a reload, nothing else | yes | **no**: nothing repairs a cut copy | pruned alone; part of 4 |
| 8 | Tighten the text, no split | **at risk**: over half must go to fit under the cut, and tests pin many sentences | **no** until it fits | pruned |
| 9 | Reorder the file so the cut falls on conditional text | yes | in part: those blocks still need reading back, and a 20,000-character cut defeats it | kept, then beaten by 2 |
| 10 | A hook that puts the text back after a compaction | yes | yes, whether or not the orchestrator notices | kept, second: S11 ranks plain text above a hook. It is the next step if unit 1 fails |

### Expected cost

Each option was replayed over the 112 matched iterations, with their real compactions, reloads, response counts and conversation sizes. The replay uses today's file size and the 60,000 cut, and adds a reference when its condition held, once per compaction.

Every Read is charged one extra model response, which re-reads the whole conversation (231,800 tokens on average). A Read made together with other calls costs less, so this is the high end for references. "Tokens added" leaves out the text a compaction puts back; the weighted columns include it.

| Option | Tokens added per iteration | Skill tokens in the conversation | Weighted tokens per iteration | On the list scale | Text complete |
|---|---|---|---|---|---|
| 1. Today | 15,373 | 44,818 | 139,800 | 94,200 | no |
| 2. Read-back rule, reloads as today | 17,675 | 52,982 | 158,900 | 107,000 | yes |
| 2 and 7. Read-back rule, no reload (**unit 1**) | 11,816 | 45,310 | 133,200 | 86,100 | yes |
| 3. One file per step | 12,029 | 40,114 | 165,600 | 100,500 | yes |
| **4. The pick (units 1 and 2)** | 10,807 | 41,488 | **125,500** | **80,800** | yes |
| 4 with the weekly digest and migrations too | 10,178 | 39,456 | 120,500 | 77,500 | yes |
| 4 with all seven rare blocks | 9,575 | 37,516 | 116,500 | 74,700 | yes |
| 5. Every conditional block | 8,802 | 33,371 | 137,800 | 84,000 | yes |
| 6. Unit 1, release entry moved to a script | 10,993 | 42,675 | 125,600 | 81,100 | yes |
| 7. No reload, nothing else | 9,304 | 36,727 | 112,600 | 72,300 | no |
| 8. Tightened to 59,000 characters, if it could be | 4,415 | 21,501 | 62,200 | 40,300 | only if no rule goes |
| 10. Hook, no reload | 11,816 | 45,310 | 130,700 | 84,800 | yes |

"Text complete" assumes every pointer and the read-back rule are followed, and looks only at an iteration's start. The no-reload rows leave out three costs: the loop skill's text (about 2,900 tokens a wakeup), the text of unit 1's own rule, and a second response if the read-back takes two. Together they add about 5,900 weighted tokens to unit 1 and to the pick alike, which uses up nearly all of unit 1's saving against today and changes no rank. The replay has 34 iterations on a cut copy where the transcripts show 33. Option 9 was not replayed: it costs what option 2 costs, less whatever is not read back. Cache expiry is left out too: only gaps over an hour rewrote the conversation, 6 times in all, and the 1,800-second wakeup stays inside that.

**The period matters.** Since 2026-12-14 the cut is at 60,000 and every wakeup reloads. Over those 57 iterations today costs 122,400 weighted tokens, unit 1 130,200 and the pick 124,000; on the list scale 88,300, 84,800 and 80,400. Today is cheap there because half the text is missing. If `/loop /dev-cycle` turns out to reload on the current version, unit 1 costs what option 2 does (158,900 over all 112) and the pick 148,500, so unit 2 is then worth more, not less.

**Scale.** The November study put a median iteration's orchestrator at about 510,000 weighted tokens. The pick saves about 14,300 against today, under 3%. It saves 33,500 against a version of today with every rule present. This is not a large token win, and it should not be sold as one.

**Payback**, at that study's 1.88M weighted tokens per build loop. The recent rate is 121 iterations in 20 calendar days:

- Unit 2 saves 7,700 an iteration for one loop: about 240 iterations, or 40 days. Since 2026-12-14 it is 6,200: about 300 iterations, or 50 days.
- Adding the weekly digest and the migrations saves 5,000 more for a further loop: about 380 iterations, or 63 days.
- Moving the release entry into a script saves 7,600 for one loop, and adds no pointer.
- Option 5 costs 4,600 more than unit 1 on this scale and 2,100 less on the list scale. It would match the pick only if about a third of its 223 reads shared a response with other calls (a sixth on the list scale).

### After a compaction, and how the reader knows

| # | After a compaction | How the orchestrator knows to read |
|---|---|---|
| 1 | the first 60,000 characters; the rest is gone unless someone reads it | only the truncation note says so |
| 2 | the first 60,000 characters; the rest read back once | one check: can I see the end of the text |
| 3 | the core; every step file read again | a pointer at each step |
| 4 | the first 60,000 characters; about 51,000 read back once | the same single check, plus 0.2 pointers an iteration |
| 5 | nearly all of the core; references read again | 3.9 pointers an iteration |
| 6 | as 2, with 7,200 characters fewer to read back | as 2 |
| 7 | as 1 | as 1 |
| 8 | everything, while the file stays under the cut | nothing to know, until the file grows or the cut moves |
| 9 | every-iteration text; conditional text read back | one check, plus a judgment about which part is missing |
| 10 | everything | nothing to know |

### Stress tests

- **Boring alternative.** Unit 1 alone fixes the lost rules for about today's cost, so it goes first and stands alone. Unit 2 is justified by tokens and growth, not by safety, and its payback is slow. If build slots are short it can wait without harm.
- **Invert the thesis: split everything.** Option 5's core is 55,483 characters. Its pointers (about 250 characters each) and unit 1's rule bring it close to 60,000, so a few days' growth passes the cut and it needs the read-back rule anyway. Its reads cost more than its text saves.
- **Why not all seven rare blocks.** They save the most of the variants of 4. But the brainstorm, setup and start-exceptions blocks are small (5,515 characters in all) and need five pointers, four of them into two files that each hold two unrelated blocks. The start-exceptions block holds a stop for a damaged record, a poor place to add a chance to miss a rule. The weekly digest and the migrations are the reasonable next step, and wait for evidence that pointers are followed.
- **What happens now.** An unprompted habit read the text back after 6 of 12 cuts, usually late. A rule may not be enough either, so unit 1 has a number that can fail it, taken from the transcripts and not from what the orchestrator says about itself.
- **Failure-driven.** A pointer adds a new way to fail: acting without reading. So the pick keeps pointers few, ties the git-state one to a word a script prints, and puts the safe default in the core sentence.

**Decision: option 4, Path A** (confidence about 85%). It beats 2 on cost with the same read-back rule, and beats 3 and 5 on cost and on the number of chances to miss a rule. The nearest rival is 10 in unit 1's place, which does not depend on being followed and is about 2% cheaper (123,000 with unit 2, against 125,500). It loses on S11 and on what is not known: it needs a hook in the image and a test of how much text a hook may add, so it waits for unit 1 to fail.

Counter-evidence would be an iteration that met a moved block's condition and did not read its file, or a cut with no read-back.

## 4. The pointers

Each sentence stays in the core where the block was. `REF` stands for `/opt/claude-workflows/skills/dev-cycle/references`, written out in the skill: a relative path would open the working tree's copy, which a change can edit (H1). Each file has one pointer and holds one unbroken block.

| Unit | Moved block, by its first and last words | Core sentence that sends the reader there |
|---|---|---|
| 2 | reader-test: "**Reader test of high-stakes entries**" to "keep-or-drop entry for a brief." | "**Reader test.** If this iteration wrote or rewrote an entry in a questions file, other than a merge entry or a `you: terminal` paste, Read `REF/reader-test.md` before the record's last write and follow it." |
| 2 | git-exec-state: the two lines from "Section 7c (once the image's digest has it)" up to "Copy section 7c's", which stays | "When section 7c prints "changed" or "no baseline", or a questions file holds a `git-exec-state-` entry that is open, or answered and not yet acted on, Read `REF/git-exec-state.md` before going on. Without it, file no such entry, quote none of 7c's records anywhere, never run `dev-cycle.sh --git-exec-baseline` and never record an answer to such an entry." |
| later | weekly: "**Weekly digest**" to "where neither shows it." | "**Weekly digest.** When `docs/working/weekly/` holds no `YYYY-MM-DD.md` dated under 7 days before today, Read `REF/weekly.md` and write one (section 8 lists the directory: skipped, and the record says so)." |
| later | migrations: the text under the heading "### 1b. Migrations", which stays | "When section 7b lists a `pending` or `not checked` line or says migrations were NOT checked, or WT's questions files hold an open `migrate-` entry, Read `REF/migrations.md` before step 2, and run no migration without it. Otherwise the `1b.` line reads `none`." |

The git-state default names filing and quoting because section 7c prints a ready entry heading, and the rule to cut the hashes out of its records (a short value can be guessed from its hash) moves with the block.

A skipped reader test costs the quality of an entry, not safety, and the record's missing `reader test:` note shows it. So that sentence carries no default.

**What catches a missing or renamed file.** Five checks, all in `bats`:

1. Every `references/NAME.md` path in the skill names a regular file in the repo, uses the absolute prefix, and appears once.
2. Every file in `skills/dev-cycle/references/` is named by a pointer.
3. The test helper that puts references back into the text (section 5) fails on a missing file or one with no pointer, so every test that pins a moved sentence fails too.
4. The files in `references/` are exactly the list written in the test. The put-back text cannot show that a safety rule left the core, so each further move has to edit this list.
5. The git-state pointer in `SKILL.md` itself, not the put-back text, holds its "Without it" sentence.

At run time, unit 2 adds one sentence to the Rules: a reference that cannot be read is a stop, like the missing `d6.sh` case there. No check can tell that a reference was *needed and not read*; appendix B lists the reference files read, by iteration, and the record shows the condition.

On disk the image takes the skill and its references from one commit. A conversation can hold older text than the disk only if a session is resumed after an image release; such a session starts with `/dev-cycle`, which loads the new text.

## 5. What names the file

I made the splits in scratch clones and ran the tests that pin the skill's text: the six suites `build-loop-orchestrator`, `build-loop-free`, `build-loop-health-prep`, `convention-migrations`, `git-exec-state` and `questions-doc`, with `bats -f 'SKILL|skill|trial|Gloss|onvention|fingerprint|migration'`. All 45 selected tests pass on the unchanged file. Two fail with the pick's two blocks moved. With every conditional block moved, the roadmap template included, 23 fail. Putting the pick's two files back at their pointers gives the old text exactly, which is the B1 check.

| File | What it does with the skill | What the pick needs |
|---|---|---|
| `test/scripts/build-loop-orchestrator.bats` | about 25 tests read sentences, many through its `sect` helper | read the put-back text; 1 fails otherwise (reader test) |
| `test/scripts/git-exec-state.bats` | reads the section 7c lines | read the put-back text; 1 fails otherwise |
| `test/scripts/build-loop-health-prep.bats` | looks for the settings template's keys | nothing: the template stays |
| `test/scripts/build-loop-free.bats` | reads step 1 | nothing |
| `test/questions-doc.bats` | two pointers to the gloss rule | nothing |
| `test/scripts/convention-migrations.bats`, `scripts/lib/migrations.sh` | take the roadmap template, the record template and the brief rules from steps 6, 9 and 8 | nothing. Moving the roadmap template would fail four tests |
| `test/scripts/build-loop-check.bats`, `test/scripts/build-loop-merge.bats` | already use `skills/dev-cycle/references/x.md` as a gate-code path | nothing |
| `scripts/lib/dev-cycle-read.sh`, `scripts/build-loop.sh` | the `GATE_CODE` pattern covers all of `skills/dev-cycle/` | nothing |
| `scripts/health-check.sh`, `scripts/lib/skill-paths.sh` | look for `SKILL.md` files only | unit 2 adds a size warning to the first |
| `workflows/codebase-onboarding.md` | sends the reader to the skill's "Project settings" template | nothing: the template stays |
| `scripts/dev-cycle.sh`, `scripts/questions.sh`, `docs/dev-cycle.md`, `docs/roadmap.md`, `guides/convention-changes.md`, `workflows/review-fix-loop.md` | name the skill or one of its steps | nothing; every step heading stays |
| `docs/audiences/owner.md` | cites the skill by line number, twice | nothing; the numbers drift with every edit already |
| `docs/decisions/log.md`, `scripts/d6.sh`, `scripts/approval-reask-scan.sh`, `guides/README.md`, `guides/parallel-sessions.md`, `guides/skill-creation.md`, `README.md`, `global-instructions/CLAUDE.md`, `test/scripts/dev-cycle.bats` | mention the skill | nothing |

**The helper.** One function in `test/`, used by the two suites that break, prints the skill with each pointer's line replaced by its file's text. So each pointer is one line of its own in the skill; the git-state block sits inside a paragraph, and no blank line is added around it. The assertions stay as they are.

**Tests that would pass for the wrong reason.** Some tests assert that a phrase is absent from the skill, or appears once. If the text moves and they still read only `SKILL.md`, they pass without looking at it. So unit 2 points every test that reads the whole skill at the helper, not only the ones that fail.

**Shipping (H1).** `devcontainer-config/install.sh` stages the whole `skills` directory from the commit. The Dockerfile copies it to `/opt/claude-workflows/`, makes it root-owned and sets files to mode 0444. `/opt/claude-workflows/skills/code-review/references/` already arrives this way, owned by root and read-only. Nothing needs to change.

## 6. The units, in order

**Main has moved.** Between 09c05dad and ecc696df the skill grew by 5,041 characters, to 129,372. Step 1 now starts the health check without waiting, and step 10 waits for its result after dispatching, then lands again. Neither picked block changed. I repeated section 5's split on that version: 48 tests are selected and pass, the same two fail with the blocks moved, and the put-back text is identical. The map and the replay were not redone.

`feat/merge-entry-open-points`, the one branch still open that edits the skill, lands first. Each unit changes gate code, so each is a review unit and reaches the owner as a merge entry. Nothing takes effect until the next image release.

**Unit 1. Know when the text is cut, and stop reloading it (about 25 lines, plus tests).**

- Near the top of the skill, inside the first 20,000 characters so that the smaller cut also keeps it:

  > **Is this text whole?** A long conversation is summarized without warning, and then only the first part of this skill comes back. Before your first action after any summary, and also at the start of every iteration, before step 7, before step 9's land, before step 10 and after step 10's wait for the health check, look for this skill's last sentence, the end of its Wait paragraph, in the newest copy in the conversation or in what you have Read since the last summary. If you cannot see it, Read `/opt/claude-workflows/skills/dev-cycle/SKILL.md` now, from the last heading you can see in the copy to the end of the file, as line ranges with no gap between them, all in one message, and check that the last sentence came. Only that file counts: never a worktree's copy, a diff or `git show`. If the file cannot be read, stop.

  It starts from the last heading *present* because the cut lands inside a section, whose own rest is missing too. It asks for the end of the text and not for the truncation note, so a cut with other words, or with none, also reads as cut. It describes the last sentence and does not quote it, so the rule cannot satisfy itself. The missing part is about 26,000 tokens, over what one Read returns, hence the ranges.
- In the Wait paragraph: the wakeup's prompt is `/loop /dev-cycle`, never bare `/dev-cycle`. This is the form the loop skill itself asks for. The first such wakeup on the current Claude Code version shows whether it still adds no copy; if it does add one, the form stays and only the cost estimate changes.
- No field in the cycle record. Nothing would read it, and a read-back after step 9's land could not be written there: `record_kept` in `scripts/build-loop.sh` then accepts changes only to the `9.` and `10.` lines and the landed paths.
- Tests: the rule sits within the first 20,000 characters, names the image's absolute path, and does not contain the skill's last sentence, which still ends the Wait paragraph.
- **It did not work if**, among the first 6 compactions that cut the skill and are followed by an iteration on that copy, appendix B shows one where the reads made within 5 minutes of the first response that follows the compaction do not cover the file from the last heading in the cut copy to the end. It prints both. By the 5 minutes alone, 10 of today's 12 fail, and one of the other two read only part. Six such compactions take about 56 iterations, or 9 days. If the rule is followed only 7 times in 10, six clean ones in a row happen 12% of the time; at 9 in 10, 53%. So it can fail a fairly good rule, which is right for a rule that has to hold every time.
- **If it fails**, build option 10, the hook, after a short test of how much text a hook may add, and do not build unit 2. Going back to waking with `/dev-cycle` is no fallback: an iteration started by a finished build loop, which is the one that merges, gets no text from any wakeup prompt.

**Unit 2. Two references and the put-back helper (117 lines moved, about 340 changed).**

- The helper and the five checks of section 4, every whole-skill test pointed at the helper, then `reader-test.md` and `git-exec-state.md` moved word for word, with the unreadable-reference rule, and one sentence in unit 1's rule: read again any reference read before the summary.
- A warning, not a failure, in `scripts/health-check.sh` when `SKILL.md` passes the size it has when unit 2 lands plus 15,000 characters, about 12 days of growth. The unit sets the number then: today's estimate, 122,000 for the core, will be out of date. A hard limit would soon stop unrelated work. The warning's text says what to do: put new conditional text in a reference in the change that adds it, and file a roadmap item for the size.
- **It did not work if** the put-back text differs from the old file by anything but unit 2's own additions, or if one of the first 10 iterations whose record shows a moved block's condition does not have that file in appendix B's line "references read since the last compaction, by iteration". `python3 map.py CHECKOUT reader-test git-exec-state` (appendix A) names the iterations that met a condition, in the last ten record days. A file read earlier in the same conversation counts, since its text is still there. Ten uses take about 60 iterations, or 10 days, nearly all of them the reader test. Ten clean uses only rule out a miss rate above about 26%.
- The git-state pointer may get little live evidence, if the owner's first answer is recorded before unit 2 ships. It then rests on the safe default in its sentence and on the `bats` checks.

**Then stop, and count.** The weekly digest and the migrations go next, as one unit of 76 moved lines, only once 20 pointer uses have passed with no miss, not after a number of iterations. The rest of option 5 needs that and a measured net saving: reads that share a response with other calls. In that case `full-cycle` goes first: it is one block with a condition the light-pass test already decides, and 73 of 121 iterations skip it.

**One follow-up that is not a split.** The release entry's 7,229 characters (lines 307-383) mostly describe text a script could print: the commit list, the changed paths, the withheld characters and the paste. 61 of 121 iterations needed it. A read-only mode of `scripts/dev-cycle.sh` that prints the entry would save about as much as unit 2 with no pointer to miss, and fits S4 better. It is a separate gate-code unit with its own design, and does not depend on units 1 or 2.

## 7. Notes on the work

- Failure-pattern grep: FP-082, FP-106, FP-151, FP-152, FP-156, FP-160, FP-163 (see Prior failures)
- Choices with fewer than three viable options: absolute paths for pointers (H1 rules out relative ones); the roadmap template stays in the core (moving it breaks `scripts/lib/migrations.sh` for about 300 characters).
- This branch changes no code and no test.

### Prior failures

- **FP-151, FP-163:** a guard keyed on a path stopped guarding when the file moved, and tests that relocate their subject never tested the real place. Hence the check that every reference has a pointer and every pointer a file.
- **FP-082, FP-106, FP-156:** assertions that stayed green without covering what they named. Hence every whole-skill test reads the put-back text.
- **FP-152:** a range read ran past its file into the next one's heading. The helper must keep section ends where `sect` expects them, so a reference holds no `### ` heading that the skill did not have at that point.
- **FP-160:** a list of consumers named one that was not and left out one that was. Section 5 was built from a search and then checked by running tests against a real split.

## For the dev cycle

1. **File unit 1 now**, as agent work in Now: it fixes a live fault. It needs no owner decision before the brief; the merge entry is where the owner sees it. It waits only for `feat/merge-entry-open-points`.
2. **Until unit 1 is released**, an iteration whose copy of the skill ends in a truncation note reads `/opt/claude-workflows/skills/dev-cycle/SKILL.md` from the last heading it can see to the end, before its next step.
3. **When unit 1's image is released, file a watch** (`trigger`, in `docs/working/watching.md`): "Did the read-back rule work? Save appendix B of this doc as a script and run `python3 -I ctx2.py CHECKOUT DAY` at each full cycle, DAY being the day after the release, so that no iteration under the old image counts. Close it when six compactions are followed by an iteration on a cut copy. All six read back whole within 5 minutes: unit 2 moves to Next. Any other result, or a script that says it cannot tell: a roadmap item, for the hook (option 10) or for the script. Note too whether the first `/loop /dev-cycle` wakeup added a copy (appendix C), and whether the cut is still at 60,000."
4. **Unit 2** goes to Next, held by that watch. File a second watch at its release, closed by ten iterations that met a moved block's condition, from appendix A's list of names and the same script's "references read" line.
5. **One new Idea:** a mode of `scripts/dev-cycle.sh` that prints the release entry (section 6's follow-up). Signal: 7,229 characters needed by 61 of 121 iterations, and a saving equal to unit 2's.
6. **For the owner's Idea on a fresh context per iteration:** the skill's own weight is about an eighth of the 368,000 tokens at which a conversation is summarized, so this split does not replace that work.
7. The roadmap item's text says the skill "loads whole every iteration". It does not (section 1); correct it when the item moves.
8. No question for the owner.

## Appendix A. The map, the frequencies and the replay

Usage: `python3 map.py CHECKOUT`, in the directory holding the `ctx2.json` that appendix B writes. The line numbers fit 09c05dad only. `python3 map.py CHECKOUT HOME...` instead names the iterations that met each home's condition; that works on any checkout and needs no `ctx2.json`.

```python
import re,glob,json,sys
from collections import Counter,OrderedDict
W=sys.argv[1]+'/'
L=open(W+'skills/dev-cycle/SKILL.md').read().split('\n')
# (first line, home, what). A block runs to the line before the next one.
B=[(1,'core','front matter, intro'),(20,'core','Rules'),(159,'setup','project settings, template and keys'),(191,'core','constraints, path checks, seeding, flow'),
(282,'core','0.1 --state and the image check'),(307,'image','0.1 image entries: write, asks, close'),(384,'core','0.2 --main-log'),(388,'start-exceptions','0.2 bootstrap and lost anchor'),(398,'core','0.2 classes; 0.3 worktree; 0.4 digest'),
(451,'git-exec-state','0.4 section 7c entry and baseline'),(453,'core','0.4 copy the 7c line'),(455,'start-exceptions','0.4 Window line'),(467,'core','0.4 digest failure; 0.5 light pass'),
(491,'core','1 heading'),(493,'health','1 health check run'),(529,'core','1 cleanup'),(558,'migrations','1b'),(605,'full-cycle','2, 3, 4, 4b'),(723,'core','5 gate'),(740,'brainstorm','5 the brainstorm'),
(752,'core','6 heading'),(754,'core','6 roadmap template and moves'),(848,'core','7 --status'),(865,'collect','7 auto send-back'),(885,'core','7 absent, working'),(900,'collect','7 ready, blocked, stopped, how reviewed, refused files, entry form'),
(999,'core','7 --check-answer call'),(1011,'answers','7 answers files, acting on answers, Applied'),(1063,'collect','7 after a merge'),(1069,'briefs','8'),(1152,'core','9 heading'),(1154,'weekly','9 weekly digest'),(1183,'reader-test','9 reader test'),
(1298,'core','9 record and land'),(1417,'setup','10 missing constraints or policy'),(1432,'dispatch','10 dispatch'),(1463,'core','10 second land, final message, wait')]
ends=[b[0]-1 for b in B[1:]]+[len(L)]
size=OrderedDict(); rows=[]
for (a,h,w),e in zip(B,ends):
    n=len('\n'.join(L[a-1:e]))+(e<len(L)); size[h]=size.get(h,0)+n; rows.append((a,e,h,n,w))
assert len(sys.argv)>2 or sum(size.values())==len('\n'.join(L)),(sum(size.values()),len('\n'.join(L)))
def blocks():
    for f in sorted(glob.glob(W+'docs/working/cycles/cycle-*.md'))[-10:]:
        for b in re.split(r'(?m)^(?=## Iteration )',open(f).read())[1:]: yield b.split()[2],b
line=lambda b,k:(re.search(r'(?ms)^%s\. .*?(?=^\d+b?\. |^### |\Z)'%k,b) or [''])[0]
sec=lambda b,k:(re.search(r'(?ms)^### %s\n(.*?)(?=^### |\Z)'%k,b) or ['',''])[1]
ENT=r'(merge|merge-gate|blocked|stopped)-20\d\d-'; MERGE=r'(merge|merge-gate)-20\d\d-'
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
    if any(not re.search(r'image-|'+MERGE+r'|terminal|merge entr|trigger|deferred|watch',x) for x in re.findall(r'(?m)^- .*Q-\d.*',q)): n.add('reader-test')
    if re.search(r'dispatched \d',s10): n.add('dispatch')
    if re.search(r'constraints-doc-missing|build-loop-policy-unset',q): n.add('setup')
    if re.search(r'bootstrap|were skipped|--since',line(b,'0')): n.add('start-exceptions')
    return n
its=OrderedDict((k,need(b)) for k,b in blocks()); N=len(its); C=Counter(x for v in its.values() for x in v)
if len(sys.argv)>2: print({h:[k for k in its if h in its[k]] for h in sys.argv[2:]}); sys.exit()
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
    # Replay over the matched iterations, by session and compaction. One read is charged one more response over the whole conversation.
    M=json.load(open('ctx2.json')); T=sum(size.values()); LIM=60000; TK=2.744; U=[x for x in M if x[7]]; MR=sum(x[7] for x in U)/len(U); MC=sum(x[8] for x in U)/len(U)
    for g,ks in (('light',li),('full',fu),('merge or file, and dispatch',busy)):
        q=[x for x in M if x[0] in ks]; print(g,'matched',len(q),'with a load',sum(x[6]>0 for x in q),'started cut',sum(x[1].startswith('cut') for x in q))
    def run(core,refs,reload,tail,again=False):
        add=held=back=turns=text=0; cur=None; have=set(); inctx=0; lost=nread=ntail=late=0; cutt=False
        for n,s0,dur,_,f,ep,ld,resp,conv in M:
            a=ex=0; inctx+=late; cutt=cutt and not late; late=0; resp=resp or MR; conv=conv or MC
            if (f,ep)!=cur:
                cur=(f,ep); have=set(); cutt=False
                if ep>0:                                    # after a compaction: the first LIM characters come back
                    inctx=min(core,LIM); back+=inctx; cutt=core>LIM
                else: inctx=core; a+=core; ld=0
            if ld and reload:                               # loaded again; if a compaction cut it at once, written but not held
                a+=core*ld
                if s0=='full': inctx+=core*ld; cutt=False
                elif 'full' in dur: late=core*ld            # it came during the iteration: held from the next one on
            if cutt and tail: a+=core-LIM; inctx+=core-LIM; ex+=1; ntail+=1; cutt=False
            lost+=cutt
            for h in (its[n] if refs else ()):
                if refs[h] and (again or h not in have): a+=refs[h]; inctx+=refs[h]; have.add(h); ex+=1; nread+=1
            add+=a; held+=inctx; turns+=ex*conv*.1; text+=inctx/TK*.1*resp
        k=len(M); w=(add+back)/TK
        return add/k/TK,held/k/TK,(1.25*w+text+turns)/k,(2*w+(text+turns)/2)/k,ntail,nread,lost,(1.25*w+text)/k
    r={h:n for h,n in size.items() if h!='core'}
    PS0=sum(n for a,e,h,n,w in rows if a<282); PS={h:0 for h in r}
    st_=lambda lo,hi: sum(n for a,e,h,n,w in rows if lo<=a<hi)
    PS['migrations']=st_(558,605); PS['full-cycle']=st_(605,723); PS['reader-test']=st_(1154,1298)
    rest=T-PS0-sum(PS.values()); EV=['s%d'%i for i in range(7)]        # the other seven steps' files, read every iteration
    for k in its: its[k]|=set(EV)
    for e in EV: PS[e]=rest/7; r[e]=0
    PICK=['reader-test','git-exec-state']; only=lambda g:(T-sum(r[h] for h in g),{h:(r[h] if h in g else 0) for h in r}); RARE=PICK+['weekly','migrations','setup','start-exceptions','brainstorm']; rs=sum(r[h] for h in PICK)
    print('picked blocks',PICK,rs,'chars; core left',T-rs,'; lines',sum(e-a+1 for a,e,h,n,w in rows if h in PICK),'; all conditional lines',sum(e-a+1 for a,e,h,n,w in rows if h!='core'))
    print('pointer conditions met per iteration: all',round(sum(C[h] for h in size if h!='core')/N,2),'picked',round(sum(C[h] for h in PICK)/N,2),'; responses, mean %.1f, conversation, mean %d'%(MR,MC))
    print('%-46s %7s %7s %8s %8s %6s %6s %5s %8s'%('option','added','held','study','list','tails','reads','cut','no-turn'))
    for nm,x in [('1 today',(T,None,True,False)),('2 read-back rule, reloads as today',(T,None,True,True)),('2+7 read-back rule, no reload (unit 1)',(T,None,False,True)),
        ('3 one file per step',(PS0,PS,False,True)),('4 the pick: reader test, git state',(*only(PICK),False,True)),('4 the pick, references read again each time',(*only(PICK),False,True,True)),('4 the pick with weekly and migrations',(*only(RARE[:4]),False,True)),('4 all seven rare blocks',(*only(RARE),False,True)),
        ('5 every conditional block',(size['core'],r,False,True)),('5 every conditional block, read again',(size['core'],r,False,True,True)),
        ('6 release entry moved into a script, unit 1',(T-size['image'],None,False,True)),('7 no reload alone',(T,None,False,False)),('8 tightened to 59,000 characters',(59000,None,False,True)),('10 hook puts the rest back, no reload',(T,None,False,True))]:
        a,c,w1,w2,nt,nr,l,nx=run(*x)
        if nm[:2]=='10': w1-=nt*MC*.1/len(M); w2-=nt*MC*.05/len(M)     # a hook adds text without a response of its own
        print('%-46s %7d %7d %8d %8d %6d %6d %5d %8d'%(nm,a,c,w1,w2,nt,nr,l,nx))
```

## Appendix B. Skill text in the conversation, per iteration

Reads the transcripts on this machine and prints counts. Run it first. The figures above come from `python3 -I ctx2.py CHECKOUT 2026-12-03 2026-12-23T08:00:00` with CHECKOUT at 09c05dad. With another first day it answers the unit tests of section 6.

```python
# Usage: python3 -I ctx2.py CHECKOUT [FIRST-DAY [UNTIL]]; without FIRST-DAY, the last ten record days. UNTIL, as
# 2026-12-23T08:00:00 (UTC), drops later transcript lines, so a run can be repeated. Prints counts only.
import json,glob,re,os,sys,statistics as st
from datetime import datetime as D,timedelta as T
from collections import Counter
days=sorted(glob.glob(sys.argv[1]+'/docs/working/cycles/cycle-*.md'))
days=[d for d in days if os.path.basename(d)[6:16]>=sys.argv[2]] if len(sys.argv)>2 else days[-10:]
if not days: sys.exit('cannot tell: no cycle record on or after that day')
day0=D.strptime(os.path.basename(days[0])[6:16],'%Y-%m-%d')
names=[n for d in days for n in re.findall(r'(?m)^## Iteration (\S+)',open(d).read())]
med=lambda x:(lambda v:st.median(v) if v else None)(list(x)); mean=lambda x:(lambda v:sum(v)/len(v) if v else 0)(list(x))
p=lambda s:D.strptime(s[:19],'%Y-%m-%dT%H:%M:%S')
cand={}; cuts=[]; sess={}; RG={}; HD={}
MARK='The outer loop. The inner loop'
if MARK not in open(sys.argv[1]+'/skills/dev-cycle/SKILL.md').read(): sys.exit('cannot tell: the skill no longer holds the words this script finds it by')
for f in glob.glob('/home/node/.claude/projects/-workspace/*.jsonl'):
    if os.path.getmtime(f)<day0.timestamp(): continue
    tl=[]; refs=[]; loads=[]; reads=[]; comp=[]; use={}; ttl=[0,0]; prev=0; pend=None; ver=set(); model=''
    for l in open(f,errors='replace'):
        try:d=json.loads(l)
        except Exception:continue
        if d.get('isSidechain') or not d.get('timestamp'):continue
        t=p(d['timestamp'])
        if len(sys.argv)>3 and t>=p(sys.argv[3]): continue
        m=d['message'] if isinstance(d.get('message'),dict) else {}
        a=d['attachment'] if isinstance(d.get('attachment'),dict) else {}
        if d.get('subtype')=='compact_boundary': tl.append((t,'none')); comp.append((t,d['compactMetadata']['preTokens'],d['compactMetadata'].get('postTokens')))
        if a.get('type')=='invoked_skills':
            for s in a['skills']:
                if s['name']=='dev-cycle':
                    n=len(s['content']); HD[(f,t)]=(re.findall(r'(?m)^##.*',s['content']) or [''])[-1]; cuts.append((t.date().isoformat(),n,d.get('version'),model)); tl.append((t,'cut%dk'%(n//1000)))
        if d.get('type')=='user' and d.get('isMeta') and MARK in json.dumps(m): tl.append((t,'full')); pend=t
        if d.get('type')=='assistant':
            u=m.get('usage') or {}; tot=sum(u.get(k) or 0 for k in('input_tokens','cache_creation_input_tokens','cache_read_input_tokens'))
            model=m.get('model') or model
            if tot:
                if pend: loads.append((pend,tot-prev,prev)); pend=None
                use[m.get('id')]=(t,tot); cc=u.get('cache_creation') or {}; use[m.get('id')]+=(cc.get('ephemeral_5m_input_tokens') or 0,cc.get('ephemeral_1h_input_tokens') or 0); prev=tot+(u.get('output_tokens') or 0)
            for b in m.get('content') or []:
                if isinstance(b,dict) and b.get('type')=='tool_use':
                    s=json.dumps(b['input'])
                    if re.search(r'(\.claude|opt/claude-workflows)/skills/dev-cycle/SKILL\.md',s) and (b['name']=='Read' or b['name']=='Bash' and re.search(r'sed -n|cat |awk',s)): reads.append(t); RG.setdefault(f,[]).append((t,'%s+%s'%(b['input'].get('offset',1),b['input'].get('limit','page')) if b['name']=='Read' else ' '.join(re.findall(r'\d+,(?:\d+|\$)p',s)) or 'other'))
                    for r in re.findall(r'(?:\.claude|opt/claude-workflows)/skills/dev-cycle/references/([\w-]+)\.md',s) if b['name']=='Read' or b['name']=='Bash' and re.search(r'sed -n|cat |awk',s) else []: refs.append((t,r))
        for n in set(re.findall(r'(?:dev-cycle-|N=|T=|\b)(\d{4}-\d\d-\d\d-\d{4})\b',l)):
            if n in names:
                t0=D.strptime(n,'%Y-%m-%d-%H%M')
                if t0-T(minutes=10)<=t<=t0+T(minutes=15): cand.setdefault(n,[]).append((t,f))
    tl=[x for x in tl if not(x[1]=='none' and any(y[1].startswith('cut') and abs((y[0]-x[0]).total_seconds())<30 for y in tl))]
    sess[f]=(sorted(tl,key=lambda x:x[0]),loads,reads,comp,sorted(use.values()),refs)
if any(s[3] for s in sess.values()) and not cuts: sys.exit('cannot tell: compactions, but no record of the skill text put back')
rows=[]
for n in names:
    if n not in cand: continue
    # the session that names it most in the window owns it
    f=Counter(x[1] for x in cand[n]).most_common(1)[0][0]; rows.append((D.strptime(n,'%Y-%m-%d-%H%M'),n,f))
rows.sort(); out=[]
for i,(t,n,f) in enumerate(rows):
    nx=min([r[0] for r in rows if r[2]==f and r[0]>t]+[t+T(hours=2)])
    tl,loads,reads,comp,us,_=sess[f]
    before=[s for a,s in tl if a<=t+T(minutes=1)]; s0=before[-1] if before else 'none'
    during=[s for a,s in tl if t+T(minutes=1)<a<nx-T(minutes=2)]
    rd=sum(t<=a<nx for a in reads)
    ep=sum(a<=t+T(minutes=1) for a,_,_ in comp); ld=sum(t-T(minutes=2)<=a<nx-T(minutes=2) for a,_,_ in loads); q=[y for y in us if t<=y[0]<nx]; out.append((n,s0,during,rd,f[-20:-6],ep,ld,len(q),mean(y[1] for y in q) if q else 0))
print('record days',[os.path.basename(d)[6:16] for d in days]); print('iterations',len(names),'matched',len(out))
print('state at start',Counter(o[1] for o in out))
c=[o for o in out if o[1].startswith('cut')]
print('started on a cut copy:',len(c),'; of them read part of the file back:',sum(o[3]>0 for o in c))
print('cut at the start, no read here or earlier since that compaction:',sum(not any(max([a for a,_,_ in sess[f][3] if a<=t+T(minutes=1)] or [t])<=a<nx for a in sess[f][2]) for t,n,f in rows for nx in [min([r[0] for r in rows if r[2]==f and r[0]>t]+[t+T(hours=2)])] if n in [o[0] for o in c]))
print('none names',[o[0] for o in out if o[1]=='none'][:40]);print('compacted during:',sum(any(s!='full' for s in o[2]) for o in out)); 
bad=[o for o in out if (o[1].startswith('cut') or any(s.startswith('cut') for s in o[2])) and o[3]==0 ]
print('cut for some of the iteration, no read back:',len(bad))
ld=[(x[0],x[1]) for s in sess.values() for x in s[1] if x[1]>0 and x[2]]; print('reloads in a running conversation (session starts left out)',len(ld),'tokens added, median',med(x[1] for x in ld)); print('the last seven',[(x[0].isoformat()[:16],x[1]) for x in sorted(ld)[-7:]])
print('loads per day/iterations',Counter(x[0].date().isoformat() for s in sess.values() for x in s[1]))
print('cuts',sorted(cuts,key=str))
mid=[o for o in out if o[1]=='full' and any(s.startswith('cut') for s in o[2])]; print('whole at the start, cut on the way:',len(mid),'; read back:',sum(o[3]>0 for o in mid))
resp=[sum(t<=a<min([r[0] for r in rows if r[2]==f and r[0]>t]+[t+T(hours=2)]) for a,*_ in sess[f][4]) for t,n,f in rows]
print('responses per iteration: median',med(resp),'mean',round(mean(resp),1),'; conversation held, mean tokens',round(mean(o[8] for o in out if o[7])))
print('cache writes in these sessions, 5-minute',sum(y[2] for s in sess.values() for y in s[4]),'1-hour',sum(y[3] for s in sess.values() for y in s[4]))
# One line per compaction that cut the skill while an iteration ran or before the next one: was the file read before the next compaction or load?
ev=[]
for f in {r[2] for r in rows}:
    tl,loads,reads,comp,us,refs=sess[f]
    for i,(t,s) in enumerate(tl):
        if not s.startswith('cut') or not any(r[2]==f and (r[0]>t or r[0]<=t<r[0]+T(hours=2)) for r in rows): continue
        end=min([a for a,_ in tl if a>t]+[D.max]); ev.append((t.isoformat()[:16],s,next((round((a-next((u[0] for u in us if u[0]>=t),t)).total_seconds()/60,1) for a in sorted(reads) if t<=a<end),None),sum(t<=r[0]<end for r in rows if r[2]==f),HD.get((f,t)),(lambda z:[x for a,x in RG.get(f,[]) if t<=a<end and a<=z+T(minutes=5)])(next((u[0] for u in us if u[0]>=t),t))))
go=[e for e in ev if e[3]]; print('compactions that cut the skill:',len(ev),'; with an iteration starting on the cut copy:',len(go),'; of those, part of the file read back:',sum(e[2] is not None for e in go))
print('date, cut, minutes from the next response to the first read, iterations started on it, last heading in the cut copy, ranges read within 5 minutes (Read offset+limit, or sed)')
print(sorted(ev))
inconv=lambda t,f,nx: sorted({r for a,r in sess[f][5] if max([c[0] for c in sess[f][3] if c[0]<nx] or [day0])<=a<nx})
print('references read since the last compaction, by iteration:',{n:inconv(t,f,min([r[0] for r in rows if r[2]==f and r[0]>t]+[t+T(hours=2)])) for t,n,f in rows if sess[f][5]})
gaps=[]
for f,s in sess.items():
    c=[x[0] for x in s[3]]; gaps+=[(b-a).total_seconds()/60 for a,b in zip(c,c[1:])]
print('compactions',sum(len(s[3]) for s in sess.values()),'pre median',med(x[1] for s in sess.values() for x in s[3]),'post',med(x[2] or 0 for s in sess.values() for x in s[3]),'gap min median',med(gaps))
json.dump(out,open('ctx2.json','w'))
```

## Appendix C. What each wakeup or command added

Each output line is a count, the prompt, the state of the skill text before it, and what was added; the last lines give each prompt's first and last day and Claude Code version. The figures above come from `python3 -I wake.py 2026-12-23T08:00:00`; without the cutoff later lines count too.

```python
# Appendix C: what each scheduled wakeup or typed command added, by its prompt and by the state of the skill text before it.
import json,glob,re,os,sys
from collections import Counter
c=Counter(); tok={}; seen={}; UNTIL=sys.argv[1] if len(sys.argv)>1 else '9'
for f in glob.glob('/home/node/.claude/projects/-workspace/*.jsonl'):
    st='none'; cur=None; prev=0; fired=False
    def close():
        global c
        if cur: c[(cur['p'],cur['st'],'+'.join(cur['got']) or 'nothing')]+=1; tok.setdefault((cur['p'],'+'.join(cur['got']) or 'nothing'),[]).append(cur.get('d',0))
    for l in open(f,errors='replace'):
        try:d=json.loads(l)
        except Exception:continue
        if d.get('isSidechain') or d.get('timestamp','')>=UNTIL:continue
        m=d['message'] if isinstance(d.get('message'),dict) else {}; k=m.get('content'); a=d['attachment'] if isinstance(d.get('attachment'),dict) else {}
        if a.get('type')=='invoked_skills' and any(s['name']=='dev-cycle' for s in a['skills']): st='cut'
        if d.get('subtype')=='scheduled_task_fire': fired=True
        if d.get('type')=='user':
            t=k if isinstance(k,str) else ''.join(b.get('text','') for b in k or [] if isinstance(b,dict))
            g=re.search(r'<command-name>/(loop|dev-cycle)</command-name>',t)
            if g: close(); cur={'p':('scheduled ' if fired else 'typed ')+'/'+g[1],'st':st,'got':[],'p0':prev,'n':0}; fired=False; seen.setdefault(cur['p'],[]).append((d.get('timestamp','')[:10],d.get('version')))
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
for k,v in sorted(seen.items()): print(k,min(v),max(v))
```
