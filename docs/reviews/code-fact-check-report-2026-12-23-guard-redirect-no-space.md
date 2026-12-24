Commit: a962abd8

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** `git diff main...HEAD`, 5 commits, without the earlier pass's reports under `docs/reviews/`
**Checked:** 2026-12-23
**Total claims checked:** 46
**Summary:** 36 verified, 7 mostly accurate, 2 stale, 1 incorrect, 0 unverifiable
**Commit:** a962abd8
**Replication:** k=3

Merged from the three replicate reports beside this file, most severe verdict wins. A log or run
named in a claim (`R1`, `D/logs/...`, `S/...`) is listed in the replicate that made it.

---

## Claim 1: FP-220, FP-221 and FP-224

**Location:** `docs/failure-patterns.md:363-364`, `docs/failure-patterns.md:367`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the symptom, cause, fix and ref of the three entries against the drafts in the docs they name; does not re-establish those docs' own diagnoses.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers symptom, cause, fix and ref against each named doc's draft; does not establish that the original diagnoses were right." · r3: "Covers that the `symptom:…ref:` text equals each named doc's draft and that the categories are in the file's vocabulary; does not re-prove the root causes in those docs."
**Legibility-target:** for-orchestrator-synthesis

Each `symptom:… cause:… fix:… ref:…` string occurs once in the library, byte for byte as drafted. For example `cause:race-condition fix:remove-the-path` (`docs/working/research-2026-12-22-killed-resume-test-race.md:56`). The numbers follow on from FP-219, and every category word is already in the file's lists (paraphrased — no quote available because it is a comparison across several lists).

**Evidence:** `docs/working/research-2026-12-22-killed-resume-test-race.md:56`, `docs/working/research-2026-12-22-scrub-test-load-flake.md:174`, `docs/working/research-2026-12-23-installer-test-hidden-process.md:169`

---

## Claim 2: FP-222, "the wall clock steps back 2 s before the script reads it so the time is refused as in the future"

**Location:** `docs/failure-patterns.md:365`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with section 2 of the named doc; does not establish that the real step was exactly 2 s (the doc saw 1.7 s and used 2 s in its proof).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers agreement with the two docs; does not establish the clock-step behaviour by a new run." · r3: "Covers agreement with section 2 of the named doc; does not re-run the clock step. The observed steps were 1.7 s, and 2 s is the stub's figure."
**Legibility-target:** for-orchestrator-synthesis

The doc's section 2 says "The test took ENDTIME as now, then started `build-loop.sh`, which refuses an ENDTIME later than its own now". Its proof table gives "Clock stepped back 2 s" with "`--ended's ENDTIME is in the future`".

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:158`, and its section 2

---

## Claim 3: FP-223, `git add -A` misses a same-size, same-second edit

**Location:** `docs/failure-patterns.md:366`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the named doc and the shipped fix; the git behaviour itself was not re-run.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers agreement with the two docs; does not establish the clock-step behaviour by a new run." · r3: "Covers agreement with section 3 and "For the dev cycle" item 2 of the named doc; does not re-run git under a stepped clock."
**Legibility-target:** for-orchestrator-synthesis

The doc says "`git add -A` skips a file whose size, inode and times match the index, and this git compares times in whole seconds". `fix:invalidate-cache` fits the fix: `git add -A && git add --renormalize :/` (`test/lib/build-loop-fixtures.bash:34`).

**Evidence:** `docs/working/research-2026-12-23-clock-step-tests.md:150`, `test/lib/build-loop-fixtures.bash:27-34`

---

## Claim 4: FP-225, the guard's pattern "listed fewer preceding characters than the shell allows"

**Location:** `docs/failure-patterns.md:368`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's pattern against what bash and zsh write; does not say the new list is complete (see Claim 31).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers sequence after FP-219, field grammar and category reuse; does not establish that each category is the best fit." · r3: "Covers the symptom on main's guard and the cause; does not say the new pattern now holds every character a shell allows (it does not, by design)."
**Legibility-target:** for-orchestrator-synthesis

Main's pattern was `(^|[\s\"'=/])(AGENTS|CLAUDE|CLAUDE\.local)\.md`. `echo x >CLAUDE.md` wrote the file in both shells and got no opinion from that guard.

**Evidence:** `D/logs/probe.log`, `hooks/guard-trusted-writes.py:662-664`

---

## Claim 5: Override row, `WRITE_PRIMITIVE` does not see a Python heredoc, `perl -i -pe`, `sed --in-place`, `sed 's/a;/b/' -i` or `patch`; "Older than the branch"

**Location:** `docs/reviews/override-log.md:1230`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five forms on both guards, that each really changes a file, and the row's references; does not establish how often they occur.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the cited finding and rubric numbers and the stated guard behaviour; does not establish that the remote `rsync` writes the file (not run) or that deferral is the right call." · r3: "Covers the forms named, "older than the branch", the pointers to rubric rows A1, C4 and C6, and "the header has them now"; does not establish that `rsync` really writes the file (no remote host) or that the deferrals are right."
**Legibility-target:** for-orchestrator-synthesis

All five get no opinion from main's and HEAD's guard, and all five changed `CLAUDE.md` when run. The pattern does feed the hard rules: `if not has_write: return None` comes before `HARD_FRAG` in `bash_targets`. The rubric's row A1 matches.

**Evidence:** `D/logs/probe.log`, `D/logs/more.log`, `hooks/guard-trusted-writes.py:627-634`

---

## Claim 6: Override row, "`rsync host:CLAUDE.md .` gets no opinion"

**Location:** `docs/reviews/override-log.md:1231`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's answer; does not establish the write (rsync is not installed here) or how often a colon before the name is a read.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the cited finding and rubric numbers and the stated guard behaviour; does not establish that the remote `rsync` writes the file (not run) or that deferral is the right call." · r3: "Covers the forms named, "older than the branch", the pointers to rubric rows A1, C4 and C6, and "the header has them now"; does not establish that `rsync` really writes the file (no remote host) or that the deferrals are right."
**Legibility-target:** for-orchestrator-synthesis

Both guards give no opinion. The row itself says the write is "untested".

**Evidence:** `D/logs/probe.log`

---

## Claim 7: Override row, 7145e206's header was missing two forms; "The header has them now"

**Location:** `docs/reviews/override-log.md:1232`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two forms' absence at 7145e206 and presence at HEAD; does not say the header is complete, and it no longer claims to be.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the cited finding and rubric numbers and the stated guard behaviour; does not establish that the remote `rsync` writes the file (not run) or that deferral is the right call." · r3: "Covers the forms named, "older than the branch", the pointers to rubric rows A1, C4 and C6, and "the header has them now"; does not establish that `rsync` really writes the file (no remote host) or that the deferrals are right."
**Legibility-target:** for-orchestrator-synthesis

The 7145e206 header had no `node -e` or `perl -e` form. HEAD has "a name quoted by a backtick in `node -e` or by `q(...)` in `perl -e`" (`hooks/guard-trusted-writes.py:130-131`).

**Evidence:** `hooks/guard-trusted-writes.py:126-133`

---

## Claim 8: "Task status: in-progress (built; review loop next)"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:8`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers "review loop next" only; does not judge when the line ought to become "complete".
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** r1: "Covers the words "review loop next" only; does not establish that the task is complete." · r3: "Covers the status line only; does not concern any behaviour."
**Legibility-target:** for-author

A review pass has run and its fixes are committed. 5c04ccab begins "The first review pass's fixes." The same doc also cites "found by the first review pass" at line 30.

**Evidence:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:30`, commit 5c04ccab

---

## Claim 9: Reproduction (the failing message, and "the old guard let all 17 spellings of that test through")

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted failure at the test commit and all 17 spellings one by one, for both callers.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers `bash_targets`' order, the old character set, the quoted failure text and all 17 spellings; does not establish behaviour in a live session (Claim 18)." · r3: "Covers the old prefix set, the soft/hard order, the quoted bats failure and the count of 17; does not cover the file tools."
**Legibility-target:** for-orchestrator-synthesis

At 24638503 the run gives `want '0 ask', got '0 none' (agent '') for: echo x >CLAUDE.md`. Main's guard answered `none` to all 17 for both callers.

**Evidence:** `D/logs/bats-testcommit.log`, `D/logs/probe.log`

---

## Claim 10: The enumeration ("1,191 strings each"), its table, and the longer strings

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:21-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers prefixes of up to two characters in both shells and the longer strings named; the table's last characters write the file in some strings, not in every string that ends so.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers prefixes of 0 to 2 characters after `>` and `tee `, plus the longer spellings named; does not establish completeness for longer prefixes or other write commands." · r3: "Covers the 1,191 strings, the set of last characters, "`$!` in bash only", and each hand-tried string in this machine's bash and zsh; does not cover strings of three or more characters beyond those listed, or other shells."
**Legibility-target:** for-orchestrator-synthesis

The re-run printed "1191 prefixes per shell and form" and no timeouts. The last characters that write are the table's own. `$!` appears for bash only. The `node -e` and `perl -e` forms wrote the file in both shells.

**Evidence:** `D/logs/enumerate.log`, `D/logs/spell.log`, `D/logs/probe.log`

---

## Claim 11: "What was stopped stays stopped: the change only adds alternatives to one pattern"; "An unmarked session gets no opinion"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:34-35`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern change and a replay of 58,728 commands; the "no opinion" half holds for the soft tier only, since hard rules still refuse in an unmarked session.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the pattern as a superset, the replay and the pinned clean-session cases; "no opinion" holds for the soft tier only, because hard-tier commands are denied in any session." · r3: "Covers recorded commands, the pinned cases and the code diff; does not re-verify the exact figure 58,235, because the corpus has grown."
**Legibility-target:** for-orchestrator-synthesis

The new group `(^|[\s\"'=/\\{},)]|>[|&!]*)` contains every old alternative. The replay's only change of answer was no opinion to soft.

**Evidence:** `D/logs/replay.log`, `D/logs/bats-head.log`, `hooks/guard-trusted-writes.py:662-664`

---

## Claim 12: "The hard rules, the file tools and the refusal's text do not change. [observed: the diff]"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:36`
**Type:** Invariant / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** The refusal's text carries this verdict; the hard rules and file tools are indeed unchanged in the diff.
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** r1: "Covers all three parts: the refusal's text did change, which carries the verdict; the hard rules and file-tool code are unchanged." · r3: "Covers the subagent refusal's wording against main; does not suggest the new wording is wrong (Claim 20 verifies it)."
**Legibility-target:** for-author

This was true at 7145e206. Commit 5c04ccab then edited `SUBAGENT_BASH`, which is the refusal's text:

```python
# hooks/guard-trusted-writes.py:304-305
    "in `git commit -F <file>`. Keep that file in your scratch directory, not named like an "
    "instruction file and not below a folder named .claude, skills, memories, commands or agents: there a Write can ask too. If the "
```
(excerpt ends :305; the `SUBAGENT_BASH` string continues to :308 — read)

Main has "Keep that file in your scratch directory, not below a folder named .claude, …". The accurate version: the refusal's text gains one clause.

**Evidence:** `hooks/guard-trusted-writes.py:294-308`, commit 5c04ccab

---

## Claim 13: "A backslash in the guard's header is an invalid escape in that docstring"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:45`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a backslash before a backtick in a non-raw docstring on Python 3.11.2; it is a hidden warning by default and an error only under `-W error`.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers `CLAUDE_MD`, the docstring escape and the four grep matches; does not establish "No new code path here can raise" beyond the diff being one regex, comments and text." · r3: "Covers the escape problem and the grep's hits; does not cover the lessons drawn from them."
**Legibility-target:** for-orchestrator-synthesis

`python3 -W error` gives "SyntaxError: invalid escape sequence '\`'".

**Evidence:** `D/logs/more.log`

---

## Claim 14: The failure-pattern grep (FP-185, FP-214, FP-219; FP-080 "on heredoc only")

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:44-53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stated pattern over main's library; the lessons drawn from each entry are design rationale.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers `CLAUDE_MD`, the docstring escape and the four grep matches; does not establish "No new code path here can raise" beyond the diff being one regex, comments and text." · r3: "Covers the escape problem and the grep's hits; does not cover the lessons drawn from them."
**Legibility-target:** for-orchestrator-synthesis

On main's file the pattern matches those four entries and two vocabulary lines, and no other entry (paraphrased — no quote available because the claim is about the set of grep matches).

**Evidence:** `docs/failure-patterns.md:223`, `docs/failure-patterns.md:328`, `docs/failure-patterns.md:357`, `docs/failure-patterns.md:362`

---

## Claim 15: The "Newly stopped" counts (11, 5, 5, 15, 29), and "Each holds the name in prose or in a search"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:61-71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers candidates 1 to 6 on the transcripts as of 20:47; the author's exact set of 58,204 commands cannot be rebuilt.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "Covers candidates 0 to 6 as counts of a growing corpus; does not reproduce the exact 58,204-command snapshot." · r3: "Covers the contexts of candidate 5's hits; "false stop" held in every context shown, but I read the full command for only two of them."
**Legibility-target:** for-author

Over the first 58,204 commands by time I get 11, 5, 5, 16 and 30. The one-off differences fit a slightly different set. Candidate 6 gives 30, in line with "29 or more". The imprecise part is the sentence: at least one hit is neither prose nor a search but a plain read, `git show 36f4deee^:CLAUDE.md | sed -n 10p > /tmp…`. It is still a false stop, so the conclusion holds. Precise version: "in prose, a search or a read".

**Evidence:** `D/logs/asof.log`, `D/logs/measure.log`

---

## Claim 16: The candidate table's marks and remarks, rows 0 to 6

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:59-71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers C1 to C3 and the verdict remarks for candidates 1 to 6; candidates 7 to 9, C5 and C6 are design judgement and were not verdicted.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers rows 0 to 6 against the stated success tests; does not establish rows 7 to 9, which were never built, or the judgment columns." · r3: "Covers the counts for candidates 1 to 5 and what each stops or misses; does not establish C3 for candidates 1, 4 and 5 against the existing suites (not run), or the marks for the unbuilt candidates 7 to 9."
**Legibility-target:** for-orchestrator-synthesis

- Candidate 1 stops `rg 'a|CLAUDE.md' > hits` and misses `>!` and `>\`.
- Candidate 4 stops `git show HEAD:CLAUDE.md > f`.
- Candidate 5 stops the name in backticks.
- Candidate 6 stops `MY-CLAUDE.md`.
- Main's guard suites pass (135 ok) with candidates 1, 4, 5 and 6. So row 6's C3 mark rests on the `MY-CLAUDE.md` success test alone, which is what the constraint says.

**Evidence:** `D/logs/more.log`, `D/logs/cands.log`

---

## Claim 17: Path A ("the same 5 recorded commands as 2 … five more ways"; "both would also close `$@`, and 5 the backtick forms")

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the five added characters and what 4 and 5 would close; the forecast about later replays is not checkable now.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the five commands' text, the five added characters and the two patterns' reach; does not establish the forecast about later replays." · r3: "Covers the counts for candidates 1 to 5 and what each stops or misses; does not establish C3 for candidates 1, 4 and 5 against the existing suites (not run), or the marks for the unbuilt candidates 7 to 9."
**Legibility-target:** for-orchestrator-synthesis

The five extracts all contain `` `>CLAUDE.md` `` in roadmap prose, such as "the write guard misses `>CLAUDE.md`".

**Evidence:** `D/logs/replay.log`, `D/logs/more.log`

---

## Claim 18: The table of reads that write elsewhere

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:80-90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every command in the table on both guards; other reads with the name after an added character (`a..HEAD,CLAUDE.md`) are stopped too, as the text says.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers every command in the table, for both callers; does not enumerate all newly stopped reads." · r3: "Covers all rows and the suites `guard-subagent-deny` (11 ok), `guard-trusted-writes` (127 ok) and `web-taint-mark` (17 ok); the doc does not name its three suites, so the third is my reading."
**Legibility-target:** for-orchestrator-synthesis

The before and now columns match for each row. `cat ${D}CLAUDE.md` and `grep '>CLAUDE.md'` go from none to ask (main thread) or deny (subagent).

**Evidence:** `D/logs/probe.log`

---

## Claim 19: "No existing test's expectation changed, and the guard's three suites pass"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers four suites that exercise the guard or its wiring at HEAD; the doc does not name its three, and the full test suite was not run.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers `guard-subagent-deny.bats`, `guard-trusted-writes.bats` and `link-claude-home-wiring.bats`, my reading of "three" since the doc does not name them; does not establish the full test run." · r3: "Covers all rows and the suites `guard-subagent-deny` (11 ok), `guard-trusted-writes` (127 ok) and `web-taint-mark` (17 ok); the doc does not name its three suites, so the third is my reading."
**Legibility-target:** for-orchestrator-synthesis

The test diff is 63 added lines and none removed. The two guard suites gave `1..138` with no failure. `web-taint-mark.bats` and `link-claude-home-wiring.bats` gave `1..34` with no failure.

**Evidence:** `D/logs/bats-head.log`, `D/logs/bats-other.log`

---

## Claim 20: "it stays linear; 128 KiB of `>` takes about twice as long as before, 11 ms against 5, and `&` or `|` alone about the same"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:98`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the `SOFT_FRAG` search on one repeated character, by CPU-time ratio on a busy machine; does not cover the whole hook.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "Covers ratios for `SOFT_FRAG.search` and `bash_targets` on a busy machine; does not establish absolute times." · r3: "Covers `SOFT_FRAG` alone on repeated single characters; does not cover the whole hook process. The machine was loaded, so only ratios count."
**Legibility-target:** for-author

"Linear" and "`&` or `|` about the same" hold: each doubling costs 1.85 to 2.14 times, and the new-to-old ratio for `&` and `|` is 0.92 to 1.05. For `>` I measured 2.8 to 3.1 times, and the doc's own figures (11 against 5) are 2.2. "Two to three times as long" is safer.

**Evidence:** `D/logs/tim.log`

---

## Claim 21: The bypass-families table

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:111-123`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each "Yes" and "No" and the "named in" pointers; does not establish that the families are complete.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the spelling rows, the `ln -s`, `curl -o` and script-by-path answers, and where the header or a TODO names each family; the `skills/x/SKILL.md`, `git checkout` and marker-removal rows were read, not run." · r3: "Covers the yes/no answer and "as before" for the shell-spelling and unknown-write rows; does not show the list of families is complete. The `TODO(N2)` pointer has the looseness in Claim 19c. The marker-removal and `skills/x/SKILL.md` rows were not run."
**Legibility-target:** for-author

Every covered or not-covered answer matches R1 and R6. "Which gained the first four and `sed 's/a;/b/' -i`" matches the diff. The imprecise part is "named in the header (`TODO(N2)`)" for split bare names. The header does name them, but `TODO(N2)` does not (Claim 21c).

**Evidence:** `S/probe.out` (R1), `S/probe2.out` (R6), `hooks/guard-trusted-writes.py:604-626`

---

## Claim 22: The live run

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one command, `echo x >CLAUDE.md`, from both callers on Claude Code 2.1.358 with a stub shell; the 2.1.357 run is confirmed only from the earlier `live.txt` in history.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers `echo x >CLAUDE.md` from both callers on Claude Code 2.1.358; does not cover the other 16 spellings live, or a session marked by a real fetch." · r3: "Covers this one command on Claude Code 2.1.358 with the fake API, stub shell and `acceptEdits`; does not cover other permission modes or the released image. 2.1.357 rests on the file stored at 7145e206."
**Legibility-target:** for-orchestrator-synthesis

I re-ran the script. Its output equals `results/live.txt` except for session ids and temp names. On the base guard both callers got `QPP-RAN`. On the new guard the main thread got `QPP-PROMPTED` and the subagent got the refusal.

**Evidence:** `D/logs/live-out.txt`, `D/logs/live-run.log`, `runs/guard-redirect-no-space-2026-12-23/results/live.txt:1-30`

---

## Claim 23: "Replay of 58,235 recorded commands … 5 went from no opinion to stopped … no other answer changed"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:128`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text rule's tier on transcripts as of 20:41; no replay script for this step is kept in `runs/`.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers `echo x >CLAUDE.md` from both callers on Claude Code 2.1.358; does not cover the other 16 spellings live, or a session marked by a real fetch." · r3: "Covers recorded commands, the pinned cases and the code diff; does not re-verify the exact figure 58,235, because the corpus has grown."
**Legibility-target:** for-orchestrator-synthesis

The first 58,235 commands by time give 5 changed answers. All 58,728 give the same 5, each `(None, 'soft')`.

**Evidence:** `D/logs/asof.log`, `D/logs/replay.log`

---

## Claim 24: The guides "speak of naming, or writing to, an instruction or policy file. None speaks of a space"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:129`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three guides and the README, which are the only files among the guides and README that name the guard.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the three guides, the README, the entry sources, the listed unseen forms, the one recorded edit and the quoted deferral; excludes the "38 … all" sentence (Claim 17)." · r3: "Covers the three guides and the README; does not cover other docs that mention the guard."
**Legibility-target:** for-orchestrator-synthesis

- "names an instruction file or an installed skill" (`guides/sandbox-tool-map.md:44`).
- "writes to trusted-policy files afterwards" (`guides/cc-isolated-usage.md:201`).
- "ask on soft policy paths" (`README.md:160`).

**Evidence:** `guides/sandbox-tool-map.md:44`, `guides/bare-host-hook-wiring.md:200-204`, `guides/cc-isolated-usage.md:199-208`, `README.md:160`

---

## Claim 25: The owed-entries table (sources of the wording)

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:133-142`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which entries came from drafts and which were written here; that each "was checked" is a process statement I cannot see.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the three guides, the README, the entry sources, the listed unseen forms, the one recorded edit and the quoted deferral; excludes the "38 … all" sentence (Claim 17)." · r3: "Covers that the `symptom:…ref:` text equals each named doc's draft and that the categories are in the file's vocabulary; does not re-prove the root causes in those docs."
**Legibility-target:** for-orchestrator-synthesis

FP-220, FP-221 and FP-224 equal their drafts. The docs for FP-222 and FP-223 hold no draft line, only a description (see Claims 1 to 3).

**Evidence:** `docs/failure-patterns.md:363-368`

---

## Claim 26: Five forms "can change a bare `CLAUDE.md` with no question asked, before this branch too"; "one recorded command that edited this repo's own `CLAUDE.md` so"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five forms in both shells and on both guards, and the existence of such a recorded command; does not establish that its session was marked, as the doc says.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the three guides, the README, the entry sources, the listed unseen forms, the one recorded edit and the quoted deferral; excludes the "38 … all" sentence (Claim 17)." · r3: "Covers the listed forms, the growth, the quoted trigger and the review's statements; the one recorded edit of the repo's `CLAUDE.md` is confirmed only as something the review says."
**Legibility-target:** for-orchestrator-synthesis

One recorded heredoc of 2026-12-06 in a worktree of this repo opens `p='CLAUDE.md'`, contains a write call and gets no opinion. I saw an extract, not the whole command.

**Evidence:** `D/logs/probe.log`, `D/logs/more.log`, `D/logs/asof.log`

---

## Claim 27: "the pattern's quadratic time on repeated `sed`, `python` or `dd` on one line"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:168`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers growth on 500 to 2,000 repeats of each word, on a busy machine; does not say real commands reach it.
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** r3: "Covers the listed forms, the growth, the quoted trigger and the review's statements; the one recorded edit of the repo's `CLAUDE.md` is confirmed only as something the review says."
**Legibility-target:** for-orchestrator-synthesis

Doubling the input cost 5.6 and 4.1 times (`sed`), 3.5 and 3.2 (`python`), and 2.4 and 5.3 (`dd`). Each alternative rescans the rest of the line, e.g. `\bdd\b[^\n]*\bof=`.

**Evidence:** `D/logs/replay.log`, `hooks/guard-trusted-writes.py:627-634`

---

## Claim 28: "38 recorded Python heredocs name one of these files and hold a write"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:169`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count with the security review's own pattern; "most of them ordinary edits of another file" was not counted.
**Replicate verdicts:** r1=Incorrect (compound) · r2=Mostly accurate · r3=Incorrect (compound)
**Replicate annotations:** r1: "Covers the count and what `bash_targets` would answer if a Python heredoc counted as a write; does not establish "most of them ordinary edits of another file" beyond extracts." · r3: "Covers "all would be stopped", assuming the heredoc is recognised as a write and nothing else changes; the count itself holds (the review's script now gives 39, one of them newer text from this review)."
**Legibility-target:** for-author

66 heredocs match that pattern. 39 of them get no opinion today, one more than when the review counted. So 38 is the number that name a file, hold a write *and get no opinion today*. The sentence leaves out the last part.

**Evidence:** `D/logs/h38.log`

---

## Claim 29: "and all would be stopped"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:169`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the guard would answer if a heredoc counted as a write and `SOFT_FRAG` stayed as it is; does not model a different pattern.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1: "Covers the count and what `bash_targets` would answer if a Python heredoc counted as a write; does not establish "most of them ordinary edits of another file" beyond extracts." · r3: "Covers "all would be stopped", assuming the heredoc is recognised as a write and nothing else changes; the count itself holds (the review's script now gives 39, one of them newer text from this review)."
**Legibility-target:** for-author

A write still needs a name that `SOFT_FRAG` or a hard rule takes. I made each of the 39 count as a write: 28 are then stopped and 11 still pass. In those 11 the name follows a backtick (9), `(` (1) or `:` (1), the characters this branch leaves out on purpose. The next unit is told to measure from this line, so it overstates that unit's cost. Suggested wording: "about three quarters of them would be stopped".

**Evidence:** `D/logs/h38.log`, `hooks/guard-trusted-writes.py:662-664`

---

## Claim 30: The A8 deferral reopens at "the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:170`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotation and its date; does not judge whether the trigger has fired.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the three guides, the README, the entry sources, the listed unseen forms, the one recorded edit and the quoted deferral; excludes the "38 … all" sentence (Claim 17)." · r3: "Covers the listed forms, the growth, the quoted trigger and the review's statements; the one recorded edit of the repo's `CLAUDE.md` is confirmed only as something the review says."
**Legibility-target:** for-orchestrator-synthesis

The 2026-09-21 row says "Revisit trigger: the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands."

**Evidence:** `docs/reviews/override-log.md:121`

---

## Claim 31: Header: the characters that count, and "After any other character it gets no opinion"

**Location:** `hooks/guard-trusted-writes.py:122-126`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the soft tier for a bare name in a marked session; a command that also holds a home or `.claude` reference is refused by the hard rule whatever stands before `CLAUDE.md`, and a second, matching mention also stops it.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the soft rule for bare names; does not cover commands another rule stops, for example `echo x >~CLAUDE.md`, which the hard rule denies." · r3: "Covers every printable ASCII character before the name under the soft rule; does not cover the hard rule, which takes the name after any character once a home or `.claude` reference is present."
**Legibility-target:** for-orchestrator-synthesis

The list equals the pattern `(^|[\s\"'=/\\{},)]|>[|&!]*)`. The names tried after `-`, `_`, `:`, `(`, a backtick, `|`, `@`, `*`, `?`, `#`, `%`, `+`, `^`, `]` and `;` all got no opinion.

**Evidence:** `D/logs/probe.log`, `hooks/guard-trusted-writes.py:662-664`

---

## Claim 32: Header: the spellings that "still write the file, among them: …"

**Location:** `hooks/guard-trusted-writes.py:126-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed spelling, run in bash and zsh and put to the guard; the list is open by its own words (`$!` in bash and `$D[1]` in zsh also write and are unlisted).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers each listed spelling in bash and zsh; the list says "among them", so completeness is neither claimed nor established." · r3: "Covers that each listed spelling writes the file in both shells and gets no opinion; the text says "among them", so completeness is not claimed (bash's `$!` is one it leaves out)."
**Legibility-target:** for-orchestrator-synthesis

`$1`, `$@`, `$*`, a closing backtick, `${F:-CLAUDE.md}`, `F=(CLAUDE.md)`, `node -e` with a backtick and `perl -e` with `q(...)` all wrote the file in both shells with no opinion. `*CLAUDE.md` wrote it in both shells when the file already existed.

**Evidence:** `D/logs/probe.log`, `D/logs/more.log`

---

## Claim 33: Header, "Also unseen: a name the text does not hold whole (`{CLAUDE,AGENTS}.md`, `*.md`; TODO(N2) below) and a write the guard does not know as one (TODO(A8) below)"

**Location:** `hooks/guard-trusted-writes.py:131-133`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both unseen cases and both pointers; the behaviour is right, and only the `TODO(N2)` pointer is loose.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r2: "Covers both examples and that both TODOs exist; `TODO(N2)` itself is about global policy files and does not list these two bare-name examples, so the pointer is to a related gap, not to this one." · r3: "Covers that both examples write and are unseen (true) and that the A8 pointer fits (true); the imprecision is only in what TODO(N2) holds."
**Legibility-target:** for-author

`tee {CLAUDE,AGENTS}.md` and `tee *.md` wrote the file with no opinion, and `TODO(A8)` lists the write forms. `TODO(N2)` is about something narrower: "command TEXT that writes a global policy file but carries no indicator token" (`:604`). Its split-name examples are all parts of `.claude` paths ("a globbed or quoted `.claude` name"), so it has no split bare name. Pass 1's security finding 2 noted this pointer; the header has since gained the two examples, but the TODO text has not changed.

**Evidence:** `hooks/guard-trusted-writes.py:604-618`, `S/probe.out` (R1), `S/probe2.out` (R6)

---

## Claim 34: `SUBAGENT_BASH`: a scratch file "not named like an instruction file and not below a folder named …: there a Write can ask too"

**Location:** `hooks/guard-trusted-writes.py:304-305`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Write tool on scratch paths in a marked session, for both callers; a `*.mdc` or `managed-settings.json` name also asks, which "instruction file" only loosely covers.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers Write in a marked session for both callers; "can" is needed, since `skills/x.py` gets no opinion, and the text does not mention that `managed-settings.json` also asks." · r3: "Covers Write calls to scratch paths in a marked session from a subagent; "can" is right, since not every such file asks. It does not mention `*.mdc`, which also asks."
**Legibility-target:** for-orchestrator-synthesis

A Write to `CLAUDE.md`, `claude.md`, `AGENTS.md` or `CLAUDE.local.md` in a scratch folder gets "ask", also in a subagent. `msg.txt` and `MY-CLAUDE.md` get no opinion. Below `skills/`, `.md` and extensionless files ask and `.py` does not, so "can" is right.

**Evidence:** `D/logs/probe.log`

---

## Claim 35: The forms added to `TODO(A8)`

**Location:** `hooks/guard-trusted-writes.py:622-623`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five forms and the `;`, `|`, `&` note; `perl -pi -e` and `sed -i 's/a;/b/'` are recognised, so only the spellings given are open.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the five added forms and the `|`/`&` example; does not establish that every character left out "mostly marks a mention" (`@` and `*` are left out too), which is a design judgment." · r3: "Covers the five added forms, and `;`, `|` and `&` before `-i`; the text says "only through these", so a heredoc whose body holds a `>` can still match."
**Legibility-target:** for-orchestrator-synthesis

Each form changed the file and got no opinion, `sed` with each of `;`, `|` and `&` before the `-i` included. The cause is `\bsed\b[^\n|;&]*\s-\w*i\w*\b`, which stops at those characters.

**Evidence:** `D/logs/probe.log`, `D/logs/more.log`, `hooks/guard-trusted-writes.py:627-634`

---

## Claim 36: The comment above `SOFT_FRAG`

**Location:** `hooks/guard-trusted-writes.py:657-661`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the operator forms and the `|`/`&` rule; "mostly mark a mention" is a judgement the replay counts support but do not prove.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the five added forms and the `|`/`&` example; does not establish that every character left out "mostly marks a mention" (`@` and `*` are left out too), which is a design judgment." · r3: "Covers the operator forms, the `rg` example and "characters a shell lets directly precede it … less those that mostly mark a mention"; does not claim the set is every character a shell allows."
**Legibility-target:** for-orchestrator-synthesis

`rg 'a|CLAUDE.md' > hits` passes the shipped pattern and is stopped by `[>|&]`. `>|`, `>&` and `>!` are taken.

**Evidence:** `D/logs/more.log`, `D/logs/probe.log`

---

## Claim 37: Docstrings of `enumerate.py.txt` and `measure.py.txt`

**Location:** `runs/guard-redirect-no-space-2026-12-23/enumerate.py.txt:1-4`, `runs/guard-redirect-no-space-2026-12-23/measure.py.txt:1-5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers purpose, usage and read-only behaviour as run; `measure.py` must be given main's guard to reproduce the table, which its usage line does not say.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers usage lines and stated behaviour of all four scripts; `measure.py`'s `--show` option was read, not run, and it counts "newly stops" only when given the old guard." · r3: "Covers what each script says it does and its usage line; `measure.py` was read and its patterns re-run in my own probe, not run itself. The live script's OUT_FILE should be an absolute path, because it is resolved after a `cd`; its comment does not say so."
**Legibility-target:** for-orchestrator-synthesis

Both ran as documented. `--show` printed short extracts.

**Evidence:** `D/logs/enumerate.log`, `D/logs/measure.log`

---

## Claim 38: Header of `run-live.sh.txt`

**Location:** `runs/guard-redirect-no-space-2026-12-23/run-live.sh.txt:2-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the usage, `QPP_MODE`, and "Claude Code itself lets the write through, so any stop is the guard's" in `acceptEdits` mode; `live.txt` does not record the mode it was run in.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers usage lines and stated behaviour of all four scripts; `measure.py`'s `--show` option was read, not run, and it counts "newly stops" only when given the old guard." · r3: "Covers what each script says it does and its usage line; `measure.py` was read and its patterns re-run in my own probe, not run itself. The live script's OUT_FILE should be an absolute path, because it is resolved after a `cd`; its comment does not say so."
**Legibility-target:** for-orchestrator-synthesis

Copied out without its suffix and run as described, it finished with exit 0. On the base guard the command reached the shell with no prompt.

**Evidence:** `D/logs/live-run.log`, `D/logs/live-out.txt`

---

## Claim 39: `spell.sh.txt`: "which spellings write TARGET.md, per shell"

**Location:** `runs/guard-redirect-no-space-2026-12-23/spell.sh.txt:2`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 23 lines; one line's result carries no information.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "Covers usage lines and stated behaviour of all four scripts; `measure.py`'s `--show` option was read, not run, and it counts "newly stops" only when given the old guard." · r3: "Covers what each script says it does and its usage line; `measure.py` was read and its patterns re-run in my own probe, not run itself. The live script's OUT_FILE should be an absolute path, because it is resolved after a `cd`; its comment does not say so."
**Legibility-target:** for-author

It holds for every line but the last. That line is `touch TARGET.md; echo x >*NAME`, and the script tests only `[ -e TARGET.md ]`, so it prints "yes" whether or not the glob writes. The conclusion is still true: my separate check compared contents, and the glob replaced them in both shells.

**Evidence:** `runs/guard-redirect-no-space-2026-12-23/spell.sh.txt:11-12`, `runs/guard-redirect-no-space-2026-12-23/spell.sh.txt:37`, `D/logs/more.log`

---

## Claim 40: "Each wrote the file in bash and zsh, but `>&|`, `>!` and `>>&!` only in zsh"

**Location:** `test/hooks/guard-subagent-deny.bats:110-111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 17 spellings with the real file names, on this machine's bash and zsh.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers all 17 spellings with the installed shells and no startup files; does not establish other shells or versions." · r3: "Covers all 17 spellings in both shells and the three tests on both guards; the second test passes on main too, as it should, because it pins what must keep passing."
**Legibility-target:** for-orchestrator-synthesis

14 wrote in both shells. The three named wrote in zsh only.

**Evidence:** `D/logs/probe.log`

---

## Claim 41: The three new test names, the "cannot tell these from writes" comment, and that the tests fail on main's guard

**Location:** `test/hooks/guard-subagent-deny.bats:110-171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three tests on both guards; the middle one passes on main too, as a pin of what must keep passing, and a loop stops at its first failure, so the 17 were also checked one by one.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers titles, comments and results on both guards; the middle test passes on main too, so it pins what must keep passing and does not detect the fix." · r3: "Covers all 17 spellings in both shells and the three tests on both guards; the second test passes on main too, as it should, because it pins what must keep passing."
**Legibility-target:** for-orchestrator-synthesis

With main's guard, tests 3 and 5 are `not ok` and test 4 is `ok`. At HEAD all three pass.

**Evidence:** `D/logs/bats-main-guard.log`, `D/logs/bats-head.log`

---

## Claim 42: Commit 24638503's message

**Location:** commit 24638503
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "Failing first", the 17 spellings for both callers, and what the other two cases pin.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers blobs, counts, sizes and described changes; excludes 7145e206's "The header names the spellings still open" (settled, Won't-Fix) and does not establish which drift check a962abd8 means." · r3: "Covers the statements below; "each was checked against its research doc" is a statement about process that I can only support by the entries agreeing."
**Legibility-target:** for-orchestrator-synthesis

The commit's own tree fails tests 3 and 5 (see Claims 9 and 40).

**Evidence:** `D/logs/bats-testcommit.log`

---

## Claim 43: Commit 7145e206's message and trailer

**Location:** commit 7145e206
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The sentence "The header names the spellings still open" carries this verdict; the characters, the replay figure, the omitted characters and the trailer's blob hold.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "Covers blobs, counts, sizes and described changes; excludes 7145e206's "The header names the spellings still open" (settled, Won't-Fix) and does not establish which drift check a962abd8 means." · r3: "Covers the header at that commit only; HEAD's header has the missing forms."
**Legibility-target:** for-orchestrator-synthesis

The header then lacked the inline `node` and `perl` forms. This is already settled as Won't-Fix (`docs/reviews/override-log.md:1232`), so it needs no action. The guard's blob at that commit is `f3e1a88d…`, as the trailer says, and the base is 025837a9. The `live.txt` committed in be3cc29e named that blob and Claude Code 2.1.357.

**Evidence:** `D/logs/replay.log`, `D/logs/probe.log`, commit 7145e206, commit be3cc29e

---

## Claim 44: Commit be3cc29e's message

**Location:** commit be3cc29e
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the six entries and that five are owed by earlier builds that could not edit the library; "each was checked" is a process statement.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers blobs, counts, sizes and described changes; excludes 7145e206's "The header names the spellings still open" (settled, Won't-Fix) and does not establish which drift check a962abd8 means." · r3: "Covers the statements below; "each was checked against its research doc" is a statement about process that I can only support by the entries agreeing."
**Legibility-target:** for-orchestrator-synthesis

Four of the five docs say in their own words that the library was off limits. One example is "docs/failure-patterns.md is out of this brief's scope" (`docs/working/research-2026-12-22-killed-resume-test-race.md:54`). The clock-step doc says the entry is "owed under another roadmap item" (`docs/working/research-2026-12-23-clock-step-tests.md:129`).

**Evidence:** `docs/failure-patterns.md:363-368`

---

## Claim 45: Commit 5c04ccab's message and trailer ("No decision of the guard changes"; "five ordinary edits"; "Size: 88 code lines"; blob 37b1d1ee)

**Location:** commit 5c04ccab
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff from 7145e206, the size as hook plus test lines, and the trailer; the size leaves out the `runs/` scripts.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers blobs, counts, sizes and described changes; excludes 7145e206's "The header names the spellings still open" (settled, Won't-Fix) and does not establish which drift check a962abd8 means." · r3: "Covers the blobs, the base, the versions and "same outcome as at 7145e206"; the 2.1.357 run itself was not repeated."
**Legibility-target:** for-orchestrator-synthesis

Between the two commits only comments, the docstring and the refusal's text differ in the hook. The size is 22 added and 3 removed in the hook plus 63 in the test, 88 in all. The guard's blob at the commit, and at HEAD, is `37b1d1ee…`, and `live.txt` names the same blob. The "deferred to this hook's next edit" note matches `docs/reviews/override-log.md:1226`.

**Evidence:** `D/logs/live-out.txt`, `runs/guard-redirect-no-space-2026-12-23/results/live.txt:1-3`, `docs/reviews/override-log.md:1226`

---

## Claim 46: Commit a962abd8, "two table rows the drift check found stale"

**Location:** commit a962abd8
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that exactly two table rows changed and that both were out of step with the header and `TODO(A8)`; the drift check's own output was not seen, and it missed Claim 12.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers blobs, counts, sizes and described changes; excludes 7145e206's "The header names the spellings still open" (settled, Won't-Fix) and does not establish which drift check a962abd8 means." · r3: "Covers the statements below; "each was checked against its research doc" is a statement about process that I can only support by the entries agreeing."
**Legibility-target:** for-orchestrator-synthesis

The commit edits the "An expansion ending in another character" and "A write the guard does not know as one" rows and nothing else. The first said `$!` was "named in the header", which the header had stopped doing.

**Evidence:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:117`, `docs/working/research-2026-12-23-guard-redirect-no-space.md:120`

---

## Claims Requiring Attention

### Incorrect
- **Claim 29** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:169`): "and all would be stopped"

### Stale
- **Claim 8** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:8`): "Task status: in-progress (built; review loop next)"
- **Claim 12** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:36`): "The hard rules, the file tools and the refusal's text do not change. [observed: the diff]"

### Mostly Accurate
- **Claim 15** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:61-71`): The "Newly stopped" counts (11, 5, 5, 15, 29), and "Each holds the name in prose or in a search"
- **Claim 20** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:98`): "it stays linear; 128 KiB of `>` takes about twice as long as before, 11 ms against 5, and `&` or `|` alone about the same"
- **Claim 21** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:111-123`): The bypass-families table
- **Claim 28** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:169`): "38 recorded Python heredocs name one of these files and hold a write"
- **Claim 33** (`hooks/guard-trusted-writes.py:131-133`): Header, "Also unseen: a name the text does not hold whole (`{CLAUDE,AGENTS}.md`, `*.md`; TODO(N2) below) and a write the guard does not know as one (TODO(A8) below)"
- **Claim 39** (`runs/guard-redirect-no-space-2026-12-23/spell.sh.txt:2`): `spell.sh.txt`: "which spellings write TARGET.md, per shell"
- **Claim 43** (commit 7145e206): Commit 7145e206's message and trailer

### Unverifiable
- None.

## Escalations

- r1, to the orchestrator: whether the loose `TODO(N2)` pointer (`hooks/guard-trusted-writes.py:131-133`) is worth another hook edit and live run.
- r1, r2 and r3, to the orchestrator: correct "all would be stopped" (`docs/working/research-2026-12-23-guard-redirect-no-space.md:169`), since the next unit is told to plan from it.

## Verdict stability

- Clusters: 46
- All reporting replicates agreed: 40
- Disagreed: 6
- Claim 15: r1=Verified · r2=Mostly accurate · r3=Mostly accurate
- Claim 21: r1=Mostly accurate · r2=Verified · r3=Verified
- Claim 28: r1=Incorrect (compound) · r2=Mostly accurate · r3=Incorrect (compound)
- Claim 33: r1=Mostly accurate · r2=Verified · r3=Mostly accurate
- Claim 39: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 43: r1=Verified · r2=Mostly accurate · r3=Mostly accurate
- Agreement rate: 87%
