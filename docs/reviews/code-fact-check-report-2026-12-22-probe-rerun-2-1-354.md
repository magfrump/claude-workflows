# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-probe-rerun-2-1-354 (branch research/probe-rerun-2-1-354)
**Scope:** `git diff main...HEAD` at 9b05f309, full branch, final confirming pass
**Checked:** 2026-12-22 (UTC)
**Commit:** 9b05f309
**Replication:** k=3
**Total claims checked:** 37
**Summary:** 24 verified, 10 mostly accurate, 1 stale, 0 incorrect, 2 unverifiable

Merged most-severe-wins from the three replicate reports (`code-fact-check-report-r1-…`, `-r2-…`, `-r3-…`), which hold the full evidence. `DOC` is `docs/working/research-2026-12-22-probe-rerun-2-1-354.md`; `RUN` is `runs/probe-rerun-2-1-354-2026-12-22`. Line numbers are those of 9b05f309. Annotations are shortened from the replicates. Replicate 1 ran without the shared brief file, which was written moments after it looked; it had the same claim list in its prompt.

---

## Claim 1: Comparison table: every "Held" and the "2.1.348 result" wording

**Location:** DOC:13, DOC:53-83
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Stored outputs of both runs; not the "Could not run" rows, nor a fresh run.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: R11's tool list is only in scratch logs

The 144 P0-P8 verdicts, the corpus files and the Edit-deny output are the same in both runs.

**Evidence:** RUN/results/retest/run-all.txt, RUN/results/edit-deny/compare-vs-2.1.348.txt:1

---

## Claim 2: P9 table and its controls

**Location:** DOC:14-17, DOC:87-98
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** 40 commands under seven variants; not other writers or spellings.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

matrix.py on the stored output reproduces p9-matrix.md.txt; every cell matches.

**Evidence:** RUN/results/retest/p9-matrix.md.txt

---

## Claim 3: P10 table, and the same results for the two deny forms

**Location:** DOC:100-106
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** 35 commands under four variants; "any variable" rests on three spellings.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: `mv` was not in P10

The verdict maps of the two deny forms are equal.

**Evidence:** RUN/results/retest/p10-matrix.md.txt

---

## Claim 4: "the absolute form most shipped `Edit` denies use"

**Location:** DOC:100, DOC:140, RUN/harness/run-all.sh.txt:55-58
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The pattern shape; nobody tested whether a literal prefix matches differently.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: DOC:140 is an inference from the tested rules

Three of four shipped denies start with `//` and a literal directory; the tested one starts with `//**/`.

**Evidence:** hooks/wiring.json:142-145, RUN/harness/p10-absdeny.json.txt

---

## Claim 5: `$D/…` and `~node/…` as spellings of a denied path

**Location:** DOC:18, DOC:100-106
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Which path the target names; not a dispute of any verdict.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Mostly accurate
**Replicate annotations:** r1: does not establish how Claude Code treats `~user` when it names the session's own `HOME`

`$D` was unset, and `~node` is the account's real home, which only the `//**/` deny covers. Its verdicts were the same there.

**Evidence:** RUN/results/retest/p10-matrix.md.txt:33-37

---

## Claim 6: Summary items 2 and 3: what narrowing the hook closes

**Location:** DOC:14-18, DOC:180
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The spellings probed; not `$PWD` and the like.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: DOC:180's "for globs and `~user`" omits the limit to `cp`, `sed -i` and `tee`

The rows that prompt natively and run under the real hook are the ones named.

**Evidence:** RUN/results/retest/p9-matrix.md.txt, RUN/results/retest/p10-matrix.md.txt

---

## Claim 7: Summary items 4 and 5: the option and the Q-474 paste

**Location:** DOC:19-20
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The flag route on 2.1.354; not the file route.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

The paste writes the top-level key, which did nothing through the flag.

**Evidence:** docs/working/questions.md:169, RUN/results/mod-gap/2e-managed-flag.txt

---

## Claim 8: Version table and isolation paragraph

**Location:** DOC:22-42
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Version lines and environment handling in every script.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection
**Replicate annotations:** none

Both stated exceptions are right.

**Evidence:** RUN/tools/modgap-load.sh.txt:39

---

## Claim 9: `modgap-guard.py` "writes nothing"

**Location:** DOC:35
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The script's own writes, not the guard's.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Verified (compound)
**Replicate annotations:** none

It creates a marker file under its TEMPDIR argument.

**Evidence:** RUN/tools/modgap-guard.py.txt:26-28

---

## Claim 10: Ran twice with identical verdicts; first 424 unchanged

**Location:** DOC:41
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Scratch copies of both passes; the repo stores a summary.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Both passes match the expected file; the first 424 rows equal those at 34b2a527.

**Evidence:** RUN/results/retest/second-pass.txt

---

## Claim 11: List of changes to the carried scripts

**Location:** DOC:44-47
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** A full diff of the two tools/ directories; no omission affects a verdict.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: compare-editdeny.sh now also creates tmp/

`assemble.sh` changed behaviour and is not listed.

**Evidence:** RUN/tools/assemble.sh.txt:9-22

---

## Claim 12: Rows F0-F8, their log lines and the hook phase

**Location:** DOC:110-128
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Every cell against stored output; not a root-owned file.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: the denied-Read case and F4, F7, F8 ran with the long id only · r2: the managed-deny output does not itself show the managed rule being kept

All cells and quotes match.

**Evidence:** RUN/results/mod-gap/2e-managed-flag.txt

---

## Claim 13: What the flag proves and does not prove

**Location:** DOC:130-132
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The fit of the two paragraphs to F0-F8.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

The limits match the evidence.

**Evidence:** RUN/results/mod-gap/2e-managed-flag.txt

---

## Claim 14: Flag facts: unlisted, inline JSON only, last `--settings` wins

**Location:** DOC:110, DOC:173-174
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Stored outputs; `--settings` was shown for hooks only.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** none

The stored outputs show each fact.

**Evidence:** RUN/results/mod-gap/2f-cli-checks.txt

---

## Claim 15: Changelog quote and "first mention (2.1.328)"

**Location:** DOC:127, DOC:186
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The cached changelog; not when the option first worked.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Verbatim, and the only mention.

**Evidence:** /home/node/.claude/cache/changelog.md:2798

---

## Claim 16: "the id every release reads"

**Location:** DOC:185
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The binary's text; that an older release ignores the long id is an inference.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Verbatim help text of a plugin-order setting.

**Evidence:** the installed claude binary

---

## Claim 17: Quotes under "Who cites what changed"

**Location:** DOC:138-149
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The quoted wording and the Q-490 basis.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

The quotes match.

**Evidence:** docs/roadmap.md:42, docs/roadmap.md:50, docs/working/questions.md:169

---

## Claim 18: "these places cite them" (completeness)

**Location:** DOC:136-147
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** docs/, hooks/ and guides/ by grep.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r3: brief criterion 4 requires a full citer list only for changed rows, and none changed

Missing: the permission re-test doc (:21, :254, :275) and the Duet harness audit (:9, :31).

**Evidence:** docs/working/research-2026-12-15-permission-premises-retest.md:254

---

## Claim 19: The narrowing item is a "Now item"

**Location:** DOC:139
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Which roadmap section holds it.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

It is under "In flight".

**Evidence:** docs/roadmap.md:46-50

---

## Claim 20: Statements about the parallel branch

**Location:** DOC:180-181
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** That branch's research doc at 629b62ed.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: it also lists `$"…"` and `cd` to such targets

Quote and split match.

**Evidence:** fix/auto-approve-narrowing:docs/working/research-2026-12-22-auto-approve-narrowing.md

---

## Claim 21: Statements about criterion 4 of the narrowing brief

**Location:** DOC:141, DOC:180-181
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The brief's text and its reach; not the branch's final behaviour.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Quote exact; `~/other.json` is outside it, `$HOME/other.json` inside when an Edit deny exists.

**Evidence:** docs/working/briefs/2026-12-22-auto-approve-narrowing.md:24

---

## Claim 22: `install` and `ln` paragraph

**Location:** DOC:182
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Tracked settings files and the stored guard probe.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

No shipped rule allows either; the guard lists `ln -sf` under TODO A8.

**Evidence:** hooks/guard-trusted-writes.py:458-471, profiles/interview/settings.json:29

---

## Claim 23: Q-474 replacement line and mod-gap design advice

**Location:** DOC:183-187
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The short id on four load paths.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "worked here as the long one did" is shown for load paths

The engine itself refuses the mods under F6.

**Evidence:** RUN/results/mod-gap/2e-managed-flag.txt

---

## Claim 24: Exit codes of `diff-verdicts.sh`

**Location:** DOC:47, DOC:189
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Match, mismatch and at least six bad inputs; not a file cut mid-line.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

0, 1 and 2 as stated.

**Evidence:** RUN/tools/diff-verdicts.sh.txt

---

## Claim 25: Exit codes of `compare-editdeny.sh`

**Location:** DOC:47
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Match, changed line, dropped line.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: also exits 1 on a missing input

0 on the stored pair, 1 on a difference.

**Evidence:** RUN/tools/compare-editdeny.sh.txt

---

## Claim 26: Counts: 564, 129, "about 50", 40 and 35

**Location:** DOC:37, DOC:41, DOC:189-190
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** r1 fed the rows to the parallel hook directly; not a live session.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: "about 50" derived by reading the hook

52 rows would move.

**Evidence:** RUN/expected/retest-verdicts.tsv

---

## Claim 27: Timing figures

**Location:** DOC:191
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The stored timestamps; not the machine's load.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1+r2+r3: the 90 seconds predates P10

The two figures compare different harness sizes.

**Evidence:** RUN/results/retest/second-pass.txt

---

## Claim 28: Re-run recipe, steps 1 and 2

**Location:** DOC:193-194
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Rebuilding harness and corpus.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** none

The rebuilt directories equal the ones used.

**Evidence:** RUN/harness/run-all.sh.txt

---

## Claim 29: Re-run recipe, step 3 and the results layout

**Location:** DOC:193-195
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** What happens when the results directories do not exist.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r3: a literal re-run can lose the `cr-*` results while still exiting 0

The directories are never said to need creating, `modgap-guard.py` prints to stdout only, and `assemble.sh` is not mentioned.

**Evidence:** RUN/tools/cr-fake.sh.txt:98, RUN/tools/cr-registry.sh.txt:59

---

## Claim 30: Step 3's probe scripts run as listed

**Location:** DOC:195
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Usage lines read; needs a run of `claude`, which reviewers may not start.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

The author's logs show the two big harnesses ending normally.

**Evidence:** RUN/tools/rerun-retest.sh.txt:4

---

## Claim 31: Invariants, base commit, path length

**Location:** DOC:8, DOC:163, DOC:175, DOC:197
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Git state and BASE paths.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection
**Replicate annotations:** none

They hold.

**Evidence:** git diff --name-only 48f27327 9b05f309

---

## Claim 32: "No process of this unit was left at the end"

**Location:** DOC:42
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** A past state with no stored output.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r3: does not independently establish the end-of-run `ps` check

None was running at review time.

**Evidence:** DOC:42

---

## Claim 33: `matrix.py`: "one column per p9 variant"

**Location:** RUN/tools/matrix.py.txt:2-3
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** The docstring only.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Mostly accurate · r3=Stale
**Replicate annotations:** none

The script serves either block.

**Evidence:** RUN/tools/matrix.py.txt:12

---

## Claim 34: `run-all.sh`'s P10 comment

**Location:** RUN/harness/run-all.sh.txt:55-61
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The comment only.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=—
**Replicate annotations:** none

All four variants run the same 35 commands.

**Evidence:** RUN/harness/run-all.sh.txt:59-61

---

## Claim 35: `assemble.sh`: "every file with a .txt suffix"

**Location:** RUN/tools/assemble.sh.txt:2-3
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The header sentence.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** none

The expected-verdict `.tsv` has none.

**Evidence:** RUN/tools/assemble.sh.txt:22

---

## Claim 36: Other script headers

**Location:** RUN/tools/*.txt
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Headers against whole script bodies.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: `flag-malformed` passes a path, and paths are never read, so it tests the same refusal as `flag-missing`

They match.

**Evidence:** RUN/tools/modgap-managed-flag.sh.txt:9-18

---

## Claim 37: Commit messages 34b2a527, 180611e7, 9b05f309

**Location:** git log main..9b05f309
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The factual sentences.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: 180611e7 also added a third phase, which its message does not mention

They hold.

**Evidence:** git log main..9b05f309

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 33** (RUN/tools/matrix.py.txt:2-3): The script serves either block.

### Mostly Accurate
- **Claim 4** (DOC:100, DOC:140, RUN/harness/run-all.sh.txt:55-58): Three of four shipped denies start with `//` and a literal directory; the tested one starts with `//**/`.
- **Claim 5** (DOC:18, DOC:100-106): `$D` was unset, and `~node` is the account's real home, which only the `//**/` deny covers. Its verdicts were the same there.
- **Claim 9** (DOC:35): It creates a marker file under its TEMPDIR argument.
- **Claim 11** (DOC:44-47): `assemble.sh` changed behaviour and is not listed.
- **Claim 18** (DOC:136-147): Missing: the permission re-test doc (:21, :254, :275) and the Duet harness audit (:9, :31).
- **Claim 19** (DOC:139): It is under "In flight".
- **Claim 27** (DOC:191): The two figures compare different harness sizes.
- **Claim 29** (DOC:193-195): The directories are never said to need creating, `modgap-guard.py` prints to stdout only, and `assemble.sh` is not mentioned.
- **Claim 34** (RUN/harness/run-all.sh.txt:55-61): All four variants run the same 35 commands.
- **Claim 35** (RUN/tools/assemble.sh.txt:2-3): The expected-verdict `.tsv` has none.

### Unverifiable
- **Claim 30** (DOC:195): Usage lines read; needs a run of `claude`, which reviewers may not start.
- **Claim 32** (DOC:42): A past state with no stored output.

## Escalations

- Fix the re-run recipe before landing, since a literal re-run can lose the `cr-*` results and still exit 0 (DOC:193-195; r3; addressee: orchestrator).
- DOC:140 tells the dev cycle that the shipped denies hold natively, and the exact shipped pattern was not probed against Bash writers (r2; addressee: orchestrator, security-reviewer).
- The shared brief was missing when replicate 1 looked (r1; addressee: orchestrator). The other two read it.

## Verdict stability

- Clusters: 37. All reporting replicates agreed: 34. Disagreed: 3.
  - Claim 9: r1=Mostly accurate, r2=—, r3=Verified (compound)
  - Claim 27: r1=Verified, r2=Mostly accurate, r3=Verified
  - Claim 33: r1=Stale, r2=Mostly accurate, r3=Stale
- Agreement rate: 92%.
