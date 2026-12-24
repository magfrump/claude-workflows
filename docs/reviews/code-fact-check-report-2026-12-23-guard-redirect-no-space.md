Commit: be3cc29e

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-guard-redirect-no-space (branch fix/guard-redirect-no-space)
**Scope:** `git diff main...HEAD` (3 commits, 9 files), the commit messages, and the guides, docs and tests they cite
**Checked:** 2026-12-23
**Total claims checked:** 29
**Summary:** 20 verified, 6 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

The guard behaves as the branch says. Both Incorrect verdicts are single sentences in the research doc, and neither affects behaviour. The one worth fixing in the guard file itself is Claim 9: its list of open spellings is incomplete. No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and nothing found here belongs in that log.

**Execution log.** `$D` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/fc1`. This is a scratch folder, so copy anything you want to keep. Times are -08:00.

| ID | Command (cwd `$D` unless noted) | Exit | Time | Output |
|---|---|---|---|---|
| E1 | `timeout 500 python3 -I <runs dir>/enumerate.py.txt` | 0 | 20:02 | `$D/enum.out` |
| E2 | `timeout 100 bash <runs dir>/spell.sh.txt` | 0 | after E1 | `$D/spell.out` |
| E3 | `timeout 500 bats` on guard-trusted-writes, guard-subagent-deny, web-taint-mark, hermetic-git (cwd `$D/head`, an archive of HEAD) | 0 | 20:04 | `$D/head.tap` (163 of 163 ok) |
| E4 | `timeout 300 bats test/hooks/new-cases.bats` (cwd `$D/base`: HEAD's guard-subagent-deny.bats against the 025837a9 guard) | 1, expected | 20:07 | `$D/oldguard.tap` |
| E5 | The same four suites at 025837a9, with a wrapper logging each hook input to the new guard (cwd `$D/base`) | 1 | done by 20:10 | `$D/baselog.tap`, `$D/log.jsonl` |
| E6 | `timeout 1500 python3 -I -u probe.py 2026-12-24T04:01:01Z` (old and new guard side by side, all candidates, transcript replay; prints counts only for transcripts) | 0 | 20:14 to 20:20 | `$D/probe.out` |
| E7 | `TMPDIR=$D/lt QPP_MODE=acceptEdits timeout 300 bash <runs dir>/run-live.sh.txt <worktree> 025837a9 $D/live2.txt` | 0 | 20:07 | `$D/live2.txt` |
| E8 | `timeout 150 bash extra.sh` (more spellings in both shells, plus CPU timing) | 0 | 20:17 | `$D/extra.out` |

- **E5's one failure** is "an uncaught error denies and names it, even before main() runs" (159 of 160 ok). I attribute it to my wrapper, which renames the guard file; I did not trace it. The same suites pass without the wrapper in E3.
- **An earlier E6 attempt** was cut off by its time limit and gave no output. It was rerun in full.

---

## Claim 1: FP-220, FP-221 and FP-224 (symptom, cause, fix, ref)

**Location:** `docs/failure-patterns.md:363-364`, `docs/failure-patterns.md:367`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the match to each doc's draft and findings, and the category lists; does not re-establish the earlier bugs.
**Legibility-target:** for-orchestrator-synthesis

All three are word for word the drafts in their research docs, for example `cause:race-condition fix:remove-the-path` at `docs/working/research-2026-12-22-killed-resume-test-race.md:56`. The bodies agree:
- FP-220: the exit trap's race with the output reader is hypothesis H2, marked "confirmed".
- FP-221: "The 10 s limit measured mostly how long the run waited for a CPU".
- FP-224: "a process that hid its working directory from everyone".

**Evidence:** `docs/working/research-2026-12-22-killed-resume-test-race.md:56`, `docs/working/research-2026-12-22-scrub-test-load-flake.md:174`, `docs/working/research-2026-12-23-installer-test-hidden-process.md:169`

---

## Claim 2: FP-222 (a time taken from now, and the clock steps back)

**Location:** `docs/failure-patterns.md:365`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers symptom, ref and category membership; does not establish that `fix-boundary` is the best-fitting word.
**Legibility-target:** for-author

Section 2 of the doc gives the cause: "The test took ENDTIME as now, then started `build-loop.sh`, which refuses an ENDTIME later than its own now". "2 s" is the doc's own headline and stub value; the measured step was "1.7 s back". The fix was to use "30 seconds ago". The library defines `fix-boundary` as "adjust loop/index/range condition", so the fit is loose but defensible.

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md` (section 2 and "For the dev cycle" item 2), `docs/failure-patterns.md` ("Fix vocabulary")

---

## Claim 3: FP-223 (`git add -A` misses a same-size edit)

**Location:** `docs/failure-patterns.md:366`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the doc; does not re-run git's behaviour.
**Legibility-target:** for-orchestrator-synthesis

The doc says "`git add -A` skips a file whose size, inode and times match the index, and this git compares times in whole seconds", and "a commit is empty and the test then sees the old content". Its shared fix makes `commit_all` re-read every tracked file, which fits `invalidate-cache`.

**Evidence:** `docs/working/research-2026-12-23-clock-step-tests.md` (section 3 and "For the dev cycle" item 2)

---

## Claim 4: FP-225, and the grammar, numbering and vocabulary of all six entries

**Location:** `docs/failure-patterns.md:363-368`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers format, sequence, vocabulary and FP-225's cause; does not establish that no unpushed or unlisted work will claim the same numbers.
**Legibility-target:** for-automated-gate

- Each entry follows the schema, with hyphenated values.
- Every cause and fix word is already in the file's lists.
- FP-225's `incomplete-regex` is defined as "a pattern omits a valid input case", which is this bug.
- main ends at FP-219, and no other local branch adds FP-220 (paraphrased — no quote available because this is an absence result from `git log --all -S`).

**Evidence:** `docs/failure-patterns.md:363-368`

---

## Claim 5: "`SOFT_FRAG` took a bare [name] only at the start of the command or after whitespace, a quote, `=` or `/`", and the hard rules "do not use `SOFT_FRAG`"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:12-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old pattern and `bash_targets`; does not cover the file-tool path.
**Legibility-target:** for-orchestrator-synthesis

The diff removes `(^|[\s\"'=/])(AGENTS|CLAUDE|CLAUDE\.local)\.md`. In `bash_targets`, all three `return "hard"` branches come before `if SOFT_FRAG.search(cmd):` (`hooks/guard-trusted-writes.py:665-675`), which is the pattern's only use.

**Evidence:** `hooks/guard-trusted-writes.py:657-676`

---

## Claim 6: The reproduction, and "the old guard let all 17 spellings of that test through"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:17`; commit 24638503
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 17 listed spellings for both callers; does not cover other spellings.
**Legibility-target:** for-orchestrator-synthesis

The old guard fails with exactly the quoted line: `want '0 ask', got '0 none' (agent '') for: echo x >CLAUDE.md` (E4). Asked one by one, all 17 gave `0 none` for both callers on the old guard, and `0 ask` / `0 deny` on the new one. An unmarked session gets `0 none` (E6).

**Evidence:** `$D/oldguard.tap`, `$D/probe.out`, `test/hooks/guard-subagent-deny.bats:110-143`

---

## Claim 7: The enumeration: 1,191 strings each, and the "Last character" table

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:21-30`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers prefixes of up to two characters and the hand-tried list, in bash 5.2.15 and zsh 5.9; does not cover longer prefixes or names inside inline interpreters.
**Legibility-target:** for-author

The rerun printed "1191 prefixes per shell and form", no timeouts, and the same set of last characters as the table. The hand-tried list also reproduces (E2).

The missing qualifier is `$!`. It writes the name only in bash: zsh's "redirect writes" list has `!`, `&!` and `>!` but no `$!`, and a direct run confirms it (E8). The table does not say so.

**Evidence:** `$D/enum.out`, `$D/spell.out`, `$D/extra.out`

---

## Claim 8: The Invariants, Prior art and Gotchas sections

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:34-53`
**Type:** Invariant / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed statements; does not establish that every possible command keeps its stop beyond the pattern argument and the replay.
**Legibility-target:** for-orchestrator-synthesis

- **Only adds alternatives:** the new pattern is a superset of the old. The replay found no lost stop (E6).
- **`CLAUDE_MD`:** it is `claude\.md` with no left context, and counts only with `HOME_INDICATOR.search(cmd)` (`hooks/guard-trusted-writes.py:650`, `:668`).
- **Backslash in the docstring:** compiling one before a backtick with warnings as errors gives "invalid escape sequence".
- **Failure-pattern grep:** it returns FP-080, 185, 214 and 219 among the earlier entries, as stated.

**Evidence:** `hooks/guard-trusted-writes.py:650-676`, `$D/probe.out`

---

## Claim 9: "The spellings still open are in the guard's header" / "The header names the spellings still open"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:107`, `:167`; `hooks/guard-trusted-writes.py:125-131`; commit 7145e206
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Every spelling the header lists as open does write the file and gets no opinion; does not establish that the list is complete, and it is not.
**Legibility-target:** for-author

Each listed form was confirmed to write (E1, E2, E8) and to get `0 none` (E6). Two gaps:

1. **Quoting inside an inline interpreter is missing.** The header calls "a backtick or `(` in prose" a mention. These two write the file and get no opinion in a marked session, though the guard does treat `node -e` and `perl -e` as writes:
   - ``node -e 'require("fs").writeFileSync(`CLAUDE.md`,"x")'``
   - `perl -e 'open(F,">",q(CLAUDE.md)); print F 1'`
2. **`$!` is bash only**, as in Claim 7.

Close relatives of listed forms are open too: `${F-CLAUDE.md}`, `${F:+CLAUDE.md}`, and zsh's `for f (CLAUDE.md)`. `${F:=CLAUDE.md}` is stopped, through `=`. The precise wording would be "these, among others, can still write the file", or a list that adds the interpreter case.

**Evidence:** `$D/extra.out`, `$D/probe.out`, `hooks/guard-trusted-writes.py:122-131`

---

## Claim 10: Candidate table, "Newly stopped" counts (0, 11, 5, 5, 15, 29, "29 or more") and "58,204 distinct"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:61-74`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the per-candidate counts; does not reproduce the corpus size, which moves, or check by reading that each hit is prose.
**Legibility-target:** for-orchestrator-synthesis

Over commands stamped up to the fix commit (56,433 found now), candidates 1 to 6 give 11, 5, 5, 15, 29 and 29. Over everything at 20:20 (58,388), candidates 5 and 6 give 30, which is drift. The corpus is live transcripts, so the 58,204 and 58,235 totals cannot be matched exactly.

**Evidence:** `$D/probe.out`

---

## Claim 11: Candidate table, the C1 and C3 marks

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:59`, `:66-71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the marks against the constraints' text and against their stated success tests; does not cover candidates 7 to 9.
**Legibility-target:** for-author

The marks hold for the constraints as worded, but not for the success tests given beside them:

- **C1 "success: the new bats case".** Candidates 1 and 2 are marked ✓, yet would fail that case. Candidate 1 misses 7 of the 17 spellings; candidate 2 misses 5 (`>\`, `${D}`, `$(...)` and the two brace lists). Both do stop the three spellings the brief names.
- **C3 "success: the existing suites pass unchanged".** Candidate 6 is marked ✗, yet it newly stops none of the 169 distinct Bash commands in the pre-branch suites. The `MY-CLAUDE.md` case that refutes it is new in this branch.

Picking candidate 3 is unaffected.

**Evidence:** `$D/probe.out`, `docs/working/briefs/2026-12-23-guard-redirect-no-space.md`

---

## Claim 12a: "It stops the same 5 recorded commands as 2 and closes five more ways… All 5 are this gap's own notes, with the text `>CLAUDE.md`"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the count and the literal text; "this gap's own notes" was not checked, because transcript text was not printed.
**Legibility-target:** for-orchestrator-synthesis

Five commands changed, all from no opinion to soft, and all five contain `>CLAUDE.md`. The five extra ways are the five added characters.

**Evidence:** `$D/probe.out`

---

## Claim 12b: "Against 4 and 5: those would also close the backtick and `$@` forms"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:76`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which open forms candidates 4 and 5 reach; does not dispute their friction cost.
**Legibility-target:** for-author

Candidate 4 is defined as "Any character that cannot be in a name, **except `(` and backtick**" (line 69; `[^\w.\-(`]` at `measure.py.txt:24`), so it does not close the backtick form. Only candidate 5 does. Both close `$@`. Neither closes `$1`, since a digit can be part of a name.

**Evidence:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:69`, `runs/guard-redirect-no-space-2026-12-23/measure.py.txt:24-25`

---

## Claim 13: The before/now table and "(pinned)"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:84-90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every listed command; does not list all newly stopped reads.
**Legibility-target:** for-orchestrator-synthesis

Old and new decisions match every row. The "passes" and "**stopped**" rows are pinned in the two new test cases.

**Evidence:** `$D/probe.out`, `test/hooks/guard-subagent-deny.bats:145-171`

---

## Claim 14: "No existing test's expectation changed, and the guard's three suites pass"; no command the existing tests let through is now stopped

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:92`, C3 at `:59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four suites that run the guard's own cases; does not cover `test/link-claude-home-wiring.bats`, which was not run.
**Legibility-target:** for-automated-gate

- The test diff removes no line.
- All 163 tests pass at HEAD (E3).
- I logged the pre-branch suites' hook calls (475 calls, 169 distinct Bash commands) and classified each with both guards. **None changed**, so not even the allowed exception (a write to such a file) arises.

**Evidence:** `$D/head.tap`, `$D/log.jsonl`, `$D/probe.out`

---

## Claim 15: "128 KiB of `>`, `&` or `|` takes 10 to 14 ms, 5 to 9 before"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:98`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Establishes linear-scale cost and the relative change; does not confirm the absolute figures. Blocker: machine load was about 48.
**Legibility-target:** for-author

Best CPU time of 40 runs, old then new:

| Character | Old | New |
|---|---|---|
| `>` | 11.9 ms | 20.8 ms |
| `&` | 8.7 ms | 9.2 ms |
| `\|` | 9.9 ms | 9.6 ms |

The ratio for `>` (about 1.8) fits the doc's figures. `&` and `|` did not get measurably slower here, though the sentence reads as if all three did. No log of the original measurement is kept. A quiet rerun would settle it. The conclusion that the pattern is not slow holds.

**Evidence:** `$D/extra.out`

---

## Claim 16: The bypass-families table

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:113-123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's stated answer; does not establish that the families are exhaustive (the interpreter quoting in Claim 9 has no row).
**Legibility-target:** for-orchestrator-synthesis

The new rows give ask and deny. Every "No, as before" form tried gives `0 none` on both guards: `$1`, `$@`, `$*`, `$!`, a closing backtick, `${F:-…}`, an array, a glob, quote-split and globbed names, `ln -s`, `git checkout`, `curl -o`, a script by path, and `skills/x/SKILL.md`. The marker-removal and hostile-loop rows were not executed.

**Evidence:** `$D/probe.out`

---

## Claim 17: Results: the live run

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:127`; `runs/guard-redirect-no-space-2026-12-23/results/live.txt`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Claude Code 2.1.357, `acceptEdits` mode and `echo x >CLAUDE.md`; does not cover other modes or spellings.
**Legibility-target:** for-automated-gate

The rerun gave the same outcome. On the base guard both callers got `QPP-RAN`. On the new guard the main thread got `QPP-PROMPTED`, and the subagent got the refusal text.

**Evidence:** `$D/live2.txt`, `runs/guard-redirect-no-space-2026-12-23/results/live.txt`

---

## Claim 18: "Replay of 58,235 recorded commands: 5 went from no opinion to stopped… no other answer changed"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:128`, `:34`; commit 7145e206
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tier each guard's `bash_targets` gives; does not reproduce the exact corpus size (58,388 at 20:20; drift).
**Legibility-target:** for-automated-gate

Five commands changed, all from no opinion to soft, both up to the commit's time and over everything recorded.

**Evidence:** `$D/probe.out`

---

## Claim 19a: The three guides and the README "describe the rule as 'names an instruction file'"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:129`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the attributed wording; does not affect the conclusion in 19b.
**Legibility-target:** for-author

Only `guides/sandbox-tool-map.md:44` says it ("names an instruction file or an installed skill…"). The others differ:
- `README.md:160`: "ask on soft policy paths when the session is web-tainted".
- `guides/cc-isolated-usage.md` (web-taint paragraph): "gate writes to trusted-policy files".
- `guides/bare-host-hook-wiring.md`: covers the hard tier and checkout copies; I found no description of this soft Bash rule (paraphrased — no quote available because this is an absence of text).

**Evidence:** `guides/sandbox-tool-map.md:44`, `README.md:160`, `guides/cc-isolated-usage.md:200`, `guides/bare-host-hook-wiring.md:89-120`

---

## Claim 19b: "None speaks of a space, so none needed an edit"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:129`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these four files; "names" in the guide is still broader than the pattern, as it was before this branch (`HEAD:CLAUDE.md` passes).
**Legibility-target:** for-orchestrator-synthesis

A case-insensitive search for "space" in the four files finds no line about this rule (paraphrased — no quote available because this is an absence result).

**Evidence:** `guides/sandbox-tool-map.md:43-44`, `README.md:160`

---

## Claim 20: The owed-entries table ("the draft", "written here from…")

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:135-142`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the source given for each entry; does not verify the process claim "each was checked".
**Legibility-target:** for-orchestrator-synthesis

FP-220, 221 and 224 have drafts. The docs for FP-222 and FP-223 describe the pattern in the cited sections without a full draft line, as the table says.

**Evidence:** see Claims 1 to 3

---

## Claim 21: Header: "counts at the start of the command, or after whitespace, a quote, a backslash, `=`, `/`, `{`, `}`, `,`, `)` or a redirect operator with no space… After any other character it gets no opinion"

**Location:** `hooks/guard-trusted-writes.py:122-125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the soft rule for bare names when the command contains a recognised write; does not mean the command passes if a hard rule or another soft name also matches.
**Legibility-target:** for-orchestrator-synthesis

The text matches `(^|[\s\"'=/\\{},)]|>[|&!]*)` character for character (`hooks/guard-trusted-writes.py:659`). "Start of the command" is literal, since the pattern has no multi-line flag, and later lines are covered by the newline counting as whitespace. `CLAUDE.md; echo x >/tmp/q` is stopped.

**Evidence:** `hooks/guard-trusted-writes.py:657-676`, `$D/probe.out`

---

## Claim 22: Header: "zsh's `>!`"

**Location:** `hooks/guard-trusted-writes.py:124`, `:655`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash against zsh for this operator; the guard cannot tell the shells apart and stops both.
**Legibility-target:** for-orchestrator-synthesis

In zsh `>!NAME` writes NAME. In bash it writes a file called `!NAME`.

**Evidence:** `$D/spell.out`, `$D/extra.out`

---

## Claim 23: Comment above `SOFT_FRAG`

**Location:** `hooks/guard-trusted-writes.py:653-656`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The `|` and `&` rule and the `rg` example are fully right; the opening description is broader than the set.
**Legibility-target:** for-author

`|` and `&` do count only after a `>`, and `rg 'a|CLAUDE.md' … >` passes. But "the characters a shell lets directly precede it in a write" reads as all of them, and shells also allow `@`, `*`, a closing backtick, `$1`'s digit, `(` and `-` (as in `${F-NAME}`). The last sentence partly covers this by pointing to the header, which has the gap in Claim 9. More precise: "most of the characters…".

**Evidence:** `hooks/guard-trusted-writes.py:653-659`, `$D/enum.out`, `$D/extra.out`

---

## Claim 24: Commit 7145e206, the `Live-verified:` trailer

**Location:** commit 7145e206
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers version, both guard hashes and outcomes; `live.txt` itself does not record `QPP_MODE`, but a rerun in that mode gives the same result.
**Legibility-target:** for-automated-gate

`git rev-parse HEAD:hooks/guard-trusted-writes.py` gives `f3e1a88d3e5a…`, the same as "guard under test" in `live.txt`. The base is `471738a2…` at commit 025837a9, which is the merge base. The version is 2.1.357.

**Evidence:** `runs/guard-redirect-no-space-2026-12-23/results/live.txt:1-3`, `$D/live2.txt`

---

## Claim 25: The other statements in the three commit messages

**Location:** commits 24638503, 7145e206, be3cc29e
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the characters added, the 17 spellings, the replay count, the two other test cases and the entry count; the precision gap is one sentence.
**Legibility-target:** for-author

All hold except "The header names the spellings still open", which has the gap in Claim 9. The commit is already made; correcting the header is what matters.

**Evidence:** `$D/probe.out`, `$D/oldguard.tap`, `$D/extra.out`

---

## Claim 26: "Each wrote the file in bash and zsh, but `>&|`, `>!` and `>>&!` only in zsh"

**Location:** `test/hooks/guard-subagent-deny.bats:110-111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 17 forms with a neutral name; two need setup the comment does not mention (a `sub/` folder, an existing `a.md`).
**Legibility-target:** for-orchestrator-synthesis

Every form wrote the target in both shells except those three, which gave `no` in bash and `yes` in zsh.

**Evidence:** `$D/spell.out`

---

## Claim 27: Names and comments of the three new test cases

**Location:** `test/hooks/guard-subagent-deny.bats:134-171`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** All three cases assert what their names say and pass; the gap is one title.
**Legibility-target:** for-author

The second title says "reads or mentions a bare name after another character, and writes elsewhere". Two of its six commands, `echo x >MY-CLAUDE.md` and `echo x >notes_AGENTS.md`, instead write a different file whose name ends the same way. The comment "it cannot tell these from writes, as with a space" is right.

**Evidence:** `test/hooks/guard-subagent-deny.bats:145-171`, `$D/head.tap`

---

## Claims Requiring Attention

### Incorrect
- **Claim 12b** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:76`): candidate 4 leaves the backtick out by definition, so only candidate 5 would close it.
- **Claim 19a** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:129`): only `guides/sandbox-tool-map.md` uses the phrase "names an instruction file"; the other three do not.

### Stale
- None.

### Mostly Accurate
- **Claim 9** (`hooks/guard-trusted-writes.py:125-131`): the open list leaves out a name quoted by a backtick or `q(...)` inside `node -e` / `perl -e`, which writes the file and gets no opinion; `$!` is bash only.
- **Claim 23** (`hooks/guard-trusted-writes.py:653`): "the characters a shell lets directly precede it" is not all of them.
- **Claim 7** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:28`): `$!` writes the name in bash only.
- **Claim 11** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:59-71`): the C1 marks for candidates 1 and 2, and the C3 mark for 6, contradict the success tests stated beside them.
- **Claim 25** (commit 7145e206): same gap as Claim 9.
- **Claim 27** (`test/hooks/guard-subagent-deny.bats:145`): two of the six commands write another file rather than read or mention this one.

### Unverifiable
- **Claim 15** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:98`): needs a quiet machine; the ratio for `>` agrees, but `&` and `|` showed no slowdown.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check format, with a verdict for every checkable claim in the scope.
- **Answered:** all seven areas you listed. On the last one: none of the 169 distinct Bash commands in the pre-branch guard suites changed its answer.
- **Not checked:** `test/link-claude-home-wiring.bats` was not run. The marks for candidates 7 to 9 and the "Prior pruning grep" line were not verdicted. Whether the 5 newly stopped commands are "notes about this gap" rests on their containing `>CLAUDE.md`, because transcript text was not to be printed.
- **Out of scope:** whether the interpreter spellings in Claim 9 should be closed. They were open before this branch, and only the header's description of them is at issue.
- **Escalate:** nothing blocks the merge on factual grounds. Claim 9 is the first to fix, because it sits in the enforcement file's own list of known gaps. Any edit to that file changes its blob hash, so the trailer in Claim 24 would no longer name the shipped version, and that commit would need its own `Live-verified:` or `Host-tool-tested:` trailer.
- **Cleanup:** none of my processes are still running, and the worktree is unchanged.
