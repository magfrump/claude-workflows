# Code Fact-Check Report

**Commit:** 39a3d46a
**Repository:** /workspace/.worktrees/wt-2026-12-23-write-guard-write-detection
**Scope:** `docs/working/research-2026-12-23-write-guard-write-detection.md` at HEAD (branch diff `main...HEAD`), against `fix/guard-redirect-no-space:hooks/guard-trusted-writes.py`
**Checked:** 2026-12-23
**Total claims checked:** 21
**Summary:** 19 verified, 1 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

"The document" and bare `:N` references mean the research document. `old.py` is the branch's guard, byte-identical to `git show fix/guard-redirect-no-space:hooks/guard-trusted-writes.py`.

**Execution provenance.** All executed claims ran in one of these, each with its output captured beside it. Scratch is `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-write-guard-write-detection/`, and `O` is its `code-fact-check-r1-pass3/`. Outputs hold counts, option shapes and invented commands only.

| Run | Command | Working directory | Exit | Started (UTC-8) | Output |
|---|---|---|---|---|---|
| R1 | `timeout 500 python3 a.py` | `O` | 0 | 2026-12-23T22:55:20 | `O/a.txt` |
| R2 | `timeout 300 python3 b.py` | `O` | 0 | 2026-12-23T22:55:45 | `O/b.txt` |
| R3 | `python3 O/c.py`, then `rules.py`, `narrow.py`, `ft.py` | scratch | not recorded; every script printed its last line | about 22:57 | `O/c.txt` |
| R4 | `timeout 500 bats test/hooks/guard-trusted-writes.bats test/hooks/guard-subagent-deny.bats` | `O/tree` (fresh archive of the branch, patched with `patch_copy2.py`) | 0 | 2026-12-23T22:59:17 | `O/bats.txt` |
| R5 | `timeout 200 python3 d.py`; `bash code-fact-checker/floor.sh` | `O`; the worktree | not recorded; both printed their last line | about 23:01 | `O/d.txt`, `O/floor.txt` |
| R6 | `timeout 60 bash e.sh` | `O/sh.*` | 0 | 2026-12-23T23:02:06 | `O/e.txt` |

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "Together they alone cause 98 of the 678 matches, 53 of which really fire. None of the 98 wrote a protected file, as far as the measurement can see, and a misread word is itself the write only in odd cases"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Summary's numbers, the misreadings table (`:61-68`) and the odd cases named; does not establish that a freed command's run-time target was harmless beyond what the target resolver could read.

R1 replayed the document's own block: `ANG freed 98 hard 51 soft 47 fire 53 main 2 sub hard 49 soft marked 2 denied 50 K {'none': 98} stdin 6` (`O/a.txt`). The single rows also match: A 35 and 13, N 44 and 30, G 18 and 9. The odd cases behave as said: `install-sh a ~/.claude/settings.json` goes from hard to no opinion and `echo x >=2/CLAUDE.md` from soft to no opinion (`O/b.txt`). R6 shows that bash writes `>=2/NAME` only into an existing folder `=2`.

**Evidence:** `O/a.txt`, `O/b.txt`, `O/e.txt`

---

## Claim 2: "Counting a Python script on standard input as a write would have made 55 more commands match a rule in 30 days, and stopped 32 of them (31 by the hard rules, 1 in a marked session). Three of the 55 wrote a file the guard protects"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Summary items 1 and 2 and the forms table (`:40-51`); does not establish the truth of targets built at run time (186 unresolved heredocs, as the document says).

R1 gives 3,690 calls (662 main), 1,559 unseen, and newly stopped 27 + 4 hard and 21 + 3 soft, 1 soft in a marked session. Three have a protected target: one hard instruction file, one soft instruction file, one skill file, all unmarked. R3 gives 146 checkout writes, 77 of them unseen, split 144 skill files and 2 instruction files. `perl -i` 5 and 1 unseen, `sed --in-place` 0, late `-i` 0, and `patch` 19 with 14 unresolved also match.

**Evidence:** `O/a.txt`, `O/c.txt`

---

## Claim 3: "Making the shell rule catch `skills/x/SKILL.md` by name would match 1,094 more commands (194 in marked sessions, where it would stop them). 73 of the 1,094 are real edits of such a file."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this item, the skill-file table (`:72-77`) and decision 3's rows 1 to 3; does not establish the split of the 7 marked writes into 3 real and 4 fixtures, which was not re-read.

R3: `new 1094 ... marked 194; real 73`, `new 1226 ... real 147`, and `new 180 ... marked 9; real 136, scratch copy 15`. Checkout skill writes: 156 by the document's class (one more command also writes under `~/.claude/jobs`), all from subagents, 7 marked, 6 with no opinion. Edit and Write calls: 88 checkout skill files, none marked. Of six marked sessions, four began before 2026-12-23; the other two hold most of the marked calls, which the sentence at `:77`, about sessions, does not deny.

**Evidence:** `O/c.txt`, `O/a.txt`

---

## Claim 4: "128 KiB of repeated `sed` on one line takes about 40 seconds. ... Looking once per line ... gives the same answers and takes about 10 milliseconds on the same text"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:14`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers growth and size of the times at `:14` and `:81-93`; does not establish the exact digits, which the document disclaims, nor the "only the `node/` fix" column.

R2 measured today's pattern at 16 and 32 KiB: `sed` 0.52 and 1.99 s, `python` 0.17 and 1.05 s, `dd` 0.61 and 2.43 s, about four times or more per doubling. The block takes 9 to 14 ms at 128 KiB. `SETTINGS_OR_HOOKS` took 0.36 s at 32 KiB, so about 6 s at 128 KiB. The longest recorded line is 3,381 characters and the longest `settings` run 61 (R1). My slowest recorded command took 7.9 ms against the document's 21 ms: run-to-run noise that does not alter the point.

**Evidence:** `O/b.txt`, `O/a.txt`

---

## Claim 5: "Main and the branch `fix/guard-redirect-no-space` (read with `git show`) have the same `WRITE_PRIMITIVE`; the branch adds only comments beside it. ... 232 soft matches against main's 226; the hard count is 446 on both."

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

**Evidence:** `O/c.txt`, `hooks/guard-trusted-writes.py:671-687` on the branch

---

## Claim 6: "They hold 68,255 shell calls (57,467 distinct), 62,442 of them from subagents. 7,669 were made after their session's first successful web fetch, in 6 sessions"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers call, session and date counts, the reader's coverage (`:29`), "442 of the 446" (`:30`), and the stops table (`:55-57`); does not establish the 2,225 file count, since the live folder has grown to 2,249.

R1: 68,255 calls, 57,467 distinct, 62,442 sub, 7,669 marked in 6 of 64 sessions; `fires 483 sub 454 hard on record 442 soft marked 37`. R3: range 2026-11-24 to 2026-12-24T05:43Z, and 9 hard matches with a live target, all below the `jobs` folder. My own text searches find a similar coverage: 3,679 of 3,736 heredocs (98%) and 563 of 671 `-c`/`-e` calls (84%, against the document's 86% with a slightly different search).

**Evidence:** `O/a.txt`, `O/c.txt`

---

## Claim 7: "I went through the listing of all 55 newly stopped heredocs ..., a listing for the commands freed by the narrowing, and a random 60 ... The 60 held no counter-example."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:32`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the hand reading happened and what it found; does not cast doubt on the counts, which were recomputed.

No record of the reading or the 60 chosen commands exists (paraphrased — no quote available because the claim covers absent evidence). The rubric's row C6 already settles this as Won't-Fix, since a record would hold private text. Nothing to change.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-write-guard-write-detection.md`

---

## Claim 8: "It gives today's answer on all 57,467 distinct commands and on 300,000 random strings." / "A first version that cut the text lost that case, even for the hard rules"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:90`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the search as written in the code block, compared with today's pattern plus only the three lookaheads, and the first version's loss (`:91`); does not prove equality for every string, though no difference was found.

I built the reference from the guard's own pattern by adding only the three lookaheads, separately from the author's `v2.py`. The block, taken from the document, gave `block vs ref on recorded: 0`, `random diff 0` over 600,000 fresh random strings rich in line breaks and separators, `gained 0`, and `newly stopped by block: 0` (`O/a.txt`). It also agrees with the tested copy on every recorded command. The first version turns `python3 \` and `sed \` with the flag on the next line from hard to no opinion (`O/d.txt`).

**Evidence:** `O/a.txt`, `O/d.txt`

---

## Claim 9: "The guard's two suites (138 tests) pass on a patched scratch copy, and none of the 98 freed commands has a protected target."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two suites named on a freshly patched copy; does not establish the repo's other suites.

R4 on a fresh archive of the branch, patched and identical to the tested copy: `1..138`, 138 ok, 0 not ok. The freed commands all have class `none` (Claim 1).

**Evidence:** `O/bats.txt`, `O/a.txt`

---

## Claim 10: "The override log defers it to 'the next change to WRITE_PRIMITIVE, or any live bypass'."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the override-log quotation, the five failure patterns (`:108-116`), record 014, Q-048 and the no-space study's "28 of 40, 18 hard" (`:51`); does not establish that no other failure pattern bears on this.

`docs/reviews/override-log.md:121` reads "Revisit trigger: the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands." FP-055, FP-127 and FP-185 all carry `cause:overbroad-guard fix:narrow-the-guard` (`docs/failure-patterns.md:198`, `:270`, `:328`); FP-214 is the fail-open case and FP-219 the unseen prompt (`:357`, `:362`). The Q-048 entry says "Three review passes on `ans/guard-q048-q050` each found new ways past the text-matched exemption" (`docs/working/questions-archive.md`). The no-space study's line 169 gives "about 28 of the 40 would be stopped, 18 of them by the hard rules".

**Evidence:** `docs/reviews/override-log.md:121`, `docs/failure-patterns.md:198`, `docs/failure-patterns.md:357-362`, `docs/decisions/014-secure-tool-guidance-layers.md:77`

---

## Claim 11: C1 and C2: "no command passes whose write the pattern recognises today as a write" and "every newly passed text is one the shell cannot read as the command, or as a redirect to a protected name in an ordinary folder"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:124-125`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three lookaheads as worded, with the stated loss for writes beside a misread word; does not establish that writes the guard never recognised are safe.

Real commands keep their answer: `sudo cp`, `/bin/cp`, `\cp`, `'cp'`, `cp\` with a line break, `env python3 -c`, and python, node, perl and ruby by path all stay hard (`O/b.txt`). `>= NAME` is freed, and R6 shows that the shell then writes a file called `=`. In zsh `>=foo` wrote into the command `foo`, which supports keeping `>=x` stopped, and `>=2/NAME` fails there, so "bash only" at `:254` is right.

**Evidence:** `O/b.txt`, `O/e.txt`

---

## Claim 12: The candidate table of decision 1 (New, Real, In a marked session), including "30 hard refusals, none right", "1 in 16 is right" and "1,297 | 3 | 143"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:135-150`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row with a number and the statement that the rarer forms change no recorded answer; does not establish the uncounted rows (7, 8, 10, 11), which are judgments.

R3 gives, for candidates 2 to 6, new 55, 49, 49, 6, 180; marked 5, 4, 4, 1, 9; real 3, 3, 3, 2, 136. Candidate 3 has 4 + 26 hard refusals, and its only hard one with a protected target is an instruction file in a checkout. R1 gives 1,297, 143 and 3 for candidate 9.

**Evidence:** `O/c.txt`, `O/a.txt`

---

## Claim 13: The candidate table of decision 2: rows A to E, N, G and G2 (counts)

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:159-174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numbers, including "N and G ... free 40 more"; does not cover the reasons given for rejecting B and C, which are Claim 14.

R3: A 35, B 40, C 40, D 40, E 60, with 0, 3, 3, 0 and 445 inline scripts no longer seen. R1: N 44 and 30, G 18 and 9. All three together fire 53 against A's 13, so 40 more. `>` not followed by `=` at all frees 22 and 12, within the document's "19 or more" and "10 or more".

**Evidence:** `O/c.txt`, `O/a.txt`

---

## Claim 14: "out: `;` and `|` are ordinary inside a quoted script" (B) and "out: loses `perl -0777 -ne`" (C)

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:163-164`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers why the three recorded inline scripts drop out under B and C; does not alter their count (3 is right) or the pick of A.

Three recorded inline scripts do drop out under each, and one is `perl -0777 -ne`. But today's pattern does not recognise that form either: `perl -0777 -ne 'x' f` alone gets no match, and with `| head -c 9` after it, it does (`O/c.txt`). All three recorded cases are perl with bundled flags (`-ne`, `-pe`), seen today only because an `od -c`, `grep -c` or `grep -e` stands later on the line (`O/d.txt`). That is the lucky stop that C1 (`:124`) accepts as a stated loss, so C1 does not rule B and C out. None of the three names a protected file. The precise reason would be: "3 bundled-flag perl scripts, seen today only through a later `-c` or `-e`, would no longer be; 5 more stops removed are not worth it."

- **Legibility-target:** for-author
- **Severity:** Low
- **Confidence:** High
- **Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:163-164`
- **Evidence (verbatim):** "out: loses `perl -0777 -ne`"

**Evidence:** `O/d.txt`, `O/c.txt`, `hooks/guard-trusted-writes.py:639` on the branch

---

## Claim 15: The code block, and "One combined pass, or skipping a whole line after a failed `sed`, loses writes that are stopped today. Stopping at `;` for all three words is slow again on repeated `python;`. The lookahead stands before the version digits because after them it is slow on `python3.3.3.../`."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:178-198`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the block run as written and each stated reason; does not cover its wiring into the hook's file, which the document does not show.

The block runs as written (`exec` of the text, only `re` supplied) and equals the reference (Claim 8). A combined pass misses `python3 a.py && sed -i x f`, which today is seen (`O/d.txt`). Skipping a whole line after a failed `sed` would miss `sed -n p a; sed -i x`, since its first `sed` match cannot cross the `;` (`:186`). Stopping at `;` for the interpreters took 0.22 s at 16 KiB and 0.88 s at 32 KiB, and the lookahead after the digits 0.28 s and 0.86 s; the block took 3 and 6 ms on both texts together (`O/b.txt`).

**Evidence:** `O/b.txt`, `O/d.txt`, `O/a.txt`

---

## Claim 16: Decision 3's readers of a checkout's skill file and what stands behind the ask: "126 recorded briefs in 30 days", the eval runner, the README's links, "A `SKILL.md` needs the owner's merge. A skill's reference files ... can be self-merged"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:214-218`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the readers listed and the merge floor on three sample paths; does not establish that the list of readers is complete, nor, as the document says, how often a brief's file differed from the installed one.

R3 finds 126 briefs that tell an agent to read and follow a worktree's own skill file, nearly all review critics. The eval runner has `claude_args+=(--system-prompt-file "$SKILL_FILE")` (`test/skills/generate-reports.bash:272`), with `SKILL_FILE` in the checkout (`:146`). The README has `ln -s ~/claude-workflows/skills    /path/to/project/skills` (`README.md:84`). The real floor function answers: `skills/code-review/SKILL.md refused: instr`, `skills/code-review/references/rubric.md passes`; the one exception, files under `skills/dev-cycle/`, is refused as gate code (`O/floor.txt`). The installed skills folder resolves to `/opt/claude-workflows/skills`, owned by root and not writable.

**Evidence:** `O/c.txt`, `O/floor.txt`, `README.md:82-87`, `test/skills/generate-reports.bash:146`, `test/skills/generate-reports.bash:272`

---

## Claim 17: "Its condition is a place the guard can check; the README's links point at a main clone, where the ask stays." and "so that a branch cannot change the rules of its own review (repo H1)"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:219`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that a linked worktree at a given folder can be verified, where the README's links point, and H1's wording; does not establish a ready check, since today's `_worktree_root` looks only below `.claude/`, nor how a globally installed hook would tell this repo's `.worktrees/` from another's.

Run on this very worktree, the guard's own `_verified_worktree` accepts it and refuses the main checkout, and `_worktree_root` returns nothing for `.worktrees/` (`O/e.txt`). So the building block exists and the location rule is new work, as a candidate should be. H1 reads "Code that gates, reviews or bounds a change runs from a copy that change cannot edit" (`docs/constraints.md`), and its success line names "a new gate or reviewer path". Today's disagreement is as stated: Edit of a checkout skill is `soft`, a shell write gets no opinion.

**Evidence:** `O/e.txt`, `docs/constraints.md`, `README.md:82-87`, `hooks/guard-trusted-writes.py:446-509` on the branch

---

## Claim 18: The Q-515 table and "[1] let scratch files written by Write and Edit pass, [2] drop every ask and keep only the hard rules, [3] change nothing"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:129`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the options as filed, on this branch and on main, and the numbers in the table (`:224-233`); does not establish which answer the owner will give.

`docs/working/questions.md:421-423` gives the three options with that meaning: "[1] pass scratch files", for "files the Write and Edit tools put in those two folders", "[2] stop asking at all", which "keeps its outright refusals and drops every ask", and "[3] leave it". The entry is the same on main. The table's 53, 51, 30 or 31, and 6 to 180 match Claims 1 and 12.

**Evidence:** `docs/working/questions.md:406-430`, `O/a.txt`, `O/c.txt`

---

## Claim 19: Acceptance criteria 1 to 5, including "must be stopped within 5 seconds under `timeout`; all five must fail on the old guard" and "Linux refuses one that long"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:237-242`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every example and timed case on both guards; does not establish timings on a slower or busier machine, for which the 5-second limit leaves wide room.

R2: the five timed cases are refused in 0.04 to 0.07 s on the new guard and hit the 5 s limit on the old one. All three "no opinion" cases give no opinion on the new guard and were stopped on the old. All five soft cases stay soft and all nine hard cases stay hard. `head -c 100 PATH` with the path last gets no opinion on both, so the note "the path first, or the case proves nothing" is right. An argument of 131,072 bytes fails with `Argument list too long` while 120 KiB plus the second line passes; the helper is `jq -n -c --arg c "$1"` (`test/hooks/guard-trusted-writes.bats:59` on the branch). `echo x >>= 2 CLAUDE.md` stays soft, as criterion 1 says of `>>=`. By hand, 98 commands is the freed count (Claim 1).

**Evidence:** `O/b.txt`, `O/bats.txt`, `O/a.txt`

---

## Claim 20: The bypass table, "No family is closed and three are opened, none seen in 30 days", and "from about 6.5 (446 in 68,255) to near 5.8"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:249-267`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's before and after on invented commands, and the arithmetic; does not establish that the listed examples exhaust a family.

Hard before and no opinion after: a standard-input script with `>= 1`; `perl -i -pe`, `sed --in-place` and `patch` beside a misread `>=`; `ln -sf install.sh`; `git checkout install.sh`; a script run by path under `node/`; `curl .../install.sh -o`; `bun -e` by path; `/opt/ruby/bin/ruby3.2 -e`; `install-sh`; `rsync-ssl`. Soft before and nothing after: `>=2/CLAUDE.md`. `curl .../a.sh -o`, bundled flags, late `-i`, `git checkout` and a shell write to a checkout's skill file get no opinion before and after. That is three opened rows (`:251`, `:253`, `:254`) and none closed. Bundled flags with no other write: 5 recorded, none naming a protected file. 446 and 395 in 68,255 are 6.53 and 5.79 per thousand.

**Evidence:** `O/b.txt`, `O/a.txt`

---

## Claim 21: "For the dev cycle" items 1 to 6, the cross-references, and the brief's acceptance criteria

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:294-301`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers item numbers, cited questions and that each brief criterion is addressed; does not cover criteria 8 and 10, which are finished by the loop and the merge rather than by the document.

`:16` "items 3 and 5" are the misreadings and the speed; `:152` "item 5" is the look back; `:208` "the review step" is item 3; item 4 waits on item 3; item 6's "the build in item 2" is the narrowing; `:252` "criteria 2 and 3" hold the continued-line cases. Q-524 is the merge entry for the no-space fix and says it blocks "any build that follows from the study of what the guard takes for a write" (`docs/working/questions.md:43`, its `Blocks` line). Brief criteria 1 to 7 and 9 are answered at `:38-51`, `:24`, `:131-198`, `:200-220`, `:79-93`, `:222-233`, `:235-268` and `:294` (paraphrased — no quote available because the claim is about document structure). Every path under "Files read" exists.

**Evidence:** `docs/working/briefs/2026-12-23-write-guard-write-detection.md`, `docs/working/questions.md:43`, `docs/reviews/override-log.md:121`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 14** (`docs/working/research-2026-12-23-write-guard-write-detection.md:163-164`): the 3 scripts that B and C lose are bundled-flag perl calls that today's pattern sees only through a later `od -c`, `grep -c` or `grep -e`; it never recognises `perl -0777 -ne` itself. Reword the two reasons. The pick does not change. (for-author, Low)

### Unverifiable
- **Claim 7** (`docs/working/research-2026-12-23-write-guard-write-detection.md:32`): the hand reading left no record; already settled as Won't-Fix (rubric C6). No action.

## Goal-Alignment Note

- **Success criterion:** "A report in the skill's format, with `**Commit:** 39a3d46a` in its header, saved to the path given last in this prompt."
- **Answered:** the code block, C1 and C2, the Summary, every numbered table, the bypass table, acceptance criteria 1 to 5 on both guards, decision 3, the dev-cycle items, the Q-515 table, main against the branch, and the brief's criteria. The decision stands on these counts.
- **Out of scope:** whether the picks are wise; earlier reports and the rubric, which are records of earlier commits.
- **Escalate:** nothing.
