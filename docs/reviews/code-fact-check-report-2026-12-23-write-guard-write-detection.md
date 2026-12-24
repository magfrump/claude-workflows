# Code Fact-Check Report

**Commit:** 39a3d46a
**Replication:** k=3
**Repository:** claude-workflows, worktree wt-2026-12-23-write-guard-write-detection
**Scope:** `docs/working/research-2026-12-23-write-guard-write-detection.md` at HEAD (`git diff main...HEAD`)
**Checked:** 2026-12-23
**Total claims checked:** 37
**Summary:** 32 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Merged from the three replicate reports beside this file (`-r1-`, `-r2-`, `-r3-`), most severe verdict first. Log names in a claim are those of the replicate it came from, and so are claim numbers inside its text.

---

## Claim 1: "Counting a Python script on standard input as a write would have made 55 more commands match a rule in 30 days, and stopped 32 of them (31 by the hard rules, 1 in a marked session). Three of the 55 wrote a file the guard protects"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Summary items 1 and 2 and the forms table (`:40-51`); does not establish the truth of targets built at run time (186 unresolved heredocs, as the document says).

R1 gives 3,690 calls (662 main), 1,559 unseen, and newly stopped 27 + 4 hard and 21 + 3 soft, 1 soft in a marked session. Three have a protected target: one hard instruction file, one soft instruction file, one skill file, all unmarked. R3 gives 146 checkout writes, 77 of them unseen, split 144 skill files and 2 instruction files. `perl -i` 5 and 1 unseen, `sed --in-place` 0, late `-i` 0, and `patch` 19 with 14 unresolved also match.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `O/a.txt`, `O/c.txt`

---

## Claim 2: "None of the 31 wrote a file the hard rules are for" and "The one that writes a protected file edits this repo's `global-instructions/CLAUDE.md`, which is a soft file"

**Location:** `DOC:11`, `DOC:155`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 31 newly hard commands on record; does not establish what an unrecorded one would write.

By query, 30 of the 31 have no protected target and 1 has a checkout one. The guard's own `classify_path` answers `soft` for `global-instructions/CLAUDE.md`.

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none

**Evidence:** `q.txt`; `python3 wt.py` → `wt.txt`

---

## Claim 3: "Together they alone cause 98 of the 678 matches, 53 of which really fire. None of the 98 wrote a protected file, as far as the measurement can see, and a misread word is itself the write only in odd cases"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Summary's numbers, the misreadings table (`:61-68`) and the odd cases named; does not establish that a freed command's run-time target was harmless beyond what the target resolver could read.

R1 replayed the document's own block: `ANG freed 98 hard 51 soft 47 fire 53 main 2 sub hard 49 soft marked 2 denied 50 K {'none': 98} stdin 6` (`O/a.txt`). The single rows also match: A 35 and 13, N 44 and 30, G 18 and 9. The odd cases behave as said: `install-sh a ~/.claude/settings.json` goes from hard to no opinion and `echo x >=2/CLAUDE.md` from soft to no opinion (`O/b.txt`). R6 shows that bash writes `>=2/NAME` only into an existing folder `=2`.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `O/a.txt`, `O/b.txt`, `O/e.txt`

---

## Claim 4: "Making the shell rule catch `skills/x/SKILL.md` by name would match 1,094 more commands (194 in marked sessions, where it would stop them). 73 of the 1,094 are real edits of such a file."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this item, the skill-file table (`:72-77`) and decision 3's rows 1 to 3; does not establish the split of the 7 marked writes into 3 real and 4 fixtures, which was not re-read.

R3: `new 1094 ... marked 194; real 73`, `new 1226 ... real 147`, and `new 180 ... marked 9; real 136, scratch copy 15`. Checkout skill writes: 156 by the document's class (one more command also writes under `~/.claude/jobs`), all from subagents, 7 marked, 6 with no opinion. Edit and Write calls: 88 checkout skill files, none marked. Of six marked sessions, four began before 2026-12-23; the other two hold most of the marked calls, which the sentence at `:77`, about sessions, does not deny.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `O/c.txt`, `O/a.txt`

---

## Claim 5: "128 KiB of repeated `sed` on one line takes about 40 seconds" and "takes about 10 milliseconds on the same text"

**Location:** `DOC:14`, `DOC:83-92`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the size and quadratic growth of today's pattern and the block's time at 128 KiB; does not establish the 128 KiB figures for today's pattern directly (scaled from 32 KiB, as the review brief asks).

Today's pattern at 32 KiB: `sed` 2.1 s, `python` 0.8 s, `dd` 2.4 s, about 34, 13 and 38 s when scaled by 16. The block at 128 KiB: 10.2, 8.6 and 10.9 ms. `settings` at 32 KiB takes 0.37 s, about 6 s scaled. The longest recorded line is 3,381 characters and the longest `settings` run 61.

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none

**Evidence:** `q2.txt`; `doc.txt` (section 6); `q.txt`

---

## Claim 6: "The slowest recorded command took 21 milliseconds"

**Location:** `DOC:14`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the search time of today's pattern over the recorded distinct commands; does not establish the time of the whole hook.
**Legibility-target:** for-author
**Severity:** Informational

One run here gives 5.2 ms, and the logs of the earlier passes give 9.0, 7.1 and 6.1 ms. The 21 ms is one run on a loaded machine; the document says so for the table at `DOC:81` but not for this sentence. The precise version is "under about 20 milliseconds" or "5 to 20 milliseconds". The conclusion does not change.

**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** none

**Evidence:** `python3 mut.py` → `mut.txt`; verbatim: `DOC:14` "The slowest recorded command took 21 milliseconds."

---

## Claim 7: "Main and the branch `fix/guard-redirect-no-space` (read with `git show`) have the same `WRITE_PRIMITIVE`; the branch adds only comments beside it. ... 232 soft matches against main's 226; the hard count is 446 on both."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern, the counts on both, and the rules described at `:20-23`; does not establish anything about main after the snapshot at 8559f821.

`git diff main fix/guard-redirect-no-space -- hooks/guard-trusted-writes.py` changes `SOFT_FRAG`, one message and comments, and leaves the `WRITE_PRIMITIVE` expression alone (paraphrased — no quote available because the claim covers the absence of a change). R3 gives main `hard 446, soft 226`, branch `hard 446, soft 232`, and 31 hard and 24 soft for standard-input scripts on both. The flow at `:20-22` is the code's:

```python
# old.py:671-675
def bash_targets(cmd: str):
    has_write = bool(WRITE_PRIMITIVE.search(cmd))
    if not has_write:
        return None
    if HARD_FRAG.search(cmd):
```

(excerpt ends inside `bash_targets()`; the remainder, to its last `return None`, was read)

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `O/c.txt`, `hooks/guard-trusted-writes.py:671-687` on the branch

---

## Claim 8: "They hold 68,255 shell calls (57,467 distinct), 62,442 of them from subagents. 7,669 were made after their session's first successful web fetch, in 6 sessions"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers call, session and date counts, the reader's coverage (`:29`), "442 of the 446" (`:30`), and the stops table (`:55-57`); does not establish the 2,225 file count, since the live folder has grown to 2,249.

R1: 68,255 calls, 57,467 distinct, 62,442 sub, 7,669 marked in 6 of 64 sessions; `fires 483 sub 454 hard on record 442 soft marked 37`. R3: range 2026-11-24 to 2026-12-24T05:43Z, and 9 hard matches with a live target, all below the `jobs` folder. My own text searches find a similar coverage: 3,679 of 3,736 heredocs (98%) and 563 of 671 `-c`/`-e` calls (84%, against the document's 86% with a slightly different search).

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `O/a.txt`, `O/c.txt`

---

## Claim 9: "I went through the listing of all 55 newly stopped heredocs ..., a listing for the commands freed by the narrowing, and a random 60 ... The 60 held no counter-example."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:32`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the hand reading happened and what it found; does not cast doubt on the counts, which were recomputed.

No record of the reading or the 60 chosen commands exists (paraphrased — no quote available because the claim covers absent evidence). The rubric's row C6 already settles this as Won't-Fix, since a record would hold private text. Nothing to change.

**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1+r2: already settled as C6 in the rubric

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-write-guard-write-detection.md`

---

## Claim 10: "3,690 (662 / 3,028) | 1,559 | 146, 77 of them not seen | 31 (4 / 27) | 24 (3 / 21), 1 in a marked session"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:40-51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all five rows, "144 are skill files in a checkout and 2 are instruction files", and the earlier 28 of 40; does not count 21 further scripts that wrote below `~/.claude/jobs/`, which the method keeps apart and today's pattern sees.

`stdin 3690 main 662 unseen 1559`, `stdin checkout 146 unseen 77` (`RUN/q1.txt`, `RUN/q2.txt`). The `perl` row counts the form with no separate `-e`: 5 of the 45 in-place `perl` calls, 1 of them unseen. `patch` has 19 calls, 14 with no readable target. The two `sed` forms have none.

**Replicate verdicts:** r1=— · r2=— · r3=Verified
**Replicate annotations:** none

**Evidence:** `RUN/q1.txt`, `RUN/q2.txt`; `docs/working/research-2026-12-23-guard-redirect-no-space.md:169` on `fix/guard-redirect-no-space`

---

## Claim 11: "678 calls match a rule: 446 hard, 232 soft. 483 of them really fire ... (454 from subagents, 29 from the main thread)." and "No hard stop wrote a live global policy file."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:55-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the split and the nine writes below `~/.claude/jobs/`; does not establish the targets of the 4 hard stops that could not be resolved, which the document states.

`fires 483 sub 454`, `hard live 9 all under jobs 9`, and 4 hard stops unresolved.

**Replicate verdicts:** r1=— · r2=— · r3=Verified
**Replicate annotations:** none

**Evidence:** `RUN/q1.txt`

---

## Claim 12: "156, all subagents | 7, of which 3 edit a real skill and 4 a fixture or copy" and "Edit or Write call on such a file | 88 | 0"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:72-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both rows, "Six of the 7 marked shell writes got no opinion" and the age of the marked sessions; does not establish that the dev cycle's hold is written into its skill, only that the roadmap and Q-515 record it.

`skillish 156 main 0 marked 7 marked no opinion 6`; Edit and Write give 88 and 0. Four of the six marked sessions began before 2026-12-23. `docs/roadmap.md:514` records the hold from iteration 2026-12-23-0920.

**Replicate verdicts:** r1=— · r2=— · r3=Verified
**Replicate annotations:** none

**Evidence:** `RUN/q2.txt`; `docs/roadmap.md:514`

---

## Claim 13: "It gives today's answer on all 57,467 distinct commands and on 300,000 random strings." / "A first version that cut the text lost that case, even for the hard rules"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:90`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the search as written in the code block, compared with today's pattern plus only the three lookaheads, and the first version's loss (`:91`); does not prove equality for every string, though no difference was found.

I built the reference from the guard's own pattern by adding only the three lookaheads, separately from the author's `v2.py`. The block, taken from the document, gave `block vs ref on recorded: 0`, `random diff 0` over 600,000 fresh random strings rich in line breaks and separators, `gained 0`, and `newly stopped by block: 0` (`O/a.txt`). It also agrees with the tested copy on every recorded command. The first version turns `python3 \` and `sed \` with the flag on the next line from hard to no opinion (`O/d.txt`).

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none

**Evidence:** `O/a.txt`, `O/d.txt`

---

## Claim 14: "A first version that cut the text lost that case, even for the hard rules, and no recorded command or existing test showed it"

**Location:** `DOC:91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a search that runs the block line by line; does not cover other ways to cut the text.

Such a version changes no recorded answer and passes all 138 suite cases, while `sed \` or `python3 \` with its flag at the start of the next line is `hard` today.

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=—
**Replicate annotations:** none

**Evidence:** `mut.txt`; `bats-cuttext.txt` (in `tree/`: `bats --jobs 8 test/hooks/guard-trusted-writes.bats test/hooks/guard-subagent-deny.bats`); `doc.txt` (section 5)

---

## Claim 15: "The guard's two suites (138 tests) pass on a patched scratch copy, and none of the 98 freed commands has a protected target."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two suites named on a freshly patched copy; does not establish the repo's other suites.

R4 on a fresh archive of the branch, patched and identical to the tested copy: `1..138`, 138 ok, 0 not ok. The freed commands all have class `none` (Claim 1).

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none

**Evidence:** `O/bats.txt`, `O/a.txt`

---

## Claim 16: "The override log defers it to 'the next change to WRITE_PRIMITIVE, or any live bypass'."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the override-log quotation, the five failure patterns (`:108-116`), record 014, Q-048 and the no-space study's "28 of 40, 18 hard" (`:51`); does not establish that no other failure pattern bears on this.

`docs/reviews/override-log.md:121` reads "Revisit trigger: the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands." FP-055, FP-127 and FP-185 all carry `cause:overbroad-guard fix:narrow-the-guard` (`docs/failure-patterns.md:198`, `:270`, `:328`); FP-214 is the fail-open case and FP-219 the unseen prompt (`:357`, `:362`). The Q-048 entry says "Three review passes on `ans/guard-q048-q050` each found new ways past the text-matched exemption" (`docs/working/questions-archive.md`). The no-space study's line 169 gives "about 28 of the 40 would be stopped, 18 of them by the hard rules".

**Replicate verdicts:** r1=Verified · r2=— · r3=—
**Replicate annotations:** none

**Evidence:** `docs/reviews/override-log.md:121`, `docs/failure-patterns.md:198`, `docs/failure-patterns.md:357-362`, `docs/decisions/014-secure-tool-guidance-layers.md:77`

---

## Claim 17: C1 and C2: "no command passes whose write the pattern recognises today as a write" and "every newly passed text is one the shell cannot read as the command, or as a redirect to a protected name in an ordinary folder"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:124-125`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three lookaheads as worded, with the stated loss for writes beside a misread word; does not establish that writes the guard never recognised are safe.

Real commands keep their answer: `sudo cp`, `/bin/cp`, `\cp`, `'cp'`, `cp\` with a line break, `env python3 -c`, and python, node, perl and ruby by path all stay hard (`O/b.txt`). `>= NAME` is freed, and R6 shows that the shell then writes a file called `=`. In zsh `>=foo` wrote into the command `foo`, which supports keeping `>=x` stopped, and `>=2/NAME` fails there, so "bash only" at `:254` is right.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `O/b.txt`, `O/e.txt`

---

## Claim 18: "a misread word is itself the write only in odd cases (a folder named `=2`, a program named `install-sh`)"

**Location:** `DOC:12`, `DOC:171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the redirect in bash and zsh and the command words the pattern lists; does not establish that the two examples are the whole list (the bypass table at `DOC:253` adds programs reached through a `node/` or `ruby/` folder).

Run in a scratch folder holding a folder `=2`: bash writes `echo x >= 2` to a file named `=` and `echo x >=2/N.md` to `=2/N.md`. zsh writes the first the same way and refuses the second ("2/N.md not found"), which matches the table's "bash only". `./install-sh -m 644 a <settings file>` goes from hard to no opinion.

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none

**Evidence:** command output of `zsh -c` / `bash -c` in `sh.*/`; `doc.txt` (section 5)

---

## Claim 19: "No recorded command was such a case" (a write the guard cannot see, stopped today only by a misread word)

**Location:** `DOC:16`, `DOC:251`, `DOC:253`, `DOC:263`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 98 freed commands as the measurement resolves their targets; does not establish what a script run by path wrote (3 of the 98 look like one), which criterion 4 asks a person to read.

By query, none of the 98 has a protected or unresolved target. A search for a program reached through a misread folder or name finds only mentions of a file name, none run.

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none

**Evidence:** `doc.txt` (section 4); `mut.txt`

---

## Claim 20: The candidate table of decision 1 (New, Real, In a marked session), including "30 hard refusals, none right", "1 in 16 is right" and "1,297 | 3 | 143"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:135-150`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row with a number and the statement that the rarer forms change no recorded answer; does not establish the uncounted rows (7, 8, 10, 11), which are judgments.

R3 gives, for candidates 2 to 6, new 55, 49, 49, 6, 180; marked 5, 4, 4, 1, 9; real 3, 3, 3, 2, 136. Candidate 3 has 4 + 26 hard refusals, and its only hard one with a protected target is an instruction file in a checkout. R1 gives 1,297, 143 and 3 for candidate 9.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `O/c.txt`, `O/a.txt`

---

## Claim 21: The candidate table of decision 2: rows A to E, N, G and G2 (counts)

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:159-174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numbers, including "N and G ... free 40 more"; does not cover the reasons given for rejecting B and C, which are Claim 14.

R3: A 35, B 40, C 40, D 40, E 60, with 0, 3, 3, 0 and 445 inline scripts no longer seen. R1: N 44 and 30, G 18 and 9. All three together fire 53 against A's 13, so 40 more. `>` not followed by `=` at all frees 22 and 12, within the document's "19 or more" and "10 or more".

**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** none

**Evidence:** `O/c.txt`, `O/a.txt`

---

## Claim 22: "out: `;` and `|` are ordinary inside a quoted script" (B) and "out: loses `perl -0777 -ne`" (C)

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:163-164`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers why the 3 recorded inline scripts stop being seen under B and C; does not question the choice of A, since C2's objection to a list of options still stands against C and D.

The three do stop matching, but not because today's pattern knows the form. `perl -0777 -ne 'print' CLAUDE.md` alone gets no opinion today. B and C lose the same three commands. In each, today's match starts at `perl` and ends at a ` -c` that belongs to a later `grep` or `od`, past a `;`, `|` or `&`. So these are accidental matches, of the kind C1 calls a stated loss, and the document's own bypass table says bundled flags are "Open, as today". Precise version: "loses 3 `perl -ne` / `-pe` calls that today's pattern sees only because a later program's `-c` is on the same line".

- **Legibility-target:** for-author
- **Severity:** Low (no decision changes)
- **Evidence in the document:** "| C | A, and only options between the name and `-c` | 40 | 17 | 3 | out: loses `perl -0777 -ne` |"

**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Mostly accurate
**Replicate annotations:** none

**Evidence:** `RUN/q3.txt`, `RUN/q4.txt`, `RUN/q5.txt`

---

## Claim 23: The code block, and "One combined pass, or skipping a whole line after a failed `sed`, loses writes that are stopped today. Stopping at `;` for all three words is slow again on repeated `python;`. The lookahead stands before the version digits because after them it is slow on `python3.3.3.../`."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:178-198`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the block run as written and each stated reason; does not cover its wiring into the hook's file, which the document does not show.

The block runs as written (`exec` of the text, only `re` supplied) and equals the reference (Claim 8). A combined pass misses `python3 a.py && sed -i x f`, which today is seen (`O/d.txt`). Skipping a whole line after a failed `sed` would miss `sed -n p a; sed -i x`, since its first `sed` match cannot cross the `;` (`:186`). Stopping at `;` for the interpreters took 0.22 s at 16 KiB and 0.88 s at 32 KiB, and the lookahead after the digits 0.28 s and 0.86 s; the block took 3 and 6 ms on both texts together (`O/b.txt`).

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `O/b.txt`, `O/d.txt`, `O/a.txt`

---

## Claim 24: "One combined pass, or skipping a whole line after a failed `sed`, loses writes that are stopped today. Stopping at `;` for all three words is slow again on repeated `python;`. ... after them it is slow on `python3.3.3.../`"

**Location:** `DOC:198`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated reason, tested by changing the block that one way; does not cover other variations.

A combined pass loses `python3 a.py && sed -i x`. Skipping the line loses `sed -n p a; sed -i x` and the same with `|`. At 8, 16 and 32 KiB, stopping at `;` takes 0.07, 0.29 and 1.11 s, and the lookahead after the digits 0.08, 0.38 and 1.45 s, four times as long for each doubling. The block takes 9 and 13 ms on the same two shapes at 128 KiB.

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `doc.txt` (sections 6 and 7)

---

## Claim 25: Decision 3's readers of a checkout's skill file and what stands behind the ask: "126 recorded briefs in 30 days", the eval runner, the README's links, "A `SKILL.md` needs the owner's merge. A skill's reference files ... can be self-merged"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:214-218`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the readers listed and the merge floor on three sample paths; does not establish that the list of readers is complete, nor, as the document says, how often a brief's file differed from the installed one.

R3 finds 126 briefs that tell an agent to read and follow a worktree's own skill file, nearly all review critics. The eval runner has `claude_args+=(--system-prompt-file "$SKILL_FILE")` (`test/skills/generate-reports.bash:272`), with `SKILL_FILE` in the checkout (`:146`). The README has `ln -s ~/claude-workflows/skills    /path/to/project/skills` (`README.md:84`). The real floor function answers: `skills/code-review/SKILL.md refused: instr`, `skills/code-review/references/rubric.md passes`; the one exception, files under `skills/dev-cycle/`, is refused as gate code (`O/floor.txt`). The installed skills folder resolves to `/opt/claude-workflows/skills`, owned by root and not writable.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `O/c.txt`, `O/floor.txt`, `README.md:82-87`, `test/skills/generate-reports.bash:146`, `test/skills/generate-reports.bash:272`

---

## Claim 26: "A `SKILL.md` needs the owner's merge. A skill's reference files, such as the code-review rubric, can be self-merged"

**Location:** `DOC:218`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the self-merge floor on four sample paths; does not cover `skills/dev-cycle/`, where every file needs the owner's merge.

The floor refuses `skills/code-review/SKILL.md` (as an instruction file) and passes `skills/code-review/references/rubric.md`. The rule is `INSTRUCTION_FILE='^(claude|agents?|gemini)...|^skill\.md$'` (`scripts/lib/dev-cycle-read.sh:681`, quote shortened in its middle).

**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `bash ../code-fact-checker/floor.sh` (it changes into the worktree); `scripts/lib/dev-cycle-read.sh:681`, `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 27: "Its condition is a place the guard can check; the README's links point at a main clone, where the ask stays." and "so that a branch cannot change the rules of its own review (repo H1)"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:219`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that a linked worktree at a given folder can be verified, where the README's links point, and H1's wording; does not establish a ready check, since today's `_worktree_root` looks only below `.claude/`, nor how a globally installed hook would tell this repo's `.worktrees/` from another's.

Run on this very worktree, the guard's own `_verified_worktree` accepts it and refuses the main checkout, and `_worktree_root` returns nothing for `.worktrees/` (`O/e.txt`). So the building block exists and the location rule is new work, as a candidate should be. H1 reads "Code that gates, reviews or bounds a change runs from a copy that change cannot edit" (`docs/constraints.md`), and its success line names "a new gate or reviewer path". Today's disagreement is as stated: Edit of a checkout skill is `soft`, a shell write gets no opinion.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `O/e.txt`, `docs/constraints.md`, `README.md:82-87`, `hooks/guard-trusted-writes.py:446-509` on the branch

---

## Claim 28: "Its condition is a place the guard can check" (a linked git worktree under this repo's `.worktrees/`)

**Location:** `DOC:208`, `DOC:219`, `DOC:299`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the guard can tell a linked worktree from a main checkout, and one repo from another, by path; does not judge the candidate.
**Legibility-target:** for-author
**Severity:** Low

The first half holds. The guard's own `_verified_worktree` confirms this worktree and answers None for the main checkout, and an Edit in the main checkout keeps its `soft` tier. "This repo's" is the part a path does not show: the sandbox mounts every project at the same place (`"workspaceFolder": "/workspace"`, `devcontainer-config/devcontainer.json:135`), so `/workspace/.worktrees/` is any project's. Checked by path, the candidate would free skill files in every sandboxed repo's linked worktrees. The precise version is "a linked worktree under a `.worktrees/` folder", or name what would identify this repo. It matters only if candidate 4 is offered to the owner as limited to this repo.

**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r1: the guard's folder lookup covers only `.claude/` today, so the rule would be new work

**Evidence:** `wt.txt`; `devcontainer-config/devcontainer.json:134-135`; `GUARD:465-509`; verbatim: `DOC:219` "Its condition is a place the guard can check"

---

## Claim 29: The Q-515 table and "[1] let scratch files written by Write and Edit pass, [2] drop every ask and keep only the hard rules, [3] change nothing"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:129`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the options as filed, on this branch and on main, and the numbers in the table (`:224-233`); does not establish which answer the owner will give.

`docs/working/questions.md:421-423` gives the three options with that meaning: "[1] pass scratch files", for "files the Write and Edit tools put in those two folders", "[2] stop asking at all", which "keeps its outright refusals and drops every ask", and "[3] leave it". The entry is the same on main. The table's 53, 51, 30 or 31, and 6 to 180 match Claims 1 and 12.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `docs/working/questions.md:406-430`, `O/a.txt`, `O/c.txt`

---

## Claim 30: Acceptance criteria 1 to 5, including "must be stopped within 5 seconds under `timeout`; all five must fail on the old guard" and "Linux refuses one that long"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:237-242`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every example and timed case on both guards; does not establish timings on a slower or busier machine, for which the 5-second limit leaves wide room.

R2: the five timed cases are refused in 0.04 to 0.07 s on the new guard and hit the 5 s limit on the old one. All three "no opinion" cases give no opinion on the new guard and were stopped on the old. All five soft cases stay soft and all nine hard cases stay hard. `head -c 100 PATH` with the path last gets no opinion on both, so the note "the path first, or the case proves nothing" is right. An argument of 131,072 bytes fails with `Argument list too long` while 120 KiB plus the second line passes; the helper is `jq -n -c --arg c "$1"` (`test/hooks/guard-trusted-writes.bats:59` on the branch). `echo x >>= 2 CLAUDE.md` stays soft, as criterion 1 says of `>>=`. By hand, 98 commands is the freed count (Claim 1).

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `O/b.txt`, `O/bats.txt`, `O/a.txt`

---

## Claim 31: "must be stopped within 5 seconds under `timeout`; all five must fail on the old guard. Not 128 KiB: the suite's `bash_payload` passes the command as one argument, Linux refuses one that long, and the empty input then looks like a fast "no opinion"."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:238`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five lines at 120 KiB on both guards and the 128 KiB trap; does not establish the margin on a much faster machine.

All five are refused in about 0.1 s on the narrowed guard and time out at 5 s on today's. With 128 KiB the payload helper fails with "too long" and the hook then gives no opinion. The suite's helper is `jq -n -c --arg c "$1"` (`test/hooks/guard-trusted-writes.bats:59`).

**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** none

**Evidence:** `RUN/e2e.txt`, `RUN/crit.txt`, `RUN/crit2.txt`; `test/hooks/guard-trusted-writes.bats:58-61`

---

## Claim 32: "a search that skips too far loses these, and no existing test ... shows it"

**Location:** `DOC:240`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two far-skipping versions the document names, on the guard's two suites; does not cover suites of other hooks.

Both versions pass all 138 cases.

**Replicate verdicts:** r1=— · r2=Verified · r3=Mostly accurate (compound)
**Replicate annotations:** none

**Evidence:** `bats-combined.txt`, `bats-skipline.txt`

---

## Claim 33: "a search that skips too far loses these, and no existing test or recorded command shows it"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:240`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two misreadings the document names, on the recorded commands and the suites; does not weaken the criterion, whose three cases catch both.

The tests half holds: the suites pass 138 of 138 when `sed` skips the whole line, and the study's own run (`S/performance-reviewer-2/suite.out`) shows the same for the combined pass. The records half holds only for the `sed` misreading, which changes no recorded answer. One combined pass changes one: a soft match, from a subagent in an unmarked session, with no protected target. A replay would show 99 freed instead of 98. The performance review of pass 2 says so too: "the second frees one more call, with no protected target". Precise version: "no existing test shows it, and a replay shows at most one more freed command".

- **Legibility-target:** for-author
- **Severity:** Low
- **Evidence in the document:** "a search that skips too far loses these, and no existing test or recorded command shows it."

**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

**Evidence:** `RUN/q3.txt`, `RUN/q4.txt`, `RUN/e2e.txt`; `docs/reviews/performance-review-2026-12-23-write-guard-write-detection.md:33`

---

## Claim 34: Criteria 4 and 5: "The existing suites pass unchanged. A replay of recorded commands shows no command newly stopped ... read the freed commands by hand (about 98)"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:241-242`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both can be met with the block and that `TODO(A8)` exists to take the new line; does not establish the count on a later month's records.

Suites: 138 ok, 0 not ok, 0 skipped on a fresh patched tree. The replay frees 98 and stops nothing new.

**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** none

**Evidence:** `RUN/e2e.txt`, `RUN/q2.txt`; `hooks/guard-trusted-writes.py:624` on `fix/guard-redirect-no-space`

---

## Claim 35: The bypass table, "No family is closed and three are opened, none seen in 30 days", and "from about 6.5 (446 in 68,255) to near 5.8"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:249-267`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's before and after on invented commands, and the arithmetic; does not establish that the listed examples exhaust a family.

Hard before and no opinion after: a standard-input script with `>= 1`; `perl -i -pe`, `sed --in-place` and `patch` beside a misread `>=`; `ln -sf install.sh`; `git checkout install.sh`; a script run by path under `node/`; `curl .../install.sh -o`; `bun -e` by path; `/opt/ruby/bin/ruby3.2 -e`; `install-sh`; `rsync-ssl`. Soft before and nothing after: `>=2/CLAUDE.md`. `curl .../a.sh -o`, bundled flags, late `-i`, `git checkout` and a shell write to a checkout's skill file get no opinion before and after. That is three opened rows (`:251`, `:253`, `:254`) and none closed. Bundled flags with no other write: 5 recorded, none naming a protected file. 446 and 395 in 68,255 are 6.53 and 5.79 per thousand.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `O/b.txt`, `O/a.txt`

---

## Claim 36: "For the dev cycle" items 1 to 6, the cross-references, and the brief's acceptance criteria

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:294-301`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers item numbers, cited questions and that each brief criterion is addressed; does not cover criteria 8 and 10, which are finished by the loop and the merge rather than by the document.

`:16` "items 3 and 5" are the misreadings and the speed; `:152` "item 5" is the look back; `:208` "the review step" is item 3; item 4 waits on item 3; item 6's "the build in item 2" is the narrowing; `:252` "criteria 2 and 3" hold the continued-line cases. Q-524 is the merge entry for the no-space fix and says it blocks "any build that follows from the study of what the guard takes for a write" (`docs/working/questions.md:43`, its `Blocks` line). Brief criteria 1 to 7 and 9 are answered at `:38-51`, `:24`, `:131-198`, `:200-220`, `:79-93`, `:222-233`, `:235-268` and `:294` (paraphrased — no quote available because the claim is about document structure). Every path under "Files read" exists.

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `docs/working/briefs/2026-12-23-write-guard-write-detection.md`, `docs/working/questions.md:43`, `docs/reviews/override-log.md:121`

---

## Claim 37: the document answers each acceptance criterion of its brief

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:3-6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers criteria 1 to 7 and 9 of the brief; does not cover 8 (this review, in progress) or 10 (the status line, due in the merging change).

1: lines 38 to 51, split by rule and caller. 2: line 24. 3: decisions 1 and 2, with "Change nothing" and "Only stop the misreadings" as candidates. 4: lines 70 to 77 and decision 3. 5: lines 79 to 93. 6: lines 222 to 233. 7: lines 235 to 268, and line 16 says which change is worth building. 9: the closing section is there, and `git diff --stat main...HEAD` shows files under `docs/` only (paraphrased — no quote available because the claim is about document structure).

**Replicate verdicts:** r1=Verified (compound) · r2=— · r3=Verified
**Replicate annotations:** none

**Evidence:** `docs/working/briefs/2026-12-23-write-guard-write-detection.md:21-30`

---

## Submitted claims

Claims the critics routed for checking, verdicted by one separate run at `39a3d46a`:

| Claim | Verdict | Note |
|---|---|---|
| No stretch of 40 characters of the document matches a recorded command, apart from paths, padding and a heading | Mostly accurate | The exceptions are four fragments of the document template; no recorded content |
| None of the 98 freed commands runs an install script, `curl`, `wget`, `ln`, `tar` or a file-changing `git` command | Verified | Two run a repo script by path, not followed |
| The 5-second limit has room on both sides | Verified | New guard at most 0.18 s in 50 runs; old guard at least 22 s |
| The second line of the timed cases proves the text arrived and tests the line search | Verified | Only while the `sed` pass runs last |
| `.search()` for `.match()` fails the timed lines | Mostly accurate | Four of the five |
| Cutting the text into lines fails the next-line cases | Verified | |

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 6**: "The slowest recorded command took 21 milliseconds"
- **Claim 22**: "out: `;` and `|` are ordinary inside a quoted script" (B) and "out: loses `perl -0777 -ne`" (C)
- **Claim 28**: "Its condition is a place the guard can check" (a linked git worktree under this repo's `.worktrees/`)
- **Claim 33**: "a search that skips too far loses these, and no existing test or recorded command shows it"

### Unverifiable
- **Claim 9**: "I went through the listing of all 55 newly stopped heredocs ..., a listing for the commands freed by the narrowing, and a random 60 ... The 60 held no counter-example."

## Escalations

None.

## Verdict stability

37 clusters, 34 with all reporting replicates in agreement (91%). Disagreements:

- Claim 6: r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
- Claim 28: r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
- Claim 32: r1=— · r2=Verified · r3=Mostly accurate (compound)

## Goal-Alignment Note

- **Success criterion:** one merged report for the confirming pass at 39a3d46a.
- **Answered:** yes; every replicate returned a full report.
- **Out of scope:** whether the picks are the right ones.
- **Escalate:** nothing.
