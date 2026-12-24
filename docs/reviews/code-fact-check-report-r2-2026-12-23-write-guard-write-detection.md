# Code Fact-Check Report

**Commit:** 39a3d46a
**Repository:** claude-workflows, worktree wt-2026-12-23-write-guard-write-detection
**Scope:** `docs/working/research-2026-12-23-write-guard-write-detection.md` at HEAD (`git diff main...HEAD`)
**Checked:** 2026-12-23
**Total claims checked:** 28
**Summary:** 24 verified, 3 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Conventions for this report:

- `DOC` is `docs/working/research-2026-12-23-write-guard-write-detection.md`. `GUARD` is `hooks/guard-trusted-writes.py` on `fix/guard-redirect-no-space`.
- **Provenance of every executed claim.** Scripts and captured output are in `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-write-guard-write-detection/code-fact-check-final/` (scratch, not committed), which was also the working directory, except where a command says otherwise. All ran 2026-12-24 between 06:56 and 07:10 UTC and exited 0. The records are `truth.pkl`, whose last call is 2026-12-24 05:43 UTC. "By query" below means a paraphrase of script output: no quote is available because the records are private.
- `guard_branch.py` there is byte-identical to `GUARD`, and `guard_main.py` to main's copy (`cmp`). `guard_doc.py` is `GUARD` with the document's own code block, extracted from the Markdown and not retyped, in place of `WRITE_PRIMITIVE`.
- No entry in `docs/reviews/hallucination-patterns.md` matches a claim here.

---

## Claim 1: "Counting a Python script on standard input as a write would have made 55 more commands match a rule in 30 days, and stopped 32 of them (31 by the hard rules, 1 in a marked session)"

**Location:** `DOC:10`, `DOC:42`, `DOC:49-50`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every number in the first row of the criterion 1 table and the two bullets under it, from the records; does not establish that the target finder misses nothing (the document says what it misses).

By query: 3,690 calls (662 main, 3,028 subagent), 1,559 unseen, 146 writing a protected file in a checkout, 77 of those unseen. Newly matched: 31 hard (4 / 27) and 24 soft (3 / 21), 1 soft one marked. Three of the 55 wrote a protected file, none marked. The 146 split into 144 skill-type files and 2 instruction files, both in unmarked sessions. Main's guard gives the same 31 and 24.

**Evidence:** `python3 q2.py` → `q2.txt`; `python3 q.py` → `q.txt`; `python3 rules.py` (from `w/`) → `rules.txt`

---

## Claim 2: "None of the 31 wrote a file the hard rules are for" and "The one that writes a protected file edits this repo's `global-instructions/CLAUDE.md`, which is a soft file"

**Location:** `DOC:11`, `DOC:155`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 31 newly hard commands on record; does not establish what an unrecorded one would write.

By query, 30 of the 31 have no protected target and 1 has a checkout one. The guard's own `classify_path` answers `soft` for `global-instructions/CLAUDE.md`.

**Evidence:** `q.txt`; `python3 wt.py` → `wt.txt`

---

## Claim 3: "Together they alone cause 98 of the 678 matches, 53 of which really fire. None of the 98 wrote a protected file"

**Location:** `DOC:12`, `DOC:61-68`, `DOC:162-169`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the misreadings table and the decision 2 table, recomputed with the document's own block; does not establish that a freed command's target was never missed by the measurement.

By query: 98 freed, 51 hard and 47 soft; 53 fire (2 main hard, 49 subagent hard, 2 soft, both subagent); 50 are refusals on record; none has a protected or unresolved target; 6 are scripts on standard input; no command is newly stopped. Alone: A 35 / 13, N 44 / 30, G 18 / 9. B, C and D each 40 / 17 with 3, 3 and 0 inline scripts lost. E 60, with 445 lost. G2 measures 22 / 12, which fits "19 or more" and "10 or more".

**Evidence:** `python3 doc.py` → `doc.txt` (section 4); `q.txt`; `q2.txt`

---

## Claim 4: "a misread word is itself the write only in odd cases (a folder named `=2`, a program named `install-sh`)"

**Location:** `DOC:12`, `DOC:171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the redirect in bash and zsh and the command words the pattern lists; does not establish that the two examples are the whole list (the bypass table at `DOC:253` adds programs reached through a `node/` or `ruby/` folder).

Run in a scratch folder holding a folder `=2`: bash writes `echo x >= 2` to a file named `=` and `echo x >=2/N.md` to `=2/N.md`. zsh writes the first the same way and refuses the second ("2/N.md not found"), which matches the table's "bash only". `./install-sh -m 644 a <settings file>` goes from hard to no opinion.

**Evidence:** command output of `zsh -c` / `bash -c` in `sh.*/`; `doc.txt` (section 5)

---

## Claim 5: "would match 1,094 more commands (194 in marked sessions, where it would stop them). 73 of the 1,094 are real edits of such a file"

**Location:** `DOC:13`, `DOC:74-77`, `DOC:205-207`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts in decision 3's table and the criterion 4 table; does not establish the split of 3 real skills and 4 fixtures beyond their paths.

By query: 1,094 new, 194 marked, 73 real (7%); with scripts on standard input 1,226 and 147 (12%); the quoted-path rule 180, 136 real, 15 scratch copies, 9 marked. 156 shell writes, all subagents, 7 marked, 6 of the 7 with no opinion. 88 Edit or Write calls, 0 marked. Four of the six marked sessions began before 2026-12-23, so "most" holds.

**Evidence:** `rules.txt`; `q2.txt`; `python3 ft.py` (from `w/`) → `ft.txt`

---

## Claim 6a: "128 KiB of repeated `sed` on one line takes about 40 seconds" and "takes about 10 milliseconds on the same text"

**Location:** `DOC:14`, `DOC:83-92`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the size and quadratic growth of today's pattern and the block's time at 128 KiB; does not establish the 128 KiB figures for today's pattern directly (scaled from 32 KiB, as the review brief asks).

Today's pattern at 32 KiB: `sed` 2.1 s, `python` 0.8 s, `dd` 2.4 s, about 34, 13 and 38 s when scaled by 16. The block at 128 KiB: 10.2, 8.6 and 10.9 ms. `settings` at 32 KiB takes 0.37 s, about 6 s scaled. The longest recorded line is 3,381 characters and the longest `settings` run 61.

**Evidence:** `q2.txt`; `doc.txt` (section 6); `q.txt`

---

## Claim 6b: "The slowest recorded command took 21 milliseconds"

**Location:** `DOC:14`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the search time of today's pattern over the recorded distinct commands; does not establish the time of the whole hook.
**Legibility-target:** for-author
**Severity:** Informational

One run here gives 5.2 ms, and the logs of the earlier passes give 9.0, 7.1 and 6.1 ms. The 21 ms is one run on a loaded machine; the document says so for the table at `DOC:81` but not for this sentence. The precise version is "under about 20 milliseconds" or "5 to 20 milliseconds". The conclusion does not change.

**Evidence:** `python3 mut.py` → `mut.txt`; verbatim: `DOC:14` "The slowest recorded command took 21 milliseconds."

---

## Claim 7: "No recorded command was such a case" (a write the guard cannot see, stopped today only by a misread word)

**Location:** `DOC:16`, `DOC:251`, `DOC:253`, `DOC:263`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 98 freed commands as the measurement resolves their targets; does not establish what a script run by path wrote (3 of the 98 look like one), which criterion 4 asks a person to read.

By query, none of the 98 has a protected or unresolved target. A search for a program reached through a misread folder or name finds only mentions of a file name, none run.

**Evidence:** `doc.txt` (section 4); `mut.txt`

---

## Claim 8: "Main and the branch ... have the same `WRITE_PRIMITIVE`; the branch adds only comments beside it"

**Location:** `DOC:24`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern, the soft rule's wider lead characters and the counts on both; does not cover the branch's new refusal text, which the document does not mention.

The compiled patterns are equal. Soft matches are 232 on the branch and 226 on main; hard is 446 on both. The diff changes `SOFT_FRAG` from `(^|[\s\"'=/])` to ``(^|[\s\"'=/\\{},)]|>[|&!]*)`` (`GUARD:667-669`), and near `WRITE_PRIMITIVE` only comment lines.

**Evidence:** `doc.txt` (section 4); `git diff main fix/guard-redirect-no-space -- hooks/guard-trusted-writes.py`

---

## Claim 9: "They hold 68,255 shell calls (57,467 distinct), 62,442 of them from subagents. 7,669 ... in 6 sessions"

**Location:** `DOC:28-33`, `DOC:55-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Records, Forms and "What is stopped today" numbers; does not establish that the transcript format records every call.

By query: 68,255 / 57,467 / 62,442, 64 sessions, 7,669 marked in 6. 2,225 transcripts existed when the records were taken. 446 hard and 232 soft, 483 firing (454 subagent, 29 main), 442 of the 446 on record. Nine hard stops wrote below `~/.claude/jobs/` and 4 are unresolved. The reader finds 98.3% of heredocs and 85.9% of `-c`/`-e` calls. 186 of 3,687 heredocs are unresolved.

**Evidence:** `q.txt`; `q2.txt`

---

## Claim 10: "The 60 held no counter-example" (and the listings read by hand)

**Location:** `DOC:32`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether a reading took place and what it found; does not touch the counts, which are checked apart.
**Legibility-target:** for-orchestrator-synthesis
**Severity:** Informational

The script that prints such a sample exists (`sample.py`: `for t,n in(("hard",35),("soft",25))`), but no record of the reading does. The rubric already settles this as C6 (a record would hold private text). Listed for completeness; nothing to do.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-write-guard-write-detection.md:55`

---

## Claim 11: "It gives today's answer on all 57,467 distinct commands and on 300,000 random strings"

**Location:** `DOC:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the document's block with the three narrowings taken out, against today's pattern; does not prove equality for every string.

0 differences over the 57,467 recorded commands and over 900,000 random strings of this pass's own, with a different seed and word list.

**Evidence:** `doc.txt` (sections 2 and 3)

---

## Claim 12: "A first version that cut the text lost that case, even for the hard rules, and no recorded command or existing test showed it"

**Location:** `DOC:91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a search that runs the block line by line; does not cover other ways to cut the text.

Such a version changes no recorded answer and passes all 138 suite cases, while `sed \` or `python3 \` with its flag at the start of the next line is `hard` today.

**Evidence:** `mut.txt`; `bats-cuttext.txt` (in `tree/`: `bats --jobs 8 test/hooks/guard-trusted-writes.bats test/hooks/guard-subagent-deny.bats`); `doc.txt` (section 5)

---

## Claim 13: "The guard's two suites (138 tests) pass on a patched scratch copy"

**Location:** `DOC:99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the suites on `GUARD` with the document's block in place; does not establish that the suites cover the new behaviour (three wrong versions pass them too, see claims 12 and 18).

138 ok, 0 not ok.

**Evidence:** `bats-doc.txt`

---

## Claim 14: C1 "no command passes whose write the pattern recognises today as a write" and C2 "every newly passed text is one the shell cannot read as the command, or as a redirect to a protected name in an ordinary folder"

**Location:** `DOC:124-125`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three misreadings the block frees, in bash and zsh; does not cover a write that only stands beside a misread word, which C1 names as a stated loss.

Over 900,000 random strings, the block never stops something new, and each string it newly passes holds one of the three misread forms. `>=x` and `>>= 2` still count.

**Evidence:** `doc.txt` (sections 3 and 5)

---

## Claim 15: Decision 1's table: New, Real and In a marked session for candidates 1 to 6 and 9

**Location:** `DOC:137-146`, `DOC:150`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counted cells; does not establish candidate 7's "about 100 lines" or "about as 6", which are estimates.

By query, as new / real / marked: 55 / 3 / 5, 49 / 3 / 4 (30 hard), 49 / 3 / 4 for the ask only (1 in 16), 6 / 2 / 1, 180 / 136 and 15 scratch copies / 9, and 1,297 / 3 / 143.

**Evidence:** `rules.txt`; `q2.txt`

---

## Claim 16: The code block run as written equals today's pattern apart from the three misreadings

**Location:** `DOC:176-196`, `DOC:237`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the block as extracted from the Markdown, against today's pattern with only the three lookaheads added; does not establish behaviour once built into the guard by someone else.

The block runs as printed. 0 differences over the recorded commands and 900,000 random strings. The exception for `>>=` in criterion 1 also holds: `x >>= 2 CLAUDE.md` stays soft.

**Evidence:** `doc.txt` (sections 1, 3 and 5)

---

## Claim 17: "One combined pass, or skipping a whole line after a failed `sed`, loses writes that are stopped today. Stopping at `;` for all three words is slow again on repeated `python;`. ... after them it is slow on `python3.3.3.../`"

**Location:** `DOC:198`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated reason, tested by changing the block that one way; does not cover other variations.

A combined pass loses `python3 a.py && sed -i x`. Skipping the line loses `sed -n p a; sed -i x` and the same with `|`. At 8, 16 and 32 KiB, stopping at `;` takes 0.07, 0.29 and 1.11 s, and the lookahead after the digits 0.08, 0.38 and 1.45 s, four times as long for each doubling. The block takes 9 and 13 ms on the same two shapes at 128 KiB.

**Evidence:** `doc.txt` (sections 6 and 7)

---

## Claim 18a: "a search that skips too far loses these, and no existing test ... shows it"

**Location:** `DOC:240`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two far-skipping versions the document names, on the guard's two suites; does not cover suites of other hooks.

Both versions pass all 138 cases.

**Evidence:** `bats-combined.txt`, `bats-skipline.txt`

---

## Claim 18b: "... and no ... recorded command shows it"

**Location:** `DOC:240`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a replay of the recorded commands through the guard with each far-skipping search; does not weaken the criterion, whose three cases catch both versions.
**Legibility-target:** for-author
**Severity:** Low

True for skipping the whole line after a failed `sed` (7 commands lose their write, no guard answer changes). Not quite true for one combined pass: 1 recorded command goes from a soft match to no opinion. It is a subagent's, in an unmarked session, so it was never stopped, and it writes no protected file. A replay under criterion 4 would therefore count 99 freed commands and not 98. The precise version is "no existing test shows it, and at most one recorded command does", or "no recorded stop shows it".

**Evidence:** `mut.txt`; `python3 one.py` → `one.txt`; verbatim: `DOC:240` "a search that skips too far loses these, and no existing test or recorded command shows it."

---

## Claim 19: The readers of a checkout's skill file, and "126 recorded briefs in 30 days"

**Location:** `DOC:214-217`, `DOC:298`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the readers listed and the count of briefs that say to read and follow a worktree's skill file; does not establish how often that file differed from the installed one (the document says it was not counted).

- Installed copy: `~/.claude/skills` is a link to `/opt/claude-workflows/skills`, whose entries belong to root and are read-only (paraphrased — no quote available because it is a directory listing).
- `test/skills/generate-reports.bash:272` has `claude_args+=(--system-prompt-file "$SKILL_FILE")`, with `SKILL_FILE` set at `:146` to the checkout's `skills/${SKILL}/SKILL.md`, and `--restricted --safe-mode` after it.
- `README.md` has `ln -s ~/claude-workflows/skills    /path/to/project/skills` (`:84`), from a `git clone <repo-url> ~/claude-workflows`, so the link points at a main clone.
- By query over the transcripts, 126 briefs, all naming a worktree. A looser search finds 133 that name a checkout's skill file and 125 told to follow it.

**Evidence:** `test/skills/generate-reports.bash:146`, `test/skills/generate-reports.bash:272`, `README.md:84`; `../code-fact-check-r2/readers2.py` → `readers2.txt` (run 06:38 UTC)

---

## Claim 20: "A `SKILL.md` needs the owner's merge. A skill's reference files, such as the code-review rubric, can be self-merged"

**Location:** `DOC:218`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the self-merge floor on four sample paths; does not cover `skills/dev-cycle/`, where every file needs the owner's merge.

The floor refuses `skills/code-review/SKILL.md` (as an instruction file) and passes `skills/code-review/references/rubric.md`. The rule is `INSTRUCTION_FILE='^(claude|agents?|gemini)...|^skill\.md$'` (`scripts/lib/dev-cycle-read.sh:681`, quote shortened in its middle).

**Evidence:** `bash ../code-fact-checker/floor.sh` (it changes into the worktree); `scripts/lib/dev-cycle-read.sh:681`, `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 21a: "review briefs should name the installed skill files, so that a branch cannot change the rules of its own review (repo H1)", and candidate 4b's "the guard cannot list the links that point at a path"

**Location:** `DOC:209`, `DOC:219`, `DOC:298`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what H1 says and that a path does not name the links to it; does not establish that every skill file is a gate in H1's sense.

H1 opens "Code that gates, reviews or bounds a change runs from a copy that change cannot edit" (`docs/constraints.md`, line `H1:`). The guard resolves links outwards from the path it is given (`Path(os.path.realpath(cand)).relative_to(real)`, `GUARD:525-541`); nothing in it looks for links that lead to a path (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `docs/constraints.md`, `GUARD:525-541`

---

## Claim 21b: "Its condition is a place the guard can check" (a linked git worktree under this repo's `.worktrees/`)

**Location:** `DOC:208`, `DOC:219`, `DOC:299`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the guard can tell a linked worktree from a main checkout, and one repo from another, by path; does not judge the candidate.
**Legibility-target:** for-author
**Severity:** Low

The first half holds. The guard's own `_verified_worktree` confirms this worktree and answers None for the main checkout, and an Edit in the main checkout keeps its `soft` tier. "This repo's" is the part a path does not show: the sandbox mounts every project at the same place (`"workspaceFolder": "/workspace"`, `devcontainer-config/devcontainer.json:135`), so `/workspace/.worktrees/` is any project's. Checked by path, the candidate would free skill files in every sandboxed repo's linked worktrees. The precise version is "a linked worktree under a `.worktrees/` folder", or name what would identify this repo. It matters only if candidate 4 is offered to the owner as limited to this repo.

**Evidence:** `wt.txt`; `devcontainer-config/devcontainer.json:134-135`; `GUARD:465-509`; verbatim: `DOC:219` "Its condition is a place the guard can check"

---

## Claim 22: The Q-515 options and the table of how each option fares

**Location:** `DOC:129`, `DOC:224-233`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paraphrase of the three options, the numbers in the table and the references to decisions and candidates; does not judge which answer is best.

The entry's rows are "**[1] pass scratch files**", with "files the Write and Edit tools put in those two folders", "**[2] stop asking at all**", with "keeps its outright refusals and drops every ask", and "**[3] leave it**". The table's 53, 51, 30 or 31 and 6 to 180 match claims 3 and 15. That [2] also frees skill builds is in the entry ("it frees builds that edit a skill").

**Evidence:** `docs/working/questions.md`, entry Q-515

---

## Claim 23: Acceptance criteria 1 to 5 as written, on both guards

**Location:** `DOC:237-242`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every example, the five timed lines and the reason against 128 KiB, end to end through the hook, for the main thread and a subagent; does not cover criterion 4's reading by hand, which is work for the build.

- **Freed:** the four forms (the `awk` one on a bare and on a global file) are asked about or refused on the old guard and get no opinion on the new one. With the path last, the old guard already has no opinion, as the criterion says.
- **Stay stopped:** all five, and `>>= 2`, are asked about on the main thread and refused in a subagent, on both guards.
- **Hard:** all nine are refused on both guards in an unmarked session.
- **Timed:** all five lines end in a refusal within 0.1 s on the new guard and time out at 5 s on the old one.
- **128 KiB:** the system refuses one argument of 131,072 bytes ("Argument list too long") and takes one of 120 KiB. An empty input gets no opinion.

**Evidence:** `python3 e2e.py` → `e2e.txt`; `test/hooks/guard-trusted-writes.bats:58-61`

---

## Claim 24: Every row of the bypass table, and "No family is closed and three are opened"

**Location:** `DOC:249-263`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers at least one command per form each row names, before and after, with a global file as the target where the row speaks of hard refusals; does not establish that no other family exists.

- **First row:** a script on standard input holding `>= 1`, and `perl -i -pe`, `sed --in-place`, `patch`, `ln -s`, a script by path and the `install.sh` download beside a misread word, all go from hard to none; `git checkout` of a bare `CLAUDE.md` goes from soft to none. The `a.sh` download gets no opinion before or after.
- **Third row:** `bun`, `ruby3.2`, `install-sh` and `rsync-ssl` go from hard to none. **Fourth row:** soft to none.
- **"Stopped, as today":** hard before and after for the continued line, `python3`, `perl` and `ruby` by path, and `cp` or `install` by path, after `sudo` or after `env`.
- **"Open, as today":** none before and after. Bundled flags: 5 unseen calls, none naming a protected file.
- Exactly three rows say "Opened".

**Evidence:** `doc.txt` (section 5); `q2.txt`

---

## Claim 25: "For the dev cycle" and the cross-references

**Location:** `DOC:152`, `DOC:208`, `DOC:259`, `DOC:296-301`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each pointer lands on what it names, that Q-524 and the override entry say what is claimed, and the files listed as read; does not judge the priorities given.

"Item 5" (`DOC:152`) is the look back; "after item 3" (`DOC:299`) is the review-brief item; "the build in item 2" (`DOC:301`) is the narrowing; "the review step below" (`DOC:208`) is at `DOC:219`; the Summary's "items 3 and 5" are the misreadings and the time bound. Q-524 is open and asks for the merge of the no-space fix. The override row of 2026-09-21 reads "Revisit trigger: the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands" (`docs/reviews/override-log.md:121`). The last-month rate also holds: 446 in 68,255 is 6.5 per 1,000, and 395 is 5.8.

**Evidence:** `docs/working/questions.md:43`, `docs/reviews/override-log.md:121`, `docs/failure-patterns.md:198`, `docs/failure-patterns.md:362`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 6b** (`DOC:14`): the slowest recorded command took 21 ms in one loaded run; four other runs give 5 to 9 ms. Say "under about 20 milliseconds".
- **Claim 18b** (`DOC:240`): one recorded command does change under one combined pass (a soft match in an unmarked session, never stopped). Say "no existing test shows it, and at most one recorded command does".
- **Claim 21b** (`DOC:219`, also `:208` and `:299`): the guard can check "a linked worktree under a `.worktrees/` folder", but not that it is this repo's, since every sandboxed project is mounted at `/workspace`.

### Unverifiable
- **Claim 10** (`DOC:32`): the reading by hand left no record; already settled as C6 in the rubric.

## Goal-Alignment Note

- **Success criterion:** A report in the skill's format, with `**Commit:** 39a3d46a` in its header, saved to the path given last in this prompt.
- **Answered:** yes. The document also answers the brief's criteria 1 to 7 and 9 (criterion 1 at `DOC:38-51`, 2 at `:24`, 3 at `:118-198`, 4 at `:70-77` and `:200-220`, 5 at `:79-93`, 6 at `:222-233`, 7 at `:235-268`, 9 in its last section). Criterion 8 is this loop.
- **Out of scope:** whether the picks are the right ones; the earlier passes' reports.
- **Escalate:** criterion 10 is still to do: the brief's first line reads `Status: open` at HEAD, and it has to change to done in the change that merges this work.
