# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter (branch `feat/git-exec-state-answer-filter`)
**Commit:** fe2dd03c
**Scope:** Submitted claims only: three critic endorsements from the final confirming pass after the merge of main (Stage 2.5), numbered from 38. No claims were harvested from the diff.
**Checked:** 2026-12-15
**Total claims checked:** 3
**Summary:** 2 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Execution provenance, common to every executed claim: `$S` below is the scratch directory `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc25`. Every probe ran under `timeout`, read the worktree (or a `git archive` extract of a commit under `$S`) and wrote only under `$S` and bats temp dirs. Raw output is in `$S`. Those are scratch paths: this report is the only file written in the worktree, so there is no `docs/reviews/execution-logs/` copy. After the last run, `ps -u $(id -u)` filtered for bats, dev-cycle and probe printed nothing. The hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) was read. No claim matches a logged pattern. Claim 38's count of 18 is the kind of figure the log's count patterns record, so it was recounted from the probe files, and it matches.

---

## Submitted Claims

## Claim 38: "For the 18 range-line histories run, `--git-exec-baseline` wrote the baseline only where `--check-answer` on the same commit printed `keep Q-001`, and every ` from PATH:LINE` line came from an entry still OPEN."

**Submitted by:** security-reviewer
**Location:** `scripts/lib/git-exec-state.sh:130-157`, `scripts/lib/dev-cycle-read.sh:1642`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the critic's 18 range-line histories (probe2.bats test 1: 14; test 2: 2 of 3; probe3.bats: 2 of 4) at fe2dd03c, re-run with `--check-answer`'s line printed beside the rule's line, plus a reading of `check_answer`'s final print. It does not establish: range-line histories outside that corpus; the converse (that every `keep Q-001` writes, which the "changed again" and heading checks deliberately break); or whether `check_answer`'s own reading is the right one. Under that reading, an ANSWERED `[1]` entry followed by an answers-file range line `[2]` plus a note or trailing text yields `keep Q-001`, and the baseline is written (see the Goal-Alignment Note).
**Legibility-target:** for-orchestrator-synthesis

Static part. `ges_baseline` (read whole, `scripts/lib/git-exec-state.sh:130-157`) reaches the write only through the first case arm, and that arm returns unless the line is exactly `keep ID`:

```bash
# scripts/lib/git-exec-state.sh:133-141
  check_answer "$1" > "$2/answer"; out="$(< "$2/answer")"
  case "$out" in
    "keep $1"|"drop $1"|"done $1"|"unrecognized $1")
      ...
      [[ "$out" == "keep $1" ]] \
        || { ges_decline "..."; return; } ;;
```

(excerpt ends :141; the enclosing `ges_baseline` continues to :157, read. Every other arm, `open`, `skip` and `*` at :142-150, ends in `return` after `ges_refuse`, before the write at :154-156.) `check_answer` prints a ` from` suffix only for an open entry:

```bash
# scripts/lib/dev-cycle-read.sh:1642
  if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi
```

(The enclosing `check_answer` runs from :1538 to :1643. Lines :1560-1643 were read, including the range-line branch at :1597-1619.)

Executed part. Copies of the critic's probes were made with one line added to `both()`: `echo "## CA[$1] => [$ca] RULE => [$rule]" >&3`. They were run from cwd `$S` as `timeout 600 bats --verbose-run probe2.bats > probe2.out` and the same for probe3. Both exited 0. The runs went from 2026-12-15T22:33:50Z to 22:34:05Z (`$S/ts.txt`). Each `both()` call asserts the filter itself: written implies `ca == "keep Q-001"` and the baseline file exists; not written implies `ca != "keep Q-001"` and no file. Every case passed (`ok 1 range-line probe`, `NT=14 NW=4`, `ok 2 plain prose exception control`, `ok 1 later [2] with a note`). The 18 range-line histories, as printed:

- Writes (6): `answered, agreeing range`, `answered, range noted with own [2]`, `answered, range noted prose`, `closed from a range line`, `range [2] then note` and `range [2] with trailing text`. Every one printed `CA[...] => [keep Q-001] RULE => [baseline written: ...]`.
- ` from` lines (2): `open, range [1]` printed `[keep Q-001 from docs/human-author/answers-12-9-26.txt:1]` and the rule refused ("...and this mode reads only a closed entry"). `open, range [2]` printed `[drop Q-001 from ...:1]` and was refused. Both entries were filed `OPEN` by `entry OPEN`.
- The other 10 (4 open-entry skips, 5 answered-entry skips and 1 `drop Q-001`) each refused or declined, with no baseline file.

**Evidence:** `scripts/lib/git-exec-state.sh:130-157`, `scripts/lib/dev-cycle-read.sh:1597-1619`, `scripts/lib/dev-cycle-read.sh:1642`, `$S/probe2.bats`, `$S/probe2.out`, `$S/probe3.bats`, `$S/probe3.out`, `$S/ts.txt`

---

## Claim 39: "Section 7c's digest path does not call `check_answer`, so main's range-line reader (per-range-line `git blame`) adds no cost to the digest."

**Submitted by:** performance-reviewer
**Location:** `scripts/dev-cycle.sh:817-822`, `scripts/lib/git-exec-state.sh:85-110`
**Type:** Architectural / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the whole plain digest at fe2dd03c (section 7c and every other section) on a repo holding an open entry and an answers-file range line that reaches it: neither `check_answer`, `answers_index` nor `git blame` runs. It does not establish the cost of `--check-answer` or `--git-exec-baseline` themselves, which do run the reader (the positive control below), or the cost that the dev cycle's own per-entry `--check-answer` calls add outside the digest.

Section 7c calls only `ges_ok`, `ges_recorded` and `ges_run ges_section`:

```bash
# scripts/dev-cycle.sh:819-822
if ! ges_ok; then echo "**Git exec state was NOT checked** — ..."
else rec=0; ges_t=$SECONDS; ges_recorded && rec=1; ges_run ges_section "$rec" || true
  # Shown because the scan's walk of the checkout is most of a digest's time.
  echo "Section 7c took $((SECONDS - ges_t)) s."; fi
```

`ges_recorded` is `rawfile` plus `grep` over cycle records (`scripts/lib/git-exec-state.sh:112`), and `rawfile` is a `realpath` check (`scripts/lib/dev-cycle-read.sh:162`). `ges_section` (`:85-110`, read whole) calls `ges_load`, `ges_snapshot`, `ges_hash`, `ges_base`, `ges_split`, `scan_diff`, `scan_vis`, `ges_list` and `ges_tail`, and no `check_answer`. The only `check_answer` call in `scripts/dev-cycle.sh` is the `--check-answer)` mode arm at :257 (paraphrased — no quote available because the claim covers the absence of a call: `grep -n 'check_answer\|answers_index' scripts/dev-cycle.sh devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` hits only :257 and two header comments).

Executed. A temp repo `$S/c39/repo` was given Q-001 and Q-002 OPEN and `docs/human-author/answers-12-9-26.txt` holding `Q-001..002: [1]`. From that repo as cwd, two runs were traced with `bash -x`. `DEV_CYCLE_SCRUBBED=1` was set because without it `scrub_reexec` re-runs the script without `-x`. The commands were `DEV_CYCLE_SCRUBBED=1 timeout 300 bash -x <wt>/scripts/dev-cycle.sh > ../digest.out 2> ../trace.txt` (exit 0) and the same with `--check-answer Q-001` (exit 0, `../trace-ca.txt`). Both ran between 2026-12-15T22:34:37Z and 22:34:38Z. Results: the digest trace has 2,359 lines, 1 `ges_section` call, and 0 `check_answer`, 0 `answers_index` and 0 `git blame`. It printed `## 7c`. The `--check-answer` control trace has 1 of each of `check_answer`, `answers_index` and `git blame`, and printed `keep Q-001 from docs/human-author/answers-12-9-26.txt:1`.

**Evidence:** `scripts/dev-cycle.sh:257`, `scripts/dev-cycle.sh:817-822`, `scripts/lib/git-exec-state.sh:85-112`, `scripts/lib/dev-cycle-read.sh:162`, `$S/c39/trace.txt`, `$S/c39/trace-ca.txt`, `$S/c39/digest.out`, `$S/c39/ca.out`

---

## Claim 40: "The merge of main did not change the t20 differential test's run time measurably: 78 s at dffa3867 and 75 s at fe2dd03c, back to back under the same load."

**Submitted by:** performance-reviewer
**Location:** `test/scripts/git-exec-state.bats:147-218`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers t20's wall time at dffa3867 against fe2dd03c on this host (16 cores, load average 12 to 18): no difference shows above a same-commit spread of about 14 s. It does not establish that the merge alone is the change measured, because the two endpoints also differ by 7de62b97, which edits `scripts/lib/git-exec-state.sh`. It also does not establish that a difference smaller than about 15 to 20% would show, or the timing of any test other than t20.

The critic's two numbers fit its own artifacts (paraphrased — no quote available because the evidence is file timestamps, not code). `crit/perf/new` was extracted at 14:28:07-08:00. `t20-old.out` was last written at 14:29:25 (78 s later) and `t20-new.out` at 14:30:40 (75 s after that). Both read `ok 1 the accept rule is a filter on --check-answer: ...`. `crit/perf/old/.../git-exec-state.bats` is byte-identical to `git show dffa3867:test/scripts/git-exec-state.bats`, and `new` to fe2dd03c's copy. t20's body (`:147-218`) is unchanged between the two commits. `git diff dffa3867 fe2dd03c -- test/scripts/git-exec-state.bats` touches only :239-241 (t21) and the new tests at :260 and :268.

Executed re-measure. Both commits were extracted with `git archive <c> | tar -x -C $S/t-<c>`. From cwd `$S`, the runs alternated old, new, old, new: `timeout 280 bats -f '^the accept rule is a filter' t-<c>/test/scripts/git-exec-state.bats`. Every run exited 0. From `$S/timing.txt`:

| Commit | Start (UTC) | Seconds | Load (1/5/15) |
|---|---|---|---|
| dffa3867 | 22:35:08 | 70.8 | 15.93 18.17 17.57 |
| fe2dd03c | 22:36:19 | 64.5 | 11.86 16.69 17.10 |
| dffa3867 | 22:37:23 | 74.8 | 17.67 17.28 17.27 |
| fe2dd03c | 22:38:38 | 78.5 | 18.20 17.83 17.48 |

The cross-commit differences (-6.3 s and +3.7 s) point in opposite directions and are smaller than the 14 s between fe2dd03c's own two runs. "No measurable change" therefore holds at this noise floor. The precise version: "between dffa3867 and fe2dd03c (the merge plus 7de62b97 and 6c54e869), t20's time did not change beyond run-to-run noise of about 15 s on a loaded host". The attribution to "the merge" alone is not isolated, which keeps this claim at Mostly accurate.

**Evidence:** `test/scripts/git-exec-state.bats:147-218`, `$S/timing.txt`, `$S/t20-dffa3867-2026-12-15T22:35:08Z.out`, `$S/t20-fe2dd03c-2026-12-15T22:36:19Z.out`, `$S/t20-dffa3867-2026-12-15T22:37:23Z.out`, `$S/t20-fe2dd03c-2026-12-15T22:38:38Z.out`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/crit/perf/t20-old.out`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/crit/perf/t20-new.out`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 40** (`test/scripts/git-exec-state.bats:147-218`): the dffa3867-to-fe2dd03c comparison also spans 7de62b97 and 6c54e869, and the same-commit noise is about 14 s. Say "no change beyond about 15 s of noise between those commits", not "the merge did not change it".

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report of the submitted claims saved to docs/reviews/code-fact-check-submitted-claims-2026-12-15-feat-git-exec-state-answer-filter.md with a Commit: fe2dd03c line, claims numbered from 38.
- Answered: yes
- Out of scope: new claims (none harvested); whether `check_answer`'s reading of range lines is right (main's code, not this branch's).
- Escalate: Claim 38's residue, for the orchestrator to weigh and not a verdict change. With an entry ANSWERED `[1]`, a later answers-file line `Q-001..002: [2]` plus a following note, or `Q-001..002: [2] (both wrong)`, makes `--check-answer` print `keep Q-001`, and `--git-exec-baseline` writes the baseline. The same `[2]` on a line of the entry's own (`Q-001: [2] (wrong)`) refuses ("reads keep but ...:1 reads drop"). This is because `check_answer` reads a refused range line as prose (`res=unrecognized`, `scripts/lib/dev-cycle-read.sh:1609-1613`), and prose never conflicts with a recorded answer. The filter property holds, since the rule writes only on `keep`, but the owner's later range `[2]` does not stop the write. The critic's own probe3 shows it, and so does this re-run (`$S/probe3.out`).
- Questions I would have asked: none
- Decisions I made: (1) Re-ran the critic's probes with `--check-answer`'s line printed, because the originals printed only the rule's line. (2) Ran claim 39 over the whole digest under `bash -x` with `DEV_CYCLE_SCRUBBED=1`, plus a `--check-answer` positive control. (3) Re-measured claim 40 as two alternating pairs from `git archive` extracts, not a git worktree, to write nothing in the repo. (4) Kept the execution logs in the scratch directory under the single-file rule.
