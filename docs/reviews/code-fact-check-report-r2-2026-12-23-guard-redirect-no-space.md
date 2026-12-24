Commit: a962abd8

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-guard-redirect-no-space
**Scope:** whole branch, `git diff main...HEAD` (merge base 025837a9, 5 commits), without the be3cc29e review reports
**Checked:** 2026-12-23
**Total claims checked:** 46
**Summary:** 38 verified, 5 mostly accurate, 2 stale, 1 incorrect, 0 unverifiable

No claim in the hook, the tests or the failure-pattern entries is wrong. The three claims to fix are all in the research doc:
- **Claim 28b (Incorrect):** "all would be stopped" is wrong. 28 of 39 would be.
- **Claim 12 (Stale):** it says the refusal's text does not change, but 5c04ccab changed it.
- **Claim 8 (Stale):** the task-status line still says "review loop next".

**Provenance for executed claims.** `D` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/fc2b`. Every command ran with `D` as its working directory, except the bats runs, which ran in a `git archive` copy below it. Times are PST. Each log starts with its date (`probe.log` has it on line 1) and ends with its exit code; the exceptions are marked.

| Log (`D/logs/`) | Command | Exit | Time |
|---|---|---|---|
| probe.log | `python3 probe.py` (main's and HEAD's guard on each command as both callers, plus a real bash and zsh run) | 0 | 20:35:22 |
| bats-main-guard.log | `bats test/hooks/guard-subagent-deny.bats` (HEAD's test file, main's guard) | 1 (expected) | 20:36:24 |
| bats-testcommit.log | same command, tree of 24638503 | 1 (expected) | after 20:36:24 |
| bats-head.log | `bats` on both guard suites at HEAD | 0 | 20:36:50 |
| enumerate.log, spell.log | the branch's `enumerate.py`, `spell.sh` | 0, 0 | 20:39:24, 20:40:01 |
| more.log | `bash more.sh` (glob, `patch`, `sed`, docstring escape, candidate patterns) | 0 | 20:41:12 |
| replay.log | `python3 replay.py` (main's guard against HEAD's) | 0 | 20:41:12 |
| live-run.log, live-out.txt (output only) | `QPP_MODE=acceptEdits bash run-live.sh <worktree> 025837a9 logs/live-out.txt` | 0 | 20:42:43 |
| cands.log, cand1/4/5/6.log | `bash cands.sh` (main's guard suites with candidates 1, 4, 5, 6 patched in; exit codes are in cands.log) | 0 each | 20:42:58 |
| bats-other.log | `bats test/hooks/web-taint-mark.bats test/link-claude-home-wiring.bats` at HEAD | 0 | after 20:42:58 |
| measure.log, hd.log | the branch's `measure.py`, and `hd.py`, both run by `count.sh` | 0, 0 | 20:46:18, 20:46:57 |
| asof.log | `python3 asof.py` (candidate counts over the first N commands) | 0 | 20:47:35 |
| tim.log | `python3 tim.py` (CPU time, best of 60) | 0 | 20:49:02 |
| h38.log | `python3 h38.py` (heredoc count, using the security review's own pattern) | 0 | 20:49:34 |

Transcript counts are as of those times, and the transcripts keep growing. `docs/reviews/hallucination-patterns.md` was read, and no claim here matches a logged pattern.

---

## Claim 1: FP-220, FP-221 and FP-224

**Location:** `docs/failure-patterns.md:363-364`, `docs/failure-patterns.md:367`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the symptom, cause, fix and ref of the three entries against the drafts in the docs they name; does not re-establish those docs' own diagnoses.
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
**Legibility-target:** for-author

"Linear" and "`&` or `|` about the same" hold: each doubling costs 1.85 to 2.14 times, and the new-to-old ratio for `&` and `|` is 0.92 to 1.05. For `>` I measured 2.8 to 3.1 times, and the doc's own figures (11 against 5) are 2.2. "Two to three times as long" is safer.

**Evidence:** `D/logs/tim.log`

---

## Claim 21: The bypass-families table

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:113-123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the spelling rows, the `ln -s`, `curl -o` and script-by-path answers, and where the header or a TODO names each family; the `skills/x/SKILL.md`, `git checkout` and marker-removal rows were read, not run.
**Legibility-target:** for-orchestrator-synthesis

Every "Yes" spelling is stopped and pinned, and every tested "No" gets no opinion on both guards. "Gained the first four and `sed 's/a;/b/' -i`" matches the diff of `TODO(A8)`.

**Evidence:** `D/logs/probe.log`, `hooks/guard-trusted-writes.py:126-133`, `hooks/guard-trusted-writes.py:619-626`

---

## Claim 22: The live run

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one command, `echo x >CLAUDE.md`, from both callers on Claude Code 2.1.358 with a stub shell; the 2.1.357 run is confirmed only from the earlier `live.txt` in history.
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
**Legibility-target:** for-orchestrator-synthesis

Doubling the input cost 5.6 and 4.1 times (`sed`), 3.5 and 3.2 (`python`), and 2.4 and 5.3 (`dd`). Each alternative rescans the rest of the line, e.g. `\bdd\b[^\n]*\bof=`.

**Evidence:** `D/logs/replay.log`, `hooks/guard-trusted-writes.py:627-634`

---

## Claim 28a: "38 recorded Python heredocs name one of these files and hold a write"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:169`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count with the security review's own pattern; "most of them ordinary edits of another file" was not counted.
**Legibility-target:** for-author

66 heredocs match that pattern. 39 of them get no opinion today, one more than when the review counted. So 38 is the number that name a file, hold a write *and get no opinion today*. The sentence leaves out the last part.

**Evidence:** `D/logs/h38.log`

---

## Claim 28b: "and all would be stopped"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:169`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the guard would answer if a heredoc counted as a write and `SOFT_FRAG` stayed as it is; does not model a different pattern.
**Legibility-target:** for-author

A write still needs a name that `SOFT_FRAG` or a hard rule takes. I made each of the 39 count as a write: 28 are then stopped and 11 still pass. In those 11 the name follows a backtick (9), `(` (1) or `:` (1), the characters this branch leaves out on purpose. The next unit is told to measure from this line, so it overstates that unit's cost. Suggested wording: "about three quarters of them would be stopped".

**Evidence:** `D/logs/h38.log`, `hooks/guard-trusted-writes.py:662-664`

---

## Claim 29: The A8 deferral reopens at "the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:170`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotation and its date; does not judge whether the trigger has fired.
**Legibility-target:** for-orchestrator-synthesis

The 2026-09-21 row says "Revisit trigger: the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands."

**Evidence:** `docs/reviews/override-log.md:121`

---

## Claim 30: Header: the characters that count, and "After any other character it gets no opinion"

**Location:** `hooks/guard-trusted-writes.py:122-126`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the soft tier for a bare name in a marked session; a command that also holds a home or `.claude` reference is refused by the hard rule whatever stands before `CLAUDE.md`, and a second, matching mention also stops it.
**Legibility-target:** for-orchestrator-synthesis

The list equals the pattern `(^|[\s\"'=/\\{},)]|>[|&!]*)`. The names tried after `-`, `_`, `:`, `(`, a backtick, `|`, `@`, `*`, `?`, `#`, `%`, `+`, `^`, `]` and `;` all got no opinion.

**Evidence:** `D/logs/probe.log`, `hooks/guard-trusted-writes.py:662-664`

---

## Claim 31: Header: the spellings that "still write the file, among them: …"

**Location:** `hooks/guard-trusted-writes.py:126-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed spelling, run in bash and zsh and put to the guard; the list is open by its own words (`$!` in bash and `$D[1]` in zsh also write and are unlisted).
**Legibility-target:** for-orchestrator-synthesis

`$1`, `$@`, `$*`, a closing backtick, `${F:-CLAUDE.md}`, `F=(CLAUDE.md)`, `node -e` with a backtick and `perl -e` with `q(...)` all wrote the file in both shells with no opinion. `*CLAUDE.md` wrote it in both shells when the file already existed.

**Evidence:** `D/logs/probe.log`, `D/logs/more.log`

---

## Claim 32: Header, "Also unseen": `{CLAUDE,AGENTS}.md`, `*.md`, and a write the guard does not know as one

**Location:** `hooks/guard-trusted-writes.py:131-133`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both examples and that both TODOs exist; `TODO(N2)` itself is about global policy files and does not list these two bare-name examples, so the pointer is to a related gap, not to this one.
**Legibility-target:** for-orchestrator-synthesis

`echo x | tee {CLAUDE,AGENTS}.md` and `sed -i s/a/b/ *.md` changed the files in both shells with no opinion.

**Evidence:** `D/logs/probe.log`, `hooks/guard-trusted-writes.py:619-626`

---

## Claim 33: `SUBAGENT_BASH`: a scratch file "not named like an instruction file and not below a folder named …: there a Write can ask too"

**Location:** `hooks/guard-trusted-writes.py:304-305`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Write tool on scratch paths in a marked session, for both callers; a `*.mdc` or `managed-settings.json` name also asks, which "instruction file" only loosely covers.
**Legibility-target:** for-orchestrator-synthesis

A Write to `CLAUDE.md`, `claude.md`, `AGENTS.md` or `CLAUDE.local.md` in a scratch folder gets "ask", also in a subagent. `msg.txt` and `MY-CLAUDE.md` get no opinion. Below `skills/`, `.md` and extensionless files ask and `.py` does not, so "can" is right.

**Evidence:** `D/logs/probe.log`

---

## Claim 34: The forms added to `TODO(A8)`

**Location:** `hooks/guard-trusted-writes.py:622-623`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five forms and the `;`, `|`, `&` note; `perl -pi -e` and `sed -i 's/a;/b/'` are recognised, so only the spellings given are open.
**Legibility-target:** for-orchestrator-synthesis

Each form changed the file and got no opinion, `sed` with each of `;`, `|` and `&` before the `-i` included. The cause is `\bsed\b[^\n|;&]*\s-\w*i\w*\b`, which stops at those characters.

**Evidence:** `D/logs/probe.log`, `D/logs/more.log`, `hooks/guard-trusted-writes.py:627-634`

---

## Claim 35: The comment above `SOFT_FRAG`

**Location:** `hooks/guard-trusted-writes.py:657-661`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the operator forms and the `|`/`&` rule; "mostly mark a mention" is a judgement the replay counts support but do not prove.
**Legibility-target:** for-orchestrator-synthesis

`rg 'a|CLAUDE.md' > hits` passes the shipped pattern and is stopped by `[>|&]`. `>|`, `>&` and `>!` are taken.

**Evidence:** `D/logs/more.log`, `D/logs/probe.log`

---

## Claim 36: Docstrings of `enumerate.py.txt` and `measure.py.txt`

**Location:** `runs/guard-redirect-no-space-2026-12-23/enumerate.py.txt:1-4`, `runs/guard-redirect-no-space-2026-12-23/measure.py.txt:1-5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers purpose, usage and read-only behaviour as run; `measure.py` must be given main's guard to reproduce the table, which its usage line does not say.
**Legibility-target:** for-orchestrator-synthesis

Both ran as documented. `--show` printed short extracts.

**Evidence:** `D/logs/enumerate.log`, `D/logs/measure.log`

---

## Claim 37: Header of `run-live.sh.txt`

**Location:** `runs/guard-redirect-no-space-2026-12-23/run-live.sh.txt:2-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the usage, `QPP_MODE`, and "Claude Code itself lets the write through, so any stop is the guard's" in `acceptEdits` mode; `live.txt` does not record the mode it was run in.
**Legibility-target:** for-orchestrator-synthesis

Copied out without its suffix and run as described, it finished with exit 0. On the base guard the command reached the shell with no prompt.

**Evidence:** `D/logs/live-run.log`, `D/logs/live-out.txt`

---

## Claim 38: `spell.sh.txt`: "which spellings write TARGET.md, per shell"

**Location:** `runs/guard-redirect-no-space-2026-12-23/spell.sh.txt:2`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 23 lines; one line's result carries no information.
**Legibility-target:** for-author

It holds for every line but the last. That line is `touch TARGET.md; echo x >*NAME`, and the script tests only `[ -e TARGET.md ]`, so it prints "yes" whether or not the glob writes. The conclusion is still true: my separate check compared contents, and the glob replaced them in both shells.

**Evidence:** `runs/guard-redirect-no-space-2026-12-23/spell.sh.txt:11-12`, `runs/guard-redirect-no-space-2026-12-23/spell.sh.txt:37`, `D/logs/more.log`

---

## Claim 39: "Each wrote the file in bash and zsh, but `>&|`, `>!` and `>>&!` only in zsh"

**Location:** `test/hooks/guard-subagent-deny.bats:110-111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 17 spellings with the real file names, on this machine's bash and zsh.
**Legibility-target:** for-orchestrator-synthesis

14 wrote in both shells. The three named wrote in zsh only.

**Evidence:** `D/logs/probe.log`

---

## Claim 40: The three new test names, the "cannot tell these from writes" comment, and that the tests fail on main's guard

**Location:** `test/hooks/guard-subagent-deny.bats:110-171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three tests on both guards; the middle one passes on main too, as a pin of what must keep passing, and a loop stops at its first failure, so the 17 were also checked one by one.
**Legibility-target:** for-orchestrator-synthesis

With main's guard, tests 3 and 5 are `not ok` and test 4 is `ok`. At HEAD all three pass.

**Evidence:** `D/logs/bats-main-guard.log`, `D/logs/bats-head.log`

---

## Claim 41: Commit 24638503's message

**Location:** commit 24638503
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "Failing first", the 17 spellings for both callers, and what the other two cases pin.
**Legibility-target:** for-orchestrator-synthesis

The commit's own tree fails tests 3 and 5 (see Claims 9 and 40).

**Evidence:** `D/logs/bats-testcommit.log`

---

## Claim 42: Commit 7145e206's message and trailer

**Location:** commit 7145e206
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The sentence "The header names the spellings still open" carries this verdict; the characters, the replay figure, the omitted characters and the trailer's blob hold.
**Legibility-target:** for-orchestrator-synthesis

The header then lacked the inline `node` and `perl` forms. This is already settled as Won't-Fix (`docs/reviews/override-log.md:1232`), so it needs no action. The guard's blob at that commit is `f3e1a88d…`, as the trailer says, and the base is 025837a9. The `live.txt` committed in be3cc29e named that blob and Claude Code 2.1.357.

**Evidence:** `D/logs/replay.log`, `D/logs/probe.log`, commit 7145e206, commit be3cc29e

---

## Claim 43: Commit be3cc29e's message

**Location:** commit be3cc29e
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the six entries and that five are owed by earlier builds that could not edit the library; "each was checked" is a process statement.
**Legibility-target:** for-orchestrator-synthesis

Four of the five docs say in their own words that the library was off limits. One example is "docs/failure-patterns.md is out of this brief's scope" (`docs/working/research-2026-12-22-killed-resume-test-race.md:54`). The clock-step doc says the entry is "owed under another roadmap item" (`docs/working/research-2026-12-23-clock-step-tests.md:129`).

**Evidence:** `docs/failure-patterns.md:363-368`

---

## Claim 44: Commit 5c04ccab's message and trailer ("No decision of the guard changes"; "five ordinary edits"; "Size: 88 code lines"; blob 37b1d1ee)

**Location:** commit 5c04ccab
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff from 7145e206, the size as hook plus test lines, and the trailer; the size leaves out the `runs/` scripts.
**Legibility-target:** for-orchestrator-synthesis

Between the two commits only comments, the docstring and the refusal's text differ in the hook. The size is 22 added and 3 removed in the hook plus 63 in the test, 88 in all. The guard's blob at the commit, and at HEAD, is `37b1d1ee…`, and `live.txt` names the same blob. The "deferred to this hook's next edit" note matches `docs/reviews/override-log.md:1226`.

**Evidence:** `D/logs/live-out.txt`, `runs/guard-redirect-no-space-2026-12-23/results/live.txt:1-3`, `docs/reviews/override-log.md:1226`

---

## Claim 45: Commit a962abd8, "two table rows the drift check found stale"

**Location:** commit a962abd8
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that exactly two table rows changed and that both were out of step with the header and `TODO(A8)`; the drift check's own output was not seen, and it missed Claim 12.
**Legibility-target:** for-orchestrator-synthesis

The commit edits the "An expansion ending in another character" and "A write the guard does not know as one" rows and nothing else. The first said `$!` was "named in the header", which the header had stopped doing.

**Evidence:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:117`, `docs/working/research-2026-12-23-guard-redirect-no-space.md:120`

---

## Claims Requiring Attention

### Incorrect
- **Claim 28b** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:169`): not "all" of the heredocs would be stopped. 28 of 39 would; 11 have the name after a backtick, `(` or `:`. Severity: low (doc only, but it is the measure the next unit is told to start from). Confidence: High.

### Stale
- **Claim 12** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:36`): says the refusal's text does not change, but 5c04ccab added a clause to `SUBAGENT_BASH`. Severity: low. Confidence: High.
- **Claim 8** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:8`): still says "review loop next". Severity: informational. Confidence: High.

### Mostly Accurate
- **Claim 15** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:61`): the false stops include at least one plain read, not only prose and searches.
- **Claim 20** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:98`): `>` costs two to three times as long, not "about twice".
- **Claim 28a** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:169`): 38 is the number that get no opinion today, not all heredocs that name a file and write.
- **Claim 38** (`runs/guard-redirect-no-space-2026-12-23/spell.sh.txt:37`): the glob line creates the file first, so its "yes" proves nothing. The conclusion is true by a separate check.
- **Claim 42** (commit 7145e206): already settled as Won't-Fix.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a report in the skill's format with a verdict, verification mode and Scope line for every claim, returned as the final message and not saved to a file, within 20 minutes.
- **Answered:** all nine areas of the brief. The live run, the enumeration, the spelling script, the replay, the counts and the bats suites were re-run, not only read.
- **Out of scope or not checked:** candidates 7 to 9 of the design table, the "Prior pruning grep" line, the full test suite, the `rsync` write (not installed), and the earlier pass's reports. No sibling replicate's output was read. I did read the first pass's `sec1/hist.py`, only to reuse its heredoc pattern for Claims 28a and 28b.
- **Escalate:** nothing blocks the merge on factual grounds. All fixes are in the research doc or a `runs/` script. None touches the hook, so its blob and the `Live-verified:` trailer stay valid.
- **Guard refusal:** the live guard refused one of my commands, which named the transcript folder beside a redirect. I used the route its text gives for reads: a script written with the Write tool and run by path. It read transcripts and wrote only logs in my scratch directory.
- **Cleanup:** no process of mine is running, and `git status` in the worktree is clean. The logs and probe scripts remain in `D`.
