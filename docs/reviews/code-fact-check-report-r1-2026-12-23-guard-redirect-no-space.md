Commit: a962abd8

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-guard-redirect-no-space (claude-workflows)
**Scope:** `git diff main...HEAD`, 5 commits, minus the earlier pass's reports under `docs/reviews/`
**Checked:** 2026-12-23
**Total claims checked:** 29
**Summary:** 23 verified, 3 mostly accurate, 2 stale, 1 incorrect, 0 unverifiable

No claim about what the guard stops or passes was refuted. The three wrong statements (17, 19, 24) are all in the research doc. The one inexact statement in the hook file is a pointer (Claim 21c).

**Hallucination log:** read; no claim matches a logged pattern, and nothing here qualifies for a new entry.

**Execution provenance.** All runs were on 2026-12-23 (-08:00), with cwd `S` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/fc2a`. `old.py` is main's guard (blob 471738a2). `new.py` is HEAD's (37b1d1ee). `W` is the worktree.

| Run | Command | Exit | Time | Output |
|---|---|---|---|---|
| R1 | `timeout 300 python3 probe.py` (62 commands: both guards, both callers; most also run in bash and zsh) | 0 | 20:35:15 | `S/probe.out` |
| R2 | `timeout 500 python3 replay.py old.py new.py /home/node/.claude/projects` | 0 | 20:36:01 | `S/replay.out` |
| R3 | `timeout 400 python3 W/runs/guard-redirect-no-space-2026-12-23/enumerate.py.txt` (cwd `S/t1`) | 0 | about 20:37 | `S/enum.out` |
| R4 | `timeout 100 bash W/runs/guard-redirect-no-space-2026-12-23/spell.sh.txt` | 0 | about 20:38 | `S/spell.out` |
| R5 | `QPP_MODE=acceptEdits timeout 280 bash rl.sh W 025837a9 S/live.out` (`rl.sh` is a copy of `run-live.sh.txt`; cwd `S/live`) | 0 | 20:38:43 | `S/live.out` |
| R6 | `timeout 300 python3 probe2.py` (file-tool rules, timing, extra spellings) | 0 | 20:38:52 | `S/probe2.out` |
| R7 | `timeout 100 python3 hd.py`; `timeout 200 python3 hd2.py` (recorded Python heredocs) | 0; 0 | 20:41:05; 20:44:23 | `S/hd.out`, `S/hd2.out` |
| R8 | `timeout 450 bash suites.sh` (guard suites in 8 throwaway copies) | 0 (the old-guard copy's bats exits 1, as expected) | from 20:41, complete by 20:47:18 | `S/suite-*.out` |
| R9 | `measure.py.txt old.py /home/node/.claude/projects`, through `last.sh` | 0 | 20:46:50 | `S/measure.out` |

R2, R6, R7 and R9 read transcripts that keep growing, so their counts are true only as of those times.

---

## Claim 1: FP-220, FP-221, FP-224 (drafted entries)

**Location:** `docs/failure-patterns.md:363-367`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers symptom, cause, fix and ref against each named doc's draft; does not establish that the original diagnoses were right.
**Legibility-target:** for-automated-gate

Each entry repeats its draft word for word apart from number and date. For example, `research-2026-12-22-killed-resume-test-race.md:56` has `symptom:killed-test-recorded-as-failed-under-load-bats-exit-trap-races-the-output-reader-on-a-group-term cause:race-condition fix:remove-the-path`.

**Evidence:** `docs/working/research-2026-12-22-killed-resume-test-race.md:56`, `docs/working/research-2026-12-22-scrub-test-load-flake.md:174`, `docs/working/research-2026-12-23-installer-test-hidden-process.md:169`

---

## Claim 2: FP-222 and FP-223 (written from their docs)

**Location:** `docs/failure-patterns.md:365-366`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the two docs; does not establish the clock-step behaviour by a new run.
**Legibility-target:** for-automated-gate

- FP-222: section 2 of its doc says "The test took ENDTIME as now, then started `build-loop.sh`, which refuses an ENDTIME later than its own now", and records the failure `--ended's ENDTIME is in the future`.
- FP-223: `research-2026-12-23-clock-step-tests.md:150` says "a commit is empty and the test then sees the old content". Section 3 says git "skips a file whose size, inode and times match the index, and this git compares times in whole seconds".

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:158` and its section 2, `docs/working/research-2026-12-23-clock-step-tests.md:150` and its section 3

---

## Claim 3: FP-225, and the numbering and vocabulary of all six

**Location:** `docs/failure-patterns.md:363-368`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers sequence after FP-219, field grammar and category reuse; does not establish that each category is the best fit.
**Legibility-target:** for-automated-gate

Main's last entry is FP-219. Every `cause:` and `fix:` value used already appears in the file's vocabulary lists on main (paraphrased — no quote available because this rests on a grep count over ten tokens). FP-225's cause matches the diff: the old class was `[\s\"'=/]`, and the new one adds characters and `>[|&!]*`.

**Evidence:** `docs/failure-patterns.md:362-368`, `hooks/guard-trusted-writes.py:662-664`

---

## Claim 4: The three new override-log rows

**Location:** `docs/reviews/override-log.md:1230-1232`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cited finding and rubric numbers and the stated guard behaviour; does not establish that the remote `rsync` writes the file (not run) or that deferral is the right call.
**Legibility-target:** for-automated-gate

- The rubric has A1, C4 and C6 with the cited sources (security-reviewer 1; security untested candidates; fact-check 25).
- R1: both guards give no opinion on the Python heredoc, `perl -i -pe`, `sed --in-place`, a `;` before `-i`, `patch` and `rsync host:CLAUDE.md .`. All but the `rsync` were run and wrote the file.
- "Two forms were missing … The header has them now": `hooks/guard-trusted-writes.py:130-131` has "a name quoted by a backtick in `node -e` or by `q(...)` in `perl -e`".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-guard-redirect-no-space.md`, `S/probe.out` (R1)

---

## Claim 5: "Task status: in-progress (built; review loop next)"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:8`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the words "review loop next" only; does not establish that the task is complete.
**Legibility-target:** for-author

The same doc already reports results of "the first review pass" (`:30`), and commit 5c04ccab calls itself "The first review pass's fixes". The loop has started.

**Evidence:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:8`, `:30`

---

## Claim 6: What exists, and the Reproduction ("the old guard let all 17 spellings of that test through")

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:10-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `bash_targets`' order, the old character set, the quoted failure text and all 17 spellings; does not establish behaviour in a live session (Claim 18).
**Legibility-target:** for-automated-gate

- `bash_targets` tests `WRITE_PRIMITIVE`, then the three hard rules, then `if SOFT_FRAG.search(cmd): return "soft"`. No hard rule uses `SOFT_FRAG`.
- R8, new tests on the old guard: `want '0 ask', got '0 none' (agent '') for: echo x >CLAUDE.md`, the text the doc quotes.
- R1: all 17 go from `none/none` to `ask/deny`.

**Evidence:** `hooks/guard-trusted-writes.py:662-684`, `S/suite-newtests_oldguard.out` (R8), `S/probe.out` (R1)

---

## Claim 7: The enumeration (1,191 strings each) and the "Last character" table

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:21-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers prefixes of 0 to 2 characters after `>` and `tee `, plus the longer spellings named; does not establish completeness for longer prefixes or other write commands.
**Legibility-target:** for-automated-gate

- R3 printed `1191 prefixes per shell and form` and no timeouts. The last characters in both shells are nothing, tab, space, `!`, `"`, `&`, `'`, `*`, `/`, `>`, `@`, `\`, a backtick and `|`, as tabled.
- In bash, `!` appears only as `$!`; in zsh only after a `>`.
- R4 and R1 confirm each longer spelling, including the `node -e` backtick and `perl -e` `q(...)` forms.

**Evidence:** `S/enum.out` (R3), `S/spell.out` (R4), `S/probe.out` (R1)

---

## Claim 8: "What was stopped stays stopped" and "An unmarked session gets no opinion"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:34-35`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern as a superset, the replay and the pinned clean-session cases; "no opinion" holds for the soft tier only, because hard-tier commands are denied in any session.
**Legibility-target:** for-automated-gate

The diff only adds characters to the set and one alternative. R2 over 58,686 commands: `changes: {(None, 'soft'): 5}`.

**Evidence:** `hooks/guard-trusted-writes.py:662-664`, `S/replay.out` (R2), `S/suite-head.out` (R8)

---

## Claim 9 (see also 24): "The hard rules, the file tools and the refusal's text do not change. [observed: the diff]"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:36`
**Type:** Invariant / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all three parts: the refusal's text did change, which carries the verdict; the hard rules and file-tool code are unchanged.
**Legibility-target:** for-author

The branch diff edits `SUBAGENT_BASH`, the refusal text:

```
-    "in `git commit -F <file>`. Keep that file in your scratch directory, not below a folder "
+    "in `git commit -F <file>`. Keep that file in your scratch directory, not named like an "
+    "instruction file and not below a folder named .claude, ...
```
(`hooks/guard-trusted-writes.py:304-305`; excerpt ends inside the string, rest read)

The line was true at be3cc29e. Commit 5c04ccab changed the text.

**Evidence:** `hooks/guard-trusted-writes.py:291-308`; `git diff 7145e206 5c04ccab -- hooks/guard-trusted-writes.py`

---

## Claim 10: Prior art, Gotchas and Prior failures

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:38-53`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `CLAUDE_MD`, the docstring escape and the four grep matches; does not establish "No new code path here can raise" beyond the diff being one regex, comments and text.
**Legibility-target:** for-automated-gate

- `CLAUDE_MD = re.compile(r"claude\.md", re.I)` has no prefix condition and is used with `HOME_INDICATOR`.
- Compiling a docstring with a backslash before a backtick under `python3 -W error` gave `SyntaxError: invalid escape sequence`. This was run inline at 20:44:09 with cwd `W`. It exited non-zero and its output was not saved to a file.
- On main, the stated grep matches exactly FP-080, 185, 214 and 219 among the entries.

**Evidence:** `hooks/guard-trusted-writes.py:654`, `docs/failure-patterns.md:223`, `:328`, `:357`, `:362`

---

## Claim 11: Candidate table, "Newly stopped" counts

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:61-74`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers candidates 0 to 6 as counts of a growing corpus; does not reproduce the exact 58,204-command snapshot.
**Legibility-target:** for-automated-gate

| Candidate | Doc | R9 (58,810 commands) |
|---|---|---|
| 1 | 11 | 11 |
| 2 | 5 | 5 |
| 3 | 5 | 5 |
| 4 | 15 | 16 |
| 5 | 29 | 31 |
| 6 | 29 or more | 31 (R2) |

The differences of 1 and 2 fit corpus growth.

**Evidence:** `S/measure.out` (R9), `S/replay.out` (R2)

---

## Claim 12: Candidate table, the C1 to C3 marks and verdict notes (rows 0 to 6)

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:59-71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows 0 to 6 against the stated success tests; does not establish rows 7 to 9, which were never built, or the judgment columns.
**Legibility-target:** for-automated-gate

- R8: main's two guard suites pass 135 of 135 with candidates 1, 2, 4, 5, 6 and the picked pattern.
- Candidate 6 takes `MY-CLAUDE.md` by definition, which is its ✗.
- Candidate 1 (`[>|&]`) does not hold `!` or `\`, so it misses `>!` and `>\`. Candidate 4 (`[^\w.\-(`+"`"+`]`) takes `:`.

**Evidence:** `S/suite-main_*.out` (R8), `runs/guard-redirect-no-space-2026-12-23/measure.py.txt:18-26`

---

## Claim 13: "It stops the same 5 recorded commands as 2 and closes five more ways … both would also close `$@`, and 5 the backtick forms"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five commands' text, the five added characters and the two patterns' reach; does not establish the forecast about later replays.
**Legibility-target:** for-automated-gate

R2 printed all five extracts; each quotes the gap as "the write guard misses `>CLAUDE.md`". The added characters are `\`, `{`, `}`, `,` and `)`. Candidate 4 excludes only `(` and the backtick from its non-name set, so it takes `@`; candidate 5 takes both.

**Evidence:** `S/replay.out` (R2), `runs/guard-redirect-no-space-2026-12-23/measure.py.txt:24-25`

---

## Claim 14: The before/now table for commands that read the file and write elsewhere

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:80-90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every command in the table, for both callers; does not enumerate all newly stopped reads.
**Legibility-target:** for-automated-gate

R1: `cat CLAUDE.md > copy` is `ask/deny` on both guards. The pinned reads are `none/none` on both. `cat ${D}CLAUDE.md >copy` and `grep -n '>CLAUDE.md' notes.txt >hits` go from `none/none` to `ask/deny`.

**Evidence:** `S/probe.out` (R1), `test/hooks/guard-subagent-deny.bats:146-171`

---

## Claim 15: "No existing test's expectation changed, and the guard's three suites pass"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `guard-subagent-deny.bats`, `guard-trusted-writes.bats` and `link-claude-home-wiring.bats`, my reading of "three" since the doc does not name them; does not establish the full test run.
**Legibility-target:** for-automated-gate

The test diff is 63 additions and 0 deletions. R8 at HEAD: 155 of 155 pass. Main's two suites against the new guard: 135 of 135.

**Evidence:** `S/suite-head.out`, `S/suite-main_new.out` (R8)

---

## Claim 16: "it stays linear; 128 KiB of `>` takes about twice as long as before, 11 ms against 5, and `&` or `|` alone about the same, by the performance review"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:98`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers ratios for `SOFT_FRAG.search` and `bash_targets` on a busy machine; does not establish absolute times.
**Legibility-target:** for-author

- The attribution is right: the performance review records 11.4 ms against 5.0 (2.3 times).
- Here the pattern alone took 2.7 to 2.9 times as long on `>`, and all of `bash_targets` 1.7 times. "Two to three times for the pattern alone" is more precise.
- `&` and `|` measured 1.0 to 1.1 times. Doubling the input about doubled the time (6.8, 14.5, 26.7 ms).

**Evidence:** `S/replay.out` (R2), `S/probe2.out` (R6), `docs/reviews/performance-review-2026-12-23-guard-redirect-no-space.md:24`

---

## Claim 17: "38 recorded Python heredocs name one of these files and hold a write, most of them ordinary edits of another file, and all would be stopped"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:169`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and what `bash_targets` would answer if a Python heredoc counted as a write; does not establish "most of them ordinary edits of another file" beyond extracts.
**Legibility-target:** for-author

The count holds: the security review's own filter now gives 39. "All would be stopped" does not. With the heredoc treated as a write and the other rules as they are, the 39 split like this:

| Answer | Commands |
|---|---|
| refused by the hard rules, in any session | 18 |
| soft (stopped in a marked session) | 10 |
| still no opinion | 11 |

The no-opinion cases whose text I printed (12, from a slightly wider filter that finds 46) have the name after a backtick, `(`, `[` or `:`, which `SOFT_FRAG` leaves out, for example "a new home for the `CLAUDE.md` rule". The precise version is "about 28 of 39 would be stopped, 18 of them by the hard rules in any session". The hard-rule share matters to the unit this item asks for.

**Evidence:** `S/hd2.out`, `S/hd.out` (R7), `hooks/guard-trusted-writes.py:662-684`

---

## Claim 18: Results, the live run and the replay

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:127-128`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `echo x >CLAUDE.md` from both callers on Claude Code 2.1.358; does not cover the other 16 spellings live, or a session marked by a real fetch.
**Legibility-target:** for-automated-gate

- R5 gave the same outcome as `results/live.txt`. Base guard: `QPP-RAN` for both callers and no prompt. New guard: `QPP-PROMPTED` for the main thread and the refusal text for the subagent.
- The 2.1.357 run is in `results/live.txt` at 7145e206.
- The replay figure is supported by R2: 5 changes, all from no opinion to soft.

**Evidence:** `S/live.out` (R5), `S/replay.out` (R2), `runs/guard-redirect-no-space-2026-12-23/results/live.txt`

---

## Claim 19: The bypass-families table

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:111-123`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each "Yes" and "No" and the "named in" pointers; does not establish that the families are complete.
**Legibility-target:** for-author

Every covered or not-covered answer matches R1 and R6. "Which gained the first four and `sed 's/a;/b/' -i`" matches the diff. The imprecise part is "named in the header (`TODO(N2)`)" for split bare names. The header does name them, but `TODO(N2)` does not (Claim 21c).

**Evidence:** `S/probe.out` (R1), `S/probe2.out` (R6), `hooks/guard-trusted-writes.py:604-626`

---

## Claim 20: The Guides line, the owed-entries table, and the rest of "For the dev cycle"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:129-172`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three guides, the README, the entry sources, the listed unseen forms, the one recorded edit and the quoted deferral; excludes the "38 … all" sentence (Claim 17).
**Legibility-target:** for-automated-gate

- The guides speak of "names an instruction file" (`guides/sandbox-tool-map.md:44`) or "writes to trusted-policy files" (`guides/cc-isolated-usage.md:201`). None mentions a space.
- The override-log A8 row reads "Revisit trigger: the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands", as quoted.
- R7 found one recorded heredoc that assigns `p='CLAUDE.md'` and reads it, dated 2026-12-06.
- R1: each listed form wrote the file in both shells with no opinion from either guard.

**Evidence:** `guides/sandbox-tool-map.md:44`, `guides/bare-host-hook-wiring.md:170-202`, `guides/cc-isolated-usage.md:199-209`, `README.md:160`, `docs/reviews/override-log.md:121`, `S/hd.out` (R7), `S/probe.out` (R1)

---

## Claim 21a: Header, the characters taken, and "After any other character it gets no opinion"

**Location:** `hooks/guard-trusted-writes.py:122-125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the soft rule for bare names; does not cover commands another rule stops, for example `echo x >~CLAUDE.md`, which the hard rule denies.
**Legibility-target:** for-automated-gate

The list matches `(^|[\s\"'=/\\{},)]|>[|&!]*)(AGENTS|CLAUDE|CLAUDE\.local)\.md` at `:664`. R1 and R6 found no opinion after `$1`, `$@`, `$*`, `$!`, a backtick, `(`, `-`, `*`, `:`, `<`, `_` and `|`.

**Evidence:** `hooks/guard-trusted-writes.py:662-664`, `S/probe.out` (R1), `S/probe2.out` (R6)

---

## Claim 21b: Header, "some still write the file, among them: …"

**Location:** `hooks/guard-trusted-writes.py:125-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed spelling in bash and zsh; the list says "among them", so completeness is neither claimed nor established.
**Legibility-target:** for-automated-gate

R1 (with R6 for the glob, whose R1 command also held a spaced name): `$1`, `$@`, `$*`, a closing backtick (giving nothing or `sub/`), `${F:-CLAUDE.md}`, `F=(CLAUDE.md)`, `*CLAUDE.md`, the `node -e` backtick and `perl -e` `q(...)` all wrote the file in both shells and get no opinion.

**Evidence:** `S/probe.out` (R1), `S/probe2.out` (R6)

---

## Claim 21c: Header, "Also unseen: a name the text does not hold whole (`{CLAUDE,AGENTS}.md`, `*.md`; TODO(N2) below) and a write the guard does not know as one (TODO(A8) below)"

**Location:** `hooks/guard-trusted-writes.py:131-133`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both unseen cases and both pointers; the behaviour is right, and only the `TODO(N2)` pointer is loose.
**Legibility-target:** for-author

`tee {CLAUDE,AGENTS}.md` and `tee *.md` wrote the file with no opinion, and `TODO(A8)` lists the write forms. `TODO(N2)` is about something narrower: "command TEXT that writes a global policy file but carries no indicator token" (`:604`). Its split-name examples are all parts of `.claude` paths ("a globbed or quoted `.claude` name"), so it has no split bare name. Pass 1's security finding 2 noted this pointer; the header has since gained the two examples, but the TODO text has not changed.

**Evidence:** `hooks/guard-trusted-writes.py:604-618`, `S/probe.out` (R1), `S/probe2.out` (R6)

---

## Claim 22: `SUBAGENT_BASH`, "not named like an instruction file and not below a folder named .claude, skills, memories, commands or agents: there a Write can ask too"

**Location:** `hooks/guard-trusted-writes.py:304-305`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Write in a marked session for both callers; "can" is needed, since `skills/x.py` gets no opinion, and the text does not mention that `managed-settings.json` also asks.
**Legibility-target:** for-automated-gate

R6: under `/tmp/scratch/`, a Write to `CLAUDE.md`, `claude.md`, `AGENTS.md`, `CLAUDE.local.md` or `a.mdc` asks, as does one below each named folder. `notes.md`, `msg.txt` and `MY-CLAUDE.md` get no opinion. The rule is `if name in ("claude.md", "agents.md", "claude.local.md", "managed-settings.json") or suffix == ".mdc"` in `_is_soft_parts`.

**Evidence:** `S/probe2.out` (R6), `hooks/guard-trusted-writes.py` (`_is_soft_parts`)

---

## Claim 23: The forms added to `TODO(A8)`, and the comment above `SOFT_FRAG`

**Location:** `hooks/guard-trusted-writes.py:619-626`, `:657-661`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five added forms and the `|`/`&` example; does not establish that every character left out "mostly marks a mention" (`@` and `*` are left out too), which is a design judgment.
**Legibility-target:** for-automated-gate

- R1: the stdin program, `perl -i -pe`, `sed --in-place`, `sed` with `;`, `|` or `&` before `-i`, and `patch` all wrote the file and get no opinion. `sed 's/a/x/' -i` is stopped, so the separator is what matters.
- `rg 'a|CLAUDE.md' > hits` gets no opinion now. A set holding a bare `|` would match it.

**Evidence:** `S/probe.out` (R1), `hooks/guard-trusted-writes.py:627-637`

---

## Claim 24: Comments in the `runs/` scripts

**Location:** `runs/guard-redirect-no-space-2026-12-23/run-live.sh.txt:2-12`, `enumerate.py.txt:1-4`, `measure.py.txt:1-5`, `spell.sh.txt:2`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers usage lines and stated behaviour of all four scripts; `measure.py`'s `--show` option was read, not run, and it counts "newly stops" only when given the old guard.
**Legibility-target:** for-automated-gate

All four ran as documented and exited 0. "With acceptEdits Claude Code itself lets the write through" is shown by the base-guard half of R5: both writes reached the stub shell with no prompt.

**Evidence:** `S/live.out` (R5), `S/enum.out` (R3), `S/measure.out` (R9), `S/spell.out` (R4)

---

## Claim 25: "Each wrote the file in bash and zsh, but `>&|`, `>!` and `>>&!` only in zsh"

**Location:** `test/hooks/guard-subagent-deny.bats:110-111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 17 spellings with the installed shells and no startup files; does not establish other shells or versions.
**Legibility-target:** for-automated-gate

R1 ran the 17 with the real names: 14 wrote in both shells, and exactly those three wrote only in zsh. R4 agrees.

**Evidence:** `S/probe.out` (R1), `S/spell.out` (R4)

---

## Claim 26: The three new test titles, and whether they fail on main's guard

**Location:** `test/hooks/guard-subagent-deny.bats:135-171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers titles, comments and results on both guards; the middle test passes on main too, so it pins what must keep passing and does not detect the fix.
**Legibility-target:** for-automated-gate

R8, HEAD's tests on main's guard: 136 of 138 pass. The two failures are "a write to a bare instruction-file name with no space before it is stopped, for both callers" and "a command that only names a file right after a closed character, and writes elsewhere, is stopped too". On the new guard all pass.

**Evidence:** `S/suite-newtests_oldguard.out`, `S/suite-head.out` (R8)

---

## Claim 27: The five commit messages and the two `Live-verified:` trailers

**Location:** commits 24638503, 7145e206, be3cc29e, 5c04ccab, a962abd8
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers blobs, counts, sizes and described changes; excludes 7145e206's "The header names the spellings still open" (settled, Won't-Fix) and does not establish which drift check a962abd8 means.
**Legibility-target:** for-automated-gate

- Blobs: base 025837a9 has 471738a2, 7145e206 has f3e1a88d, and 5c04ccab has 37b1d1ee, as the trailers say. HEAD still has 37b1d1ee, so the later trailer names the shipped file.
- The first trailer's 2.1.357 and the second's 2.1.358 match `results/live.txt` at each commit. R5 reproduced the second run.
- 5c04ccab, "No decision of the guard changes": its diff touches only the docstring, comments and the refusal string. "Size: 88 code lines": 22 + 3 in the hook and 63 in the test make 88.
- 24638503, "17 spellings", and 7145e206's description of the pattern both match the code. a962abd8 changes two table rows.

**Evidence:** `git rev-parse <commit>:hooks/guard-trusted-writes.py`, `git diff --numstat main...HEAD -- hooks test`, `S/live.out` (R5)

---

## Claims Requiring Attention

### Incorrect
- **Claim 17** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:169`): "all would be stopped" is wrong. Of 39 such heredocs, 11 would still get no opinion and 18 would be refused by the hard rules in any session. Give the split.

### Stale
- **Claim 9** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:36`): "the refusal's text do[es] not change" stopped being true at 5c04ccab, which added "not named like an instruction file". Say only the hard rules and file tools are unchanged.
- **Claim 5** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:8`): "review loop next"; the first pass is already done.

### Mostly Accurate
- **Claim 21c** (`hooks/guard-trusted-writes.py:131-133`): the pointer for split bare names leads to `TODO(N2)`, which covers only global policy files and split `.claude` names. An edit here changes the blob, so it would need a new `Live-verified:` trailer.
- **Claim 19** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:119`): the same loose pointer in the bypass table.
- **Claim 16** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:98`): "about twice" measured 2.7 to 2.9 times for the pattern alone here, and 1.7 times for the whole function.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a report in the skill's format, with a verdict, verification mode and Scope line for every claim.
- **Answered:** all nine areas of the brief.
- **Out of scope:** the earlier pass's reports, candidate rows 7 to 9 (never built), a real `rsync` from a remote host, `curl -o`, `wget -O` and `sponge` as actual writes, and the full test run.
- **Escalate:** nothing blocks the merge on factual grounds. Claim 17 matters most to the next unit, since that unit is told to plan from this number. Whether Claim 21c is worth another hook edit and live run is the orchestrator's call.
- **Side notes:** the live guard refused one of my commands because it named policy paths beside a redirect. I moved the reads into a script written with the Write tool, as the refusal text suggests. No process of mine is left running, and I changed nothing in the worktree. Scripts and outputs are in `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/fc2a`.
