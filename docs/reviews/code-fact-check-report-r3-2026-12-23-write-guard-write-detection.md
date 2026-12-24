# Code Fact-Check Report

**Commit:** 39a3d46a
**Repository:** claude-workflows, worktree wt-2026-12-23-write-guard-write-detection
**Scope:** `docs/working/research-2026-12-23-write-guard-write-detection.md` ("the document") as it stands at HEAD, full branch (`git diff main...HEAD`), confirming pass, replicate r3
**Checked:** 2026-12-23 (runs 2026-12-24 06:55 to 07:09 UTC)
**Total claims checked:** 27
**Summary:** 24 verified, 2 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

**How the runs were made.** "Today's guard" is `git show fix/guard-redirect-no-space:hooks/guard-trusted-writes.py`; it is identical to the study's `v2tree.4UWGlq/old.py`. "The narrowed guard" is `v2tree.4UWGlq/hooks/guard-trusted-writes.py`. S is `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-write-guard-write-detection`; RUN is `S/code-fact-check-p3-r3`, which holds my scripts and logs. The logs stay in scratch because some of the study's own scripts print recorded text. This report holds counts, methods and invented commands only. The load average was about 20 to 26, so timings show size only. No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

| Log (in RUN) | Command | Working directory | Exit | Ended (UTC, 2026-12-24) |
|---|---|---|---|---|
| q1.txt | `python3 q1.py` (own recount of the tables) | RUN | 0 | 06:55:16 |
| misc.txt | `bash misc.sh` (repo lookups) | RUN | 0 | 06:55:16 |
| q2.txt | `python3 RUN/q2.py` (skill rows, block equality, mutants, timing) | S | 0 | 06:58:10 |
| briefs.txt | `python3 RUN/briefs.py` (recorded briefs) | S | 0 | 06:58:19 |
| rules.txt, narrow.txt, narrow2.txt | `python3 rules.py`, `narrow.py`, `narrow2.py` (the study's) | S | 0 | 06:58:48 to 06:59:47 |
| block.txt, crit.txt, crit2.txt | `python3 block.py`, `crit.py`, `crit2.py` (the study's) | S | 0 | 07:00:03 to 07:00:28 |
| e2e.txt | `bash e2e.sh`: `new.bats` (17 own cases) on both guards, the two suites, the self-merge floor | RUN | 0 on the narrowed guard; 1 on today's, as intended | 07:02:48 to 07:06:29 |
| q3.txt, q4.txt, q5.txt | `python3 q3.py`, `q4.py`, `q5.py` (mutants' answers, bypass rows, candidates B and C) | RUN | 0 | 07:06:57 to 07:08:54 |

---

## Claim 1: "Counting a Python script on standard input as a write would have made 55 more commands match a rule in 30 days, and stopped 32 of them (31 by the hard rules, 1 in a marked session)."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:10-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 55, 32, 31 and 1, the three real writes, and "None of the 31 wrote a file the hard rules are for"; does not establish what the commands whose targets could not be resolved wrote.

My recount: `newly 55 ... hard sub 27, soft sub 21, hard main 4, soft main 3 ... soft marked 1` (`RUN/q1.txt`). Three write a protected file, all in unmarked sessions. The one hard among them edits `global-instructions/CLAUDE.md`, and the guard's `classify_path` answers `soft` for that path (`RUN/q3.txt`).

**Evidence:** `RUN/q1.txt`, `RUN/q3.txt`

---

## Claim 2: "Together they alone cause 98 of the 678 matches, 53 of which really fire. None of the 98 wrote a protected file, as far as the measurement can see"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:12`, `:16`, `:61-68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every number in the misreadings table and the Summary's sentence on odd cases; does not establish what a script run by path inside a freed command wrote.

A regex with only the three lookaheads added gives A 35 (13 fire), N 44 (30), G 18 (9), and all three `lost 98 hard 51 fire 53 fire main 2 soft marked 2 prot 0 ... denied 50 unres 0` (`RUN/q1.txt`). The odd cases are real: `echo x >=2/CLAUDE.md` and `./install-sh -m 644 a ~/.claude/settings.json` go from stopped to no opinion (`RUN/crit2.txt`).

**Evidence:** `RUN/q1.txt`, `RUN/narrow2.txt`, `RUN/crit2.txt`

---

## Claim 3: "Making the shell rule catch `skills/x/SKILL.md` by name would match 1,094 more commands (194 in marked sessions, where it would stop them). 73 of the 1,094 are real edits of such a file."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:13`, `:202-210`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts of decision 3's candidates 1, 2 and 3 as the study's rules define them; does not establish counts for another spelling of the path rule.

The study's `rules.py`, re-run after reading its patterns: `new 1094 ... marked 194; real 73`, `new 1226 ... real 147`, `new 180 ... marked 9; real 136, scratch copy 15` (`RUN/rules.txt`). 73 of 1,094 is 6.7% and 147 of 1,226 is 12.0%.

**Evidence:** `RUN/rules.txt`

---

## Claim 4: "128 KiB of repeated `sed` on one line takes about 40 seconds. The slowest recorded command took 21 milliseconds. Looking once per line ... takes about 10 milliseconds on the same text"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:14`, `:81-93`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the sizes, the quadratic growth and the two longest recorded texts; does not establish the digits, which the document itself calls single runs on a loaded machine, and I did not repeat the 128 KiB runs of today's pattern.

At 32 KiB today's pattern took 2.75 s (`sed`), 1.14 s (`python`) and 2.50 s (`dd`). Sixteen times that is 44, 18 and 40 s at 128 KiB. The `node/` fix alone saves nothing (3.30, 1.26 and 3.21 s). The document's block took 0.012 to 0.018 s at 128 KiB. The slowest recorded command took 14 ms in one run and 4 ms as the best of several, so 21 ms is an upper size. `SETTINGS_OR_HOOKS` took 0.10 s at 16 KiB and 0.43 s at 32 KiB, which gives about 7 s at 128 KiB. The longest line is 3,381 characters and the longest `settings` run 61.

**Evidence:** `RUN/q2.txt`, `RUN/q3.txt`, `RUN/q1.txt`

---

## Claim 5: "Main and the branch ... have the same `WRITE_PRIMITIVE`; the branch adds only comments beside it. ... it gives 232 soft matches against main's 226; the hard count is 446 on both."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:20-24`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of the rules, the two pattern objects and all recorded commands on both guards; does not establish anything about the file tools' rules on main.

`hooks/guard-trusted-writes.py:671-674` on the branch:

```python
def bash_targets(cmd: str):
    has_write = bool(WRITE_PRIMITIVE.search(cmd))
    if not has_write:
        return None
```

(excerpt ends :674; enclosing bash_targets() continues to :687 — read). The hard rules come next, then `SOFT_FRAG`. The two patterns compare equal. The replay gives 446 and 226 on main, 446 and 232 on the branch, and 31 hard and 24 soft for unseen scripts on standard input on both.

**Evidence:** `RUN/q1.txt`; `hooks/guard-trusted-writes.py:632-687` on `fix/guard-redirect-no-space`

---

## Claim 6: "2,225 files, 64 sessions with shell commands ... 68,255 shell calls (57,467 distinct), 62,442 of them from subagents. 7,669 were made after their session's first successful web fetch, in 6 sessions"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:28-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the record counts, the dates, the reader's 98% and 86%, the 186 of 3,687, the 4 of 446 and the 442 refusals on record; does not establish that the shell reader is right on commands both methods miss.

All match (`RUN/q1.txt`). 2,225 transcripts on this machine start at or before the cutoff (`RUN/briefs.txt`). The study's cross-check gives 3,676 of 3,739 heredocs (98.3%) and 860 of 1,001 inline calls (85.9%).

**Evidence:** `RUN/q1.txt`, `RUN/briefs.txt`, `RUN/cross.txt`

---

## Claim 7: "I went through the listing of all 55 newly stopped heredocs ..., a listing for the commands freed by the narrowing, and a random 60 of the stopped commands ... The 60 held no counter-example."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:32`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only whether the reading by hand can be confirmed; does not cast doubt on the counts, which are checked in claims 1 and 2.

A record of the reading would have to hold private text, and none was kept (paraphrased — no quote available because the claim covers the absence of a record). The rubric already lists this as C6, not to be fixed.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-write-guard-write-detection.md`

---

## Claim 8: "3,690 (662 / 3,028) | 1,559 | 146, 77 of them not seen | 31 (4 / 27) | 24 (3 / 21), 1 in a marked session"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:40-51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all five rows, "144 are skill files in a checkout and 2 are instruction files", and the earlier 28 of 40; does not count 21 further scripts that wrote below `~/.claude/jobs/`, which the method keeps apart and today's pattern sees.

`stdin 3690 main 662 unseen 1559`, `stdin checkout 146 unseen 77` (`RUN/q1.txt`, `RUN/q2.txt`). The `perl` row counts the form with no separate `-e`: 5 of the 45 in-place `perl` calls, 1 of them unseen. `patch` has 19 calls, 14 with no readable target. The two `sed` forms have none.

**Evidence:** `RUN/q1.txt`, `RUN/q2.txt`; `docs/working/research-2026-12-23-guard-redirect-no-space.md:169` on `fix/guard-redirect-no-space`

---

## Claim 9: "678 calls match a rule: 446 hard, 232 soft. 483 of them really fire ... (454 from subagents, 29 from the main thread)." and "No hard stop wrote a live global policy file."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:55-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the split and the nine writes below `~/.claude/jobs/`; does not establish the targets of the 4 hard stops that could not be resolved, which the document states.

`fires 483 sub 454`, `hard live 9 all under jobs 9`, and 4 hard stops unresolved.

**Evidence:** `RUN/q1.txt`

---

## Claim 10: "156, all subagents | 7, of which 3 edit a real skill and 4 a fixture or copy" and "Edit or Write call on such a file | 88 | 0"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:72-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both rows, "Six of the 7 marked shell writes got no opinion" and the age of the marked sessions; does not establish that the dev cycle's hold is written into its skill, only that the roadmap and Q-515 record it.

`skillish 156 main 0 marked 7 marked no opinion 6`; Edit and Write give 88 and 0. Four of the six marked sessions began before 2026-12-23. `docs/roadmap.md:514` records the hold from iteration 2026-12-23-0920.

**Evidence:** `RUN/q2.txt`; `docs/roadmap.md:514`

---

## Claim 11: "no command passes whose write the pattern recognises today as a write. A write stopped only because a misread word stands beside it may pass" (C1), with C2 and the invariants

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:99`, `:124-125`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the block against today's pattern and C2's named exceptions (a folder named `=2`, a program such as `install-sh`); does not prove the invariant for every possible text.

The block differs from today's pattern only by the three lookaheads (claim 15), so every freed text lost its only match to one of them. In bash, `echo x >=2/NAME` wrote into a folder named `=2`; zsh answered `2/NAME not found`. The narrowed guard passes 138 of 138 suite cases.

**Evidence:** `RUN/q2.txt`, `RUN/e2e.txt`

---

## Claim 12: Decision 1's table: "Any script on standard input, both rules | 55 | 3 | 5", "49 | 3 | 4", "6 | 2 | 1", "180 | 136, and 15 scratch copies | 9", "1,297 | 3 | 143"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:135-155`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counted rows (1 to 6 and 9) and "a wider one refuses 30 or 31 more commands"; does not establish rows the document marks as not counted.

All rows reproduce. The candidate 3 row splits into 30 hard and 19 soft, and candidate 5 fires once in a marked session, not on a protected file.

**Evidence:** `RUN/rules.txt`, `RUN/q1.txt`

---

## Claim 13: Decision 2's counts: A 35/13/0, B 40/17/3, C 40/17/3, D 40/17/0, E 60/445, N 44/30/0, G 18/9/0, G2 "19 or more"/"10 or more"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:159-174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts; does not cover the reasons given for B and C (claim 14).

All reproduce. G2 measures 22 removed and 12 firing, which fits "or more". "N and G ... free 40 more" is 53 less 13.

**Evidence:** `RUN/narrow.txt`, `RUN/narrow2.txt`, `RUN/q1.txt`

---

## Claim 14: "out: `;` and `|` are ordinary inside a quoted script" (B) and "out: loses `perl -0777 -ne`" (C)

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

**Evidence:** `RUN/q3.txt`, `RUN/q4.txt`, `RUN/q5.txt`

---

## Claim 15: the code block, "The shape tried on the scratch copy", and "It gives today's answer on all 57,467 distinct commands and on 300,000 random strings."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:90`, `:176-196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the block executed as it stands in the document, on recorded commands and random strings that include tabs, carriage returns and continued lines; does not prove equality for every text.

Three comparisons, each on all 57,467 commands and 400,000 random strings of my own, each with 0 differences: the block with the three lookaheads removed against today's pattern; the block against one regex that has only the three narrowings; and the block against the tested copy. The block never matched where today's pattern does not.

**Evidence:** `RUN/q2.txt`, `RUN/block.txt`

---

## Claim 16: "One combined pass, or skipping a whole line after a failed `sed`, loses writes that are stopped today. Stopping at `;` for all three words is slow again on repeated `python;`. The lookahead stands before the version digits because after them it is slow on `python3.3.3.../`."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:91`, `:110`, `:198`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated reason, tested by changing the block that way; does not cover other ways of misreading it.

One combined pass misses `python3 a.py && sed -i x f`. Skipping the line after `sed` misses `sed -n p a; sed -i x f` and the `|` form. Stopping at `;` for all words takes 1.1 s at 32 KiB and 3.8 s at 64 KiB, against 0.003 s for the block. The lookahead after the digits takes 1.1 and 5.4 s, against 0.004 s. Cutting the text into lines first loses no recorded command. An options pattern that takes values grows from 0.05 s at 25 repeats to 0.6 s at 30.

**Evidence:** `RUN/q2.txt`

---

## Claim 17: "a checkout's skill file has other readers before a release: review agents that a brief tells to follow a worktree's own skill file (126 recorded briefs in 30 days ...)"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:214-217`, `:298`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 126, the eval runner, the linked projects and "Claude Code itself loads only the installed copy" in this container; does not establish that the list of readers is complete or how often a worktree's file differed.

My count to the study's cutoff is 126 briefs that name a worktree's `SKILL.md`, and all 126 tell the agent to read and follow it. `test/skills/generate-reports.bash:272`: `claude_args+=(--system-prompt-file "$SKILL_FILE")`, with a `--tools` list. `~/.claude/skills` links to the root-owned `/opt/claude-workflows/skills`.

**Evidence:** `RUN/briefs.txt`, `RUN/misc.txt`; `test/skills/generate-reports.bash:146`, `:272`, `:282`

---

## Claim 18: "A `SKILL.md` needs the owner's merge. A skill's reference files, such as the code-review rubric, can be self-merged"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:218`, `:299`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `floor` for these two paths; does not extend to `skills/dev-cycle/`, whose reference files the floor also refuses, or to the gate's rules outside `floor`.

Running `floor`: `skills/code-review/SKILL.md refused instr`, `skills/code-review/references/rubric.md may self-merge`, `skills/dev-cycle/references/x.md refused gate`.

**Evidence:** `RUN/e2e.txt`; `scripts/lib/dev-cycle-read.sh:679`, `:1064`, `:1091-1108`

---

## Claim 19: "Its condition is a place the guard can check; the README's links point at a main clone, where the ask stays." (candidate 4), candidate 4b's reason, and "(repo H1)"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:208-209`, `:219`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the guard has the means to check a linked worktree, where the README's links point and what H1 says; does not establish that candidate 4 is built (the guard finds worktree roots only below `.claude/` today) or that no link anywhere points into a worktree.

The guard already has `_verified_worktree` (`hooks/guard-trusted-writes.py:465` on the branch). Called on this worktree under `.worktrees/` it verifies it, and on `/workspace` it answers None. `README.md:84` links `~/claude-workflows/skills`, the clone made just above it. H1 in `docs/constraints.md` says "Code that gates, reviews or bounds a change runs from a copy that change cannot edit"; reading a review skill as such code is the document's fair reading. A path does not hold the links that lead to it, so 4b's reason stands.

**Evidence:** `RUN/q3.txt`, `RUN/misc.txt`; `README.md:78-88`; `docs/constraints.md` (H1)

---

## Claim 20: the table "How each option fares under each answer to Q-515" and "Q-515's options, in short"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:129`, `:222-233`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three options as `docs/working/questions.md` words them and the numbers 53, 51, 30 or 31, and 6 to 180; does not cover the owner's possible wish under [2] to keep the ask for a project's settings and hooks.

`docs/working/questions.md`, Q-515: [1] "The guard no longer asks about files the Write and Edit tools put in those two folders", [2] "The guard keeps its outright refusals and drops every ask", [3] "No change". 51 is the hard part of the 53. The entry reads the same on main and at HEAD.

**Evidence:** `docs/working/questions.md:406`; `RUN/q1.txt`

---

## Claim 21: Acceptance criteria 1 and 3: every named example

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:237`, `:239-240`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every example, through the hook itself, for the main thread and a subagent in a marked session, on both guards; does not cover the sentence that ends line 240 (claim 23).

My 17 cases all pass on the narrowed guard. On today's guard the three "no opinion" cases fail, so they pin the change, and the cases that must stay stopped pass. `x >>= 2 CLAUDE.md` is still stopped.

**Evidence:** `RUN/e2e.txt`, `RUN/new.bats`, `RUN/crit.txt`, `RUN/crit2.txt`

---

## Claim 22: "must be stopped within 5 seconds under `timeout`; all five must fail on the old guard. Not 128 KiB: the suite's `bash_payload` passes the command as one argument, Linux refuses one that long, and the empty input then looks like a fast "no opinion"."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:238`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five lines at 120 KiB on both guards and the 128 KiB trap; does not establish the margin on a much faster machine.

All five are refused in about 0.1 s on the narrowed guard and time out at 5 s on today's. With 128 KiB the payload helper fails with "too long" and the hook then gives no opinion. The suite's helper is `jq -n -c --arg c "$1"` (`test/hooks/guard-trusted-writes.bats:59`).

**Evidence:** `RUN/e2e.txt`, `RUN/crit.txt`, `RUN/crit2.txt`; `test/hooks/guard-trusted-writes.bats:58-61`

---

## Claim 23: "a search that skips too far loses these, and no existing test or recorded command shows it"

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

**Evidence:** `RUN/q3.txt`, `RUN/q4.txt`, `RUN/e2e.txt`; `docs/reviews/performance-review-2026-12-23-write-guard-write-detection.md:33`

---

## Claim 24: Criteria 4 and 5: "The existing suites pass unchanged. A replay of recorded commands shows no command newly stopped ... read the freed commands by hand (about 98)"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:241-242`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both can be met with the block and that `TODO(A8)` exists to take the new line; does not establish the count on a later month's records.

Suites: 138 ok, 0 not ok, 0 skipped on a fresh patched tree. The replay frees 98 and stops nothing new.

**Evidence:** `RUN/e2e.txt`, `RUN/q2.txt`; `hooks/guard-trusted-writes.py:624` on `fix/guard-redirect-no-space`

---

## Claim 25: the bypass table, and "No family is closed and three are opened, none seen in 30 days"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:249-263`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's before and after on both guards, hard or soft as stated; does not cover the row on deliberate attackers, which is a scope statement.

Opened, from stopped to no opinion: `curl .../install.sh -o ~/.claude/hooks/x.sh`, `ln -sf install.sh ~/.claude/hooks/x.sh`, `/home/node/bin/bun -e`, `/opt/ruby/bin/ruby3.2 -e`, `install-sh`, `rsync-ssl`, `>=2/CLAUDE.md`. `curl .../a.sh` with the same target passes on both. Still stopped: the four interpreters by path, `install` and `cp` by path and after `sudo`, continued lines. Open on both: `perl -i -pe`, `sed --in-place`, a late `-i`, `patch`, `ln -s`, `git checkout`, a script by path, `python3 -Ic`, a checkout's skill file. The three rows marked "Opened" match the three lookaheads. 6 of the 98 are scripts on standard input; 5 bundled calls are unseen, none naming a protected file.

**Evidence:** `RUN/crit2.txt`, `RUN/q3.txt`, `RUN/q1.txt`

---

## Claim 26: "For the dev cycle" items 1 to 6 and the cross-references between sections

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:104`, `:152`, `:252`, `:267`, `:294-301`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each pointer lands on what it names, Q-524's meaning, the override-log row and the refusal rate; does not establish that the dev cycle will file the items.

Each pointer resolves: the Summary's items 3 and 5, decision 1's "item 5", "criteria 2 and 3", "first row", items 3 and 4 with candidate 4, and item 6 with item 2 (paraphrased — no quote available because the claim spans many short pointers). `docs/reviews/override-log.md:121` reads "Revisit trigger: the next change to WRITE_PRIMITIVE, or any live bypass". Q-524 is the merge question for the no-space fix. 446 in 68,255 is 6.53 per 1,000, and 395 is 5.79. All paths under "Files read" exist.

**Evidence:** `docs/reviews/override-log.md:121`; `docs/working/questions.md` (Q-524); `RUN/misc.txt`; `RUN/q1.txt`

---

## Claim 27: the document answers each acceptance criterion of its brief

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:3-6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers criteria 1 to 7 and 9 of the brief; does not cover 8 (this review, in progress) or 10 (the status line, due in the merging change).

1: lines 38 to 51, split by rule and caller. 2: line 24. 3: decisions 1 and 2, with "Change nothing" and "Only stop the misreadings" as candidates. 4: lines 70 to 77 and decision 3. 5: lines 79 to 93. 6: lines 222 to 233. 7: lines 235 to 268, and line 16 says which change is worth building. 9: the closing section is there, and `git diff --stat main...HEAD` shows files under `docs/` only (paraphrased — no quote available because the claim is about document structure).

**Evidence:** `docs/working/briefs/2026-12-23-write-guard-write-detection.md:21-30`

---

## Claims Requiring Attention

### Incorrect

None.

### Stale

None.

### Mostly Accurate

- **Claim 14** (`docs/working/research-2026-12-23-write-guard-write-detection.md:163-164`): today's pattern does not see `perl -0777 -ne` either. B and C lose 3 calls that match today only because a later program's `-c` is on the same line.
- **Claim 23** (`docs/working/research-2026-12-23-write-guard-write-detection.md:240`): no existing test shows a search that skips too far, but one recorded command does show the combined pass (99 freed, not 98).

### Unverifiable

- **Claim 7** (`docs/working/research-2026-12-23-write-guard-write-detection.md:32`): the reading by hand left no record, by design; a second reader would have to repeat it.

## Goal-Alignment Note

- **Success criterion:** "A report in the skill's format, with `**Commit:** 39a3d46a` in its header, saved to the path given last in this prompt."
- **Answered:** every weighted claim was run or queried again: the code block and its reasons, C1 and C2, the bypass table, criteria 1 to 5 on both guards, decision 3, the dev-cycle items, the Summary against the tables, Q-515, main against the branch, and the brief's criteria. Neither correction changes a decision or a criterion.
- **Out of scope:** whether the picks are the right ones; building the narrowing; the earlier passes' reports.
- **Escalate:** nothing.
