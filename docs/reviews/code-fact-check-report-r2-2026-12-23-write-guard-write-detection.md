# Code Fact-Check Report

**Commit:** aee9f856
**Repository:** claude-workflows, worktree wt-2026-12-23-write-guard-write-detection
**Scope:** `git diff main...HEAD`: docs/working/research-2026-12-23-write-guard-write-detection.md ("the document"), full branch, confirming pass, replicate r2
**Checked:** 2026-12-23 (runs 2026-12-24 06:29 to 06:39 UTC)
**Total claims checked:** 25
**Summary:** 22 verified, 1 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

**How the runs were made.** "Today's guard" is `git show fix/guard-redirect-no-space:hooks/guard-trusted-writes.py`, byte-identical to the study's `v2tree.4UWGlq/old.py` (`cmp`). "The narrowed guard" is `v2tree.4UWGlq/hooks/guard-trusted-writes.py`. My scripts and logs are in `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-write-guard-write-detection/code-fact-check-r2` (RUN); the study's own scripts ran in its parent folder. Every final run exited 0; each log ends with its exit code and time. The load average was about 26, so timings show size only.

| Log | Command (cwd RUN unless noted) | Ended (UTC, 2026-12-24) |
|---|---|---|
| RUN/q.txt | `python3 q.py` (own recount and replay) | 06:30:18 |
| RUN/rules.txt | `python3 rules.py` (parent folder) | 06:30:48 |
| RUN/crit.txt | `python3 crit.py` (parent folder) | 06:31:09 |
| RUN/ft_narrow2.txt | `python3 ft.py`, `python3 narrow2.py` (parent folder) | 06:31:17 |
| RUN/eq.txt | `python3 eq.py` (own equality and growth checks) | 06:33:11 |
| RUN/bats.txt | `bats test/hooks/guard-trusted-writes.bats test/hooks/guard-subagent-deny.bats` in RUN/tree, a copy with the narrowed guard | 06:34:57 |
| RUN/q2.txt | `python3 q2.py` | 06:35:53 |
| RUN/fl.txt | `bash fl.sh` (the self-merge floor asked about every tracked file in `skills/`) | 06:36:38 |
| RUN/misc.txt | `bash misc.sh` (redirects in bash and zsh on dummy files; `bash_payload` at 120 and 128 KiB) | 06:37:36 |
| RUN/q3.txt | `python3 q3.py` (criteria through `main()`, both callers) | 06:37:42 |
| RUN/readers2.txt | `python3 readers2.py` (counts of agent briefs) | 06:38:15 |
| RUN/expo.txt | `python3 expo.py` | 06:38:41 |

The logs are scratch, because this review allows one file in the worktree. They and this report hold counts and invented commands only. No logged hallucination pattern matches a claim here, and the Incorrect verdict is not a fabricated symbol, so the pattern log needs no entry.

---

## Claim 1: "55 more commands match a rule in 30 days, and stopped 32 of them (31 by the hard rules, 1 in a marked session). Three of the 55 wrote a file the guard protects, and none of those three was in a session that had fetched a web page." and "None of the 31 wrote a file the hard rules are for."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:10-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts over the 68,255 recorded calls and the study's estimate of write targets; does not establish that the estimate finds every target (2 of the 55 stay unresolved).

RUN/q.txt: `new 55`, hard 4 main and 27 subagent, soft 3 and 21, one soft in a marked session. Three have a protected target, `real marked 0`. Of the 31, 30 have no protected target and one writes this repo's `global-instructions/CLAUDE.md`, which today's guard treats as SOFT for the file tools unless it is a live link target (paraphrased — no quote available because the evidence is counts over private records).

**Evidence:** RUN/q.txt, RUN/q3.txt, `docs/working/research-2026-12-23-write-guard-write-detection.md:155`

---

## Claim 2: "Together they alone cause 98 of the 678 matches, 53 of which really fire. None of the 98 wrote a protected file, as far as the measurement can see"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the replay of both guards on every recorded command; does not establish anything about commands not on record (Claims 3 and 12).

My own replay gives `freed 98`, hard 51, soft 47, `fire 53` (2 main hard, 49 subagent hard, 2 soft), `denied 50`, no command newly stopped, and no freed command with a protected target or an unresolved one. Six of the 98 are scripts on standard input. This agrees with every place the changed counts appear (`:16`, `:61-68`, `:138`, `:215`, `:237`).

**Evidence:** RUN/q.txt, RUN/ft_narrow2.txt

---

## Claim 3: "the misread words can never be the command, or a redirect to a protected name"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:13`, restated at `:125` (C2) and `:171`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three narrowed forms in bash and zsh; does not establish anything for `.exe` spellings such as `cp.exe`, which the `cp` rule would also stop seeing.

It holds for the interpreter and `install.sh` forms, and for `>=` before a space: both shells wrote a file called `=` (RUN/misc.txt). The digit form has one exception. The narrowed lookahead is `=[\s\d]` (`docs/working/research-2026-12-23-write-guard-write-detection.md:179`), so it also drops `>=2/NAME`, a redirect into a folder called `=2`:

- In bash, `echo x >=2/PROTECTED.md` wrote the file when the folder existed. zsh refused it (`2/PROTECTED.md not found`).
- Today's guard stops that spelling with a `CLAUDE.md` name (soft) and with a settings path that climbs back out of the folder (hard). The narrowed guard has no opinion on either (RUN/q3.txt).

The case needs a folder whose name starts with `=` and a digit, so it is far-fetched and matters only because the text says "never" and C2's success line depends on it. Precise version: "except through a folder whose name starts with `=` and a digit, in bash".

- Legibility-target: for-author
- Severity: Low
- Evidence (verbatim): "the misread words can never be the command, or a redirect to a protected name"

**Evidence:** RUN/misc.txt, RUN/q3.txt, `docs/working/research-2026-12-23-write-guard-write-detection.md:171`

---

## Claim 4: "would match 1,094 more commands (194 in marked sessions, where it would stop them). 73 of the 1,094 are real edits of such a file."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts for the study's candidate pattern; does not establish the counts for another way of naming checkout skill files.

RUN/rules.txt: `today's writes + checkout skill paths | new 1094`, marked 194, real 73.

**Evidence:** RUN/rules.txt

---

## Claim 5: "128 KiB of repeated `sed` on one line takes about 40 seconds. The slowest recorded command took 21 milliseconds. Looking once per line gives the same answers and takes about 10 milliseconds", and the timing table

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:15`, `:79-93`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers size and growth on this loaded machine; does not establish the exact digits, nor what Claude Code does when a hook times out (which the document says it did not check).

- Today: 2.6, 1.1 and 2.3 s at 32 KiB for `sed`, `python` and `dd`, and 41.5 s for `sed` at 128 KiB.
- Slowest recorded command: 9 ms in my run, the same small size as 21 ms.
- New search at 128 KiB: 13 to 31 ms on those three lines.
- `SETTINGS_OR_HOOKS` took 0.33 s at 32 KiB, about 5 s when scaled to 128 KiB. The longest recorded `settings` run is 61 characters and the longest line 3,381.

**Evidence:** RUN/q2.txt, RUN/q3.txt, RUN/eq.txt, RUN/q.txt

---

## Claim 6: What exists: how `bash_targets` decides, and main against the branch (same `WRITE_PRIMITIVE`; soft 232 against 226; hard 446 on both; 31 and 24 on both)

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:20-24`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Bash path of the guard on the branch and the difference in counts on recorded commands; does not cover the file-tool path beyond the SOFT names used here.

I read the whole of `bash_targets` and `main()`. The first test is `if not has_write: return None` (`hooks/guard-trusted-writes.py:673-674` on the branch), then the three hard tests, then `SOFT_FRAG`; the function ends at `:686`, read. The two patterns are equal (`same primitive main/branch True`), and the branch's diff near them is comments only. `SOFT_FRAG` differs. Replay: main 446 hard and 226 soft, branch 446 and 232.

**Evidence:** `hooks/guard-trusted-writes.py:632-686` (branch), RUN/q.txt, RUN/q2.txt

---

## Claim 7: Method: the records, the forms, "442 of the 446 hard matches", "186 of 3,687 heredocs, 4 of the 446 hard stops"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:28-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts in the pickles; does not re-extract the transcripts, so the 2,225 files figure rests on the study's `extract.py`, which I read but did not run.

Recounted: 68,255 calls, 57,467 distinct, 62,442 subagent, 64 sessions, 7,669 marked in 6 sessions, the stated dates, 442 refusals on record for the 446, 186 and 4 unresolved. The small shell reader finds 98.3% of heredocs and 85.9% of `-c`/`-e` calls that a plain text search finds.

**Evidence:** RUN/q.txt, RUN/q2.txt

---

## Claim 8: "I went through the listing of all 55 ... and a random 60 ... The 60 held no counter-example."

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

**Evidence:** `docs/working/research-2026-12-23-write-guard-write-detection.md:32-34`, RUN/q.txt

---

## Claim 9: The table of missed forms and the notes under it

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:40-51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every number in the table and the 146/144/2 and 55/3 splits; does not establish the hand-read description of the other 52 (Claim 8).

Recounted: standard input 3,690 (662 / 3,028), 1,559 unseen, 146 protected with 77 unseen, 31 (4 / 27) and 24 (3 / 21); `perl -i` with a bundled `e` 5 (0 / 5), 1 unseen; `sed --in-place` and the late `-i` 0; `patch` 19 (0 / 19), 14 unresolved. The 146 split into 144 skill files and 2 instruction files, neither marked. The no-space study's text reads "about 28 of the 40 would be stopped, 18 of them by the hard rules" and counts heredocs that "name one of these files, hold a write" (`docs/working/research-2026-12-23-guard-redirect-no-space.md:169` on the branch).

**Evidence:** RUN/q.txt, RUN/q2.txt, RUN/q3.txt

---

## Claim 10: What is stopped today, and the misreadings table

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:55-68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all counts in both parts; does not establish that a refusal had no use as a deterrent (the document says so itself).

678 = 446 + 232; 483 fire (454 subagent, 29 main; 37 soft marked). All 9 hard stops with a live target lie below `~/.claude/jobs/`, and 4 are unresolved. Alone: `node/` 35 and 13, `install.sh` 44 and 30, `>=` 18 and 9; none protected.

**Evidence:** RUN/q.txt, RUN/q2.txt

---

## Claim 11: Skill files in a checkout: 156, 7 marked (3 real, 4 fixture or copy), six with no opinion, 88 and 0 file-tool calls; the hold "since 2026-12-23"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:70-77`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and the date of the hold; does not establish how much of the Edit row's 0 is due to it (the document says "partly").

156, all subagents, 7 marked, 6 with no opinion; 88 file-tool calls, none marked. `docs/roadmap.md:514` dates the finding behind the hold "iteration 2026-12-23-0920". The six marked sessions start on 2026-12-04, 12-09 (two), 12-22 and 12-23 (two), so most are older.

**Evidence:** RUN/q2.txt, RUN/ft_narrow2.txt, `docs/roadmap.md:514`

---

## Claim 12: The search shape: "It gives today's answer on all 57,467 distinct commands and on 300,000 random strings", "Do not cut the text into lines first", the code block and its comments

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:90-91`, `:171`, `:176-189`
**Type:** Behavioral / Performance / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers equality of the final shape with one regex that is today's pattern plus only the three lookaheads, and growth on 25 line shapes up to 256 KiB; does not establish the `=2` folder case in Claim 3, and the code block is a sketch whose loop and "end" patterns a builder must still write as its comments say.

- **Same answers.** Against that single regex: no difference on the 57,467 recorded commands, on every string of one to four tokens from a list of 42 (3,187,590 strings, with tabs, `\r`, U+2028 and backslash line breaks), or on 1.5 million longer random strings.
- **Nothing else is freed.** On 500,000 more strings, each changed answer went from "write" to "not a write" and held one of the three misreadings.
- **Why it holds.** A later `sed`, `dd` or interpreter on the same stretch can only reach a flag the first one also reaches, because `[^\n]*` runs from the first word over the later one (paraphrased — no quote available because the reasoning spans the pattern and the loop).
- **Linear.** Every shape took 2 to 9 ms at 32 KiB and at most 78 ms at 256 KiB, including `python3.3.3.../` and a flag with no `i`.
- **The `\` line.** Both guards stop `sed \` with `-i` at the start of the next line. An indented `-i` there is unseen today too, which fits the document's "at the start of the next line".

**Evidence:** RUN/eq.txt, RUN/q3.txt, `docs/working/research-2026-12-23-write-guard-write-detection.md:178-186`

---

## Claim 13: "A write the pattern recognises today stays recognised, apart from the three misreadings. The guard's two suites (138 tests) pass on a patched scratch copy", and C1

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:97-99`, `:124`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the narrowed guard against the unchanged suites and the replay; does not make the stated loss (unseen kinds beside a misread word) go away.

My run: `1..138`, 138 ok, none failing; `test/hooks/guard-trusted-writes.bats` in the copy equals the branch's.

**Evidence:** RUN/bats.txt, RUN/q.txt, RUN/eq.txt

---

## Claim 14: Prior art, gotchas and prior failures

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:101-120`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cited entries and the exponential-time remark; does not cover the anecdote about the author's own refused command.

- FP-055, FP-127 and FP-185 each read `cause:overbroad-guard fix:narrow-the-guard`; FP-214 reads `cause:fail-open`; FP-219 is the unseen prompt (`docs/failure-patterns.md:198`, `:270`, `:328`, `:357`, `:362`).
- The override log's A8 row has "Revisit trigger: the next change to WRITE_PRIMITIVE, or any live bypass" (`docs/reviews/override-log.md:121`).
- `docs/decisions/014-secure-tool-guidance-layers.md:77` holds "[4 deny-with-guidance hook]".
- An options pattern that takes a value grew from 0.03 s at 24 options to 1.4 s at 32.

**Evidence:** `docs/failure-patterns.md:198`, `docs/reviews/override-log.md:121`, RUN/expo.txt

---

## Claim 15: Decision 1's table and its text

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:135-155`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows 0 to 6 and 9; does not cover the estimates for rows 7, 8, 10 and 11, which are judgments.

55/3/5, 49/3/4 (30 hard), 49/3/4, 6/2/1, 180/136 and 15 scratch/9, and 1,297/3/143 all match. 3 of 49 is 1 in 16.

**Evidence:** RUN/rules.txt, RUN/q.txt, RUN/q2.txt

---

## Claim 16: Decision 2's table, including G2's "19 or more" and "10 or more", and "free 40 more"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:159-174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all numbers in the table; does not cover "a list of options to keep up", a judgment.

A 35/13/0; B 40/17/3; C 40/17/3; D 40/17/0; E 60 and 445; N 44/30; G 18/9. G2 is exactly 22 and 12, so the lower bounds hold. 53 − 13 = 40. In zsh, `>=x` is `=`-expansion (RUN/misc.txt shows the lookup).

**Evidence:** RUN/q.txt, RUN/q2.txt, RUN/misc.txt

---

## Claim 17: Decision 3's table

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:193-200`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and percentages; does not cover candidate 4's effect, which has no count.

1,094 with 73 real (6.7%) and 194 marked; 1,226 with 147 real (12.0%); 180 with 136 real, 15 scratch, 9 marked.

**Evidence:** RUN/rules.txt

---

## Claim 18a: "in this repo no interactive session loads a checkout's `skills/x/SKILL.md` before it is merged and released. One reader does: `test/skills/generate-reports.bash`"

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

**Evidence:** RUN/readers2.txt, `skills/code-review/SKILL.md:14`, `test/skills/generate-reports.bash:146`

---

## Claim 18b: "the installed skills are a root-owned copy, and `install.sh` copies them on a bare host"; "A self-merged build cannot change a `SKILL.md` ...; a skill's reference files it can"; the links in the README

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:204-205`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the installed layout, the floor's answer for every tracked file under `skills/`, and the README's links for other tools and the old `~/.claude` links; does not establish a README instruction to link a project's own `.claude/skills`, which it does not hold.

- `~/.claude/skills` links to `/opt/claude-workflows/skills`, which is root-owned and read-only. The README says the install makes "**copies, not symlinks**" (`README.md:21`).
- The floor refused all 37 `SKILL.md` files and passed all 14 other files in `skills/`.
- `README.md:84` has `ln -s ~/claude-workflows/skills    /path/to/project/skills`, and the "Migrating from the old symlink install" part covers links in `~/.claude`.

**Evidence:** RUN/fl.txt, `README.md:21`, `README.md:84`, `devcontainer-config/link-claude-home.sh:16-26`

---

## Claim 19: Q-515's options and how each choice fares under them

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:129`, `:208-219`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the options as worded in the questions file on this branch and on main, and the numbers in the table; does not predict the owner's answer.

- [1] reads "The guard no longer asks about files the Write and Edit tools put in those two folders"; [2] "keeps its outright refusals and drops every ask"; [3] "No change" (`docs/working/questions.md:421-423`).
- Under [2] only hard stops remain, so the narrowing frees 51; under [1] and [3] 53. "6 to 180" are candidates 5 and 6; "30 or 31" are 3 and 2.
- The entry also says [2] "frees builds that edit a skill" (`docs/working/questions.md:426`), as `:217` does.

**Evidence:** `docs/working/questions.md:406-430`, RUN/q.txt, RUN/rules.txt

---

## Claim 20: Acceptance criteria 1 and 2, with the timed cases and what is said of `bash_payload`

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:223-224`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four timed lines on both guards and the helper at 120 and 128 KiB; does not establish the margin on a much slower machine.

- All four lines: denied in 0.1 s by the narrowed guard, over 5 s on today's (RUN/crit.txt).
- `bash_payload` passes the command as one argument: `jq -n -c --arg c "$1"` (`test/hooks/guard-trusted-writes.bats:58-61`, whole function). At 120 KiB it works: the narrowed guard denied in 63 ms and today's ran out of time. At 128 KiB jq fails with "Argument list too long", the payload is empty, and both guards exit 0 with no decision in about 50 ms.

**Evidence:** RUN/crit.txt, RUN/misc.txt, `test/hooks/guard-trusted-writes.bats:58-61`

---

## Claim 21: Acceptance criterion 3, every example command, for both callers; criterion 4's replay

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:225-227`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the example commands through the guard's `main()` with and without a marked session; does not cover variants beyond those listed.

- **Freed:** in a marked session, today's guard asks the main thread and denies a subagent (the `awk` on a settings file is denied for both); the narrowed guard has no opinion for either.
- **Stay stopped:** all five ask or deny on both guards.
- **Hard cases:** all six are denied on both guards in an unmarked session.
- **"the path first, or the case proves nothing":** with the path last, today's guard already has no opinion.
- **Replay:** none newly stopped, 98 freed, none protected.

**Evidence:** RUN/q3.txt, RUN/crit.txt, RUN/q.txt

---

## Claim 22: The bypass table

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:235-247`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row with an invented command and the recorded counts; does not list the `=2` folder redirect (Claim 3), the one write form recognised for what it is today that the change would lose.

- **Opened, as stated:** a standard-input script with `>= 1`, `perl -i -pe` beside `install.sh`, and a script by path beside `install.sh` go from stopped to no opinion, hard ones included. So does another unseen command beside a `/home/node/` path (`ipython3 -c`), which is the same family.
- **Still stopped:** `/usr/bin/python3 -c`, `/usr/bin/cp`, `sudo install`, `env cp`, and a flag at the start of the next line.
- **Bundled flags:** 5 recorded calls with no other write, none naming a protected file.

**Evidence:** RUN/q3.txt, RUN/q2.txt, RUN/q.txt

---

## Claim 23: "from about 6.5 (446 in 68,255) to near 5.8"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:251`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic for hard matches; does not count soft refusals.

446 / 68.255 = 6.53 and (446 − 51) / 68.255 = 5.79.

**Evidence:** RUN/q.txt

---

## Claim 24: The document answers each acceptance criterion of the brief, and its notes for the dev cycle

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

**Evidence:** `docs/working/briefs/2026-12-23-write-guard-write-detection.md:1`, `docs/working/questions.md:43`

---

## Claims Requiring Attention

### Incorrect
- **Claim 18a** (`docs/working/research-2026-12-23-write-guard-write-detection.md:204`): `generate-reports.bash` is not the only reader of a checkout's skill file. 126 recorded agent briefs told a review agent to read and follow a worktree's skill file, and `skills/code-review/SKILL.md:14` points there inside this repo. Name that reader and weigh it in candidate 4 and "For the dev cycle" item 3.

### Stale
- None.

### Mostly Accurate
- **Claim 3** (`docs/working/research-2026-12-23-write-guard-write-detection.md:13`, `:125`, `:171`): "never ... a redirect to a protected name" has one far-fetched exception: `>=2/NAME` in bash, when a folder called `=2` exists.

### Unverifiable
- **Claim 8** (`docs/working/research-2026-12-23-write-guard-write-detection.md:32`): the hand reading left no record; a record would hold private text.

## Goal-Alignment Note

- **Success criterion:** A report in the skill's format, with `**Commit:** aee9f856` in its header, saved to the path given last in this prompt.
- **Answered:** Every checkable claim at HEAD, including the changed counts, the search shape beyond the replay, C1, C2 and the bypass table, each acceptance criterion on both guards, decision 3's statements, the Q-515 table, and the brief's criteria.
- **Out of scope:** Whether the picks are the right ones; what Claude Code does when a hook times out; re-extracting the transcripts.
- **Escalate:** Claim 18a. The picks stand on the counts, but the case for candidate 4, which the document proposes to offer the owner, leaves out a reader that is in use.
