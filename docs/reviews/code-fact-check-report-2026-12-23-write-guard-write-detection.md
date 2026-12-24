# Code Fact-Check Report

**Commit:** bc0b1a20
**Replication:** k=1 (loop pass, decision 031)
**Repository:** claude-workflows, worktree wt-2026-12-23-write-guard-write-detection
**Scope:** `git diff main...HEAD`: docs/working/research-2026-12-23-write-guard-write-detection.md ("the document")
**Checked:** 2026-12-23 (runs 2026-12-24 06:06 to 06:13 UTC)
**Total claims checked:** 36
**Summary:** 25 verified, 5 mostly accurate, 0 stale, 5 incorrect, 1 unverifiable

**How the runs were made.** "The guard" is `git show fix/guard-redirect-no-space:hooks/guard-trusted-writes.py` (add1b4ac); it is byte-identical to the study's `old.py`. "The patched copy" is the study's `tree.c1M3Yb/hooks/guard-trusted-writes.py`. Every executed claim ran in `/tmp/claude-1000/s/197459234517/scratchpad/wgwd-code-fact-check` (below: RUN) or, for the study's own scripts, in the study's scratch folder beside it. All final runs exited 0. The captured output opens with its timestamp and ends with its exit code:

| Log | Command | Time (UTC) |
|---|---|---|
| RUN/q1.txt | `python3 q1.py` | 06:09 |
| RUN/q2.txt | `python3 q2.py` | 06:09:16 |
| RUN/q3.txt | `python3 q3.py` | 06:10:29 |
| RUN/q4.txt | `python3 q4.py` | 06:10:50 |
| RUN/check.txt, narrow2.txt, rules.txt, ft.txt | the study's `check.py`, `narrow2.py`, `rules.py`, `ft.py` | 06:06:49 to 06:07:33 |
| RUN/bats.txt | `bats test/hooks/guard-trusted-writes.bats test/hooks/guard-subagent-deny.bats` in RUN/tree (a copy with the patched guard) | 06:11 to 06:13 |
| RUN/shell.txt | `bash run.sh` (writes in bash and zsh on a dummy file) | 06:13:23 |
| RUN/floor.txt | `bash fl.sh` (the self-merge floor asked about four paths) | 06:13:19 |

The logs are scratch: the brief for this review allows no other file in the worktree. They hold counts and invented commands only. No logged hallucination pattern matches a claim here. No Incorrect verdict below is a fabricated symbol, so the pattern log needs no entry.

---

## Claim 1a: "Counting a Python script on standard input as a write would have stopped 55 more commands in 30 days."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:10`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how many of the 55 the guard would have stopped in the sessions they ran in; does not dispute that 55 match a rule.
**Legibility-target:** for-author
**Severity:** Medium

55 commands newly match a rule, but only 32 would have been stopped: 31 hard and 1 soft in a marked session. The other 23 are soft matches in unmarked sessions, where the document itself says there is no stop: "An unmarked session gets no soft stop" (`:96`). RUN/q1.txt gives `hard (4, 27) soft (3, 21) softmarked 1`. Decision 1's table carries the missing condition ("if every session were marked", `:131`); the Summary does not.

Correction: "would have matched a rule in 55 more commands, and really stopped 32 of them (31 hard, 1 soft in a marked session)". The decision does not change.

**Evidence:** RUN/q1.txt, `docs/working/research-2026-12-23-write-guard-write-detection.md:96`, `docs/working/research-2026-12-23-write-guard-write-detection.md:131`

---

## Claim 1b: "Three of them wrote a file the guard protects, and none of those three was in a session that had fetched a web page."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the study's target resolver on the 55 and the marked flag; does not establish the targets of the 2 that could not be resolved.

RUN/q1.txt lists three with a protected target: one hard and one soft on an instruction-file name, one soft on a skill file. All three have the marked flag false. Five of the 55 are in marked sessions (4 hard, 1 soft), as decision 1's row 2 says.

**Evidence:** RUN/q1.txt, RUN/check.txt

---

## Claim 2: "They would have refused 31 of those 55. None wrote a file the hard rules are for."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 31 hard matches; does not establish anything about writes made by a script run by path.

Of the 31, 30 have no protected target and 1 writes an instruction file in a checkout, which is a soft file (RUN/q1.txt: `('hard', 'none'): 30`, `('hard', 'checkout'): 1`). The document says the same at `:153`.

**Evidence:** RUN/q1.txt, RUN/rules.txt

---

## Claim 3a: "Together they caused 102 of 678 recorded stops ... None of the 102 wrote a protected file, as far as the measurement can see"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a replay of all 68,255 calls through the old and patched guards; does not establish that commands of other shapes are safe to free (Claims 5b and 21b).

The replay changes 102 answers, all from a stop to no opinion: 53 hard and 49 soft, 102 distinct commands. All 102 have no protected target and no unresolved target.

**Evidence:** RUN/q2.txt, RUN/check.txt

---

## Claim 3b: "56 of them stops that really fired" and "483 of them really fire"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:12`, `docs/working/research-2026-12-23-write-guard-write-detection.md:55`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the transcripts record against what the replay computes; does not establish why the few differences exist.
**Legibility-target:** for-author
**Severity:** Low

Both numbers are the branch's guard replayed over old commands, not stops on record. "Fire" is computed as a hard answer, or a soft answer in a marked session. The transcripts hold the guard's own refusal text for 442 of the 446 hard matches, and for 52 of the 56. Of the 37 soft matches in marked sessions, 9 have an error result. 28 of the 483 ran and returned no error.

The Method section states the replay for the newly stopped commands (`:30`) but not for the ones "stopped today". Correction: say once that "stopped" and "fire" are today's guard replayed, and that 442 hard refusals (52 of the 56 freed) are on record.

**Evidence:** RUN/q1.txt, RUN/q2.txt, `docs/working/research-2026-12-23-write-guard-write-detection.md:30`

---

## Claim 4: "Making the shell rule catch `skills/x/SKILL.md` by name would stop 1,094 more commands, 73 of them real edits of such a file."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:13`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Summary's wording; decision 3's table row (`:190`) states the same count correctly.
**Legibility-target:** for-author
**Severity:** Medium

This is a soft rule, so it stops only in marked sessions. RUN/rules.txt gives 1,094 new soft matches, 194 of them marked. The table says it right: "1,094 newly stopped if marked, 73 real; 194 in marked sessions".

Correction: "would match 1,094 more commands (194 in marked sessions, where it stops them), 73 of the 1,094 real edits".

**Evidence:** RUN/rules.txt, `docs/working/research-2026-12-23-write-guard-write-detection.md:190`

---

## Claim 5a: "128 KiB of repeated `sed` on one line takes about 40 seconds. The slowest recorded command took 21 milliseconds ... takes about 10 milliseconds on the same text"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:14`, `docs/working/research-2026-12-23-write-guard-write-detection.md:81-91`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 8, 16 and 32 KiB on the old pattern and 128 KiB on the patched copy; the old pattern's 128 KiB time is extrapolated from the growth, not re-run.

| Word | Old, 8 / 16 / 32 KiB (s) | Patched, 128 KiB (s) |
|---|---|---|
| `sed` | 0.185 / 0.846 / 2.942 | 0.0115 |
| `python` | 0.078 / 0.301 / 1.057 | 0.0114 |
| `dd` | 0.186 / 0.708 / 2.655 | 0.0124 |

Each doubling costs about four times as much, so the growth is quadratic and 128 KiB lands near the document's 20 to 43 seconds. The slowest recorded command took 12.4 ms here, against 21 ms on what the document calls a loaded machine. The longest recorded line is 3,381 characters, as stated.

**Evidence:** RUN/q2.txt, RUN/q1.txt

---

## Claim 5b: "Searching line by line gives the same answers", and the change "gives nothing up"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:14`, `docs/working/research-2026-12-23-write-guard-write-detection.md:16`
**Type:** Behavioral / Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the search as described at `:90` and as built in the patched copy; the narrower claim about recorded commands is Claim 15 and holds.
**Legibility-target:** for-author
**Severity:** High

Today's pattern can cross one line break, because the `\s` before the flag matches a newline:

```python
# hooks/guard-trusted-writes.py:636, :639 (fix/guard-redirect-no-space)
r"|\btee\b|\bsed\b[^\n|;&]*\s-\w*i\w*\b"       # tee, sed -i
r"|\b(python[0-9.]*|node|perl|ruby)\b[^\n]*\s-[ce]\b"  # inline interpreters
```

(excerpt of two alternatives; the whole pattern, `:632-640`, was read)

So a flag at the start of a continued line is seen today and is lost by a search that splits on newlines. In the table, `⏎` is a backslash and a line break:

| Command | Old | Patched |
|---|---|---|
| `python3 ⏎-c '...'` naming a bare CLAUDE.md | soft | none |
| `sed ⏎-i s/a/b/ CLAUDE.md` | soft | none |
| `sed 's/a/b/' ⏎-i CLAUDE.md` | soft | none |
| `sed ⏎-i s/a/b/` on the CLAUDE.md in `~/.claude` | **hard** | none |

The first two forms were run in bash and zsh on a dummy file, and both wrote it. With an indented second line the old pattern already misses them (`python3 ⏎  -c`: none on both). No recorded command starts a continued line with such a flag, which is why the replay shows no difference.

Correction: say "the same answer on every recorded command", and either join continued lines (backslash and newline) before splitting, or keep one `\s` across the break. Then add the case to the acceptance criteria.

**Evidence:** RUN/q2.txt (named examples), RUN/shell.txt, `hooks/guard-trusted-writes.py:632-640`

---

## Claim 6: What exists: how `bash_targets` decides, and what differs between main and the branch

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:20-24`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `bash_targets` and `soft_gate`'s caller in full and both guards on every recorded call; "only in a marked session" leaves out that the soft rule also asks when the mark cannot be read.

```python
# hooks/guard-trusted-writes.py:671-674 (branch)
def bash_targets(cmd: str):
    has_write = bool(WRITE_PRIMITIVE.search(cmd))
    if not has_write:
        return None
```

(excerpt ends :674; enclosing `bash_targets` continues to :687, read)

The hard fragments and co-occurrence rules follow, then `SOFT_FRAG`. No rule links the write to the name. `git diff main fix/guard-redirect-no-space` on the file changes `SOFT_FRAG`, the subagent message and comments, and leaves `WRITE_PRIMITIVE`'s code alone. The counts agree: hard 446 on both, soft 232 against 226, and 31 hard and 24 soft on both for standard-input scripts.

**Evidence:** RUN/q1.txt, `hooks/guard-trusted-writes.py:632-687`

---

## Claim 7: Records: 64 sessions, 68,255 calls, 57,467 distinct, 62,442 from subagents, 7,669 marked in 6 sessions

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:28`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every count held in the pickles; the 2,225 transcript files are not in them (2,234 exist now, and the folder grows).

RUN/q1.txt reproduces each number and the time span 2026-11-24T00:12 to 2026-12-24T05:43.

**Evidence:** RUN/q1.txt

---

## Claim 8: "it finds about 98% of Python heredocs and 86% of `-c`/`-e` calls"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the study's `cross.py` comparison; does not establish that each missed call is prose or a script being written to a file.

The plain search finds 3,739 distinct heredoc commands, 63 of them missed by the reader (98.3% found), and 1,001 inline calls, 141 missed (85.9% found). Paraphrased — no quote available because the script also prints transcript text, so only its count lines were read and no log was kept (`python3 cross.py | grep "regex "`, exit 0).

**Evidence:** the study's `cross.py`

---

## Claim 9: "I went through the listing of all 55 ... and a random 60 ... The 60 held no counter-example."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:32`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the scripts for such a review exist; does not establish that a person or agent read the listings, or what they concluded.
**Legibility-target:** for-orchestrator-synthesis
**Severity:** Low

`newstop.py` lists the 55 and `sample.py` draws 35 hard and 25 soft commands, 60 in all (paraphrased — no quote available because the claim is about a reading that left no record). Checking it would need the reader's notes.

**Evidence:** the study's `newstop.py`, `sample.py`

---

## Claim 10: "186 of 3,687 heredocs, 4 of the 446 hard stops" could not be resolved

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:33`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers calls classed "unresolved"; 7 more heredocs have one unresolved target beside a protected one that was found.

RUN/q1.txt: heredocs 3,687, class unresolved 186; hard stops unresolved 4.

**Evidence:** RUN/q1.txt

---

## Claim 11: The table of missed forms, and the split of the 146 and the 55

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:40-51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cell and the three bullets with counts; does not establish writes made through a subprocess or a script run by path.

- Standard input: 3,690 (662 / 3,028), 1,559 unseen, 146 protected of which 77 unseen, hard 4 / 27, soft 3 / 21, 1 marked. All the programs are Python.
- `perl -i -pe`: 5 (0 / 5), 1 unseen. `sed --in-place` and the late `-i`: 0. `patch`: 19 (0 / 19), 0 unseen, 14 unreadable.
- The 146 are 144 skill-type files and 2 instruction files, both unmarked.
- The no-space research's "28 of the 40 ... 18 of them by the hard rules" is quoted correctly.

**Evidence:** RUN/q1.txt, RUN/q2.txt, RUN/q3.txt, `docs/working/research-2026-12-23-guard-redirect-no-space.md:169` (branch fix/guard-redirect-no-space)

---

## Claim 12: "No hard stop wrote a live global policy file. Nine wrote below `~/.claude/jobs/` ... 4 could not be resolved."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:55-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 446 hard matches, the 678 total and the 454 / 29 split; the word "fire" is Claim 3b.

All 9 hard matches with a live target aim below `.claude/jobs`. Another 2 aim at skill-type files in a checkout and 36 at scratch copies, neither of them a global policy file.

**Evidence:** RUN/q1.txt

---

## Claim 13: The misreadings table: 35/13, 44/30, 19/10, 102 (53 hard, 49 soft), 56 (2, 51, 3)

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:61-68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's counts on recorded commands; "fire" carries Claim 3b's caveat.

`narrow2.py` reproduces the three rows and `check.py` the last. The simple `>=` rule that is actually picked removes 22 stops alone, 12 firing, which fits "19 or more" and "10 or more". The document could state 22 and 12 and drop the mixed definitions.

**Evidence:** RUN/narrow2.txt, RUN/check.txt, RUN/q2.txt

---

## Claim 14a: Checkout skill files: 156 shell writes, all subagents, 7 marked (3 real, 4 fixture or copy), 6 with no opinion; 88 and 0 file-tool calls

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:74-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts; does not establish that every one of the 156 changed the file.

RUN/q2.txt gives 156 (0 / 156), 7 marked, 6 with no opinion and 1 hard. RUN/q3.txt gives 3 on a real skill and 4 on fixtures. RUN/ft.txt gives 88 checkout skill calls, none marked.

**Evidence:** RUN/q2.txt, RUN/q3.txt, RUN/ft.txt

---

## Claim 14b: "The Edit column is 0 because the dev cycle holds back skill-editing builds in a marked session."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:77`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers when the hold is first on record against when sessions were marked; does not establish why the earlier marked sessions edited no skill.
**Legibility-target:** for-author
**Severity:** Low

The hold exists: "it frees builds that edit a skill, which the cycle now holds back in any session that has fetched a page" (`docs/working/questions.md:426`). The roadmap first records it from "iteration 2026-12-23-0920" (`docs/roadmap.md:514`). Of the 6 marked sessions, 4 ended before that (2026-12-04, two on 12-09, and 12-22), so the hold cannot explain their zeros.

Correction: "0, in part because the dev cycle has held back such builds since 2026-12-23".

**Evidence:** RUN/q4.txt, `docs/working/questions.md:426`, `docs/roadmap.md:514`

---

## Claim 15: "It gives today's answer on all 57,467 distinct commands."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers recorded commands with today's words and only the search changed; does not establish equality on other text, where Claim 5b shows a difference.

An independent line-by-line version differs from the old pattern on 0 of 57,467 commands.

**Evidence:** RUN/q2.txt

---

## Claim 16a: "What writes a protected file and is stopped today stays stopped."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:97`, `docs/working/research-2026-12-23-write-guard-write-detection.md:122`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the invariant and hard constraint C1 as worded for any command; the two success checks named beside them pass (Claim 16b).
**Legibility-target:** for-author
**Severity:** High

Claim 5b's commands write a protected file, are stopped by the old guard (one of them by the hard rules) and pass the patched copy. The success tests cannot see this, since no suite case and no recorded command has the form.

Correction: fix the search as in Claim 5b, or state the lost form as a known cost. As picked, the design does not meet its own C1.

**Evidence:** RUN/q2.txt (named examples), RUN/shell.txt

---

## Claim 16b: "the guard's two suites (138 tests) pass on a patched scratch copy, and none of the 102 freed commands has a protected target"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two named suites on a copy of the patched tree; does not establish the full test suite or a live run.

138 passed, 0 failed, exit 0. The study's own two logs also hold 138 passes each.

**Evidence:** RUN/bats.txt, RUN/q2.txt

---

## Claim 17: Prior art, gotchas and prior failures

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:101-118`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cited entries and quotes; the author's own refused command (`:107`) was not looked up.

- The override log's trigger reads "the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands" (`docs/reviews/override-log.md:121`).
- FP-055, FP-127 and FP-185 all read `cause:overbroad-guard fix:narrow-the-guard`. FP-214 reads `cause:fail-open`. FP-219 is the unseen prompt.
- Q-048's archive entry says "Three review passes ... each found new ways past the text-matched exemption". Decision 014 names the "deny-with-guidance hook" at `:77`.
- The options pattern does grow exponentially: 16, 20 and 24 repeated options took 0.001, 0.007 and 0.054 seconds.

**Evidence:** `docs/reviews/override-log.md:121`, `docs/failure-patterns.md:198`, `docs/failure-patterns.md:270`, `docs/failure-patterns.md:328`, `docs/failure-patterns.md:357`, `docs/failure-patterns.md:362`, `docs/decisions/014-secure-tool-guidance-layers.md:77`, `docs/working/questions-archive.md:1294`, RUN/q3.txt

---

## Claim 18: Decision 1's table and the numbers in its text

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:133-153`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows 0 to 6 and 9 and the text's counts; rows 7, 8, 10 and 11 hold judgments, not measurements.

| Row | New | Real | Marked |
|---|---|---|---|
| 2 | 55 (31 hard) | 3 | 5 |
| 3 | 49 (30 hard) | 3 | 4 |
| 4 | 49 | 3 | 4 |
| 5 | 6 | 2 | 1 |
| 6 | 180 | 136, and 15 scratch | 9 |
| 9 | 1,297 | 3 | 143 |

3 in 49 is 1 in 16, as stated.

**Evidence:** RUN/rules.txt, RUN/q2.txt

---

## Claim 19: Decision 2's table

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:157-171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts for A to E, N and G; does not establish D's "a new one would be a way through".

A 35/13/0, B 40/17/3, C 40/17/3, D 40/17, E 60 stops and 445 inline scripts, N 44/30. E's "not counted" firing figure is 33. One of C's 3 lost scripts holds `perl -0777 -ne`. N and G free 43 more firing stops than A (56 less 13).

**Evidence:** RUN/q2.txt, RUN/q3.txt, RUN/narrow2.txt

---

## Claim 20: "a command name followed by `/` is a folder, one followed by `.sh` is another name"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:168`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the matched words for A and N; does not establish that the rest of a freed command writes nothing.

I found no honest command in bash or zsh where the word freed by A or N is the command itself. What they do free is a write by another program that today is caught only by the misread word. An inline script given to `/home/node/.venv/bin/ipython` that names CLAUDE.md goes from hard to no opinion. The first bypass row (`:230`) states this family.

**Evidence:** RUN/q2.txt (named examples), `docs/working/research-2026-12-23-write-guard-write-detection.md:230`

---

## Claim 21a: The acceptance examples other than `head -c 100` behave as stated

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:219`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rule each command matches on the old and patched guards; the caller (main thread or subagent) was not varied, as `bash_targets` does not read it.

`rg x install.sh CLAUDE.md` and `awk 'NR>=2' CLAUDE.md` go from soft to none (the `awk` on the file in `~/.claude`: hard to none). `/usr/bin/python3 -c`, `install -m 644 a CLAUDE.md`, `/usr/bin/install a CLAUDE.md` and `awk 'NR>=2' a >CLAUDE.md` stay soft.

**Evidence:** RUN/q2.txt, RUN/check.txt

---

## Claim 21b: "`>=x` writes to a file whose name starts with `=`" (and so cannot be "a redirect to a protected name")

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:168`, `docs/working/research-2026-12-23-write-guard-write-detection.md:12`, `docs/working/research-2026-12-23-write-guard-write-detection.md:123`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash 5.2 and zsh 5.9 with default options; does not suggest that either form turns up in honest use.
**Legibility-target:** for-author
**Severity:** Low

- **zsh**, the shell these sessions use, expands `=name` to the path of a command of that name. With an executable `PROT.txt` in a folder on `PATH`, `echo x >=PROT.txt` overwrote it.
- **bash** reads `>=/../PROT.txt` as a path through a folder named `=`. Where that folder exists, the write reached `PROT.txt`.

The same two spellings of CLAUDE.md go from soft to none on the patched copy. Both need an odd setup, so the pick can stand, but C2's "one the shell cannot read as ... a redirect to a protected name" is not met as worded.

Correction: "in bash, `>=x` writes to a file named `=x`; zsh can expand `=x` to a command's path, which matters only if a protected file is an executable on `PATH`".

**Evidence:** RUN/shell.txt, RUN/q2.txt (named examples)

---

## Claim 22: Decision 3's table

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:187-196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows 1 to 3; rows 4 and 5 are design judgments.

1,094 / 73 / 194 marked, 1,226 / 147, and 180 / 136 / 15 / 9 marked all reproduce. 73 in 1,094 is 7% and 147 in 1,226 is 12%.

**Evidence:** RUN/rules.txt

---

## Claim 23a: "In this container the installed skills are a root-owned copy, and `install.sh` copies them on a bare host"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:198`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the link script and README say; does not establish the state of any bare host.

"The payload is baked into the image at /opt/claude-workflows (root owned, mode 0555) and symlinked into the volume here" (`devcontainer-config/link-claude-home.sh:15-18`). The README says the skills are "copied into `~/.claude/skills` by `install.sh`" (`README.md:183`).

**Evidence:** `devcontainer-config/link-claude-home.sh:15-18`, `README.md:183`

---

## Claim 23b: "A self-merged build cannot change one: instruction and prompt files need the owner's merge."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:198`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the self-merge floor's answer for four paths; does not establish other checks a self-merge passes through, such as its brief's `Paths:` line.
**Legibility-target:** for-author
**Severity:** Medium

True of a file named `SKILL.md`: the floor matches `^skill\.md$` (`scripts/lib/dev-cycle-read.sh:681`). It is not true of a skill's other prompt files. The floor refused `skills/code-review/SKILL.md` as an instruction file, but let `skills/code-review/references/chat-synthesis.md` and `skills/ai-personas-critique/personas.md` pass.

It matters because the decision and candidate 4 cover the whole `skills/` folder. 21 of the 156 shell writes touched only files other than a `SKILL.md`.

Correction: "A self-merged build cannot change a `SKILL.md`; a skill's reference files can be self-merged, and reach a session at the next release".

**Evidence:** RUN/floor.txt, RUN/q4.txt, `scripts/lib/dev-cycle-read.sh:681`

---

## Claim 24: Q-515's options and how each choice fares under them

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:127`, `docs/working/research-2026-12-23-write-guard-write-detection.md:204-213`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the match with the open question and the counts; "contradicts the direction" and the like are judgments.

Q-515 reads: [1] "no longer asks about files the Write and Edit tools put in those two folders", [2] "keeps its outright refusals and drops every ask", [3] "No change" (`docs/working/questions.md:421-423`). Under [2] only the hard stops count, so 53 of the 56 remain a saving.

**Evidence:** `docs/working/questions.md:406-430`, RUN/check.txt

---

## Claim 25: "`head -c 100` on an installed skill given by its `/home/node/...` path" is newly freed

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:219`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two natural spellings of the example; does not cover other readers with a later ` -c`.
**Legibility-target:** for-author
**Severity:** Medium

Read literally, `head -c 100 /home/node/.claude/skills/x/SKILL.md` gets no opinion from the old guard either, because its ` -c` comes before `node/`. A test written that way passes before the change and pins nothing. The misread needs the path first: `cat /home/node/.claude/skills/x/SKILL.md | head -c 100` goes from soft to none.

Correction: spell the example with the pipe.

**Evidence:** RUN/q2.txt (named examples)

---

## Claim 26: The bypass table

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:228-239`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rows given and one family missing; does not establish that no other family is missing.
**Legibility-target:** for-author
**Severity:** Medium

The rows hold: bundled flags with no other write are 5 calls, none naming a protected file, and the "stopped, as today" rows were run. The table leaves out a family the change opens: an interpreter's `-c` or `-e`, or `sed`'s `-i`, at the start of a line continued with a backslash (Claim 5b). The first row does not cover it, since there the real write is what is caught today, not a misread word.

Correction: add the row, or remove the family by fixing the search.

**Evidence:** RUN/check.txt, RUN/q2.txt (named examples)

---

## Claim 27: "from about 6.5 (446 in 68,255) to near 5.8"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:243`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic for hard matches; does not establish that a later month's work is comparable.

446 / 68,255 is 6.53 per 1,000, and 393 / 68,255 is 5.76.

**Evidence:** RUN/q1.txt, RUN/check.txt

---

## Claim 28: The notes for the dev cycle (Q-524, Q-515, the override log's trigger)

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:269-273`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the references; does not judge the proposals.

Q-524 is the open merge entry of the no-space fix (`docs/working/questions.md:43`). Q-515 says option [2] "frees builds that edit a skill" (`:426`). The deferral of 2026-09-21 names the next change to `WRITE_PRIMITIVE`.

**Evidence:** `docs/working/questions.md:43`, `docs/working/questions.md:426`, `docs/reviews/override-log.md:121`

---

## Claim 29: The document answers each of the brief's acceptance criteria

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:3-7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that an answer to criteria 1 to 7 and 9 is present; its correctness is judged above, and criteria 8 and 10 belong to the review and the merge.

| Criterion | Answered at |
|---|---|
| 1 counts per form, by rule and caller | `:38-51` |
| 2 branch guard, and main's difference | `:24` |
| 3 three choices settled, with both named candidates | `:129-183` |
| 4 skill files | `:70-77`, `:185-200` |
| 5 time, and whether the pick bounds it | `:79-91`, `:218` |
| 6 Q-515 | `:202-213` |
| 7 criteria, bypass families, what would show failure | `:215-244` |
| 9 this file, with "For the dev cycle" last | `:267-273` |

The brief's status line still reads open, which criterion 10 leaves to the merging change.

**Evidence:** `docs/working/briefs/2026-12-23-write-guard-write-detection.md`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1a** (`docs/working/research-2026-12-23-write-guard-write-detection.md:10`): 55 commands newly match; only 32 would have been stopped (31 hard, 1 soft in a marked session).
- **Claim 4** (`docs/working/research-2026-12-23-write-guard-write-detection.md:13`): 1,094 newly match; only the 194 in marked sessions would be stopped.
- **Claim 5b** (`docs/working/research-2026-12-23-write-guard-write-detection.md:14`): line by line does not give the same answers. A `-c` or `-i` at the start of a backslash-continued line is caught today and lost.
- **Claim 16a** (`docs/working/research-2026-12-23-write-guard-write-detection.md:97`): for the same reason, a protected write stopped today can pass, once from the hard rules. C1 is not met.
- **Claim 21b** (`docs/working/research-2026-12-23-write-guard-write-detection.md:168`): `>=x` can reach a protected name, by zsh's `=name` expansion or a folder named `=`. Rare; reword.

### Stale
- None.

### Mostly Accurate
- **Claim 3b** (`docs/working/research-2026-12-23-write-guard-write-detection.md:12`): "really fired" is a replay of today's guard; 52 of the 56, and 442 of the 446 hard stops, are refusals on record.
- **Claim 14b** (`docs/working/research-2026-12-23-write-guard-write-detection.md:77`): the hold is on record only from 2026-12-23, after 4 of the 6 marked sessions.
- **Claim 23b** (`docs/working/research-2026-12-23-write-guard-write-detection.md:198`): true of `SKILL.md`; a skill's reference files pass the self-merge floor.
- **Claim 25** (`docs/working/research-2026-12-23-write-guard-write-detection.md:219`): `head -c 100 <path>` already gets no opinion; the example needs `cat <path> | head -c 100`.
- **Claim 26** (`docs/working/research-2026-12-23-write-guard-write-detection.md:228`): add the continued-line family.

### Unverifiable
- **Claim 9** (`docs/working/research-2026-12-23-write-guard-write-detection.md:32`): the reading by hand left no record; the reader's notes would be needed.

## Goal-Alignment Note

- **Success criterion:** A report saved to /workspace/.worktrees/wt-2026-12-23-write-guard-write-detection/docs/reviews/code-fact-check-report-2026-12-23-write-guard-write-detection.md in the skill's format, with `**Commit:** <sha>` and `**Replication:** k=1 (loop pass, decision 031)` in its header.
- **Answered:** every table was recomputed and agrees with the records. The decision not to widen holds on the corrected numbers. The narrowing needs its line-by-line search fixed before its own hard constraint C1 holds.
- **Out of scope:** the guard itself, the choice between the options, and any change to the document.
- **Escalate:** nothing for the owner. The author should settle Claims 5b and 16a first, since a build made from these acceptance criteria would pass its tests and still lose a stop that works today.
