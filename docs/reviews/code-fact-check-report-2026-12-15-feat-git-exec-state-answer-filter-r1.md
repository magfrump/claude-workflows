# Code Fact-Check Report

**Commit:** fe2dd03c
**Replication:** r1 of k=3
**Repository:** /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter (branch `feat/git-exec-state-answer-filter`)
**Scope:** full branch against `refs/heads/main` (`git diff refs/heads/main...HEAD -- . ':!docs/reviews'`, 17 files), with emphasis on the six areas the shared review context names (check_answer's contract comment, the accept-rule comment, the research doc's section 9 range-line paragraph, the contract table's test columns after the merge, the skill's 7c lines and record rider, and the commit messages)
**Checked:** 2026-12-15
**Total claims checked:** 27
**Summary:** 24 verified, 1 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

Execution logs are in this run's scratch directory, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc1/logs/` (referred to below as `FC1/`). They are not in the repo, because this run was told to write only this file. All commands ran with cwd `/workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter` (bats) or the fc1 scratch directory (probes), at HEAD fe2dd03c:

| Log | Command | Started (UTC) | Exit |
|---|---|---|---|
| `FC1/git-exec-state-bats.txt` | `timeout 600 bats test/scripts/git-exec-state.bats` | 2026-12-15T22:16:16Z | 0 (13/13 ok) |
| `FC1/contract-table-bats.txt` | `timeout 300 bats -f "contract table names only" test/scripts/dev-cycle.bats` | 2026-12-15T22:16Z (after the above) | 0 |
| `FC1/range-probe.txt` | `timeout 300 bash FC1/range-probe.sh FC1` (a fresh repo, `--check-answer` and `--git-exec-baseline` on 10 range-line histories) | 2026-12-15T22:18:56Z | 0 |
| `FC1/convention-migrations-bats.txt` | `timeout 300 bats test/scripts/convention-migrations.bats` | 2026-12-15T22:19:53Z | 0 (no `not ok`) |
| `FC1/corpus-count.txt` | `timeout 400 bats -f 'accept rule is a filter' FC1/count1.bats` (a copy of git-exec-state.bats that prints NT and NW) | 2026-12-15T22:20:32Z | 0 |
| `FC1/opt-probe.txt` | `timeout 30 bash FC1/opt-probe.sh` (OPTION_AWK on four answer texts) | 2026-12-15T22:21:50Z | 0 |

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 11 entries) was compared against every claim. The one near pattern is "`build-loop.sh --check-answer` claimed ... but the option is `scripts/dev-cycle.sh`'s". No claim here repeats it: every `--check-answer` mention on this branch names it as `dev-cycle.sh`'s mode or as the mode the `declined:` line quotes.

---

## Claim 1a: "A later roadmap item has `check_answer` read a range line ... accepts a range line as that backing, which is that change's own job."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:307-309`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the paragraph's tense and its framing of the range-line reader as future work whose row-20 behaviour is still undecided. Does not cover the touch-point account itself, which is Claim 1b, or the revisit trigger at `:277`, which still reads correctly as a trigger.

The heading reads "Where a range-line reader **would** touch this rule". The paragraph opens "A later roadmap item has `check_answer` read a range line". It leaves row-20 backing as "that change's own job". The branch now carries that change, through the merge fe2dd03c of `feat/answers-file-range-line`, and the reader lib documents it in the present tense:

```
# 23 | H open, a range line (not passed over) with R order, wide, noted, undated or unrecognized | skip ID: P:L, a range line, WHY, ... | t21 t22
```
(`scripts/lib/dev-cycle-read.sh:1430`)

Row 20 now takes a range line as the backing of a recorded file close. The match does not depend on whether the row is a range:

```
    case "$res" in keep) n=1 ;; drop) n=2 ;; done) n=3 ;; *) n="" ;; esac
    if [[ -n "$n" && "$rec" == "$a: [$n] (from $p:"* ]]; then x="${rec#"$a: [$n] (from $p:"}"; [[ ! "$x" =~ ^[0123456789]+\)$ ]] || cl=1; fi
```
(`scripts/lib/dev-cycle-read.sh:1599-1600`; excerpt ends inside `check_answer`, which continues to `:1622`, read)

The range probe confirms it. Case B, an entry closed as `Q-001: [1] (from docs/human-author/answers-r.txt:1)` from the range line `Q-001..Q-002: [1]`, prints `keep Q-001`, and `baseline written`. The merge did not touch this doc: `git diff 235efefa fe2dd03c` shows no change to it. So the paragraph still describes as pending something that is now on the default branch and in this branch. What is true now: the range-line reader is on main; row 20 accepts a plain range line as backing (and names a refused one as the cause, row 20's CAUSE); and it added no new printed shape.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:307-309`, `scripts/lib/dev-cycle-read.sh:1426-1431`, `scripts/lib/dev-cycle-read.sh:1599-1600`, `FC1/range-probe.txt` (case B)

---

## Claim 1b: "A range line changes which open entries print `keep ID from PATH:LINE`; the rule refuses those until the cycle closes the entry ... If it adds a new printed shape for an answered entry, `ges_baseline`'s last case arm refuses it as a line in no known shape."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:309`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three touch points (the printed line compared whole, `ANSWER_HEADING`, `answer_word`), the refusal of a range-answered open entry, and the claim that a range line adds no new printed shape. Checked against `check_answer`'s every `echo` and ten executed range histories. Does not establish behaviour for ranges a questions-file history the probe did not build would produce, for example a range last changed in a merge commit (K is the merge).

`check_answer` prints a ` from` suffix only for an open entry, and in the same `R ID` shape whatever kind of line SRC is:

```
  ANSWER_HEADING="$head"
  if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi
}
```
(`scripts/lib/dev-cycle-read.sh:1620-1622`, the end of `check_answer`)

For an open entry, a range row reaches `fr` only with `res` keep, drop or done. Every other range result returns a skip first (`:1588-1589`). The executed range probe shows each case:

- Open entry, plain range `[1]`: `keep Q-001 from docs/human-author/answers-r.txt:1`, refused ("this mode reads only a closed entry").
- Text after the option, a near line, or `seen`: a `skip`, refused.
- Closed in session with an agreeing range: `keep Q-001`, written.
- Disagreeing range: a skip, refused.
- Refused range against a closed entry: `keep Q-001`, written, consistent with the filter.

In all ten cases the baseline was written exactly when `--check-answer` printed `keep Q-001`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1538-1622`, `scripts/lib/git-exec-state.sh:130-158`, `FC1/range-probe.txt`

---

## Claim 2: "the corpus ... 116 in all: 64 write, 39 decline and 13 refuse"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:313`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the total (116) and the write count (64), counted at fe2dd03c. Does not establish the 39/13 split between decline and refuse, which was not counted; it is only consistent with 116 - 64 = 52.

An instrumented copy of the differential test printed its own counters after the corpus ran. The last lines of `FC1/corpus-count.txt` read `NT=116 NW=64` and `ok 1 the accept rule is a filter on --check-answer: ...`.

**Evidence:** `test/scripts/git-exec-state.bats:147-217`, `FC1/corpus-count.txt`

---

## Claim 3: "`--git-exec-baseline` write section 7c's baseline ... when `--check-answer`'s reading of Q-NNN is "keep Q-NNN" and the entry's heading is ... One line, exit 0"

**Location:** `scripts/dev-cycle.sh:98-101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the write condition, the four outcome words and exit 0 on refusals. Does not establish exit status when bash itself is killed by a signal mid-mode.

The mode calls `ges_run ges_baseline "${CHECK_ARGS[0]}"; exit` (`scripts/dev-cycle.sh:247`). `ges_run` always ends with `[[ "$rc" -eq 0 ]] || echo ...` (`scripts/lib/git-exec-state.sh:162`), so the script exits 0. Every branch of `ges_baseline` prints one `echo` and returns (`scripts/lib/git-exec-state.sh:130-158`). The `bmode` helper asserts `status -eq 0` in every corpus case, and it passed (`FC1/git-exec-state-bats.txt`, ok 6 and ok 8).

**Evidence:** `scripts/dev-cycle.sh:154-155`, `scripts/dev-cycle.sh:244-248`, `scripts/lib/git-exec-state.sh:130-162`, `FC1/git-exec-state-bats.txt`

---

## Claim 4: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c)"

**Location:** `scripts/dev-cycle.sh:118`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 7c code: `ges_section` writes only under `ges_run`'s temp dir, and the baseline path is written only in `ges_baseline`. Does not re-establish the read-only property of the digest's other sections, which this branch did not change.

`ges_section` writes only `"$D/..."` files, with D being `ges_run`'s `mktemp -d`, removed by `rm -rf -- "$d"` (`scripts/lib/git-exec-state.sh:161`). The one write to the baseline is `mv -f -- "$t" "$b"` inside `ges_baseline` (`scripts/lib/git-exec-state.sh:156`). Test 8's title, "writes only its own file", holds it, and test 8 passed.

**Evidence:** `scripts/lib/git-exec-state.sh:84-110`, `scripts/lib/git-exec-state.sh:155-162`, `FC1/git-exec-state-bats.txt`

---

## Claim 5: "Caller: dev-cycle.sh after git_harden and resolve_main; uses check_answer (and its ANSWER_HEADING), answer_word and rawfile (dev-cycle-read.sh)."

**Location:** `scripts/lib/git-exec-state.sh:8-9`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the order of the calls in `dev-cycle.sh` and the lib's uses of the reader. Does not establish that no other script sources the lib (a grep found none).

`git_harden` runs at `scripts/dev-cycle.sh:166`, and `resolve_main ||` at `:234`. `GES_LIB` is sourced by `ges_ok` only after those, at `:241-248` and `:819`. The lib calls `check_answer` and reads `ANSWER_HEADING` (`:133`, `:137`), calls `answer_word` (`:145`) and calls `rawfile` (`:112`).

**Evidence:** `scripts/dev-cycle.sh:166`, `scripts/dev-cycle.sh:234-248`, `scripts/lib/git-exec-state.sh:112-145`

---

## Claim 6: "for every entry text and history, if ges_baseline writes the baseline, then check_answer on the same commit printed "keep ID" for that entry (git-exec-state.bats runs both over one corpus)"

**Location:** `scripts/lib/git-exec-state.sh:113-115`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every path of `ges_baseline`, by reading it, plus the 116-case corpus and 10 range-line histories, by running them. Does not establish the property for a `check_answer` that writes to stdout more than once, which no path does today.

The only path to the write passes `case "$out" in "keep $1"|"drop $1"|"done $1"|"unrecognized $1")`, and then:

```
      [[ "$out" == "keep $1" ]] \
        || { ges_decline "$1's answer on the default branch reads ${out% "$1"} to --check-answer, not keep ([1] accepts; seen or prose picks no option)"; return; } ;;
```
(`scripts/lib/git-exec-state.sh:140-141`)

Every other arm returns (`:142-150`). The differential test checks both directions in every case. It passed at fe2dd03c, and so did the range probe.

**Evidence:** `scripts/lib/git-exec-state.sh:130-158`, `test/scripts/git-exec-state.bats:47-60`, `FC1/git-exec-state-bats.txt`, `FC1/range-probe.txt`

---

## Claim 7: "the pattern of build-loop.sh's approval() without its answers-file acceptance ... "keep ID from PATH:LINE" ... which approval() takes ... a bare "keep ID" is an entry marked ANSWERED (check_answer's contract says so)"

**Location:** `scripts/lib/git-exec-state.sh:115-118`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the comparison of the two callers and the cross-reference to the contract. Does not establish the other checks `approval()` makes beyond the answer and the heading.

`approval()` strips the suffix and so accepts it: `r="$(answer_word "$raw" "$1")"` and then `"keep $1") ;;` (`scripts/build-loop.sh:1996-2000`). It then checks the heading (`:2007`). The contract comment now states the bare-means-ANSWERED property (`scripts/lib/dev-cycle-read.sh:1434`).

**Evidence:** `scripts/build-loop.sh:1990-2009`, `scripts/lib/dev-cycle-read.sh:1434-1437`

---

## Claim 8: "This lib reads no line of the questions files or the answers files, so an answer is what check_answer reads ... text after an option it takes is not read, and "seen" or prose is unrecognized, which declines."

**Location:** `scripts/lib/git-exec-state.sh:120-122`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers "reads no line" (the lib has no read of either file family) and "text after an option it takes is not read" (OPTION_AWK, executed). The verdict rests on "which declines", which holds only for a closed entry. Does not establish anything about prose the reader never sees.

The mechanism is right. Executed through OPTION_AWK, `[1] but hold it -> keep`, `keep it -> unrecognized` and `1 yes -> unrecognized` (`FC1/opt-probe.txt`). The lib holds no read of `docs/working/questions*.md` or `docs/human-author/`. Its only file reads are cycle records (`ges_recorded`, `:112`) and its own snapshot files.

The conclusion "which declines" holds only for an answered entry. For an open entry, `seen` or prose refuses instead:

- In an answers file, `seen` prints `unrecognized Q-001 from PATH:LINE`, which takes the `*)` arm and refuses (`scripts/lib/git-exec-state.sh:149`). The corpus asserts this: `both "an open entry a file answers seen" r` (`test/scripts/git-exec-state.bats:207`).
- A range line reading `seen` is a skip, which also refuses (`FC1/range-probe.txt`, case E).

The precise version: "... is unrecognized, which declines for an entry marked ANSWERED and refuses for an open one." `:129` lists those refusals, so a careful reader can reconcile the two, and the result is never a write.

**Evidence:** `scripts/lib/git-exec-state.sh:120-122`, `scripts/lib/git-exec-state.sh:144-150`, `test/scripts/git-exec-state.bats:207-208`, `FC1/opt-probe.txt`, `FC1/range-probe.txt`

---

## Claim 9: "ges_baseline ID DIR: one line, exit 0 ... "refuse baseline: ..." (an entry still open, an answers file's reading of one included; a skip, in check_answer's words; a line in no known shape; a heading that is not 7c's; a fault)"

**Location:** `scripts/lib/git-exec-state.sh:126-129`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each listed refusal against the arms at `:135-156`, and the `declined:` word being `check_answer`'s own. Does not establish the wording of every fault message.

Each listed refusal maps to an arm:

- "Still open": `"open $1") ges_refuse` (`:142`).
- "An answers file's reading of one": `:148-149`.
- "A skip, in check_answer's words": `:143` prints the skip text after `skip $1: `.
- "A line in no known shape": `:147`.
- "A heading that is not 7c's": `:137-138`.
- "A fault": `:152-156`.

The probe's refusals show the skip words reproduced verbatim (`FC1/range-probe.txt`, cases B2 to G).

**Evidence:** `scripts/lib/git-exec-state.sh:126-158`, `FC1/range-probe.txt`

---

## Claim 10: "The heading first, so another entry's answer is never read as a reading of this state."

**Location:** `scripts/lib/git-exec-state.sh:136`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four bare-reading arms, where the heading test at `:137` runs before the keep test at `:140`. Does not cover the open, skip and suffix arms, which never check the heading. They refuse whatever the heading says, so no write and no `declined:` can come from them.

```
      [[ "$ANSWER_HEADING" =~ ^"$1 · $GES_SLUG"([0123456789abcdef]{16})$ ]] \
        || { ges_refuse "$1 is not a git exec state entry: ...
      w="${BASH_REMATCH[1]}"
      [[ "$out" == "keep $1" ]] \
```
(`scripts/lib/git-exec-state.sh:137-140`; excerpt ends inside `ges_baseline`, which continues to `:158`, read)

Test 8, "another heading refuses", passed.

**Evidence:** `scripts/lib/git-exec-state.sh:135-141`, `FC1/git-exec-state-bats.txt`

---

## Claim 11: "answer_word (the reader lib) is the one classifier of an answers file's " from PATH:LINE" suffix"

**Location:** `scripts/lib/git-exec-state.sh:144`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every reader of `check_answer`'s output in `scripts/` that tells the suffix apart. Does not cover skill prose that tells the cycle to read the suffix.

The suffix is classified only here:

```
answer_word() {
  case "$1" in "keep $2 from "*|"drop $2 from "*|"done $2 from "*|"unrecognized $2 from "*) printf '%s\n' "${1%% from *}" ;; *) printf '%s\n' "$1" ;; esac
}
```
(`scripts/lib/dev-cycle-read.sh:1510-1512`)

A grep for `answer_word` and `from *` across `scripts/` finds the callers: `git-exec-state.sh:145`, `build-loop.sh:1996` and `:3057`, `rubric-check.sh:333` and `board-answer.sh:235`. None has a glob of its own over ` from `. The `${raw#"$r from "}` expansions at `build-loop.sh:1998` and `:3062` strip a prefix that `answer_word` has already produced. (paraphrased — no quote available because the claim covers the absence of other classifiers: the grep found no other matches.)

**Evidence:** `scripts/lib/dev-cycle-read.sh:1507-1512`, `scripts/lib/git-exec-state.sh:144-149`, `scripts/build-loop.sh:1996-1998`, `scripts/build-loop.sh:3057-3062`

---

## Claim 12: "A bare "keep ID", "drop ID" or "done ID" is an entry marked ANSWERED (row 22), and a line ends " from PATH:LINE" only when the entry is open (row 21; an open entry no file answers prints "open ID"). lib/git-exec-state.sh's ges_baseline relies on both ... (t20, its cases "an open entry a file answers")"

**Location:** `scripts/lib/dev-cycle-read.sh:1434-1437`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every non-skip `echo` in `check_answer`, including the range-line paths from the merge, and the t20 cases it names. Does not establish what other callers (`approval()`, `rubric-check.sh`) need from the property.

`check_answer` prints a non-skip line in only two places:

- `echo "$hit $a"` at `:1563`, reached only when `hit == open` with no Opened: date. That gives `open ID`.
- The final `echo` at `:1622` (quoted in Claim 1b). It adds ` from` only when `hit == open`, and otherwise prints `$hit $a`.

`hit` is ANSWER_AWK's open, keep, drop, done or unrecognized. A bare keep, drop or done therefore comes only from an entry ANSWER_AWK reads as answered.

Range lines feed only `fr` and `src`, not a new `echo`. For an open entry `fr` is only keep, drop or done (`:1588-1589` returns a skip for any other range result). The range probe printed only these shapes or a skip across all ten cases.

t20's cases "an open entry a file answers" exist (`test/scripts/git-exec-state.bats:206-212`), and test 6 passed.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1538-1622`, `test/scripts/git-exec-state.bats:204-212`, `FC1/range-probe.txt`, `FC1/git-exec-state-bats.txt`

---

## Claim 13: contract table rows 21 and 22 list `t20`; the range rows list `t21 t22`; legend "t20 git-exec-state.bats the accept rule is a filter on --check-answer"; "each prefix starts exactly one @test title, which the contract-table case in dev-cycle.bats checks"

**Location:** `scripts/lib/dev-cycle-read.sh:1427-1431`, `scripts/lib/dev-cycle-read.sh:1438-1461`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the merged table's labels, each legend line and the bats case that checks them. Also covers t20 actually exercising rows 21 (open, `R1 ID from SRC`) and 22 (bare `H ID`). Does not establish that t21 and t22 pin every clause of rows 23 to 25, which is main's unit.

The merged rows read `# 21 | H open, SRC set | R1 ID from SRC | t5 t7 t20` and `# 22 | otherwise: ... | H ID | t1 t2 t3 t4 t7 t20` (`:1427-1428`). Rows 23 to 25 carry `t21 t22`, `t21` and `t22` (`:1429-1431`). The legend has `#   t20  git-exec-state.bats  the accept rule is a filter on --check-answer` (`:1459`), and its title starts that way (`test/scripts/git-exec-state.bats:147`).

The contract-table case passed. It counts `@test "PREFIX` matches per legend line and requires exactly 1, and it requires every row label to have a legend line (`test/scripts/dev-cycle.bats:1336-1346`). t20 exercises row 21 through the three "an open entry a file answers" cases and row 22 through every `w` case (`test/scripts/git-exec-state.bats:164`, `:192`, `:211`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1424-1461`, `test/scripts/dev-cycle.bats:1330-1347`, `FC1/contract-table-bats.txt`, `FC1/git-exec-state-bats.txt`

---

## Claim 14: "a caller that reads it (build-loop.sh --approved, lib/git-exec-state.sh's ges_baseline) calls check_answer in its own shell, its output to a file."

**Location:** `scripts/lib/dev-cycle-read.sh:1381-1382`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two named callers. Does not establish that no other caller reads `ANSWER_HEADING`.

Both callers redirect to a file in their own shell: `check_answer "$1" > "$2/answer"; out="$(< "$2/answer")"` (`scripts/lib/git-exec-state.sh:133`) and `check_answer "$1" > "$GATE_TMP/answer"; raw="$(< "$GATE_TMP/answer")"` (`scripts/build-loop.sh:1995`).

**Evidence:** `scripts/lib/git-exec-state.sh:132-133`, `scripts/build-loop.sh:1994-1995`

---

## Claim 15: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them (lib/git-exec-state.sh)"

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1060`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `ges_load` sourcing both files, and GATE_CODE matching them. Does not establish the image-side staging, which needs a host release.

`for f in "$GES_SCAN" "${GES_SCAN%/*}/cc-gitdir.sh"` and `source "$GES_SCAN"` (`scripts/lib/git-exec-state.sh:16-20`). GATE_CODE ends `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$` (`scripts/lib/dev-cycle-read.sh:1064`). Test 10, "staged by install.sh and GATE_CODE", passed.

**Evidence:** `scripts/lib/git-exec-state.sh:14-21`, `scripts/lib/dev-cycle-read.sh:1064`, `FC1/git-exec-state-bats.txt`

---

## Claim 16: "lib/git-exec-state.sh is left out: dev-cycle.sh checks it before use (ges_ok), and it checks the scan it sources (ges_load)."

**Location:** `scripts/d6.sh:50`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both checks. Does not establish d6's other checks.

`ges_ok() { [[ -f "$GES_LIB" && ! -L "$GES_LIB" ]] && bash -n -- "$GES_LIB" 2>/dev/null && source "$GES_LIB"; }` (`scripts/dev-cycle.sh:243`). `ges_load` runs the same tests on the scan and on `cc-gitdir.sh` (`scripts/lib/git-exec-state.sh:16-17`).

**Evidence:** `scripts/dev-cycle.sh:241-243`, `scripts/lib/git-exec-state.sh:14-21`

---

## Claim 17: "mig record-7c-hash-line record 81cc4749eb504322 ... the record template only shows the Git exec state hash line that step 0.4 already has the cycle copy below Main at"

**Location:** `scripts/lib/migrations.sh:168`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fingerprint registry passing, and step 0 item 4 holding the copy rule. Does not establish what older records contain.

Step 0's item 4 is "**The digest**", and its paragraph ends "Copy section 7c's `Git exec state hash:` line, or its NOT checked line, into the record below `Main at:`" (`skills/dev-cycle/SKILL.md:453`). The template line is `skills/dev-cycle/SKILL.md:1313`. `convention-migrations.bats` passed with no `not ok`.

**Evidence:** `skills/dev-cycle/SKILL.md:453`, `skills/dev-cycle/SKILL.md:1313`, `FC1/convention-migrations-bats.txt`

---

## Claim 18: "Section 7c ...: on "changed" or "no baseline" it prints an `Entry heading:` line, `Q-NNN · git-exec-state-` and the hash's first 16 digits."

**Location:** `skills/dev-cycle/SKILL.md:451`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three paths that print the heading: a first run, a missing baseline after a recorded hash, and a change. Does not cover a change that touches only data-only keys, which prints no heading by design.

The heading line is `ges_tail() { ...; [[ -z "$2" ]] || echo "Entry heading: Q-NNN · $GES_SLUG${1:0:16}"; }` (`scripts/lib/git-exec-state.sh:83`). It is called with ENTRY set on the no-baseline paths (`:96`) and with `e=1` on a change (`:104`, `:109`). Tests 1 and 8 passed.

**Evidence:** `scripts/lib/git-exec-state.sh:83-109`, `FC1/git-exec-state-bats.txt`

---

## Claim 19: "The baseline mode is a filter on the answer reader: it writes only when `--check-answer` prints `keep Q-NNN` for the entry ... and its heading names the current hash. That is `--approved`'s check without its answers-file acceptance"

**Location:** `skills/dev-cycle/SKILL.md:452`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Same coverage as Claims 6 and 7. Does not establish the cycle's compliance with the surrounding instructions.

See Claims 6 and 7. The hash pin is `[[ "${h:0:16}" == "$w" ]] || { echo "changed again: ..."` (`scripts/lib/git-exec-state.sh:154`).

**Evidence:** `scripts/lib/git-exec-state.sh:130-158`, `FC1/git-exec-state-bats.txt`, `FC1/range-probe.txt`

---

## Claim 20: "`[1] but hold it` reads `keep`; `keep it` reads `unrecognized`"

**Location:** `skills/dev-cycle/SKILL.md:452`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers OPTION_AWK's reading of the two examples, and of `[1], but revert the hook first`. Does not cover range lines, where any text after the option makes the line unreadable for an open entry (row 23).

`FC1/opt-probe.txt` reads `[1] but hold it -> keep`, `keep it -> unrecognized` and `[1], but revert the hook first -> keep`.

**Evidence:** `scripts/lib/dev-cycle-read.sh` (OPTION_AWK), `FC1/opt-probe.txt`

---

## Claim 21: "For an open entry an answers file answers, `--check-answer` prints the same `keep Q-NNN from PATH:LINE` whatever follows the option, so read the line at PATH:LINE itself."

**Location:** `skills/dev-cycle/SKILL.md:452`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers single `Q-NNN:` lines, whose leading option is taken whatever follows. With the merge's range lines the sentence still holds, because a range line with anything after its option does not answer (it prints a skip, probe case C), so it never reaches "an entry an answers file answers". Does not establish that the cycle reads PATH:LINE as told.

This is the `$fr $a from $src` print (`scripts/lib/dev-cycle-read.sh:1622`), with `fr` coming from OPTION_AWK's leading-token reading (Claim 20). For the range case: `skip Q-001: docs/human-author/answers-r.txt:1, a range line, answers with something other than one plain option ...` (`FC1/range-probe.txt`, case C).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1588-1622`, `FC1/range-probe.txt`

---

## Claim 22: "the baseline mode reads only a closed entry, so it runs at the next iteration"; "A `declined:` line carries `--check-answer`'s word after "reads" (the mode's usage line)"

**Location:** `skills/dev-cycle/SKILL.md:452`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the refusal of any open entry, and the decline word being `${out% "$1"}`. Does not establish the cycle's iteration timing.

Open entries refuse at `scripts/lib/git-exec-state.sh:142` and `:148-149`. The decline line has `reads ${out% "$1"} to --check-answer` (`:141`). The usage line at `scripts/dev-cycle.sh:100-101` names it. The corpus asserts `d` cases on this text (`test/scripts/git-exec-state.bats:57`), and they passed.

**Evidence:** `scripts/lib/git-exec-state.sh:140-149`, `scripts/dev-cycle.sh:98-101`, `FC1/git-exec-state-bats.txt`

---

## Claim 23: "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC"

**Location:** `skills/dev-cycle/SKILL.md:1304-1305`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers consistency with the skill's own date rules. Does not establish what a cycle actually writes; this is skill prose, not code.

The skill dates the record with `date +%F`, local time, and states "the branch name's DATE-HHMM is UTC" (`skills/dev-cycle/SKILL.md:1298-1299`, and `:422` "(UTC time ...)"). West of UTC, a local evening is already the next UTC day, so a local day's file holds branches dated past UTC midnight. East of UTC it holds branches dated before UTC midnight. The sentence says the same.

**Evidence:** `skills/dev-cycle/SKILL.md:422`, `skills/dev-cycle/SKILL.md:1298-1305`

---

## Claim 24: commit 6c96f1b8: "dev-cycle-read.sh loses the two comments that described the removed copy; check_answer itself is unchanged."

**Location:** commit `6c96f1b8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that commit's diff to `scripts/lib/dev-cycle-read.sh`. Does not cover the other commits' messages beyond Claims 25 to 27.

`git show 6c96f1b8 -- scripts/lib/dev-cycle-read.sh` touches comment lines only: two removed blocks ("GES_ENTRY_AWK copies the heading rule ..." and "ges_baseline matches rows 17 to 19 by their wording ...") and one caller list extended. (paraphrased — no quote available because the claim covers the absence of code changes in a diff; the diff output was read whole.)

**Evidence:** `scripts/lib/dev-cycle-read.sh` (`git show 6c96f1b8`)

---

## Claim 25: commit 7de62b97: "ges_baseline checks the 7c heading before the answer's word, so an ID naming another entry refuses instead of printing declined:"; "Host-tool-tested: no — the cc-exit-scan.sh change is comments only"

**Location:** commit `7de62b97`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the heading order (Claim 10) and the cc-exit-scan diff. Does not cover the commit's "Size: 728 code lines" (Claim 27).

Filtering `git show 7de62b97 -- devcontainer-config/cc-exit-scan.sh` to added and removed lines that are not comments leaves only the file header lines. Every changed line is a `#` comment. The heading order is quoted in Claim 10.

**Evidence:** `devcontainer-config/cc-exit-scan.sh` (`git show 7de62b97`), `scripts/lib/git-exec-state.sh:136-141`

---

## Claim 26: merge commit fe2dd03c: "Conflicts: docs/reviews/override-log.md, scripts/lib/dev-cycle-read.sh" (the resolution combined the contract table's test columns and the test list)

**Location:** commit `fe2dd03c`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the resolved `dev-cycle-read.sh` holds both sides: this branch's t20 on rows 21 and 22 and its contract paragraph, and main's rows 23 to 25, changed row 20, t21 and t22. Does not audit the override-log resolution line by line.

Claim 13's quotes show both sides present. The contract-table case passed. The full `git-exec-state.bats`, which loads the merged reader, passed.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1424-1461`, `FC1/contract-table-bats.txt`, `FC1/git-exec-state-bats.txt`

---

## Claim 27: commit 7de62b97: "Size: 728 code lines against main"

**Location:** commit `7de62b97`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers nothing beyond noting the count's existence. Does not establish the count.

The count follows pr-prep step 1a's rule for which lines are "code". This run did not reproduce that rule. Checking it would need that counting command, run at 7de62b97 against the main of that time. (paraphrased — no quote available because the claim concerns a measurement procedure that is not in the scoped files.)

**Evidence:** commit `7de62b97` message; `docs/working/research-2026-12-15-git-exec-state-answer-filter.md` (Review section)

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 1a** (`docs/working/research-2026-12-07-git-exec-state-c2.md:307-309`): it speaks of the range-line reader as "a later roadmap item" whose row-20 backing is "that change's own job". That reader is now on main and in this branch, and row 20 does take a plain range line as backing (probe case B writes). Rewrite it in the present tense and drop the conditional.

### Mostly Accurate
- **Claim 8** (`scripts/lib/git-exec-state.sh:122`): "'seen' or prose is unrecognized, which declines" holds only for an entry marked ANSWERED. For an open entry, a file's `seen` or a range `seen` refuses.

### Unverifiable
- **Claim 27** (commit `7de62b97`): checking "728 code lines" needs pr-prep step 1a's counting command, run at that commit.

---

## Goal-Alignment Note

**Success criterion (verbatim):** a code-fact-check report saved at the output path below, per the code-fact-check skill, with a Commit: fe2dd03c line at the top.

**Answered:**
- All six check areas in the shared context were verified against the code that exercises them: `check_answer`'s every print, `ges_baseline`'s arms, `approval()`, the tests, and an executed range-line probe.
- `check_answer` with range lines prints no new shape, and no ` from` suffix for a closed entry. The filter property held in all 116 corpus cases and all 10 range histories.
- The one drift the merge introduced is the research doc's tense (Claim 1a).

**Out of scope:**
- Size counts in commit messages (Claim 27).
- Line-by-line audit of the override-log merge resolution.
- Historical commit-message statements that later commits superseded, for example b1c37eac's "[2] not accepted" and 84d52584's "[1] or keep alone". These describe their own commits and are not current claims.
- Code-quality concerns.

**Escalate:** none. Nothing here blocks landing. Claim 1a is a doc-tense fix. No prior override row covers it, and its premise is new with the merge.

**Questions / Decisions:** The differential corpus (t20) has no range-line case. The probe in `FC1/range-probe.sh` shows the property holds today. Whether to add range cases to the corpus is the author's call (test-strategy, not a fact-check finding).
