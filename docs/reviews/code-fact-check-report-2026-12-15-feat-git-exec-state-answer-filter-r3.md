Commit: fe2dd03c

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter`)
**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at fe2dd03c (17 files), plus the branch's commit messages (`git log refs/heads/main..HEAD --no-merges`) and merge fe2dd03c; replicate r3 of the final confirming pass, weighted to the six areas in the shared review context
**Checked:** 2026-12-15
**Total claims checked:** 20
**Summary:** 17 verified, 0 mostly accurate, 3 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 33 lines) read first. The one related pattern (line 32: `build-loop.sh --check-answer` named where the option is `scripts/dev-cycle.sh`'s) does not recur: the branch diff has no `build-loop.sh --check-answer`. No claim below matches a logged pattern, and no new fabrication was found, so the log is not changed.

Execution provenance. Every executed claim below cites one or more of these runs. All ran from the stated cwd under `timeout`, and each finished before this report was written. The raw output is in the replicate's scratch directory `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/`. The brief allows only this one file in the worktree, so no copy went to `docs/reviews/execution-logs/`.

- **E1**: `timeout 900 bats test/scripts/git-exec-state.bats`, cwd the worktree, 2026-12-15T22:15:46Z, exit 0 (13/13 ok). Log: `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/ges.log`
- **E2**: `timeout 900 bats -f 'contract table|range line|t20|accept rule' test/scripts/dev-cycle.bats`, cwd the worktree, 2026-12-15T22:17:59Z, exit 0 (4/4 ok, including the contract-table case and main's range-line cases t21 and t22). Log: `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/dc.log`
- **E3**: `timeout 300 bash /tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/probe-range.sh`, cwd a fresh mktemp repo under fc3 (removed at the end), 2026-12-15T22:18:28Z, exit 0. It runs `--check-answer Q-001` and `--git-exec-baseline Q-001` against a 7c entry under eight range-line histories. Log: `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/probe-range.log`
- **E4**: `timeout 120 bash /tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/probe-opt.sh`, cwd a fresh mktemp repo, 2026-12-15T22:18:43Z, exit 0. It runs `--check-answer` for `[1] but hold it`, `keep it` and `[3]`. Log: `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/probe-opt.log`
- **E5**: `timeout 600 bats -f 'accept rule is a filter' count.bats`, cwd fc3, 2026-12-15T22:18:52Z, exit 0. `count.bats` is a scratch copy of `test/scripts/git-exec-state.bats` with `DC` set to the worktree's absolute `scripts/dev-cycle.sh` and decline/refuse counters added. Output: `# NT=116 NW=64 ND=39 NR=13`. Log: `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/count.log`
- **E6**: `git merge-tree --write-tree --name-only fe2dd03c^1 fe2dd03c^2`, cwd the worktree, 2026-12-15 (output read inline, not saved). It reports `CONFLICT (content)` in `docs/reviews/override-log.md` and in `scripts/lib/dev-cycle-read.sh`, and no other conflict. Because the output was not captured to a file, Claim 20 is marked static, with E6 cited only as a navigation aid.

---

## Claim 1: "For an open entry a file answers, `--check-answer` prints the same `keep ID from PATH:LINE` with or without a caveat"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:305`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `check_answer` prints for an open entry when the answers-file line carrying the option has trailing text, for both a single `Q-NNN:` line and a range line. It does not establish anything about closed entries, which Claim 7 covers.
**Legibility-target:** for-author

The sentence was true when written: for a single line, the option rule reads the leading option only. Main's range-line reader, which arrived in the merge fe2dd03c, refuses a range line that has anything after its option. The range branch of `check_answer`:

```bash
# scripts/lib/dev-cycle-read.sh:1610-1631 (excerpt ends :1631; enclosing check_answer continues to :1675 — read)
    if [[ "$id" == *..* ]]; then
      case "$res" in
        keep|drop|done) why="" ;;
        ...
        noted) why="is followed by a line of text (an exception would be written there)" ;;
        ...
        *) why="answers with something other than one plain option ([1], [2] or [3], nothing after it)" ;;
      esac
      ...
      elif [[ "$hit" == open ]]; then
        echo "skip $a: $p:$l, a range line, $why, so it is not read for $a"; return
```

E3 bears this out. `Q-001..002: [1] but revert it` against an open 7c entry prints `skip Q-001: docs/human-author/answers-12-9-26.txt:1, a range line, answers with something other than one plain option ...`, not `keep Q-001 from ...`. A range line followed by a line of text prints the `is followed by a line of text` skip. So "with or without a caveat" now holds only for single `Q-NNN:` lines. The rule's outcome does not change, because a skip also refuses (Claim 8). A precise version would read: "for an open entry a single `Q-NNN:` line answers ...; a range line with text after its option is a skip (check_answer row 23)".

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:305`, `scripts/lib/dev-cycle-read.sh:1610-1631`, `scripts/lib/dev-cycle-read.sh:1426`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/probe-range.log`

---

## Claim 2a: "A later roadmap item has `check_answer` read a range line (`Q-A..B: [N]`) in an answers file."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:309`
**Type:** Staleness / Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tense and the status of the range-line reader: the section describes it as future work, and it is now on the default branch. It does not cover the touch-point account, which is Claim 2b.
**Legibility-target:** for-author

The range-line reader is on main and in this branch through the merge. It is contract rows 23 to 25, the changed row 20, and tests t21 and t22:

```
# scripts/lib/dev-cycle-read.sh:1428
# 23 | H open, a range line (not passed over) with R order, wide, noted, undated or unrecognized | skip ID: P:L, a range line, WHY, ... | t21 t22
```

E2 also shows main's tests passing on this branch ("--check-answer reads a range line in an owner's answers file ..."). The section's heading ("Where a range-line reader would touch this rule") and its conditionals ("which is that change's own job", "If it adds a new printed shape ...") still describe a pending change. They now have answers, recorded in Claim 2b: row 20 accepts a range line as backing, and the range reader added no new printed shape for an answered entry. The revisit trigger at `:277` ("`check_answer` gains a printed shape for an answered entry other than `keep ID` (the range-line reader below)") has therefore not fired. Its parenthetical still points at the section as future work.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:277`, `docs/working/research-2026-12-07-git-exec-state-c2.md:307-309`, `scripts/lib/dev-cycle-read.sh:1425-1430`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/dc.log`

---

## Claim 2b: "The rule touches the reader lib at three points only ... (a new suffix form it leaves unchanged refuses as a line in no known shape). A range line changes which open entries print `keep ID from PATH:LINE`; the rule refuses those until the cycle closes the entry ... After the close, the entry prints `keep ID` only if `check_answer`'s row 20 ... accepts a range line as that backing ... If it adds a new printed shape for an answered entry, `ges_baseline`'s last case arm refuses it"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:309`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers, with main's range reader merged in: the three touch points, refusal of an open range-answered entry, acceptance after a close that cites a range line, refusal when that line later changes, and the no-known-shape arm. It does not establish behavior for a range line last changed in a merge commit (the K caveat on row 24), which E3 did not build.
**Legibility-target:** for-orchestrator-synthesis

The lib's only reader-lib touch points are `check_answer` (its printed line compared whole), `ANSWER_HEADING`, and `answer_word`:

```bash
# scripts/lib/git-exec-state.sh:133-145 (excerpt ends :145; enclosing ges_baseline continues to :158 — read)
  check_answer "$1" > "$2/answer"; out="$(< "$2/answer")"
  case "$out" in
    "keep $1"|"drop $1"|"done $1"|"unrecognized $1")
      [[ "$ANSWER_HEADING" =~ ^"$1 · $GES_SLUG"([0123456789abcdef]{16})$ ]] \
      ...
    *)  # answer_word (the reader lib) is the one classifier of an answers file's " from PATH:LINE" suffix
      out="${out//$'\n'/ }"; w="$(answer_word "$out" "$1")"; ...
      case "$w" in
        "$out") ges_refuse "--check-answer printed a line in no known shape for $1" ;;
```

E3, with an open 7c entry:

- `Q-001..002: [1]` prints `keep Q-001 from docs/human-author/answers-12-9-26.txt:1`, and the baseline mode prints `refuse baseline: ... an answers file answers it (keep from ...), and this mode reads only a closed entry`.
- After a close that cites the range line (`Q-001: [1] (from docs/human-author/answers-12-9-26.txt:1)`, Status ANSWERED), `--check-answer` prints `keep Q-001` and the mode prints `baseline written: <hash>`. Row 20 accepts the range line as backing: the `cl=1` match at `scripts/lib/dev-cycle-read.sh:1636-1637` runs for range rows too.
- If the range line later gains text, it is a row-20 skip; if it later reads `[2]`, it is a row-19 skip. Both refuse.

The `"$out"` arm was not reached by any real output: no range-line history produced a shape other than `open`, `skip`, a bare word, or `WORD ID from P:L`.

**Evidence:** `scripts/lib/git-exec-state.sh:133-151`, `scripts/lib/dev-cycle-read.sh:1507-1512`, `scripts/lib/dev-cycle-read.sh:1634-1675`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/probe-range.log`

---

## Claim 3: "The review's fix round adds two refusing cases ... 116 in all: 64 write, 39 decline and 13 refuse"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:313`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the differential corpus's case count and its outcome split at fe2dd03c. It does not establish the earlier "at 6c96f1b8, 64 of its 114" figure (a different commit) or the "44 of the 64 carry other text" breakdown.
**Legibility-target:** for-orchestrator-synthesis

E5 ran the corpus test from a scratch copy with counters added to `both()` and printed `# NT=116 NW=64 ND=39 NR=13`. "Refuse" here counts `refuse baseline:` and `changed again:` lines; the corpus produced no `changed again:` line (paraphrased — no quote available because the claim is a count over one test run's outcomes, recorded in the log).

**Evidence:** `test/scripts/git-exec-state.bats:147-217`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/count.log`

---

## Claim 4: "Rider: already in the carried skill text (step 9 of `skills/dev-cycle/SKILL.md`), unchanged."

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:134`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the rider sentence (brief criterion 11, UTC branch names against local file dates) arrived in the carry-over commit and was not edited by any later branch commit. It does not cover the record-template line that 7de62b97 added in the same step, which is Claim 16.
**Legibility-target:** for-orchestrator-synthesis

`git log -S'past UTC midnight' refs/heads/main..HEAD -- skills/dev-cycle/SKILL.md` names only `a51fee8b feat(dev-cycle): bring over the git exec-state section from 6df3f0f4`. The sentence stands at `skills/dev-cycle/SKILL.md:1304-1305`: "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC". Its correctness is Claim 15.

**Evidence:** `skills/dev-cycle/SKILL.md:1298-1305`, `docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md:28`

---

## Claim 5: "--git-exec-baseline  write section 7c's baseline ... when --check-answer's reading of Q-NNN is "keep Q-NNN" and the entry's heading is ... One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: Q-NNN's answer ... reads WORD to --check-answer ..." (WORD its drop, done or unrecognized) or "refuse baseline: WHY"."

**Location:** `scripts/dev-cycle.sh:98-101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the write condition, the four line shapes, the WORD set, exit 0 on refusals, and exit 1 on a bad argument. It does not establish the "one line" property when the `ges_run` subshell dies after printing: `ges_run` then adds its own `the check stopped` line, which no test provokes.
**Legibility-target:** for-orchestrator-synthesis

The decline line passes through the reader's own word:

```bash
# scripts/lib/git-exec-state.sh:140-141
      [[ "$out" == "keep $1" ]] \
        || { ges_decline "$1's answer on the default branch reads ${out% "$1"} to --check-answer, not keep ([1] accepts; seen or prose picks no option)"; return; } ;;
```

Argument checking and exit:

```bash
# scripts/dev-cycle.sh:154-155
    --git-exec-baseline) CHECK="$1"; CHECK_ARGS=("${2:-}")
      [[ $# -eq 2 && "${2:-}" =~ ^Q-[0123456789]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }; break ;;
```

E1's corpus asserts the `declined:` prefix with `--check-answer`'s word in every `d` case, and the baseline-mode test asserts exit 1 for `'Q-001 x'`.

**Evidence:** `scripts/dev-cycle.sh:98-101`, `scripts/dev-cycle.sh:154-155`, `scripts/dev-cycle.sh:244-248`, `scripts/lib/git-exec-state.sh:124-162`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/ges.log`

---

## Claim 6: Contract-table test columns after the merge, and "each prefix starts exactly one @test title, which the contract-table case in dev-cycle.bats checks"

**Location:** `scripts/lib/dev-cycle-read.sh:1426-1427`, `scripts/lib/dev-cycle-read.sh:1438-1461`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers t20 on rows 21 and 22, t21/t22 on rows 17, 19, 20 and 23 to 25, the t20 legend line, and the contract-table case passing. It does not establish that each test actually exercises every row that names it, beyond Claims 7 and 8 for t20.
**Legibility-target:** for-orchestrator-synthesis

```
# scripts/lib/dev-cycle-read.sh:1426-1427
# 21 | H open, SRC set | R1 ID from SRC | t5 t7 t20
# 22 | otherwise: H with every file line agreeing, or R1 unrecognized against a recorded H | H ID | t1 t2 t3 t4 t7 t20
# scripts/lib/dev-cycle-read.sh:1459
#   t20  git-exec-state.bats  the accept rule is a filter on --check-answer
```

The t20 legend matches the start of `test/scripts/git-exec-state.bats:147`'s title, "the accept rule is a filter on --check-answer: over one corpus ...". E2's contract-table case ("each legend prefix starts exactly one @test title") passed with the merged table.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1422-1461`, `test/scripts/git-exec-state.bats:147`, `test/scripts/dev-cycle.bats:1330`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/dc.log`

---

## Claim 7: "A bare "keep ID", "drop ID" or "done ID" is an entry marked ANSWERED (row 22), and a line ends " from PATH:LINE" only when the entry is open (row 21; an open entry no file answers prints "open ID"). lib/git-exec-state.sh's ges_baseline relies on both to refuse an open entry (t20, its cases "an open entry a file answers")"

**Location:** `scripts/lib/dev-cycle-read.sh:1434-1437`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every print path in `check_answer` at fe2dd03c, including main's range-line rows 23 to 25 and the range handling inside rows 17, 19 and 20, and the named t20 cases. It does not cover an answers-file PATH that itself contains " from " (not built; answers paths are `docs/human-author/answers-*`).
**Legibility-target:** for-orchestrator-synthesis

The only non-skip prints are at the open-with-no-Opened early return and the final line:

```bash
# scripts/lib/dev-cycle-read.sh:1579 (inside check_answer)
    ANSWER_HEADING="$head"; echo "$hit $a"; return
# scripts/lib/dev-cycle-read.sh:1673-1674 (the unit's last two lines; check_answer ends :1675)
  ANSWER_HEADING="$head"
  if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi
```

The ` from ` suffix therefore requires `hit == open`. A bare word is `hit`, which is `keep`, `drop`, `done` or `unrecognized` only when ANSWER_AWK found the entry ANSWERED. The range code does not add a suffix for an answered entry: it sets `res=unrecognized; rw=" (a range line that $why)"`, and `rw` reaches only the row-17 skip text (`scripts/lib/dev-cycle-read.sh:1630`). E3 confirms this from the outside. Open plus range gives `keep|drop Q-001 from ...`. Closed gives `keep Q-001` or a skip. The test cases "an open entry a file answers seen", "... [2]" and "an open entry a file answers" exist at `test/scripts/git-exec-state.bats:208-213`, and E1 passed.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1538-1675`, `test/scripts/git-exec-state.bats:206-214`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/probe-range.log`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/ges.log`

---

## Claim 8: "for every entry text and history, if ges_baseline writes the baseline, then check_answer on the same commit printed "keep ID" ... It is the pattern of build-loop.sh's approval() without its answers-file acceptance ... "keep ID from PATH:LINE" (an open entry an answers file answers, which approval() takes) refuses until the cycle closes the entry"

**Location:** `scripts/lib/git-exec-state.sh:113-123`
**Type:** Invariant / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the filter property on `ges_baseline`'s only write path, including range-line answers, and the comparison with `approval()`. It does not establish that check_answer's own readings are what the owner meant: text after an option is not read, which is the acknowledged A14 residual.
**Legibility-target:** for-orchestrator-synthesis

The only path to the `mv` at `scripts/lib/git-exec-state.sh:156` passes the `[[ "$out" == "keep $1" ]]` test at `:140`. Every other arm `return`s first (`:142`, `:143`, `:150`). `approval()` takes the answers-file reading through `answer_word` before its case:

```bash
# scripts/build-loop.sh:1996-1999 (excerpt ends :1999; enclosing approval() continues to :2008 — read)
  r="$(answer_word "$raw" "$1")"  # an answers file's answer names it after " from ": the same answer
  ...
  case "$r" in
    "keep $1") ;;
```

`ges_baseline` compares `out` whole, so a `from` line never reaches its write. E1's corpus (116 cases, E5) asserts write ⇔ `keep Q-001`. E3 adds the range-line histories, which the corpus does not hold: no write occurred unless `--check-answer` printed `keep Q-001`.

**Evidence:** `scripts/lib/git-exec-state.sh:113-158`, `scripts/build-loop.sh:1981-2008`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/ges.log`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/probe-range.log`

---

## Claim 9: "answer_word (the reader lib) is the one classifier of an answers file's " from PATH:LINE" suffix"

**Location:** `scripts/lib/git-exec-state.sh:144`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that this lib has no suffix match of its own and calls `answer_word`, and that the repo's other callers of `check_answer`'s suffix use it too. It does not establish that `answer_word`'s glob suits paths containing " from ".
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/dev-cycle-read.sh:1510-1512
answer_word() {
  case "$1" in "keep $2 from "*|"drop $2 from "*|"done $2 from "*|"unrecognized $2 from "*) printf '%s\n' "${1%% from *}" ;; *) printf '%s\n' "$1" ;; esac
}
```

Grepping for `answer_word` finds callers in `scripts/build-loop.sh:1996`, `scripts/build-loop.sh:3057`, `scripts/lib/rubric-check.sh:333`, a comment in `scripts/lib/board-answer.sh:234`, and `scripts/lib/git-exec-state.sh:145`. `git-exec-state.sh` contains no other ` from ` pattern match (paraphrased — no quote available because the claim covers the absence of code, i.e. no other matching grep hit).

**Evidence:** `scripts/lib/git-exec-state.sh:144-150`, `scripts/lib/dev-cycle-read.sh:1507-1512`

---

## Claim 10: ges_baseline's output contract: "declined: ... (a 7c entry answered, and not keep: WORD is check_answer's drop, done or unrecognized ...); "changed again: ..." (the heading pins another state); "refuse baseline: ..." (an entry still open, an answers file's reading of one included; a skip, in check_answer's words; a line in no known shape; a heading that is not 7c's; a fault)"

**Location:** `scripts/lib/git-exec-state.sh:126-129`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed outcome against its arm in `ges_baseline` and the heading-before-word order. It does not establish the wording of every fault message.
**Legibility-target:** for-orchestrator-synthesis

The arms map one to one: `:137-138` is the heading refusal, `:140-141` the decline, `:142` open, `:143` skip passthrough, `:147` no known shape, `:148-149` answers-file readings of an open entry, `:152-156` faults, and `:154` `changed again:`. E1's baseline-mode test asserts the heading refusal for six non-7c slugs and for "another entry's [2]", `changed again:`, and a skip passed through as `refuse baseline: no such entry`.

**Evidence:** `scripts/lib/git-exec-state.sh:126-158`, `test/scripts/git-exec-state.bats:230-258`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/ges.log`

---

## Claim 11: "The baseline mode is a filter on the answer reader: it writes only when `--check-answer` prints `keep Q-NNN` for the entry ... and its heading names the current hash. That is `--approved`'s check without its answers-file acceptance, with the state's hash where a merge entry has the tip."

**Location:** `skills/dev-cycle/SKILL.md:452`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The same property as Claims 8 and 10, stated in the skill. It does not cover the later sentence of the same paragraph, which is Claim 13.
**Legibility-target:** for-orchestrator-synthesis

The code is `[[ "$out" == "keep $1" ]]` at `scripts/lib/git-exec-state.sh:140`, then `[[ "${h:0:16}" == "$w" ]]` at `:154`. `approval()` matches `ANSWER_HEADING` against `merge-STEM-SHA12` (`scripts/build-loop.sh:2005-2006`) after it accepts a `from` reading through `answer_word`. The same evidence as Claim 8 applies.

**Evidence:** `skills/dev-cycle/SKILL.md:452`, `scripts/lib/git-exec-state.sh:137-157`, `scripts/build-loop.sh:1990-2007`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/ges.log`

---

## Claim 12: "The reader decides by the answer's leading option and reads none of the text after an option it takes (`[1] but hold it` reads `keep`; `keep it` reads `unrecognized`) ... a `done` reading (`[3]`, which the entry does not offer)"

**Location:** `skills/dev-cycle/SKILL.md:452`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these three examples in a questions-file entry marked ANSWERED. It does not establish the same reading for an answers-file range line, where text after the option is a skip (Claim 13).
**Legibility-target:** for-orchestrator-synthesis

E4 printed `Q-001: [1] but hold it => keep Q-001`, `Q-001: keep it => unrecognized Q-001` and `Q-001: [3] => done Q-001`.

**Evidence:** `skills/dev-cycle/SKILL.md:452`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/probe-opt.log`

---

## Claim 13: "For an open entry an answers file answers, `--check-answer` prints the same `keep Q-NNN from PATH:LINE` whatever follows the option, so read the line at PATH:LINE itself."

**Location:** `skills/dev-cycle/SKILL.md:452`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `--check-answer` prints for an open 7c entry whose answers-file line has text after its option, for single lines and for range lines, since the merge. It does not cover the instruction that follows. That instruction is still safe: in E3, closing an entry from a plain range line `Q-001..002: [1]` led to `keep Q-001` and a written baseline.
**Legibility-target:** for-author

This is the same drift as Claim 1, in the skill text the cycle acts on. For a single `Q-NNN: [1] but ...` line, the printed reading is still `keep Q-NNN from PATH:LINE`. Since the merge brought main's range reader, a range line with anything after its option, or with a text line under it, prints a skip:

```
# probe-range.log, "open, range [1] with trailing text"
check-answer: skip Q-001: docs/human-author/answers-12-9-26.txt:1, a range line, answers with something other than one plain option ([1], [2] or [3], nothing after it), so it is not read for Q-001
```

The code is the range branch quoted in Claim 1 (`scripts/lib/dev-cycle-read.sh:1610-1631`, row 23). "Whatever follows the option" is therefore true only for a line of the entry's own (`Q-NNN:`). The skill's routing still works for the skip: the `refuse baseline:` / skip routes apply. But a cycle that reads this sentence as "a caveat never changes the printed line" is wrong for range lines. A precise version would read: "for an open entry a `Q-NNN:` line answers, `--check-answer` prints the same `keep Q-NNN from PATH:LINE` whatever follows the option (a range line with text after its option is a skip)". Not covered by any row in `docs/reviews/override-log.md:1144-1158`, which predate the merge.

**Evidence:** `skills/dev-cycle/SKILL.md:452`, `scripts/lib/dev-cycle-read.sh:1428`, `scripts/lib/dev-cycle-read.sh:1610-1631`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/probe-range.log`

---

## Claim 14: "Keep its shape: the installer runs only after all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)"

**Location:** `skills/dev-cycle/SKILL.md:331-332`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count against the PATHS line and the paste's `case "$n" in 11)`. It does not execute the paste, which is host-only.
**Legibility-target:** for-orchestrator-synthesis

PATHS at `skills/dev-cycle/SKILL.md:306` lists eight paths: `scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh`. The paste's loop is `for p in PATHS devcontainer-config/install.sh`, which is nine increments, plus the `cd` and the tip, making 11. It ends `case "$n" in 11) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 11 checks passed"` (`skills/dev-cycle/SKILL.md:326`). `test/scripts/build-loop-orchestrator.bats:639-640` pins PATHS to GATE_CODE.

**Evidence:** `skills/dev-cycle/SKILL.md:306`, `skills/dev-cycle/SKILL.md:326`, `skills/dev-cycle/SKILL.md:331-332`, `test/scripts/build-loop-orchestrator.bats:637-643`

---

## Claim 15: "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC"

**Location:** `skills/dev-cycle/SKILL.md:1304-1305`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the direction of the date skew implied by the skill's own date rules. It does not check what any record file holds.
**Legibility-target:** for-orchestrator-synthesis

The skill dates the record "(`date +%F`, local time; the branch name's DATE-HHMM is UTC)" (`skills/dev-cycle/SKILL.md:1299`) and names the worktree "(UTC time ...)" (`:422`). West of UTC, local time lags UTC, so late-local iterations carry the next UTC date in the file of the earlier local date ("past UTC midnight"). East of UTC the skew runs the other way ("before it"). The brief's signal (`cycle-2026-11-26.md` holding 2026-11-27-0012) matches the west case.

**Evidence:** `skills/dev-cycle/SKILL.md:422`, `skills/dev-cycle/SKILL.md:1298-1305`, `docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md:28`

---

## Claim 16: Record template line "<section 7c's `Git exec state hash:` line or its NOT checked line, as printed, once the digest has the section>" and "Copy section 7c's `Git exec state hash:` line ... into the record below `Main at:`"

**Location:** `skills/dev-cycle/SKILL.md:1313`, `skills/dev-cycle/SKILL.md:453`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the copied line is the one `ges_recorded` greps for, and that the template change has its migration-registry line. It does not establish that past records were never edited.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/git-exec-state.sh:112
ges_recorded() { local f; for f in docs/working/cycles/cycle-*.md; do rawfile "$f" && grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f" && return 0; done; return 1; }
```

`GES_HASHLINE='Git exec state hash:'` (`:10`) is exactly what `ges_tail` prints (`:83`). The registry line is `scripts/lib/migrations.sh:168` (`mig record-7c-hash-line record 81cc4749eb504322 ...`).

**Evidence:** `scripts/lib/git-exec-state.sh:10`, `scripts/lib/git-exec-state.sh:83`, `scripts/lib/git-exec-state.sh:112`, `scripts/lib/migrations.sh:168`, `skills/dev-cycle/SKILL.md:1313`

---

## Claim 17: "dev-cycle-read.sh loses the two comments that described the removed copy; check_answer itself is unchanged."

**Location:** commit `6c96f1b8` message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that 6c96f1b8's diff of `scripts/lib/dev-cycle-read.sh` touches only comment lines. It does not cover later commits, which Claim 7 covers at fe2dd03c.
**Legibility-target:** for-orchestrator-synthesis

`git show 6c96f1b8 -- scripts/lib/dev-cycle-read.sh | grep '^[-+]' | grep -v '^[-+]#'` returns only the `---`/`+++` header lines, so every changed line is a comment (paraphrased — no quote available because the claim covers the absence of non-comment changes; the grep had no other hits).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1372-1382`

---

## Claim 18: "ges_baseline checks the 7c heading before the answer's word, so an ID naming another entry refuses instead of printing declined: (C21); a case in the baseline-mode test." / "Host-tool-tested: no — the cc-exit-scan.sh change is comments only"

**Location:** commit `7de62b97` message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the heading-before-word order with its test, and that 7de62b97's `cc-exit-scan.sh` hunk changes only comment lines. It does not verify the message's "Size: 728 code lines" count.
**Legibility-target:** for-orchestrator-synthesis

The heading test (`scripts/lib/git-exec-state.sh:137-138`) comes before the keep test (`:140`). The test case `entry OPEN "$h" merge-x-0123456789ab; ans 'Q-001: [2]'; bmode` expects `refuse baseline: Q-001 is not a git exec state entry` (`test/scripts/git-exec-state.bats:242-243`), and E1 passed. `git show 7de62b97 -- devcontainer-config/cc-exit-scan.sh`, filtered to non-comment `+`/`-` lines, is empty.

**Evidence:** `scripts/lib/git-exec-state.sh:137-141`, `test/scripts/git-exec-state.bats:242-243`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc3/ges.log`

---

## Claim 19: "test(git-exec-state): the tie test's title says what it reads" and "the d6.sh comment's ges_ok and ges_load claims, which hold as written"

**Location:** commit `6c54e869` message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the title against the test body, and the d6.sh comment (`scripts/d6.sh:50`) against `ges_ok` and `ges_load`. It does not cover the lite-review run the message cites.
**Legibility-target:** for-orchestrator-synthesis

The title, "the skill's 7c lines name each word the cycle routes on, and the lib's source holds each as the start of a printed line" (`test/scripts/git-exec-state.bats:260`), matches its body, which greps the skill paragraph and `grep -qF -e "\"$w" ... git-exec-state.sh` (`:263-265`). The d6.sh comment reads "dev-cycle.sh checks it before use (ges_ok), and it checks the scan it sources (ges_load)". That matches `ges_ok() { [[ -f "$GES_LIB" && ! -L "$GES_LIB" ]] && bash -n ...` (`scripts/dev-cycle.sh:245`) and `ges_load`'s regular-file and `bash -n` loop (`scripts/lib/git-exec-state.sh:16-18`).

**Evidence:** `test/scripts/git-exec-state.bats:260-267`, `scripts/d6.sh:50`, `scripts/dev-cycle.sh:243-245`, `scripts/lib/git-exec-state.sh:14-21`

---

## Claim 20: "# Conflicts: docs/reviews/override-log.md, scripts/lib/dev-cycle-read.sh"

**Location:** commit `fe2dd03c` message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that a re-merge of fe2dd03c's two parents conflicts in exactly those two files. It does not judge the resolution, beyond Claims 6 and 7, which verify the merged contract table and comment block.
**Legibility-target:** for-orchestrator-synthesis

E6 (`git merge-tree --write-tree --name-only fe2dd03c^1 fe2dd03c^2`) printed `CONFLICT (content): Merge conflict in docs/reviews/override-log.md` and `CONFLICT (content): Merge conflict in scripts/lib/dev-cycle-read.sh`, and auto-merged every other file. Its output was read inline and not saved to a file, so this claim is marked static (paraphrased — no quote file available because the merge-tree output was not captured; the two CONFLICT lines are reproduced verbatim above).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1426-1461`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 1** (`docs/working/research-2026-12-07-git-exec-state-c2.md:305`): "prints the same `keep ID from PATH:LINE` with or without a caveat" is true only for a single `Q-NNN:` line. Since the merge, a range line with a caveat is a row-23 skip.
- **Claim 2a** (`docs/working/research-2026-12-07-git-exec-state-c2.md:309`, also `:277`): "A later roadmap item has `check_answer` read a range line" is future tense, but the reader is on main and merged. The section's conditionals now have answers: row 20 accepts a range line as backing, and no new printed shape was added.
- **Claim 13** (`skills/dev-cycle/SKILL.md:452`): "prints the same `keep Q-NNN from PATH:LINE` whatever follows the option" no longer holds for range lines, where text after the option prints a skip. Qualify it to a line of the entry's own.

### Mostly Accurate
None.

### Unverifiable
None.

---

## Goal-Alignment Note

**Success criterion (restated verbatim):** a code-fact-check report saved at the output path below, per the code-fact-check skill, with a Commit: fe2dd03c line at the top.

**Answered:**

- Shared-context item 1: yes. With range lines, `check_answer` still prints a bare word only for an ANSWERED entry and ` from PATH:LINE` only for an open one. Range lines add only skip shapes (rows 23 to 25) and no other printed shape. Executed in E3.
- Item 2: the filter property holds, including range-line histories, and `answer_word` is the lib's only suffix classifier.
- Item 3: the touch-point account holds (2b), but the tense is stale (2a).
- Item 4: the merged test columns hold, and the contract-table case passes.
- Item 5: the skill's accept-rule sentence, the `keep Q-NNN from PATH:LINE` naming (one occurrence) and the record-template rider hold. One sentence of the 7c paragraph is stale for range lines (Claim 13).
- Item 6: the spot-checked commit claims hold, as do the merge's conflict list and the corpus counts (116/64/39/13).

**Out of scope:** whether the two stale sentences need fixing before landing. That is a rubric call; both affect explanation only, and the rule still refuses in every range case run. Also out of scope: earlier commit messages superseded by later commits (for example f9b1bac7's "the entry stays you: fyi"), which are point-in-time records. Size counts in commit messages were not recounted.

**Escalate:** none. Neither stale claim is covered by override-log rows 1144-1158. Both arise from the merge's range-line reader, so they are new premises and not re-filed findings.

**Questions / Decisions:** none for the owner.
