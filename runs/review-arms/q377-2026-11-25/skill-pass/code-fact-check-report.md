# Code Fact-Check Report

**Commit:** e69bb568
**Replication:** k=3
**Repository:** /tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/target-skill
**Scope:** branch `work` at e69bb568 against `main` ad2dcd30 (`git diff main...HEAD`: scripts/board.sh, scripts/lib/board-answer-file.sh, scripts/lib/board-answer.sh, test/scripts/board.bats, guides/cross-project-board.md, docs/working/research-2026-11-24-board-answer-file.md) plus the two commit messages
**Checked:** 2026-11-25
**Total claims checked:** 65
**Summary:** 12 incorrect, 18 mostly accurate, 2 stale, 1 unverifiable, 32 verified

Merged from `code-fact-check-report-r1.md`, `-r2.md` and `-r3.md` (all `Commit: e69bb568`) by most severe verdict. The merge is collation: each claim below is the winning replicate's section, carried verbatim, with three fields added (`Replicate verdicts`, `Replicate annotations`, `Carried from`). Claim numbers and execution IDs (E1, E2, ...) inside a carried section are that replicate's own; the execution tables are at the top of each replicate report.

## Claim 1: "`scripts/board.sh` (161 lines at base)", "`scripts/lib/board-answer.sh` (239)", "`scripts/lib/board-collect.sh` (198)"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:10-12`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three line counts at `main` (ad2dcd30). Does not establish the per-file descriptions on those lines beyond the function names they cite.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 (Claim 1): "Covers the base line counts, the projected ~370 and the HEAD sizes; does not establish anything about S8 beyond the line counts." · r3 (Claim 1): "Covers the three line counts at base ad2dcd30; does not establish the descriptive prose on those lines beyond what Claims 2-3 check."
**Carried from:** r2 Claim 3 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

Command: `git show main:scripts/board.sh | wc -l` → `161`; `git show main:scripts/lib/board-answer.sh | wc -l` → `239`; `git show main:scripts/lib/board-collect.sh | wc -l` → `198`. cwd: the clone. Exit 0. Run at the start of the session, before E1. The output was read inline and was not captured to a file; it can be reproduced with that one command. `read_main`, `open_rows` and `trim` exist at `scripts/lib/board-collect.sh:40`, `:62` and `:176`.

**Evidence:** `scripts/lib/board-collect.sh:40`, `scripts/lib/board-collect.sh:62`, `scripts/lib/board-collect.sh:176`

---

## Claim 2: "FP-118 and FP-159 (errexit surprises around status and read) are the relevant family"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both IDs exist and are errexit patterns; does not establish that the design in fact avoided that family (Claim 34b shows one path that did not).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 (Claim 2): "Covers that both IDs exist and are errexit patterns; does not establish that the code fully avoids that family (see Claim 4b)." · r2 (Claim 2): "Covers that both IDs exist and are errexit patterns about a status and a read. Does not establish that the design fully avoids them (see Claim 41b)."
**Carried from:** r3 Claim 2 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

`docs/failure-patterns.md:260`: `- **FP-118** 2026-08-19 symptom:exit-5-dead-code-pipeline-status-kills-shell-under-errexit`; `docs/failure-patterns.md:301`: `- **FP-159** 2026-09-12 symptom:read-at-eof-under-errexit-kills-script-before-abort-message`.

**Evidence:** `docs/failure-patterns.md:260`, `docs/failure-patterns.md:301`

---

## Claim 3: "**Branch:** feat/board-answer-file"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:3`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether this clone holds a branch by that name. Does not establish what the branch was called in the authoring repo.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Unverifiable · r3=— · single-replicate detection
**Replicate annotations:** none
**Carried from:** r2 Claim 1 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

`git branch -a` in the clone lists only `main` and `* work`. The review clone may have renamed the branch, so this cannot be settled here. The claimed base, `ad2dcd30`, does match `git rev-parse main`.

**Evidence:** `docs/working/research-2026-11-24-board-answer-file.md:3`

---

## Claim 4: "`board-answer.sh` would reach ~370 of ~400 lines"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:20`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic: the branch's board-answer.sh plus the new lib. Does not establish S8's cap itself.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none
**Carried from:** r2 Claim 4 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

`wc -l` gives 275 for `scripts/lib/board-answer.sh` and 94 for `scripts/lib/board-answer-file.sh`, and 275 + 94 = 369.

**Evidence:** `scripts/lib/board-answer.sh:1-275`, `scripts/lib/board-answer-file.sh:1-94`

---

## Claim 5: "a `WANT_SLUG` input checked inside `answer` against the slug from the same `open_rows` read the write uses … It runs after the route checks, so an absent or watch entry keeps its own, clearer refusal."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the ordering of the slug guard against the watch, open-entry and route checks, and that the slug and the rewritten file come from one `read_main`; does not establish that a listing's printed slug always byte-equals `open_rows`' slug after the scrub (the scrub removes control characters only, so it can differ only for a slug holding one).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 (Claim 3): "Covers the order of the checks inside `answer` and that the slug comes from the same `read_main` the rewrite uses; does not establish anything about concurrency with other writers, which the later update-ref compare-and-swap covers." · r2 (Claim 5): "Covers the order of the watch, answered-state, absent and route refusals relative to the slug guard inside `answer`. Does not establish the earlier refusals (text, identity, registry), which also come before it."
**Carried from:** r3 Claim 3 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

```bash
# scripts/lib/board-answer.sh:203-206
  mkdir "$d"; read_main "$d" || nope "$WHY"
  while IFS=$'\t' read -r x route slug; do [[ "$x" == "$QID" ]] && break; route=""; done < <(open_rows)
  oslug="$slug"
  case "$route" in deferred|trigger) nope "$QID is a watch in watching.md, not an owner question" ;; esac
```
```bash
# scripts/lib/board-answer.sh:215-219
  [[ -n "$route" ]] || nope "$QID is not an open entry of $f (questions-archive.md holds it)"
  [[ "$route" == you:* ]] || nope "$QID's route is $route, not an owner (you:) route"
  # answer-file's stale-file guard: the line's slug is the entry's on main.
  [[ -z "${WANT_SLUG:-}" || "$WANT_SLUG" == "$oslug" ]] \
```
(excerpt ends :219; enclosing answer() continues to :275 — read). The rewrite at `:233` reads `"$d/questions.md"`, the same `$d` that `read_main` filled at `:203`.

**Evidence:** `scripts/lib/board-answer.sh:186-275`, `scripts/lib/board-collect.sh:40-62`

---

## Claim 6: "`local -` restores the caller's options, so the file's loop can call it under `set +e` and read a 1."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:24`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers run_answer's `return "$rc"` paths, which hold when answer itself exits 0, 1 or 3. Does not hold for run_answer's "stopped before moving" path, where the caller never reads a 1 (Claim 41b).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate (compound) · r3=Verified (compound)
**Replicate annotations:** r3 (Claim 4): "Covers the path where `answer` itself exits 1 (`nope`) and `run_answer` returns it; does not establish that every not-written outcome reaches the caller as a 1 (the rc>1 branch kills the caller instead, Claim 34b)."
**Carried from:** r2 Claim 6 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

E2 shows `answer exit 1 -> run_answer rc=1; errexit now: off`, so `local -` does give back `set +e`. For an `answer` exit above 1 with no `$TMP/moved`, the loop never reads a 1: the process exits 1 inside run_answer (E2: no line printed after the `NOT WRITTEN … the board stopped (exit 3)` block, and the probe exits 1). The precise version: "the loop reads 0, 1 or 3 when answer exits with one of them. On any other exit before main moved, the whole run ends with exit 1."

**Evidence:** `scripts/lib/board-answer.sh:173-184`, `$FC/p1/out.txt`, `$FC/p1/out2.txt`

---

## Claim 7: the same sentence, for the "board stopped (exit N) before moving" path

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:24`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the branch `run_answer` takes when `answer` exits with a status other than 0, 1 or 3 before the ref moved; does not establish how often an unmodelled failure occurs in practice (any `git` failure under `set -e`, such as exit 128, reaches it).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Mostly accurate (compound) · r3=Verified (compound)
**Replicate annotations:** r3 (Claim 4): "Covers the path where `answer` itself exits 1 (`nope`) and `run_answer` returns it; does not establish that every not-written outcome reaches the caller as a 1 (the rc>1 branch kills the caller instead, Claim 34b)."
**Carried from:** r1 Claim 4b (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r1.md`)

```bash
# scripts/lib/board-answer.sh:176-183
  set +e; ( set -e; answer ); rc=$?; set -e
  if [[ -e "$TMP/moved" && $rc -ne 0 && $rc -ne 3 ]]; then
    echo "board: $PROJ's main has the answer, but the board stopped after writing it (exit $rc)" >&2; return 0
  fi
  if [[ $rc -gt 1 && ! ( $rc -eq 3 && -e "$TMP/moved" ) ]]; then
    ( nope "the board stopped (exit $rc) before moving $PROJ's main" ); return 1
  fi
```
(excerpt ends :183; enclosing run_answer() continues to :184 — read)

`:176` turns errexit back on inside `run_answer`. `nope` always `exit 1`s (`:26`), so the subshell `( nope … )` fails and errexit ends the whole shell with status 1. The `return 1` never runs, and the caller's loop never reads a 1. In E4 the loop printed the NOT WRITTEN block once and then stopped (exit 1). It never printed `loop 1: run_answer returned …` or `reached the end`.

**Evidence:** `scripts/lib/board-answer.sh:23-27`, `:173-184`, `SC/probe1/out.txt`

---

## Claim 8: "`--dry-run`: a `DRY` input that stops `answer` after its last check and before `git hash-object -w`, so a dry run reports the real verdicts and writes no object …; `log_run` writes nothing on a dry run."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stop position, the absence of new objects, commits and run-log lines; does not establish that the dry run's verdict always equals the real run's. The checks that can only run after a write (the new commit's diff-tree post-condition, the cycle reader's re-read of the new commit, the compare-and-swap `update-ref`, the in-place `mv`) are not run.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate (compound) · r3=Mostly accurate (compound)
**Replicate annotations:** r1 (Claim 5a): "Covers the position of the stop, the absence of objects, commits and run-log lines, and that nothing before the stop writes to the repo (only `$TMP` is written); does not establish which checks a dry run skips (Claim 5b)."
**Carried from:** r3 Claim 5 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

The stop sits after the last pre-write check and before the first write:
```bash
# scripts/lib/board-answer.sh:235-241
  [[ $(wc -c < "$d/new") -eq $(($(wc -c < "$d/questions.md") + ${#LINE} + 5)) ]] \
    && awk "$ALLOW_AWK" "$d/questions.md" "$d/new" || nope "the rewritten file changes more than the answer line and Status"
  if [[ -n "${DRY:-}" ]]; then  # every check passed; the first write is next
    printf 'WOULD WRITE to %s: %s on %s%s\n%s\n' "$p" "$slug" "$MAIN" "${W:+, in place in $R}" "$LINE"; exit 0
  fi
  # Plumbing only: no checkout, status or filter; a temporary index outside the repo.
  blob="$(git hash-object -w --no-filters --stdin < "$d/new")"
```
(excerpt ends :241; enclosing answer() continues to :275 — read). The checks at `:248-254` (`nope "the new commit changes more than $f"`, `nope "the cycle's reader does not read the new commit …"`, `nope "… compare-and-swap lost …"`) come after it. E1/E2 test 50 passed: `still alpha && still beta`, an unchanged `count-objects -v`, and no `runs.log`. Precise version: "stops after every check that can run without writing".

**Evidence:** `scripts/lib/board-answer.sh:235-275`, `test/scripts/board.bats:869-883`, E1, E2

---

## Claim 9: "`--dry-run`: a `DRY` input that stops `answer` after its last check and before `git hash-object -w`, so a dry run reports the real verdicts and writes no object …; `log_run` writes nothing on a dry run."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stop position, the absence of new objects, commits and run-log lines; does not establish that the dry run's verdict always equals the real run's. The checks that can only run after a write (the new commit's diff-tree post-condition, the cycle reader's re-read of the new commit, the compare-and-swap `update-ref`, the in-place `mv`) are not run.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate (compound) · r3=Mostly accurate (compound)
**Replicate annotations:** r1 (Claim 5b): "Covers which refusals a dry run can and cannot report; does not establish how likely the skipped post-conditions are to fail."
**Carried from:** r3 Claim 5 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

The stop sits after the last pre-write check and before the first write:
```bash
# scripts/lib/board-answer.sh:235-241
  [[ $(wc -c < "$d/new") -eq $(($(wc -c < "$d/questions.md") + ${#LINE} + 5)) ]] \
    && awk "$ALLOW_AWK" "$d/questions.md" "$d/new" || nope "the rewritten file changes more than the answer line and Status"
  if [[ -n "${DRY:-}" ]]; then  # every check passed; the first write is next
    printf 'WOULD WRITE to %s: %s on %s%s\n%s\n' "$p" "$slug" "$MAIN" "${W:+, in place in $R}" "$LINE"; exit 0
  fi
  # Plumbing only: no checkout, status or filter; a temporary index outside the repo.
  blob="$(git hash-object -w --no-filters --stdin < "$d/new")"
```
(excerpt ends :241; enclosing answer() continues to :275 — read). The checks at `:248-254` (`nope "the new commit changes more than $f"`, `nope "the cycle's reader does not read the new commit …"`, `nope "… compare-and-swap lost …"`) come after it. E1/E2 test 50 passed: `still alpha && still beta`, an unchanged `count-objects -v`, and no `runs.log`. Precise version: "stops after every check that can run without writing".

**Evidence:** `scripts/lib/board-answer.sh:235-275`, `test/scripts/board.bats:869-883`, E1, E2

---

## Claim 10: "`DRY` and `WANT_SLUG` are set by `board.sh` before use, never inherited from the environment, so a single answer is never a dry run."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:28`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the environment and the `scrub_reexec` re-exec for both modes. Does not establish anything about other globals the libs read (TMP, REG, IDENT).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r1 (Claim 6): "Covers the environment variables `DRY` and `WANT_SLUG` reaching a single `answer`; does not establish anything about other inherited variables."
**Carried from:** r2 Claim 8 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

`scripts/board.sh:73` reads `DRY="" WANT_SLUG="" AFILE=""`. It runs after `scrub_reexec` (`:69`), which re-execs `bash "$self" "$@"` with the environment intact (`scripts/lib/dev-cycle-read.sh:142-147`). Nothing reads either variable between process start and `:73`. E3 P2 ran `DRY=1 WANT_SLUG=bogus` with `answer alpha Q-001 '[1]'`, and the result was `status=0` with a new commit `docs(questions): answer Q-001 from the board`.

**Evidence:** `scripts/board.sh:69-78`, `scripts/lib/dev-cycle-read.sh:142-147`, `$FC/bats/probe.log`

---

## Claim 11: "Duplicate key: the project's registry line when exactly one matches …, else the header text; the ID." / "A duplicate prints `NOT WRITTEN … answered more than once` without a paste line" / "An `IGNORED LINE`, or a file with no answered line, makes the exit 1"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:29-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the key, the duplicate message and the exit-1 rule; does not establish the exit when a later answer aborts the run (Claim 21).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none
**Carried from:** r1 Claim 7 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r1.md`)

`scripts/lib/board-answer-file.sh:61` reads `k="$([[ $M -eq 1 ]] && printf '%s' "$P" || printf '?%s' "$proj") $E_ID"`. `:70` prints `NOT WRITTEN to %s: %s is answered more than once in this file (lines %s), so none of them is written` with no paste line, and `:84` reads `[[ $st -eq 3 ]] || [[ $nw -eq 0 && $ig -eq 0 && ${#lns[@]} -gt 0 ]] || st=1`. In E1 the duplicate test ("lines 2 and 4") and the IGNORED / no-answer test (exit 1) passed.

**Evidence:** `scripts/lib/board-answer-file.sh:47-94`, `SC/bats-answer-file.log`

---

## Claim 12: "A duplicate prints `NOT WRITTEN … answered more than once` without a paste line"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the duplicate branch of answer_file. Does not establish anything about the other NOT WRITTEN sources (those go through `nope` and do print a paste line).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none
**Carried from:** r2 Claim 9 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

```bash
# scripts/lib/board-answer-file.sh:69-72
    if [[ "$lines" == *" and "* ]]; then
      printf 'NOT WRITTEN to %s: %s is answered more than once in this file (lines %s), so none of them is written\n' "$PROJ" "$QID" "$lines"
      nw=$((nw + 1)); continue
    fi
```
(excerpt ends :72; enclosing answer_file() continues to :94 — read)

**Evidence:** `scripts/lib/board-answer-file.sh:47-94`

---

## Claim 13: "An `IGNORED LINE`, or a file with no answered line, makes the exit 1"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers runs where every line returns from run_answer and none was written behind. Does not establish what happens when a 3 also holds, which outranks this as designed.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** r3 (Claim 6): "Covers the exit when no line earned a 3; does not establish the outcome when a 3 coexists (3 wins, by design)."
**Carried from:** r2 Claim 10 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

`scripts/lib/board-answer-file.sh:84` reads `[[ $st -eq 3 ]] || [[ $nw -eq 0 && $ig -eq 0 && ${#lns[@]} -gt 0 ]] || st=1`. E1 test 2 asserts `1 written, 0 not written, 4 ignored lines; exit 1`, and for a file with no answered line, `holds no answered line` with `exit 1`.

**Evidence:** `scripts/lib/board-answer-file.sh:83-94`, `$FC/bats-answer-file.log`

---

## Claim 14: "a slug with a blank, single blanks, or a missing colon after a slug followed by text is IGNORED, never a silent skip"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:32`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the missing-colon case where the text has no blank between it and the slug. Single blanks between columns and a blank between slug and text are IGNORED as claimed.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Incorrect · r3=Verified (compound)
**Replicate annotations:** r3 (Claim 7): "Covers answered lines of each named shape. It does not establish what happens to *unanswered* listing lines with such slugs. The claim does not speak to them, but the guide does (Claim 12): an untouched entry whose slug holds a blank is IGNORED (exit 1), and an untouched entry whose slug holds `:` is parsed as an answer and comes back NOT WRITTEN, so neither entry can ever be answered through `answer-file`."
**Carried from:** r2 Claim 11a (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

When the last column holds no colon, entry_line returns 1 (skipped) for any token with no blank in it:
```bash
# scripts/lib/board-answer-file.sh:40-42
  if [[ "$rest" != *:* ]]; then
    [[ "$rest" =~ ^[^[:space:]]+$ ]] && return 1 || return 2
  fi
```
(excerpt ends :42; enclosing entry_line() continues to :45 — read)

So `run-the-paste[2]` (a missing colon, with text after the slug) is skipped silently. In E3 P3, a file holding `pick-a-name: [1]` and `run-the-paste[2]` printed only the Q-001 WRITTEN block and `1 written, 0 not written, 0 ignored lines; exit 0`. The Q-002 answer was dropped with no IGNORED line and with exit 0.

**Evidence:** `scripts/lib/board-answer-file.sh:33-45`, `scripts/lib/board-answer-file.sh:55-56`, `$FC/bats/probe.log`

---

## Claim 15: "a slug with a blank, single blanks, or a missing colon after a slug followed by text is IGNORED, never a silent skip. A slug holding `:` would mis-split, and then the stale guard refuses it (fail closed)."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers answered lines of each named shape. It does not establish what happens to *unanswered* listing lines with such slugs. The claim does not speak to them, but the guide does (Claim 12): an untouched entry whose slug holds a blank is IGNORED (exit 1), and an untouched entry whose slug holds `:` is parsed as an answer and comes back NOT WRITTEN, so neither entry can ever be answered through `answer-file`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2 (Claim 11b): "Covers the hypothetical mis-split. It is also unreachable from a real listing. Does not establish anything about slugs in a hand-written file."
**Carried from:** r3 Claim 7 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

E3: `pick a name: [1]` gives `rc=2` (IGNORED). `pick-a-name [1]` and single-blank columns give rc 2 (also test 829). `a:b` gives `rc=0 slug=[a] text=[b]`. The guard compares `WANT_SLUG` with `oslug` by equality (`scripts/lib/board-answer.sh:218`). A slug split at its first `:` is a strict prefix of the real slug, so it can never be equal, and the line fails closed. `questions.sh` keeps whatever follows ` · ` in the heading as the slug (`scripts/questions.sh:228-230`: `split(line, parts, " · ")` … `slug = parts[2]`), and `check` only refuses an empty one (`:418`). Blanks and colons in slugs therefore pass check.

**Evidence:** `scripts/lib/board-answer-file.sh:33-45`, `scripts/lib/board-answer.sh:218-219`, `scripts/questions.sh:213-233`, `scripts/questions.sh:418`, E3

---

## Claim 16: "The answers file is read by its real path, resolved before `cd /`; an unreadable path is exit 2."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a missing path and a non-file path (both refused with exit 2), resolved at `board.sh:75` before `cd /` at `:84`; does not establish behaviour if the file changes between resolution and read (not claimed).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Carried from:** r3 Claim 8 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

```bash
# scripts/board.sh:74-78
if [[ "${1:-}" == answer-file ]]; then
  AFILE="$(realpath -e -- "$2" 2>/dev/null)" && [[ -f "$AFILE" && -r "$AFILE" ]] || die "refusing to run: $2 is not a readable file"
  # shellcheck disable=SC2034  # read by answer and answer_file
  [[ $# -eq 2 ]] || DRY=1
fi
```
`die` exits 2 (`:52`). Test 885 asserts the `none.txt` refusal with status 2, and it passed in E1.

**Evidence:** `scripts/board.sh:52`, `scripts/board.sh:70-84`, `test/scripts/board.bats:885-901`, E1

---

## Claim 17: "See the commit log on this branch for the test runs (touched suite, hermeticity lint, health check, confinement probe)."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:45`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the content of both commit messages on `main..HEAD`; does not establish whether those runs happened (only that the cited place does not record them).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1 (Claim 10): "Covers the two commits on `main..HEAD`; does not establish whether the runs happened, only that the commit log does not record them." · r2 (Claim 13): "Covers the full bodies of both branch commits. Does not establish whether those runs took place."
**Carried from:** r3 Claim 9 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

`git log main..HEAD` holds two commits, e69bb568 and 54b7b020. Their bodies are a summary paragraph, `Confidence:`/`Notes:` lines and trailers. Neither mentions a suite run, `hermeticity-lint`, `health-check.sh` or `confine-tests.sh` (paraphrased — no quote available because the claim is about absence; the full bodies are short and were read in full via `git log --format=%B main..HEAD`). The brief requires these runs (`docs/working/briefs/2026-11-24-board-answer-file.md:20`). As written, the Verification section points to nothing. Fix: record the runs and their exits in the doc or in a commit body. The E2 run in this check passed 51/51 for `board.bats`. The lint, health check and confinement probe were not run here.

**Evidence:** `git log main..HEAD`, `docs/working/research-2026-11-24-board-answer-file.md:43-45`, `docs/working/briefs/2026-11-24-board-answer-file.md:20`

---

## Claim 18: "… `lib/board-answer.sh` (writing an answer) and `lib/board-answer-file.sh` (reading an answers file) it needs beside it; with any of them missing it refuses to run (exit 2)"

**Location:** `guides/cross-project-board.md:5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the missing-file refusal for the listing, `answer` and `answer-file` modes; does not establish the rest of that paragraph (unchanged prose about hardening).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 (Claim 11): "Covers the refusal for each lib in all three modes; does not establish anything about `install.sh`'s payload, which the diff does not touch." · r2 (Claim 14): "Covers the missing-file refusal for the new lib in all three modes. Does not establish install.sh's payload (not read)."
**Carried from:** r3 Claim 10 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

`scripts/board.sh:53-55` loops over `"$QS" "$LIB" "$HF" "$COLLECT" "$ANSWER" "$AFILE_LIB"` with `[[ -f "$f" ]] || die "refusing to run: $f is missing …"`, before any argument check. Test 162 removes each lib in turn and asserts exit 2 for `list`, `answer` and `file`. It passed in E2. E1 did not run it, because its name does not contain "answer-file".

**Evidence:** `scripts/board.sh:51-55`, `test/scripts/board.bats:162-182`, E2

---

## Claim 19: "`2`: … arguments other than the `answer` and `answer-file` forms below (or an answers file that is not a readable file)" / "`3` (`answer` and `answer-file` only)"

**Location:** `guides/cross-project-board.md:62-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refused argument shapes tested (none, `--wet`, an extra word, a missing file) and an exit 3 from `answer-file`; does not establish exit 3 surviving an aborted run (Claim 21).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3 (Claim 11): "Covers the argument and file refusals and that both modes can exit 3; does not establish the 3 > 1 ordering in `answer-file` (Claim 18)."
**Carried from:** r1 Claim 12 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r1.md`)

`scripts/board.sh:56-57` refuses anything outside `$# -eq 0`, `answer` with 4 arguments, or `answer-file` with 2 arguments (or 3 ending in `--dry-run`). E1's last test asserts exit 2 for `""`, `"$f --wet"` and `"$f --dry-run x"`, and exit 3 under the `mv` shim. Both passed.

**Evidence:** `scripts/board.sh:56-58`, `SC/bats-answer-file.log`

---

## Claim 20: "`3` (`answer` and `answer-file` only): the answer is on main, but the checkout that has `main` out could not be brought level with it; the repair is printed"

**Location:** `guides/cross-project-board.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that exit 3 means written-behind, with the repair printed. Does not establish that answer-file always exits 3 when this holds (Claim 25).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none
**Carried from:** r2 Claim 16 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

`behind()` prints the repair and calls `exit 3` (`scripts/lib/board-answer.sh:124-133`). answer_file maps that 3 to `st=3` (`scripts/lib/board-answer-file.sh:79`). E1 test 6 shows `WRITTEN to …alpha on main, but its checkout … is behind` and `exit 3`.

**Evidence:** `scripts/lib/board-answer.sh:124-133`, `scripts/lib/board-answer-file.sh:77-81`, `$FC/bats-answer-file.log`

---

## Claim 21: "A `== PATH` header sets the project …, matched against the registry as `answer`'s `PROJECT` is" / "An entry line is `Q-NNN`, two or more blanks, the route, two or more blanks, the slug, then `: TEXT`."

**Location:** `guides/cross-project-board.md:111-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers header matching and column splitting; does not establish the trailing-colon-with-no-text case (it parses as an answer and `answer` then refuses it as empty, Claim 30).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2 (Claim 17): "Covers header matching and the column split for the listing's own routes. Does not establish anything about routes that are absent from the listing."
**Carried from:** r1 Claim 13 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r1.md`)

`scripts/lib/board-answer-file.sh:53` reads `if [[ "$l" =~ ^==\ +(.+)$ ]]; then proj="${BASH_REMATCH[1]}"`, and `:67` passes `PROJ="${projs[i]}"` to `run_answer`, which runs `answer`'s `project_line`. The route column holds one blank (`you: judgment`), and `:38-39` (`[[ "$rest" == *"  "* ]]`, `rest="${rest#*  }"`) splits on the first double blank. E6 parsed `Q-001  you: walkthrough  s: t` (a 16-character route followed by exactly two blanks) as `slug=[s] text=[t]`.

**Evidence:** `scripts/lib/board-answer-file.sh:33-63`, `SC/probe3/out.txt`

---

## Claim 22: "Skipped, with nothing printed: blank lines, an entry with no `: TEXT`, and every other line the board prints (…)" / "Anything else prints `IGNORED LINE N: …`, so a typo (…) is never dropped silently."

**Location:** `guides/cross-project-board.md:113-114`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every line shape `render_text`, `collect_repo`, `harness-feedback.py pending` and the footer print, checked against `board_line` in both directions; does not establish stderr lines (not in a `> file` capture).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate (compound)
**Replicate annotations:** r2 (Claim 18): "Covers every stdout line the listing prints: render_text, board-collect's WHY texts, harness-feedback.py's `feedback…` lines, and the footer. Does not establish anything about stderr lines, which `>` does not save."
**Carried from:** r3 Claim 12 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

Every line the listing prints to stdout is skipped or read as a header. `main DATE · 1 open watch` / `… watches`, `feedback: …`, `feedback UNREADABLE/NOT COMPARED …`, `weekly: …`, `UNREADABLE …`, `no questions doc on main: …`, `REGISTRY LINE …`, the footer, `To answer: …`, `feedback not compared: …` and `board: the registry … lists no project` all matched in E3 or in test 808. Two residues remain:
1. *An unanswered entry is not always skipped.* `entry_line` returns 1 (skip) only when the slug matches `^[^[:space:]]+$` (`scripts/lib/board-answer-file.sh:41`: `[[ "$rest" =~ ^[^[:space:]]+$ ]] && return 1 || return 2`). An untouched entry whose slug holds a blank therefore prints IGNORED and makes the exit 1. An untouched entry whose slug holds `:` is sent as an answer and comes back NOT WRITTEN (E3: `a:b` gives `rc=0 slug=[a] text=[b]`). `questions.sh check` accepts both slug shapes (Claim 7).
2. *Some lines the board does not print are skipped silently.* The patterns are prefixes (`scripts/lib/board-answer-file.sh:24`: `[[ "$l" =~ ^(feedback|weekly)[\ :] ]] && return 0`, and `UNREADABLE*`). E3 shows `feedback typo Q-001: x`, `UNREADABLEx` and `weekly:whatever` all skipped. No `Q-NNN` entry line can match these prefixes, so no answer is lost this way.

Precise version: "an entry with no `: TEXT` whose slug has no blank or colon".

**Evidence:** `scripts/lib/board-answer-file.sh:19-45`, `scripts/board.sh:110-127`, `scripts/board.sh:162-173`, `scripts/lib/board-collect.sh:92-130`, `scripts/harness-feedback.py:584-621`, E3

---

## Claim 23: "Anything else prints `IGNORED LINE N: …`, so a typo (a missing colon, single blanks between the columns, an answer above any header) is never dropped silently."

**Location:** `guides/cross-project-board.md:114`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a missing colon where the text has no blank between it and the slug. Single blanks, an answer above any header, and a missing colon followed by a blank are IGNORED as stated.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate (compound)
**Replicate annotations:** r1 (Claim 15): "Covers lines that are neither listing lines nor entries; does not establish whether an owner would ever type such a line." · r3 (Claim 12): "Covers every line shape `render_text`, `collect_repo`, `harness-feedback.py pending` and the footer print, checked against `board_line` in both directions; does not establish stderr lines (not in a `> file` capture)."
**Carried from:** r2 Claim 19 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

This is the same mechanism as Claim 11a (`scripts/lib/board-answer-file.sh:40-42`: a colon-free last column with no blank returns 1, which is skipped). E3 P3: `   Q-002  you: terminal     run-the-paste[2]` was dropped with no IGNORED line, and the run printed `1 written, 0 not written, 0 ignored lines; exit 0`. An owner who trusts "never dropped silently", or the exit 0, would believe Q-002 was answered.

**Evidence:** `scripts/lib/board-answer-file.sh:40-42`, `scripts/lib/board-answer-file.sh:56`, `$FC/bats/probe.log`

---

## Claim 24: "Each answer goes through `answer` itself, with every check above, and prints its `WRITTEN` or `NOT WRITTEN` lines (a `NOT WRITTEN` with the line to paste)."

**Location:** `guides/cross-project-board.md:115`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers non-duplicate answered lines; does not hold for duplicate lines, which never reach `answer` and print a NOT WRITTEN with no paste line.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1 (Claim 16): "Covers which answered lines reach `answer` and what they print; does not establish the abort path's effect on later lines (Claim 21)."
**Carried from:** r3 Claim 13 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

```bash
# scripts/lib/board-answer-file.sh:69-72
    if [[ "$lines" == *" and "* ]]; then
      printf 'NOT WRITTEN to %s: %s is answered more than once in this file (lines %s), so none of them is written\n' "$PROJ" "$QID" "$lines"
      nw=$((nw + 1)); continue
    fi
```
(excerpt ends :72; enclosing answer_file() continues to :94 — read). The research record says this is deliberate (`:30`), but the guide's parenthesis reads as universal. It should say "(except a duplicate, which prints no paste line)".

**Evidence:** `scripts/lib/board-answer-file.sh:64-82`, `docs/working/research-2026-11-24-board-answer-file.md:30`

---

## Claim 25: "**Stale file:** the slug on the line must be the entry's slug on main, or the line is refused (`NOT WRITTEN … slug differs`)."

**Location:** `guides/cross-project-board.md:116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a line whose ID is open with a different slug. Does not establish anything about a line whose ID is gone or answered, which gets its own earlier refusal (Claim 5).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3 (Claim 14): "Covers the refusal and its paste line; does not establish detection of a stale file whose ID was reused with the *same* slug (equality is the only test)."
**Carried from:** r2 Claim 21 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

`oslug` is the slug from the same `open_rows` read (`scripts/lib/board-answer.sh:204-205`), compared at `:218-219`. E1 test 3 asserts `NOT WRITTEN to alpha: slug differs: the line says old-name, Q-001 on main is pick-a-name`, then the paste line, with main unmoved.

**Evidence:** `scripts/lib/board-answer.sh:203-219`, `$FC/bats-answer-file.log`

---

## Claim 26: "**Twice:** the same project (by its registry line) and ID answered on two lines refuses both; the other lines still run."

**Location:** `guides/cross-project-board.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers duplicate detection by registry line (name and path forms) and that other lines run in the normal case; does not establish that other lines run when an earlier line takes `run_answer`'s abort path (Claim 34b).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (Claim 22): "Covers name-vs-path duplicates, where one registry line matches. Does not establish anything about ambiguous names (M≠1), which are keyed by header text and then refused by `answer`'s registry check."
**Carried from:** r3 Claim 15 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

The key is built from `project_line`'s `P` when `M -eq 1` (`scripts/lib/board-answer-file.sh:60-62`). Test 855 (`== alpha` and `== $BATS_TEST_TMPDIR/alpha`, both Q-001) asserts both NOT WRITTEN lines, `lines 2 and 4`, Q-002 written and Q-001 still `open`. It passed in E1.

**Evidence:** `scripts/lib/board-answer-file.sh:59-72`, `test/scripts/board.bats:855-867`, E1

---

## Claim 27: "`--dry-run` runs every check and prints `WOULD WRITE to …` for each line that would be written: no commit, no git object and no run-log line."

**Location:** `guides/cross-project-board.md:118`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers no commit, no object, no run log, the checkout untouched in place, and every check before the write. It does not run the post-condition, compare-and-swap and write-time checks.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate (compound) · r3=Mostly accurate (compound)
**Replicate annotations:** r3 (Claim 16): "Covers the WOULD WRITE output and that nothing is committed, written as an object or logged; does not establish "every check". The post-write checks are skipped (Claim 5)."
**Carried from:** r2 Claim 23 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

See Claim 7. "No commit, no git object and no run-log line" holds (E1 test 5; E3 P5). "Runs every check" leaves out the four refusal points after `:241` in `scripts/lib/board-answer.sh`. The precise version: "runs every check that comes before the first write".

**Evidence:** `scripts/lib/board-answer.sh:237-267`, `$FC/bats-answer-file.log`, `$FC/bats/probe.log`

---

## Claim 28: "`--dry-run` runs every check and prints `WOULD WRITE to …` for each line that would be written: no commit, no git object and no run-log line."

**Location:** `guides/cross-project-board.md:118`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers no commit, no object, no run log, the checkout untouched in place, and every check before the write. It does not run the post-condition, compare-and-swap and write-time checks.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate (compound) · r3=Mostly accurate (compound)
**Replicate annotations:** r1 (Claim 19b): "Same finding as Claim 5b; does not establish how often the skipped post-conditions fail." · r3 (Claim 16): "Covers the WOULD WRITE output and that nothing is committed, written as an object or logged; does not establish "every check". The post-write checks are skipped (Claim 5)."
**Carried from:** r2 Claim 23 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

See Claim 7. "No commit, no git object and no run-log line" holds (E1 test 5; E3 P5). "Runs every check" leaves out the four refusal points after `:241` in `scripts/lib/board-answer.sh`. The precise version: "runs every check that comes before the first write".

**Evidence:** `scripts/lib/board-answer.sh:237-267`, `$FC/bats-answer-file.log`, `$FC/bats/probe.log`

---

## Claim 29: "A footer counts the lines: `W written, N not written, I ignored lines; exit X` … The run log gets one `answer-file` line beside each answer's own."

**Location:** `guides/cross-project-board.md:120`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the footer format and the run-log line in normal runs; does not hold on the abort path, where neither is written.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** none
**Carried from:** r3 Claim 17 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

```bash
# scripts/lib/board-answer-file.sh:90-93
    log_run "answer-file written=$w not=$nw ignored=$ig exit=$st" || { echo "board: could not append to the run log" >&2; }
    printf '\n%d written, %d not written, %d ignored line%s; exit %d\n' "$w" "$nw" "$ig" "$([[ $ig -eq 1 ]] || echo s)" "$st"
  fi
  exit "$st"
```
The footer says `1 ignored line` (singular) when I is 1. Test 808 checks the run-log lines (E1). In E5 and E6 the process died inside `run_answer`. `probe-af.out` holds no footer, and `runs.log` holds only `answer Q-001 printed`, with no `answer-file` line.

**Evidence:** `scripts/lib/board-answer-file.sh:83-94`, `test/scripts/board.bats:808-827`, E1, E5, E6

---

## Claim 30: "`3`: at least one answer is on main while its checkout could not be brought level …, whatever else happened."

**Location:** `guides/cross-project-board.md:124`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a run in which some answer's `answer` subshell exits with a status other than 0, 1 or 3 before its ref moved; does not establish the 3 > 1 > 0 computation itself, which is correct when the loop completes (Claim 33).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** none
**Carried from:** r1 Claim 21 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r1.md`)

Because of Claim 4b, the `( nope … )` at `scripts/lib/board-answer.sh:181` ends the whole `board.sh` process with status 1. Earlier answers have been written, and possibly one returned 3, but the run exits 1. Later lines never run, and `answer_file` never reaches its footer or its `answer-file` run-log line (`board-answer-file.sh:83-93`). In E5, Q-001 stopped with status 2: the output was its NOT WRITTEN block only, the exit was 1, Q-002 was never attempted, and the run log held only `answer Q-001 printed`. The "the other lines still run" property (Claim 18) also fails on this path. One more consequence of the same mechanism: at that moment `TMP` is `$base/fN` (`:73`), so the EXIT trap (`board.sh:105`) removes only that subdirectory and leaves `$base` behind (paraphrased — no quote available because this is inferred from the trap's late `$TMP` expansion together with `:73`; the probe stubbed `answer` and did not exercise the trap).

**Evidence:** `scripts/lib/board-answer.sh:173-184`, `scripts/lib/board-answer-file.sh:65-93`, `scripts/board.sh:105`, `SC/probe2/out.txt`, `SC/probe2/home/.local/state/claude-board/runs.log`

---

## Claim 31: "`1`: otherwise, at least one line was not written or ignored, or the file holds no answered line." / "`0`: every answered line was written (on a dry run: would be)." / "`2`: the run refused before reading any repo, as for the listing."

**Location:** `guides/cross-project-board.md:125-127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three codes as computed at `board-answer-file.sh:84` and the exit-2 refusals; does not establish the abort path (which exits 1 too, but without the footer, Claim 17).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (Claim 26): "Covers the three bullets as stated. Does not establish the 3 ordering (Claim 25)."
**Carried from:** r3 Claim 19 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

`:84` quoted in Claim 6. Tests 808 (0), 829/845/855 (1), 869 (dry 1 and 0) and 885 (2) passed in E1. The "moved, then stopped" branch of `run_answer` returns 0 (`scripts/lib/board-answer.sh:177-178`) and counts as written, matching the old single-answer `exit 0`.

**Evidence:** `scripts/lib/board-answer-file.sh:76-85`, `scripts/lib/board-answer.sh:177-179`, E1

---

## Claim 32: Usage block: "board.sh", "board.sh answer PROJECT Q-NNN TEXT", "board.sh answer-file FILE [--dry-run]", and the argument checks

**Location:** `scripts/board.sh:16-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three accepted forms and the refusals tested (no FILE, `--wet`, an extra argument, the old usage cases, a bad Q-ID); does not establish `answer-file --dry-run FILE` (refused by usage, consistent with the stated form) beyond static reading.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Carried from:** r3 Claim 20 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

```bash
# scripts/board.sh:56-58
[[ $# -eq 0 || ( $# -eq 4 && "$1" == answer ) || ( "$1" == answer-file && ( $# -eq 2 || ( $# -eq 3 && "$3" == --dry-run ) ) ) ]] \
  || die "usage: board.sh, board.sh answer PROJECT Q-NNN TEXT, or board.sh answer-file FILE [--dry-run]"
[[ $# -ne 4 || "$3" =~ ^Q-[0123456789]+$ ]] || die "not a question ID (Q- and digits): $3"
```
Under `set -u`, every `$1`/`$3` reference is guarded by an earlier `$#` test. Usage and Q-ID tests passed in E2.

**Evidence:** `scripts/board.sh:52-58`, `test/scripts/board.bats:142-160`, `test/scripts/board.bats:885-901`, E2

---

## Claim 33: "3 (answer only) written to main, but the checkout with main checked out is behind it, and the repair is printed"

**Location:** `scripts/board.sh:27-28`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header's exit paragraph. Does not establish anything about its other exit descriptions, which are unchanged and still hold for the listing and for `answer`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** r1 (Claim 24): "Covers the header's exit list; does not establish anything about the guide, which was updated (Claim 12)."
**Carried from:** r2 Claim 28 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

answer-file also exits 3 (`scripts/lib/board-answer-file.sh:79`, `:93`), and the usage lines of the same header (`scripts/board.sh:18-19`) say so. The guide was updated to "`answer` and `answer-file` only" (`guides/cross-project-board.md:63`). This paragraph should be updated to match.

**Evidence:** `scripts/board.sh:24-30`, `scripts/lib/board-answer-file.sh:77-93`

---

## Claim 34: "DRY and WANT_SLUG are set here, never inherited, so a single answer is never a dry run."

**Location:** `scripts/board.sh:70-73`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the environment, `scrub_reexec`'s parent and child, and the order of the assignment against every reader of `DRY`/`WANT_SLUG`; does not establish that the exported attribute is dropped (an inherited exported `DRY` stays exported, with value "").
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 (Claim 25): "Same evidence as Claims 6 and 9; does not establish anything about other inherited variables."
**Carried from:** r3 Claim 22 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

`scrub_reexec` (`scripts/lib/dev-cycle-read.sh:142-147`) re-runs the script and exits in the parent (`exit "${PIPESTATUS[0]}"`), so only the child runs on. The child reaches `DRY="" WANT_SLUG="" AFILE=""` at `scripts/board.sh:73` before any `log_run`, `run_answer` or `answer_file` call (`:132`, `:135`). `DRY=1` is set only inside `if [[ "${1:-}" == answer-file ]]` (`:74-77`), and `WANT_SLUG` only in `answer_file` (`board-answer-file.sh:67`).

**Evidence:** `scripts/board.sh:69-78`, `scripts/board.sh:129-135`, `scripts/lib/dev-cycle-read.sh:142-147`, `scripts/lib/board-answer-file.sh:66-67`

---

## Claim 35: "`if [[ -n "$AFILE" ]]; then answer_file; fi  # it exits`"

**Location:** `scripts/board.sh:135`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every path out of `answer_file` (the final `exit "$st"`, and the errexit abort of Claim 21); does not establish that the exit code is the documented one on the abort path.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** r3 (Claim 23): "Covers every exit of `answer_file` (its final `exit "$st"`, or the errexit abort of Claim 34b); does not establish which code it exits with on the abort path."
**Carried from:** r1 Claim 26 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r1.md`)

`scripts/lib/board-answer-file.sh:93` reads `exit "$st"`, and the abort path also ends the process. The call sits in an `if` body, not its condition, so errexit stays in force inside it.

**Evidence:** `scripts/board.sh:135`, `scripts/lib/board-answer-file.sh:47-94`

---

## Claim 36: "This file only parses: every answered line goes through lib/board-answer.sh's run_answer, with all of answer's checks, so the board keeps one write path (S3)."

**Location:** `scripts/lib/board-answer-file.sh:5-7`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one-write-path claim (no repo write outside `run_answer`); does not hold for "only parses" or "every answered line", because the file also refuses duplicates itself, prints the footer and writes the `answer-file` run-log line.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (compound) · r2=Verified · r3=Mostly accurate (compound)
**Replicate annotations:** r1 (Claim 27): "Covers what this file writes and which lines reach `run_answer`; does not establish S3 for the listing path."
**Carried from:** r3 Claim 24 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

The only repo-touching call in the file is `run_answer` (`:75`). Its other side effects are `mkdir -- "$TMP"` (`:73`) and `log_run` (`:90`). Duplicate lines are refused at `:69-72` (quoted in Claim 13) and never reach `run_answer`. Precise version: "every answered line that is not a duplicate goes through run_answer".

**Evidence:** `scripts/lib/board-answer-file.sh:47-94`

---

## Claim 37: "This file only parses: every answered line goes through lib/board-answer.sh's run_answer, with all of answer's checks, so the board keeps one write path (S3)."

**Location:** `scripts/lib/board-answer-file.sh:5-7`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one-write-path claim (no repo write outside `run_answer`); does not hold for "only parses" or "every answered line", because the file also refuses duplicates itself, prints the footer and writes the `answer-file` run-log line.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (compound) · r2=Mostly accurate · r3=Mostly accurate (compound)
**Replicate annotations:** r1 (Claim 27): "Covers what this file writes and which lines reach `run_answer`; does not establish S3 for the listing path."
**Carried from:** r3 Claim 24 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

The only repo-touching call in the file is `run_answer` (`:75`). Its other side effects are `mkdir -- "$TMP"` (`:73`) and `log_run` (`:90`). Duplicate lines are refused at `:69-72` (quoted in Claim 13) and never reach `run_answer`. Precise version: "every answered line that is not a duplicate goes through run_answer".

**Evidence:** `scripts/lib/board-answer-file.sh:47-94`

---

## Claim 38: "Sourced, never run, by board.sh from its own directory, after lib/board-answer.sh (run_answer, project_line, log_run) and lib/board-collect.sh (trim). board.sh sets AFILE (the file's real path) and DRY (non-empty for --dry-run)."

**Location:** `scripts/lib/board-answer-file.sh:9-12`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the source order and the two inputs; does not establish that `TMP`, `REG` and `PROJ`/`QID` (also consumed) are listed, which they are not.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Carried from:** r3 Claim 25 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

`scripts/board.sh:64-68` sources `"$COLLECT"`, `"$ANSWER"`, then `"$AFILE_LIB"`, and `:73-77` sets `AFILE` and `DRY`. The file also reads `TMP` (`:48`) and, through `project_line`, `REG` (paraphrased — no quote available because this is an omission from the header, not a line).

**Evidence:** `scripts/board.sh:61-78`, `scripts/lib/board-answer-file.sh:47-48`

---

## Claim 39: "Skipped: blank lines, an entry line with no `: TEXT`, and every other line the listing prints. Anything else prints `IGNORED LINE N: ...`." (and `board_line`: "Whether $1 … is a line the listing prints that answers nothing")

**Location:** `scripts/lib/board-answer-file.sh:14-20`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 12: listing lines are all skipped, but an unanswered entry with a blank or `:` in its slug is not skipped, and prefix patterns skip some non-listing lines.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate (compound)
**Replicate annotations:** r2 (Claim 32a): "Covers every stdout listing line, as enumerated under Claim 18. Does not establish anything about lines that only resemble listing lines (a prefix match also skips a hand-written `feedback…` or `UNREADABLE…` line, which is harmless)."
**Carried from:** r3 Claim 26 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

See Claim 12 for the quotes and E3 results.

**Evidence:** `scripts/lib/board-answer-file.sh:19-45`, E3

---

## Claim 40: "Anything else prints `IGNORED LINE N: ...`."

**Location:** `scripts/lib/board-answer-file.sh:17`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an entry line whose text abuts the slug with no colon. Other non-listing lines are IGNORED.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate (compound)
**Replicate annotations:** r1 (Claim 29b): "Same finding as Claim 15; does not establish whether an owner would type such a line."
**Carried from:** r2 Claim 32b (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

This is the same defect as Claims 11a and 19. `run-the-paste[2]` returns 1 from entry_line (`scripts/lib/board-answer-file.sh:41`), and `[[ $rc -ne 1 ]] || continue` (`:56`) skips it. That gives E3 P3's exit 0 with nothing printed. One fix is to return 1 only when the last column equals a slug-shaped token with no trailing text. That is beyond this report's remit; the comment and the code disagree.

**Evidence:** `scripts/lib/board-answer-file.sh:40-42`, `scripts/lib/board-answer-file.sh:55-58`, `$FC/bats/probe.log`

---

## Claim 41: "sets E_ID, E_SLUG and E_TEXT and returns 0 for an answer; returns 1 for an entry with no `: TEXT` (skipped); returns 2 for a line that is neither."

**Location:** `scripts/lib/board-answer-file.sh:30-32`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each return path, run on crafted lines; does not hold as written for `slug:` with empty text, or for an unanswered slug containing `:`. Both return 0.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none
**Carried from:** r3 Claim 27 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

E3 results:
- `pick-a-name:` returns `rc=0 … text=[]`. This is an entry with no TEXT but it counts as an answer, and `answer` then refuses it with "the answer is empty". It is loud, not skipped.
- `a:b` returns `rc=0 slug=[a] text=[b]`.
- `pick-a-name` returns 1.
- Single blanks, a slug with a blank, and a tab between columns all return 2.
- Colons inside TEXT are kept (`a: b`).
- Leading blanks and tabs in TEXT are stripped (`:\t$x` gives `[$x]`; the `$'\t'` inside the nested quotes does expand).
- On return 2, `E_ID`, and sometimes `E_SLUG`, are still set (`pick a name: [1]` gives `slug=[pick a name]`). The caller ignores them.

Precise version: "returns 1 for an entry with no `:` after a blank-free slug".

**Evidence:** `scripts/lib/board-answer-file.sh:33-45`, E3 (`$SCR/probe-parse.out`)

---

## Claim 42: "The same project (by its registry line, when exactly one matches) and ID."

**Location:** `scripts/lib/board-answer-file.sh:59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the key built from `P` when `M -eq 1`, else `?`+header text; does not establish matching of header forms the registry rejects (they get distinct keys and `answer` refuses them anyway).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Carried from:** r3 Claim 28 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

```bash
# scripts/lib/board-answer-file.sh:60-62
    PROJ="$proj"; project_line
    k="$([[ $M -eq 1 ]] && printf '%s' "$P" || printf '?%s' "$proj") $E_ID"
    seen["$k"]="${seen["$k"]:+${seen["$k"]} and }$n"
```
(excerpt ends :62; enclosing answer_file() continues to :94 — read). Test 855 passed (E1).

**Evidence:** `scripts/lib/board-answer-file.sh:47-94`, E1

---

## Claim 43: "Not under if or ||, which would switch errexit off inside answer."

**Location:** `scripts/lib/board-answer-file.sh:74`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `run_answer` is a plain command in a context where errexit is not suppressed (`answer_file` is called from an `if` *body* at `board.sh:135`, not its condition); does not establish that the call is safe for the caller (Claim 34b).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 (Claim 32): "Covers the bash rule and that `:75` is a plain call; does not establish that the plain call returns, which it does not on the abort path (Claim 4b)." · r2 (Claim 35): "Covers bash's errexit-suppression rule for a subshell under `||`. Does not establish anything about run_answer's own errexit handling (Claim 41b)."
**Carried from:** r3 Claim 29 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

`scripts/lib/board-answer-file.sh:75`: `set +e; run_answer; rc=$?; set -e`; `scripts/board.sh:135`: `if [[ -n "$AFILE" ]]; then answer_file; fi`.

**Evidence:** `scripts/lib/board-answer-file.sh:74-76`, `scripts/board.sh:135`

---

## Claim 44: "The most severe code wins: 3 (written, a checkout behind) > 1 > 0."

**Location:** `scripts/lib/board-answer-file.sh:83`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the function's exit as a whole; the expression at `:84` is itself correct when reached, but on the abort path it is never reached.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Incorrect (compound)
**Replicate annotations:** r1 (Claim 33): "Covers the computation at `:84` once the loop completes; does not establish that the loop always completes (Claim 21 is the residue)."
**Carried from:** r3 Claim 30 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

E6: a 3 followed by an aborting line exits 1. Cause and quotes are in Claim 34b. Fix direction (stated, not prescribed): make the rc>1 branch of `run_answer` return 1 instead of exiting, e.g. by not running the `( nope … )` subshell under the re-enabled `set -e`.

**Evidence:** `scripts/lib/board-answer-file.sh:73-85`, `scripts/lib/board-answer.sh:176-182`, E6

---

## Claim 45: "The most severe code wins: 3 (written, a checkout behind) > 1 > 0."

**Location:** `scripts/lib/board-answer-file.sh:83`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the function's exit as a whole; the expression at `:84` is itself correct when reached, but on the abort path it is never reached.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Incorrect · r3=Incorrect (compound)
**Replicate annotations:** r1 (Claim 33): "Covers the computation at `:84` once the loop completes; does not establish that the loop always completes (Claim 21 is the residue)."
**Carried from:** r3 Claim 30 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

E6: a 3 followed by an aborting line exits 1. Cause and quotes are in Claim 34b. Fix direction (stated, not prescribed): make the rc>1 branch of `run_answer` return 1 instead of exiting, e.g. by not running the `( nope … )` subshell under the re-enabled `set -e`.

**Evidence:** `scripts/lib/board-answer-file.sh:73-85`, `scripts/lib/board-answer.sh:176-182`, E6

---

## Claim 46: "the design and trust notes are board.sh's header, and board.sh runs answer in a subshell and maps its exit."

**Location:** `scripts/lib/board-answer.sh:2-6`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file header; does not cover the `:199` comment, which still holds because `run_answer`'s subshell runs `answer` under `set -e`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** r2 (Claim 37): "Covers who runs the subshell and maps the exit. Does not establish anything about the design pointer."
**Carried from:** r1 Claim 34 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r1.md`)

The subshell-and-map block moved into this file's `run_answer` (`:173-184`: `( set -e; answer ); rc=$?` and the mapping). `board.sh:132` now only calls `run_answer`. The header also names only `board.sh answer PROJECT Q-NNN TEXT`, though `answer` now also serves `answer-file` (the `WANT_SLUG` and `DRY` inputs at `:218` and `:237`).

**Evidence:** `scripts/lib/board-answer.sh:1-9`, `:173-184`, `scripts/board.sh:129-133`

---

## Claim 47: "One run-log line, $1 after the time; none on a dry run (DRY, answer-file)."

**Location:** `scripts/lib/board-answer.sh:11-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `log_run` caller (`nope`, `behind`, the WRITTEN path, `answer_file`'s footer); does not cover the listing's own log write, which is separate and not reachable on a dry run.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Carried from:** r3 Claim 32 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

`:14`: `[[ -z "${DRY:-}" ]] || return 0`. Test 869's dry run includes a NOT WRITTEN line (beta) and asserts `[ ! -e "$HOME/.local/state/claude-board/runs.log" ]`. It passed (E1).

**Evidence:** `scripts/lib/board-answer.sh:11-27`, `test/scripts/board.bats:869-883`, E1

---

## Claim 48: "sets P to it and M to the number of lines that match" / "return 0  # the loop's status is its last test's, which a caller under set -e must not see"

**Location:** `scripts/lib/board-answer.sh:155-165`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers matching identical to the loop it replaced (base `board-answer.sh:164-167`, same `trim`, comment skip, `x="${l%/}"` last-part rule) and the need for `return 0`; does not establish anything about `P` when `M>1` (last match, as before).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2 (Claim 39): "Covers that project_line matches exactly as the base loop in `answer` did (P holds the last match when M>1, as `p` did). Does not establish anything about registry semantics outside this function."
**Carried from:** r3 Claim 33 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

The body is token-for-token the base loop with `p`/`m` renamed `P`/`M` (base `:164-167` vs new `:160-163`). E7: `alpha` gives `M=2` (two `…/alpha` lines), `/x/alpha/` gives `M=1`, and `/x/alpha` gives `M=0` (as before). The control function without `return 0`, whose last test fails, gave `rc 1` under `set -e`. The comment's premise holds.

**Evidence:** `scripts/lib/board-answer.sh:155-165`, `git show main:scripts/lib/board-answer.sh` `:164-167`, E7 (`$SCR/probe-pl.out`)

---

## Claim 49: "sets P to it and M to the number of lines that match" / "return 0  # the loop's status is its last test's, which a caller under set -e must not see"

**Location:** `scripts/lib/board-answer.sh:155-165`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers matching identical to the loop it replaced (base `board-answer.sh:164-167`, same `trim`, comment skip, `x="${l%/}"` last-part rule) and the need for `return 0`; does not establish anything about `P` when `M>1` (last match, as before).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none
**Carried from:** r3 Claim 33 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

The body is token-for-token the base loop with `p`/`m` renamed `P`/`M` (base `:164-167` vs new `:160-163`). E7: `alpha` gives `M=2` (two `…/alpha` lines), `/x/alpha/` gives `M=1`, and `/x/alpha` gives `M=0` (as before). The control function without `return 0`, whose last test fails, gave `rc 1` under `set -e`. The comment's premise holds.

**Evidence:** `scripts/lib/board-answer.sh:155-165`, `git show main:scripts/lib/board-answer.sh` `:164-167`, E7 (`$SCR/probe-pl.out`)

---

## Claim 50: "One answer ... in a subshell, its exit mapped: 0 written (or, on a dry run, would be), 1 not written, 3 written with the checkout behind ... the caller runs it under set +e (local - gives the options back on return, so a 1 never trips its errexit)."

**Location:** `scripts/lib/board-answer.sh:167-172`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers answer exiting 0, 1 or 3 (with moved), plus the moved-then-stopped path (returns 0). Does not cover the not-moved, exit-above-1 path (Claim 41b).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Carried from:** r2 Claim 41a (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

E2 results, each with `errexit now: off` afterwards:
- `answer exit 0 -> run_answer rc=0`
- `answer exit 1 -> run_answer rc=1`
- `answer exit 3m -> run_answer rc=3`
- `answer exit 5m -> rc=0`, with `board: alpha's main has the answer, but the board stopped after writing it (exit 5)`

Both callers really are under `set +e` at the call (`scripts/board.sh:132`, `scripts/lib/board-answer-file.sh:75`).

**Evidence:** `scripts/lib/board-answer.sh:173-184`, `$FC/p1/out.txt`, `$FC/p1/out2.txt`

---

## Claim 51: "1 not written ... Never under if or ||, ...; the caller runs it under set +e (local - gives the options back on return, so a 1 never trips its errexit)." (the "board stopped before moving" path)

**Location:** `scripts/lib/board-answer.sh:167-172`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers answer exiting with any status above 1 except a 3 after the move (errexit inside answer on a failing git command, for example) and no `$TMP/moved`. Other paths are Claim 41a.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** none
**Carried from:** r2 Claim 41b (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

```bash
# scripts/lib/board-answer.sh:174-183
  local - rc
  LINE="$QID: $TEXT (owner, board $(date +%Y-%m-%d))"; export LINE
  set +e; ( set -e; answer ); rc=$?; set -e
  ...
  if [[ $rc -gt 1 && ! ( $rc -eq 3 && -e "$TMP/moved" ) ]]; then
    ( nope "the board stopped (exit $rc) before moving $PROJ's main" ); return 1
  fi
```
(excerpt ends :183; enclosing run_answer() continues to :184 — read)

At `:176`, run_answer turns errexit back on inside itself. `( nope … )` always exits 1, which trips that errexit before `return 1` runs. The whole board process then exits 1, and the caller never "reads a 1".

E2, `answer exit 3` and `answer exit 5` with no moved: the probe printed the NOT WRITTEN block and then exited 1, with no `run_answer rc=` line and no `loop finished`.

E3 P1, end to end: a git shim made `hash-object` exit 128. The board printed `NOT WRITTEN to alpha: the board stopped (exit 128) before moving alpha's main` and then exited 1. It did not attempt Q-002, printed no footer, and wrote no `answer-file` log line. In P1c, an earlier exit 3 became exit 1.

For the single `answer` the exit code (1) matches the old behaviour. For answer-file it breaks "the other lines still run", the footer, the 3 > 1 > 0 order and the run-log line.

**Evidence:** `scripts/lib/board-answer.sh:173-184`, `scripts/lib/board-answer-file.sh:75`, `$FC/p1/out.txt`, `$FC/p1/out2.txt`, `$FC/bats/probe.log`

---

## Claim 52: "1 not written ... Never under if or ||, ...; the caller runs it under set +e (local - gives the options back on return, so a 1 never trips its errexit)." (the "board stopped before moving" path)

**Location:** `scripts/lib/board-answer.sh:167-172`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers answer exiting with any status above 1 except a 3 after the move (errexit inside answer on a failing git command, for example) and no `$TMP/moved`. Other paths are Claim 41a.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Incorrect (compound) · r3=Verified (compound)
**Replicate annotations:** r1 (Claim 39): "Covers both callers' option state (`board.sh:132` and `board-answer-file.sh:75`, both plain calls under `set +e`), the bash rule, and the restore on `return`; does not establish that every branch reaches `return` (`:181` exits first, Claim 38b)."
**Carried from:** r2 Claim 41b (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

```bash
# scripts/lib/board-answer.sh:174-183
  local - rc
  LINE="$QID: $TEXT (owner, board $(date +%Y-%m-%d))"; export LINE
  set +e; ( set -e; answer ); rc=$?; set -e
  ...
  if [[ $rc -gt 1 && ! ( $rc -eq 3 && -e "$TMP/moved" ) ]]; then
    ( nope "the board stopped (exit $rc) before moving $PROJ's main" ); return 1
  fi
```
(excerpt ends :183; enclosing run_answer() continues to :184 — read)

At `:176`, run_answer turns errexit back on inside itself. `( nope … )` always exits 1, which trips that errexit before `return 1` runs. The whole board process then exits 1, and the caller never "reads a 1".

E2, `answer exit 3` and `answer exit 5` with no moved: the probe printed the NOT WRITTEN block and then exited 1, with no `run_answer rc=` line and no `loop finished`.

E3 P1, end to end: a git shim made `hash-object` exit 128. The board printed `NOT WRITTEN to alpha: the board stopped (exit 128) before moving alpha's main` and then exited 1. It did not attempt Q-002, printed no footer, and wrote no `answer-file` log line. In P1c, an earlier exit 3 became exit 1.

For the single `answer` the exit code (1) matches the old behaviour. For answer-file it breaks "the other lines still run", the footer, the 3 > 1 > 0 order and the run-log line.

**Evidence:** `scripts/lib/board-answer.sh:173-184`, `scripts/lib/board-answer-file.sh:75`, `$FC/p1/out.txt`, `$FC/p1/out2.txt`, `$FC/bats/probe.log`

---

## Claim 53: "answer-file's stale-file guard: the line's slug is the entry's on main."

**Location:** `scripts/lib/board-answer.sh:217`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that `oslug` is open_rows' slug for QID from this answer's own read_main of MAIN_SHA, and that the guard is off when WANT_SLUG is empty (the single answer). Does not establish anything about the ANSWER_HEADING slug printed on success, which is a different source and equals it in the tested fixtures.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** none
**Carried from:** r2 Claim 42 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

`scripts/lib/board-answer.sh:204-205` reads the rows and sets `oslug="$slug"` before `:207` overwrites `slug` with `ANSWER_HEADING`. The guard at `:218-219` compares against `oslug`. E1 test 3 passed.

**Evidence:** `scripts/lib/board-answer.sh:203-219`, `$FC/bats-answer-file.log`

---

## Claim 54: "every check passed; the first write is next"

**Location:** `scripts/lib/board-answer.sh:237`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** "the first write is next" is verified: nothing before `:237` writes to the repo, its checkout, its objects or the run log on a dry run. "every check passed" holds only for the pre-write checks.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate (compound)
**Replicate annotations:** none
**Carried from:** r3 Claim 35 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

Before `:237` the code writes only `$TMP/wts`, `$TMP/r`, `$d/*` and `$d/new`, plus `log_run` (a no-op on a dry run). `:241` is the first write to the repo (`git hash-object -w`). The checks at `:248-254` follow it (quoted in Claim 5).

**Evidence:** `scripts/lib/board-answer.sh:186-254`

---

## Claim 55: "every check passed; the first write is next"

**Location:** `scripts/lib/board-answer.sh:237`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** "the first write is next" is verified: nothing before `:237` writes to the repo, its checkout, its objects or the run log on a dry run. "every check passed" holds only for the pre-write checks.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate (compound)
**Replicate annotations:** none
**Carried from:** r3 Claim 35 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

Before `:237` the code writes only `$TMP/wts`, `$TMP/r`, `$d/*` and `$d/new`, plus `log_run` (a no-op on a dry run). `:241` is the first write to the repo (`git hash-object -w`). The checks at `:248-254` follow it (quoted in Claim 5).

**Evidence:** `scripts/lib/board-answer.sh:186-254`

---

## Claim 56: The six `answer-file` test names (lines 808, 829, 845, 855, 869, 885)

**Location:** `test/scripts/board.bats:808-901`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each test's assertions match its name and pass; does not establish coverage of the abort path (no test makes `answer` exit >1 unmoved inside `answer-file`), of an unanswered slug with a blank or `:`, or of 3 *followed* by a not-written line (test 885 orders beta's not-written line first).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r1 (Claim 42): "Covers that each name states what the assertions check; does not establish coverage of the abort path, which no test exercises (Claim 21), or of a 3 followed by a 1 (test 6 orders the 1 first)."
**Carried from:** r3 Claim 36 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

All six passed in E1 and E2. Each asserts what its name says. For example, 869 checks `count-objects -v` equality, `still` on both repos and the absence of `runs.log`, and 885 checks status 3 with `1 written, 1 not written … exit 3`.

**Evidence:** `test/scripts/board.bats:796-901`, E1, E2

---

## Claim 57: "answer-file --dry-run runs every check and writes nothing: no commit, no object, no run-log line"

**Location:** `test/scripts/board.bats:869`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test's assertions; does not cover the post-write checks, which the dry run skips (Claim 5b).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r3 (Claim 36): "Covers that each test's assertions match its name and pass; does not establish coverage of the abort path (no test makes `answer` exit >1 unmoved inside `answer-file`), of an unanswered slug with a blank or `:`, or of 3 *followed* by a not-written line (test 885 orders beta's not-written line first)."
**Carried from:** r1 Claim 43 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r1.md`)

The "writes nothing" half is asserted and passed (`still alpha && still beta`, an unchanged `count-objects -v` for alpha, no `runs.log`). The object count is checked only for alpha, and beta's line is refused before any write anyway. "Runs every check" has the overstatement of Claim 5b.

**Evidence:** `test/scripts/board.bats:869-883`, `SC/bats-answer-file.log`

---

## Claim 58: test name "a board library missing beside the script refuses the listing and the answer (exit 2), and writes nothing"

**Location:** `test/scripts/board.bats:162`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the name against the assertions.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Verified
**Replicate annotations:** none
**Carried from:** r2 Claim 44 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

The body now also asserts the answer-file refusal for each missing lib (`test/scripts/board.bats:171-178`, `file) board "$c/board.sh" answer-file …`), but the name still lists only "the listing and the answer". All of its assertions hold (E5).

**Evidence:** `test/scripts/board.bats:162-182`, `$FC/bats-refusals.log`

---

## Claim 59: "The complete copy runs, so the refusal below is the missing file's." (missing-library test, now including `lib/board-answer-file.sh` and an `answer-file` mode)

**Location:** `test/scripts/board.bats:168`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three libs × three modes; the test name ("refuses the listing and the answer") understates the new `answer-file` mode, but nothing in it is false.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none
**Carried from:** r1 Claim 44 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r1.md`)

The loop copies all four libs and asserts that the complete copy lists `Q-001`. It then removes each lib and asserts `refusing to run: $c/$gone is missing` with exit 2 for `list`, `answer` and `file`. It passed in E2.

**Evidence:** `test/scripts/board.bats:162-183`, `SC/bats-missing-lib.log`

---

## Claim 60: "sends each answered line through run_answer, the one write path, now shared with board.sh answer … WANT_SLUG (the stale-file guard, compared with the entry's slug on main in the same read as the write)"

**Location:** commit 54b7b020 message
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the shared write path and the same-read guard; "each answered line" excludes duplicates and answers above any header, which are refused before `run_answer` (Claim 27).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** none
**Carried from:** r1 Claim 45 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r1.md`)

`scripts/board.sh:132` and `scripts/lib/board-answer-file.sh:75` both call `run_answer`. The guard compares `oslug` from the same `read_main` the rewrite uses (`board-answer.sh:203-219`, `:233`).

**Evidence:** `scripts/board.sh:132`, `scripts/lib/board-answer-file.sh:75`, `scripts/lib/board-answer.sh:203-233`

---

## Claim 61: "DRY (stop after every check, before the first object is written) … any other line prints IGNORED LINE N"

**Location:** commit 54b7b020 message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** "before the first object is written" is verified. "after every check" omits the post-write checks (Claim 5), and "any other line" omits the skipped lines and the unanswered-slug cases (Claim 12).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** none
**Carried from:** r3 Claim 38b (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

See Claims 5 and 12.

**Evidence:** `scripts/lib/board-answer.sh:235-254`, `scripts/lib/board-answer-file.sh:19-45`, E1, E3

---

## Claim 62: commit 54b7b020: "any other line prints IGNORED LINE N. Exit 3 > 1 > 0."

**Location:** commit 54b7b020 message, body paragraph 1
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Both parts fail on the cases in Claims 32b and 36b. They hold otherwise.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect (compound) · r3=Mostly accurate (compound)
**Replicate annotations:** none
**Carried from:** r2 Claim 47 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r2.md`)

"Any other line": `run-the-paste[2]` is skipped silently with exit 0 (E3 P3). "3 > 1 > 0": a stopped-before-moving line ends the run with 1 after an earlier 3 (E3 P1c). Both parts earn the same verdict, so the claim is not split.

**Evidence:** `scripts/lib/board-answer-file.sh:40-42`, `scripts/lib/board-answer.sh:180-182`, `$FC/bats/probe.log`

---

## Claim 63: "Exit 3 > 1 > 0."

**Location:** commit 54b7b020 message
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Same defect as Claim 21; correct whenever the loop completes (Claim 33).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Incorrect (compound) · r3=Incorrect
**Replicate annotations:** none
**Carried from:** r1 Claim 47b (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r1.md`)

A run that has already returned a 3 exits 1 when a later answer stops with an unmodelled status before moving main (E5, `board-answer.sh:181`).

**Evidence:** `scripts/lib/board-answer.sh:176-182`, `SC/probe2/out.txt`

---

## Claim 64: "Notes: an IGNORED line, or a file with no answered line, counts as not written (exit 1), so a typo never passes as a clean run."

**Location:** commit 54b7b020 message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Exit 1 is verified (Claim 6). "counts as not written" is imprecise: the footer counts IGNORED lines separately (`ig`), not in "not written" (`nw`).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** none
**Carried from:** r3 Claim 39 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

`scripts/lib/board-answer-file.sh:57-58` increments `ig`, never `nw`, for IGNORED lines. Test 829's footer is `1 written, 0 not written, 4 ignored lines; exit 1` (E1).

**Evidence:** `scripts/lib/board-answer-file.sh:56-58`, `test/scripts/board.bats:829-843`, E1

---

## Claim 65: "Notes: exit order 3 > 1 > 0 written down as the spec asks."

**Location:** commit e69bb568 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the spec asks for the order to be written in the guide and that the guide does so; does not establish that the code honours it in every case (Claim 18).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 (Claim 49): "Covers that the guide records the order and that the brief names it as the spec; does not establish that the code holds it in every case (Claim 21)."
**Carried from:** r3 Claim 40 (evidence and reasoning below are that replicate's, verbatim; its claim numbers and E-numbers refer to `code-fact-check-report-r3.md`)

The spec says: "When several conditions hold, the most severe code wins (3 > 1 > 0); write that order down in the guide." (`docs/working/design-2026-11-23-board-html-and-answers-file.md`, Unit 2, section line 11 of the excerpt from :18). The guide does: `guides/cross-project-board.md:122` "**Exit code**, the most severe that holds: `3` > `1` > `0`."

**Evidence:** `docs/working/design-2026-11-23-board-html-and-answers-file.md:18-30`, `guides/cross-project-board.md:122`

---

## Escalations

| # | Escalation | Location | Raised by | Addressee |
|---|---|---|---|---|
| E1 | `run_answer` turns errexit back on, so on the "the board stopped (exit N) before moving main" path `( nope … ); return 1` exits the whole process: under `answer-file` the remaining lines never run, no footer or `answer-file` run-log line is written, and an earlier exit 3 becomes 1. A real behaviour defect, not a doc fix | `scripts/lib/board-answer.sh:176-182` | r1 (Claims 38b, 21), r2 (Claim 41b), r3 (Claim 34b) | security-reviewer and the correctness critics (r2); orchestrator (r1, r3) |
| E2 | An entry whose last column has no blank and no colon (a typo such as `run-the-paste[2]`) is read as an unanswered entry and skipped with nothing printed and nothing counted; with another good line the run exits 0. A fail-loud (H2) gap | `scripts/lib/board-answer-file.sh:38-42` | r2 (Claim 32b) | orchestrator |
| E3 | Sibling critics own code-quality and refactor judgements; `install.sh` packaging was not checked (not in the diff) | — | r1, r2 (Out of scope) | orchestrator |

## Verdict stability

- Total clusters: 65
- Clusters surfaced by two or three replicates: 59; all reporting replicates agreed on 38 of them (64%).
- Single-replicate clusters: 6.
- A compound verdict (one replicate judged a whole sentence that another split) is counted against each of its parts.

Clusters where the verdicts differed:

| Claim | Merged verdict | Replicate verdicts | Location |
|---|---|---|---|
| 6 | Mostly accurate | r1=Verified · r2=Mostly accurate (compound) · r3=Verified (compound) | `docs/working/research-2026-11-24-board-answer-file.md:24` |
| 7 | Incorrect | r1=Incorrect · r2=Mostly accurate (compound) · r3=Verified (compound) | `docs/working/research-2026-11-24-board-answer-file.md:24` |
| 8 | Mostly accurate | r1=Verified · r2=Mostly accurate (compound) · r3=Mostly accurate (compound) | `docs/working/research-2026-11-24-board-answer-file.md:27` |
| 14 | Incorrect | r1=Verified (compound) · r2=Incorrect · r3=Verified (compound) | `docs/working/research-2026-11-24-board-answer-file.md:32` |
| 22 | Mostly accurate | r1=Verified · r2=Verified · r3=Mostly accurate (compound) | `guides/cross-project-board.md:113-114` |
| 23 | Incorrect | r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate (compound) | `guides/cross-project-board.md:114` |
| 27 | Mostly accurate | r1=Verified · r2=Mostly accurate (compound) · r3=Mostly accurate (compound) | `guides/cross-project-board.md:118` |
| 29 | Mostly accurate | r1=Verified · r2=Verified · r3=Mostly accurate | `guides/cross-project-board.md:120` |
| 36 | Mostly accurate | r1=Mostly accurate (compound) · r2=Verified · r3=Mostly accurate (compound) | `scripts/lib/board-answer-file.sh:5-7` |
| 39 | Mostly accurate | r1=Verified · r2=Verified · r3=Mostly accurate (compound) | `scripts/lib/board-answer-file.sh:14-20` |
| 40 | Incorrect | r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate (compound) | `scripts/lib/board-answer-file.sh:17` |
| 41 | Mostly accurate | r1=Verified · r2=Mostly accurate · r3=Mostly accurate | `scripts/lib/board-answer-file.sh:30-32` |
| 44 | Incorrect | r1=Verified (compound) · r2=Verified · r3=Incorrect (compound) | `scripts/lib/board-answer-file.sh:83` |
| 45 | Incorrect | r1=Verified (compound) · r2=Incorrect · r3=Incorrect (compound) | `scripts/lib/board-answer-file.sh:83` |
| 52 | Incorrect | r1=Verified · r2=Incorrect (compound) · r3=Verified (compound) | `scripts/lib/board-answer.sh:167-172` |
| 54 | Mostly accurate | r1=Verified · r2=Verified · r3=Mostly accurate (compound) | `scripts/lib/board-answer.sh:237` |
| 57 | Mostly accurate | r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound) | `test/scripts/board.bats:869` |
| 58 | Mostly accurate | r1=— · r2=Mostly accurate · r3=Verified | `test/scripts/board.bats:162` |
| 61 | Mostly accurate | r1=Mostly accurate · r2=Verified (compound) · r3=Mostly accurate | commit 54b7b020 message |
| 62 | Incorrect | r1=Mostly accurate · r2=Incorrect (compound) · r3=Mostly accurate (compound) | commit 54b7b020 message, body paragraph 1 |
| 64 | Mostly accurate | r1=Mostly accurate · r2=Verified · r3=Mostly accurate | commit 54b7b020 message |

## Submitted Claims

Stage 2.5: one fact-check run (k=1) on the fourteen claims the critics of this pass submitted, appended from `code-fact-check-submitted-claims.md` (`Commit: e69bb568`). Execution IDs in these sections are that report's own.

## Claim 66: "An unedited listing entry line cannot parse as an answer in a way that passes the stale-slug guard, because `questions.sh check` (run on main by both the listing and `answer`) refuses any heading whose slug is not `[a-z0-9-]+`, so a repo slug can never hold the `:` the parser splits on."

**Submitted by:** security-reviewer
**Location:** `scripts/questions.sh:396`, `scripts/lib/board-answer-file.sh:33-45`, `scripts/lib/board-answer.sh:218-219`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers entry lines the board prints from a `questions.sh open` row: the slug is grammar-checked on main before it is listed, so an unedited entry line has no `:` and `entry_line` skips it (return 1). Does not establish that no other line the listing prints can be shaped like an answered entry line. That is false (see Claim 79: a newline smuggled through a repo-local `core.worktree` forges one with a real slug that passes the guard). It also does not establish anything about lines the owner edits.
**Legibility-target:** for-orchestrator-synthesis

`check` refuses every `### Q-` heading whose slug is outside the grammar:

```bash
# scripts/questions.sh:394-399
while IFS= read -r line; do
    if [[ ! "$line" =~ ^\#\#\#\ Q-[0-9]{3}\ ·\ [a-z0-9-]+$ ]]; then
        echo "  ✗ $(basename "$file"): malformed entry heading: $line" >&2
        rc=1
    fi
done < <(grep -a '^### Q-' "$file" || true)
```

The `grep -a '^### Q-'` is a superset of the headings `parse_entries` takes (`/^### Q-[0-9]+ /`, `scripts/questions.sh:224`). `check` runs over the live file and over the watching file when one is present (`scripts/questions.sh:360-366`). Both the listing and `answer` reach it through `read_main`:

```bash
# scripts/lib/board-collect.sh:53-55 (excerpt ends :55; enclosing read_main() continues to :59 — read)
if ! out="$(qs check 2>&1)"; then
  WHY="UNREADABLE (questions.sh check: $(first_refusal "$out" "$d"))"; return 3
fi
```

`answer` calls it at `scripts/lib/board-answer.sh:203` (`mkdir "$d"; read_main "$d" || nope "$WHY"`). An unedited entry line with no `:` in its slug is a skip:

```bash
# scripts/lib/board-answer-file.sh:40-42 (excerpt ends :42; enclosing entry_line() continues to :45 — read)
if [[ "$rest" != *:* ]]; then
  [[ "$rest" =~ ^[^[:space:]]+$ ]] && return 1 || return 2
fi
```

The route column, which may hold `you: judgment`, is consumed first, by the first two-blank run (`rest="${rest#*  }"`, `:39`). Its colon is never the split point.

Executed (E2, case P1). A committed heading `### Q-010 · has:colon` turned the repo into `UNREADABLE (questions.sh check: ✗ questions.md: malformed entry heading: ### Q-010 · has:colon)` with no entries listed. The saved, unedited listing of that repo and a clean one, run through `answer-file`, printed `holds no answered line` and `0 written, 0 not written, 0 ignored lines; exit 1`, and the clean repo's main did not move (`$S/p1-listing.out`, `$S/p1-af.out`).

**Evidence:** `scripts/questions.sh:394-399`, `scripts/questions.sh:224-231`, `scripts/questions.sh:360-366`, `scripts/lib/board-collect.sh:40-62`, `scripts/lib/board-answer.sh:203-219`, `scripts/lib/board-answer-file.sh:33-45`, `$S/p1-listing.out`, `$S/p1-af.out`, `$S/probes-1.log`

---

## Claim 67: "An inherited `DRY=1` or `WANT_SLUG` in the environment does not turn a single `answer` into a dry run or a stale-guarded one."

**Submitted by:** security-reviewer
**Location:** `scripts/board.sh:73`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `DRY` and `WANT_SLUG` for the single `answer` path. Both are reassigned to empty after `scrub_reexec` and before any reader, and only `answer-file` sets them again. Does not establish anything about other inherited variables (`AFILE` is reset on the same line; `TMP`, `REG` and the rest were not checked here).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/board.sh:73-78
DRY="" WANT_SLUG="" AFILE=""
if [[ "${1:-}" == answer-file ]]; then
  AFILE="$(realpath -e -- "$2" 2>/dev/null)" && [[ -f "$AFILE" && -r "$AFILE" ]] || die "refusing to run: $2 is not a readable file"
  # shellcheck disable=SC2034  # read by answer and answer_file
  [[ $# -eq 2 ]] || DRY=1
fi
```

The readers are `log_run` (`[[ -z "${DRY:-}" ]] || return 0`, `scripts/lib/board-answer.sh:14`), the guard (`[[ -z "${WANT_SLUG:-}" || ... ]]`, `:218`) and the dry-run stop (`if [[ -n "${DRY:-}" ]]`, `:237`). None of them runs before `board.sh:73`: lines 53-69 only check files and arguments, source the libs and re-exec, and the child of `scrub_reexec` resets the variables at the same line. The single-answer branch (`board.sh:129-133`) never sets either variable.

Executed (E2, case P2). `DRY=1 WANT_SLUG=zzz bash board.sh answer alpha Q-001 '[1]'` exited 0 and printed `WRITTEN to …: Q-001 · pick-a-name on main at 5e95eff2328e`, with no `WOULD WRITE` and no `slug differs`. main moved one commit and the run log got `answer Q-001 written` (`$S/p2.out`).

**Evidence:** `scripts/board.sh:53-78`, `scripts/board.sh:129-133`, `scripts/lib/board-answer.sh:12-16`, `scripts/lib/board-answer.sh:218-219`, `scripts/lib/board-answer.sh:237-239`, `$S/p2.out`, `$S/probes-1.log`

---

## Claim 68a: "Per-answer wall time stays roughly flat as the number of answered lines K grows (214, 217, 246 and 277 ms per answer at K = 1, 5, 20 and 40 on a 40-entry doc)"

**Submitted by:** performance-reviewer
**Location:** `scripts/lib/board-answer-file.sh:65-82`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the measured per-answer times for K = 1 to 40 answers to one repo whose objects start packed. Does not establish flatness for larger K or for a repo that already holds many loose objects. The per-answer cost rises with the target repo's count of loose-object fan-out directories (Claim 68b), up to roughly +260 ms per answer at the 256-directory ceiling. That is about 2.3 times the packed cost on this host, not flat.
**Legibility-target:** for-author

The figures reproduce in shape. E3 (case P3, a fresh 40-entry repo per K, objects packed by `git gc` first) measured 209, 219, 227 and 263 ms per answer at K = 1, 5, 20 and 40. The critic's figures were 214, 217, 246 and 277 (`$S/p3.out`). Per-answer time rises about 26% from K = 1 to K = 40, and the rise is still steepening at K = 40. The precise version would read: "rises slowly with K (+26% by K = 40, from one repo starting packed), bounded by the loose-object-directory cost in Claim 68b."

Over the same runs, the repo's `objects/??` count went 0 → 5, 25, 78 and 133 directories (`$S/p3.out`).

**Evidence:** `scripts/lib/board-answer-file.sh:65-82`, `$S/p3.out`, `$S/probes-perf.log`

---

## Claim 68b: "`scripts/lib/board-answer-file.sh:65-82` has no per-iteration cost that grows with the loop index other than the target doc's size."

**Submitted by:** performance-reviewer
**Location:** `scripts/lib/board-answer-file.sh:65-82`
**Type:** Performance
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the growth source within one `answer-file` run: each written answer adds loose objects to the target repo, and every later answer's `gitdir_link` forks one `realpath` per `objects/??` directory. Does not establish costs outside `gitdir_link` (the doc-size growth exists but was not separately measured, and is tiny next to this). It also does not establish cost across many repos, where the count is per repo.
**Legibility-target:** for-author

Every answer runs `gitdir_link`, dry runs included (`scripts/lib/board-answer.sh:231`, before the `DRY` stop at `:237`). That function globs every loose-object fan-out directory and forks a `realpath` for each one:

```bash
# scripts/lib/board-answer.sh:46-54 (excerpt ends :54; enclosing gitdir_link() continues to :55 — read)
for e in objects refs refs/heads "refs/heads/$MAIN" packed-refs logs logs/refs logs/refs/heads "logs/refs/heads/$MAIN" 'objects/??'; do
  # shellcheck disable=SC2206  # the glob in objects/?? is meant; no name here holds a blank
  qs+=("$c"/$e)
done
for e in "${wg[@]}"; do qs+=("$c/$e"); done
for q in "${qs[@]}"; do
  [[ -e "$q" || -L "$q" ]] || continue
  r="$(realpath -e -- "$q" 2>/dev/null)" && [[ ! -L "$q" && "$r" == "$q" ]] || { echo "${q#"$c"/}"; return; }
done
```

Each written answer adds a blob, trees and a commit as loose objects (`git hash-object -w`, `git write-tree` and `git commit-tree`, `:241-245`). The directory count therefore grows with the loop index, up to 256. The doc-size growth the claim names is one answer line per iteration.

Executed:
- E4 (`$S/p3c.out`): `gitdir_link` alone took a mean of 11 ms with 0 loose directories and 274 ms with 256, in the same repo.
- E3 case P3b (`$S/p3.out`): one dry-run answer to an identical 40-entry doc took 179 ms when packed and 424 ms with 256 loose directories.
- E3 case P3: the count rose 0 → 133 over a K = 40 run, which accounts for the per-answer rise reported in 68a.

The growth is bounded (256 directories, roughly +260 ms per answer), so this is a cost the claim omitted, not a runaway. The stated mechanism is still the wrong one.

**Evidence:** `scripts/lib/board-answer.sh:32-55`, `scripts/lib/board-answer.sh:231-245`, `scripts/lib/board-answer-file.sh:65-82`, `$S/p3.out`, `$S/p3c.out`, `$S/probes-perf.log`

---

## Claim 69: "The subcommand name `answer-file` and the `--dry-run` spelling match existing names in this repo's scripts (`next-id`; `--dry-run` in two other scripts)."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/board.sh:56`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence of a hyphenated subcommand `next-id` in `scripts/questions.sh` and of a `--dry-run` flag in `scripts/archive-working-docs.sh` and `scripts/cross-model-review.py`. Does not establish that those are the only precedents, or that their `--dry-run` semantics match `answer-file`'s (each script defines its own).
**Legibility-target:** for-orchestrator-synthesis

- `next-id) cmd_next_id ;;` (`scripts/questions.sh:936`)
- `# Usage: scripts/archive-working-docs.sh [-n|--dry-run] [PREFIX]` (`scripts/archive-working-docs.sh:4`)
- `ap.add_argument("--dry-run", action="store_true", …` (`scripts/cross-model-review.py:418`)
- The new spelling is `"$3" == --dry-run` (`scripts/board.sh:56`).

**Evidence:** `scripts/questions.sh:34`, `scripts/questions.sh:936`, `scripts/archive-working-docs.sh:4`, `scripts/archive-working-docs.sh:22`, `scripts/cross-model-review.py:418`, `scripts/board.sh:56`

---

## Claim 70: "Every new output line reuses an existing shape: `WOULD WRITE to` beside `WRITTEN to` / `NOT WRITTEN to`, `IGNORED LINE N:` beside `REGISTRY LINE N:`, and the footer's `; exit N` and computed plural as the listing's footer has them."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/lib/board-answer.sh:238`, `scripts/lib/board-answer-file.sh:57-58,87-91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three named line families and their formats against the existing `WRITTEN`, `NOT WRITTEN`, `REGISTRY LINE` and listing-footer formats, plus the two other new lines (the duplicate refusal and the empty-file notice), which also reuse an existing prefix. Does not establish byte-for-byte parity: only the ignored count is pluralised, and the dry-run footer uses its own words ("would be written, would not").
**Legibility-target:** for-orchestrator-synthesis

- `printf 'WOULD WRITE to %s: %s on %s%s\n%s\n' "$p" "$slug" "$MAIN" …` (`scripts/lib/board-answer.sh:238`) sits beside `printf 'WRITTEN to %s: %s on %s at %s\n%s\n'` (`:269`) and `printf 'NOT WRITTEN to %s: %s\n…'` (`:24`).
- `printf 'IGNORED LINE %d: %s\n'` (`scripts/lib/board-answer-file.sh:58`, with the header variant at `:57`) sits beside `printf 'REGISTRY LINE %d: %s: %s\n'` (`scripts/board.sh:148`).
- The footers are `printf '\n%d written, %d not written, %d ignored line%s; exit %d\n' … "$([[ $ig -eq 1 ]] || echo s)"` (`scripts/lib/board-answer-file.sh:91`, dry-run variant `:87-88`) and the listing's `printf '\n%d project%s, %d open for you, %d unreadable or refused; exit %d\n' … "$([[ $projects -eq 1 ]] || echo s)"` (`scripts/board.sh:171-172`).
- The duplicate refusal reuses the `NOT WRITTEN to %s:` prefix (`scripts/lib/board-answer-file.sh:70`). The empty-file notice reuses the listing's stdout `board: …` form (`:85`, compare `scripts/board.sh:164`).

**Evidence:** `scripts/lib/board-answer.sh:24`, `scripts/lib/board-answer.sh:238`, `scripts/lib/board-answer.sh:269`, `scripts/lib/board-answer-file.sh:57-58`, `scripts/lib/board-answer-file.sh:70`, `scripts/lib/board-answer-file.sh:85-91`, `scripts/board.sh:148`, `scripts/board.sh:164`, `scripts/board.sh:171-172`

---

## Claim 71: "Exit 2 keeps its one meaning (refused before reading any repo): bad arguments and an unreadable FILE are both refused before `cd /` and before any git call."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/board.sh:56-58,74-78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the usage refusal and the FILE refusal (missing path, directory, mode-000 file) for `answer-file`. Both exit 2 with no git process started. Does not establish that every other exit-2 path (missing registry, bad date) comes before git calls. The registry check at `:103` comes after the repo-free git calls at `:86` and `:96`, though still before any repo read. It also does not establish that `answer_file` can never exit 2 later. Statically its `st` is only 0, 1 or 3 (`scripts/lib/board-answer-file.sh:77-84`), but that was not executed for every failure.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/board.sh:56-58
[[ $# -eq 0 || ( $# -eq 4 && "$1" == answer ) || ( "$1" == answer-file && ( $# -eq 2 || ( $# -eq 3 && "$3" == --dry-run ) ) ) ]] \
  || die "usage: board.sh, board.sh answer PROJECT Q-NNN TEXT, or board.sh answer-file FILE [--dry-run]"
[[ $# -ne 4 || "$3" =~ ^Q-[0123456789]+$ ]] || die "not a question ID (Q- and digits): $3"
```

The FILE check is at `:75`. `cd /` is at `:84`, and the first git call is `unset $(git rev-parse --local-env-vars)` at `:86`. `scrub_reexec` (`scripts/lib/dev-cycle-read.sh:142-147`) runs only `bash` and `perl`.

Executed (E2, case P6, with a logging `git` shim first on PATH). `answer-file` alone, a directory, a mode-000 file, a missing path, `x --wet` and `x y z` each exited 2 with the usage or `is not a readable file` message, and the shim recorded zero git calls (`$S/p6.out`).

**Evidence:** `scripts/board.sh:52-86`, `scripts/board.sh:103`, `scripts/lib/dev-cycle-read.sh:142-147`, `$S/p6.out`, `$S/probes-1.log`

---

## Claim 72: "Every answered line goes through `answer`'s own checks and `nope`, so refusal wording stays uniform with the single answer (one write path)."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/lib/board-answer-file.sh:73-75`
**Type:** Architectural / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers answered lines that are not duplicates: they go through `run_answer`, then `answer`, and so through every check and `nope`. Does not hold for duplicated project-and-ID lines, which never reach `answer`. Their refusal is a separate `printf` with no paste line and no `answer Q-NNN printed` run-log line.
**Legibility-target:** for-author

```bash
# scripts/lib/board-answer-file.sh:68-75 (excerpt ends :75; enclosing answer_file() continues to :94 — read)
lines="${seen["${keys[i]}"]}"
if [[ "$lines" == *" and "* ]]; then
  printf 'NOT WRITTEN to %s: %s is answered more than once in this file (lines %s), so none of them is written\n' "$PROJ" "$QID" "$lines"
  nw=$((nw + 1)); continue
fi
TMP="$base/f${lns[i]}"; mkdir -- "$TMP"
# Not under if or ||, which would switch errexit off inside answer.
set +e; run_answer; rc=$?; set -e
```

`nope` prints the paste block and logs `answer $QID printed` (`scripts/lib/board-answer.sh:23-27`). The duplicate branch does neither. The design record and the guide state this as intended ("A duplicate prints `NOT WRITTEN … answered more than once` without a paste line"). The precise version would read: "every answered line that is not a duplicate goes through `answer`; duplicates get their own `NOT WRITTEN` line without a paste line or run-log entry." The one-write-path part holds: no line is written except through `answer` (`scripts/lib/board-answer.sh:173-184`).

**Evidence:** `scripts/lib/board-answer-file.sh:65-82`, `scripts/lib/board-answer.sh:23-27`, `scripts/lib/board-answer.sh:173-184`, `docs/working/research-2026-11-24-board-answer-file.md:30`

---

## Claim 73: "A run-log append failure in `answer-file` warns on stderr and keeps the exit code, matching `answer`'s documented 'written, even if the run log then fails' and not the listing's exit 1."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/lib/board-answer-file.sh:90`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `answer-file` summary log line and each answer's own log line when the run-log directory cannot be created. Both warn on stderr and leave the exit at 0. Does not establish behaviour when the log fails part way through a write (for example a full disk), which was not probed.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/board-answer-file.sh:90-93 (excerpt ends :93; enclosing answer_file() continues to :94 — read)
log_run "answer-file written=$w not=$nw ignored=$ig exit=$st" || { echo "board: could not append to the run log" >&2; }
printf '\n%d written, %d not written, %d ignored line%s; exit %d\n' "$w" "$nw" "$ig" "$([[ $ig -eq 1 ]] || echo s)" "$st"
fi
exit "$st"
```

The listing instead sets `status=1` (`scripts/board.sh:167-170`). The documented contract is `# Exit: 0 every project read (answer: written, even if the run log then fails)` (`scripts/board.sh:24`).

Executed (E2, case P8, with `~/.local/state/claude-board` made a plain file). The run exited 0 with `1 written, 0 not written, 0 ignored lines; exit 0` on stdout. stderr carried `board: the answer is written, but the run log could not be appended to` (from `answer`) and `board: could not append to the run log` (from `answer_file`), and main moved one commit (`$S/p8.out`).

**Evidence:** `scripts/lib/board-answer-file.sh:90-93`, `scripts/lib/board-answer.sh:12-16`, `scripts/lib/board-answer.sh:273`, `scripts/board.sh:24`, `scripts/board.sh:167-170`, `$S/p8.out`, `$S/probes-1.log`

---

## Claim 74: "The parser `scripts/lib/board-answer-file.sh` is a leaf module: it depends only downward on `board-answer.sh` and `board-collect.sh`, and nothing but `board.sh` references it, so no dependency cycle is introduced."

**Submitted by:** architecture-review
**Location:** `scripts/lib/board-answer-file.sh:9-12`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers sourcing and function calls: only `board.sh` sources the file, it calls only `trim`, `project_line`, `run_answer` and `log_run`, and neither lower lib calls back into it, so there is no call or source cycle. Does not hold for the "only downward" part: the file also reads state that `board.sh` sets (`AFILE`, `DRY`, `TMP`, and `REG` through `project_line`). It also does not cover the test suite and docs, which name the file too.
**Legibility-target:** for-author

The header lists the dependencies, including the caller-set globals:

```bash
# scripts/lib/board-answer-file.sh:9-12
# Sourced, never run, by board.sh from its own directory, after
# lib/board-answer.sh (run_answer, project_line, log_run) and
# lib/board-collect.sh (trim). board.sh sets AFILE (the file's real path) and
# DRY (non-empty for --dry-run).
```

The body uses `base="$TMP"` (`:48`) and `done < "$AFILE"` (`:64`), and through `project_line` it reads `done < "$REG"` (`scripts/lib/board-answer.sh:163`).

In code outside `docs/` and `test/`, a grep for `board-answer-file|answer_file` hits only `scripts/board.sh` (`:19,51,54,67,76,135`) and the file itself (paraphrased — no quote available because the claim covers absence of code: no matching grep results elsewhere). `test/scripts/board.bats` copies it in several cases. Neither `board-answer.sh` nor `board-collect.sh` names `answer_file`, `board_line` or `entry_line` (paraphrased — no quote available because the claim covers absence of code: no matching grep results). The precise version would read: "a leaf by calls and sourcing, though it reads the globals `board.sh` sets (`AFILE`, `DRY`, `TMP`)."

**Evidence:** `scripts/lib/board-answer-file.sh:9-12`, `scripts/lib/board-answer-file.sh:47-64`, `scripts/lib/board-answer.sh:157-165`, `scripts/board.sh:51-68`, `scripts/board.sh:135`

---

## Claim 75: "Moving the exit mapping into `run_answer` puts the single answer and the file run on the same code, keeping one write path (S3), and shrinks `board.sh`'s answer branch to three lines."

**Submitted by:** architecture-review
**Location:** `scripts/board.sh:129-133`, `scripts/lib/board-answer.sh:173-184`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both callers reach `answer` only through `run_answer`, that `run_answer` maps the exit as the removed `board.sh` block did (0, 1, 3, a post-move stop to 0, any other code to `nope`), and the line count of the branch body. Does not establish that the duplicate refusal in `answer-file` shares this code (it does not, Claim 72). "Three lines" counts the shellcheck comment.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/board.sh:129-133
if [[ $# -eq 4 ]]; then
  # shellcheck disable=SC2034  # read by run_answer and answer (lib/board-answer.sh)
  PROJ="$2" QID="$3" TEXT="$4"
  set +e; run_answer; rc=$?; set -e; exit "$rc"
fi
```

```bash
# scripts/lib/board-answer.sh:173-184
run_answer() {
  local - rc
  LINE="$QID: $TEXT (owner, board $(date +%Y-%m-%d))"; export LINE
  set +e; ( set -e; answer ); rc=$?; set -e
  if [[ -e "$TMP/moved" && $rc -ne 0 && $rc -ne 3 ]]; then
    echo "board: $PROJ's main has the answer, but the board stopped after writing it (exit $rc)" >&2; return 0
  fi
  if [[ $rc -gt 1 && ! ( $rc -eq 3 && -e "$TMP/moved" ) ]]; then
    ( nope "the board stopped (exit $rc) before moving $PROJ's main" ); return 1
  fi
  return "$rc"
}
```

The removed `board.sh` block (diff, old lines 115-120) mapped the same three conditions with `exit 0`, `nope` and `exit "$rc"`. The only caller of `answer` is `run_answer` (`:176`), and `answer_file` calls `run_answer` at `scripts/lib/board-answer-file.sh:75`.

Executed: the full `board.bats` suite (E6) passed 51/51, including the single-answer cases from before this branch.

**Evidence:** `scripts/board.sh:129-133`, `scripts/lib/board-answer.sh:173-184`, `scripts/lib/board-answer-file.sh:75`, `$S/bats-board-full.log`

---

## Claim 76: "Extracting `project_line` gives the duplicate check and `answer` one registry-matching rule, not two."

**Submitted by:** architecture-review
**Location:** `scripts/lib/board-answer.sh:157-165`, `scripts/lib/board-answer-file.sh:60-61`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two PROJ-to-registry matches, in `answer` and in the duplicate key. Both call `project_line`, and the inline loop that was removed from `answer` is not duplicated anywhere. Does not cover the listing's own registry walk or `find_harness`, which read the registry for other purposes and do not match a PROJ.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/board-answer.sh:157-165
project_line() {
  local l x
  P=""; M=0
  while IFS= read -r l || [[ -n "$l" ]]; do
    l="$(trim "$l")"; [[ -z "$l" || "$l" == \#* ]] && continue
    x="${l%/}"; [[ "$l" == "$PROJ" || "${x##*/}" == "$PROJ" ]] && { P="$l"; M=$((M + 1)); }
  done < "$REG"
  return 0  # the loop's status is its last test's, which a caller under set -e must not see
}
```

The callers are `project_line; p="$P"; m="$M"` (`scripts/lib/board-answer.sh:196`) and `PROJ="$proj"; project_line` followed by `k="$([[ $M -eq 1 ]] && printf '%s' "$P" || printf '?%s' "$proj") $E_ID"` (`scripts/lib/board-answer-file.sh:60-61`). E1 test 4 exercises the name-and-path duplicate and passes.

**Evidence:** `scripts/lib/board-answer.sh:157-165`, `scripts/lib/board-answer.sh:196-197`, `scripts/lib/board-answer-file.sh:60-62`, `$S/bats-answer-file.log`

---

## Claim 77: "The stale-slug guard sits inside `answer` against the same `read_main` the write uses, so there is no second reader and no window between the check and the write."

**Submitted by:** architecture-review
**Location:** `scripts/lib/board-answer.sh:204-205`, `:217-219`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the guard's slug (`oslug`) comes from the `open_rows` of the same `read_main` of `MAIN_SHA` from which the rewritten file is built, and that the ref moves only by compare-and-swap against that `MAIN_SHA`, so a main that moved in between cannot receive the write. Does not establish that the guard catches a stale file whose IDs and slugs still match (by design, only the slug is compared).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/board-answer.sh:203-205
mkdir "$d"; read_main "$d" || nope "$WHY"
while IFS=$'\t' read -r x route slug; do [[ "$x" == "$QID" ]] && break; route=""; done < <(open_rows)
oslug="$slug"
```

```bash
# scripts/lib/board-answer.sh:217-219
# answer-file's stale-file guard: the line's slug is the entry's on main.
[[ -z "${WANT_SLUG:-}" || "$WANT_SLUG" == "$oslug" ]] \
  || nope "slug differs: the line says $WANT_SLUG, $QID on $MAIN is $oslug (a listing older than main?)"
```

The write is built from `"$d/questions.md"`, the same `read_main` output (`:233`, `:241`). It lands with `git update-ref … "refs/heads/$MAIN" "$new" "$MAIN_SHA"` (`:253`), which fails if main moved. `oslug` is saved before `slug` is overwritten with `ANSWER_HEADING` at `:207`. When the ID is absent, `route` is empty and `:215` refuses before the guard.

Executed: E1 test 3 ("a slug that differs from main's … is refused with the paste line; nothing moves") passes.

**Evidence:** `scripts/lib/board-answer.sh:203-219`, `scripts/lib/board-answer.sh:233-254`, `scripts/lib/board-collect.sh:40-62`, `$S/bats-answer-file.log`

---

## Claim 78: "File sizes stay under constraint S8's ~400-line cap: `scripts/board.sh` 174 lines, `scripts/lib/board-answer-file.sh` 94, `scripts/lib/board-answer.sh` 275, at e69bb568."

**Submitted by:** architecture-review
**Location:** `scripts/board.sh`, `scripts/lib/board-answer-file.sh`, `scripts/lib/board-answer.sh`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three line counts at e69bb568 and the cap's wording in `docs/constraints.md`. Does not cover S8's other clauses (no growth of the 500-plus-line files, dependency-free, one-revert undo).
**Legibility-target:** for-orchestrator-synthesis

E7 (`wc -l`, clone, exit 0) printed 174, 94 and 275. S8 reads `S8: Keep units small and dependency-free: under the ~400-line cap (log row 62), …` (`docs/constraints.md:22`).

**Evidence:** `docs/constraints.md:22`, `scripts/board.sh:174`, `scripts/lib/board-answer-file.sh:94`, `scripts/lib/board-answer.sh:275`

---

## Claim 79: "No record the listing prints that carries repo text (an `UNREADABLE (check_answer: …)` line, an `UNREADABLE Q-NNN (check_answer: …)` line, a `feedback` or `weekly` line, an `oddwhy` message) can carry a raw newline from repo content into the listing, so an unedited saved listing can never hold a forged entry line with a real slug."

**Submitted by:** security-reviewer (stated as only partly traced)
**Location:** `scripts/lib/board-collect.sh:155`, `scripts/lib/board-collect.sh:113-130,166-169`, `scripts/board.sh:110-127`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `weekly` record. Its `$TOP` comes from `git rev-parse --show-toplevel`, which honours a repo-local `core.worktree`; `git_harden` does not override that setting, so a newline in that value reaches the listing raw. The run below shows the result: a forged `Q-001 … pick-a-name: …` line, which `answer-file` wrote to main from an unedited saved listing. Does not establish whether the `check_answer`, `first_refusal`, `entry_why` and `oddwhy` paths leak. Those were traced and each emits one line, but only statically. It also does not settle whether this attacker (a writer of the repo's `.git/config`) is in scope for this review.
**Legibility-target:** for-author

```bash
# scripts/lib/board-collect.sh:166-169 (excerpt ends :169; enclosing collect_repo() continues to :173 — read)
TOP="$(git rev-parse --show-toplevel 2>/dev/null)" || TOP="$p"
# feedback and weekly print their line indented, as the listing shows it.
x="$(feedback "$n")" || : > "$TMP/$n.bad"; [[ -z "$x" ]] || rec feedback "${x#   }"
x="$(weekly "$n")" || : > "$TMP/$n.bad"; [[ -z "$x" ]] || rec weekly "${x#   }"
```

`weekly` prints `echo "   weekly: $TOP/$l (${x%.md})$s"` (`:129`). The `HARDEN` list (`scripts/lib/dev-cycle-read.sh:349`) sets `core.hooksPath`, `core.fsmonitor`, `core.attributesFile` and others, but not `core.worktree`. The scrub keeps LF on purpose (`drops C0 controls but TAB and LF`, `scripts/lib/dev-cycle-read.sh:100`), and `render_text` prints the record raw (`unreadable|feedback|weekly) printf '   %s\n' "$v"`, `scripts/board.sh:117`).

Executed (E5, `$S/p14.out`). Setup: a repo with `docs/working/weekly/2026-11-20.md` on main, and `git config core.worktree "$r/x"$'\n''   Q-001  you: judgment     pick-a-name: [1] forged'`, where that directory exists. The listing printed:

```
   weekly: /tmp/bats-run-MJBebl/test/1/alpha/x
   Q-001  you: judgment     pick-a-name: [1] forged/docs/working/weekly/2026-11-20.md (2026-11-20)
   Q-001  you: judgment     pick-a-name
```

`answer-file` on that unedited saved listing exited 0 with `WRITTEN to …/alpha: Q-001 · pick-a-name on main`. main's `questions.md` now holds `Q-001: [1] forged/docs/working/weekly/2026-11-20.md (2026-11-20) (owner, board 2026-11-25)` under a `Status: ANSWERED` header. The stale-slug guard passed because the forged slug is the real one.

The other records named in the claim each emit a single line, by static trace only:
- `first_refusal` keeps one line (`grep -a -m1 … || head -n1`, `scripts/lib/board-collect.sh:31`).
- `entry_why` maps newlines to spaces (`local w="${1//$'\n'/ }"`, `scripts/lib/dev-cycle-read.sh:407`).
- `check_answer` echoes once per path, and its paths pass `pathform`'s `NAMECHARS` (`scripts/lib/dev-cycle-read.sh:208-212`) or have newlines replaced (`${p//[$'\n\t']/ }`, `:1280`).
- `feedback` keeps the first or last line (`scripts/lib/board-collect.sh:106-107`).

**Evidence:** `scripts/lib/board-collect.sh:113-130`, `scripts/lib/board-collect.sh:166-173`, `scripts/lib/dev-cycle-read.sh:100`, `scripts/lib/dev-cycle-read.sh:349-360`, `scripts/board.sh:110-127`, `scripts/lib/board-answer-file.sh:33-45`, `$S/p14.out`, `$S/probes-p14.log`

---
