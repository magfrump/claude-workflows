# Code Fact-Check Report

Commit: e69bb568

**Repository:** /tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/target-skill
**Scope:** branch `work` at e69bb568 vs `main` ad2dcd30 (`git diff main...HEAD`: scripts/board.sh, scripts/lib/board-answer-file.sh, scripts/lib/board-answer.sh, test/scripts/board.bats, guides/cross-project-board.md, docs/working/research-2026-11-24-board-answer-file.md) plus the two commit messages
**Checked:** 2026-11-25
**Total claims checked:** 43
**Summary:** 25 verified, 11 mostly accurate, 2 stale, 5 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 8 entries) was read; no claim here matches a logged pattern.

Execution provenance (all commands run with cwd `/tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/target-skill` for bats, `.../q377/skill-scratch/fact-check-r3/` for probes; captured output under `SCR=/tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/skill-scratch/fact-check-r3/`):

| ID | Command | Started (UTC, sandbox clock) | Exit | Output |
|---|---|---|---|---|
| E1 | `timeout 600 bats -f answer-file test/scripts/board.bats` | 2026-11-26T07:30:29Z | 0 (6/6 ok) | `$SCR/bats-af.log` |
| E2 | `timeout 600 bats test/scripts/board.bats` | 2026-11-26T07:34:19Z | 0 (51/51 ok) | `$SCR/bats-full.log` |
| E3 | `timeout 30 bash probe-parse.sh <clone>` (sources board-collect.sh + board-answer-file.sh, calls `entry_line` and `board_line` on crafted lines) | ~2026-11-26T07:32:44Z | 0 | `$SCR/probe-parse.out`, script `$SCR/probe-parse.sh` |
| E4 | `timeout 30 bash probe-run.sh <clone> <scr> {r0,r1,r2,r3nomove,moved5}` (real `run_answer`, stubbed `answer`, caller `set -e; set +e; run_answer; rc=$?; set -e`) | ~2026-11-26T07:32:55Z | r0/r1/moved5: 0; r2, r3nomove: 1 with "AFTER" line never printed | `$SCR/probe-run.out`, script `$SCR/probe-run.sh` |
| E5 | `timeout 30 bash probe-af.sh <clone> <scr>` (real `answer_file` + `run_answer`; stub `answer`: beta exits 2, alpha moves and exits 3; beta first) | 2026-11-26T07:33:08Z | 1 | `$SCR/probe-af.out`, script `$SCR/probe-af.sh` |
| E6 | `timeout 30 bash probe-af2.sh <clone> <scr>` (same, alpha (exit 3) first, beta (exit 2) second) | 2026-11-26T07:34:10Z | 1 | `$SCR/probe-af2.out`, script `$SCR/probe-af2.sh` |
| E7 | `timeout 10 bash probe-pl.sh <clone> <scr>` (real `project_line` on a crafted registry) plus a function-without-`return 0` control | 2026-11-26T07:36:34Z | 0 (control: 1) | `$SCR/probe-pl.out`, script `$SCR/probe-pl.sh` |
| E8 | `git show main:scripts/board.sh \| wc -l` (and the two libs) | 2026-11-26T07:30Z | 0 | inline (161 / 239 / 198) — re-runnable one-liner |

**Headline finding.** One defect underlies four of the five Incorrect verdicts (Claims 18, 30, 34b, 38c). `run_answer`'s "stopped before moving main" branch runs `( nope … ); return 1` under the `set -e` that `run_answer` itself turned back on. The subshell's exit 1 trips errexit, so the whole `board.sh` process exits 1 at that point and `return 1` is never reached. With `answer` this changes nothing: the old code exited 1 there too. With `answer-file` the loop stops part-way. The remaining lines never run, no footer prints, no `answer-file` run-log line is written, and an exit 3 that an earlier line earned becomes exit 1 (E5, E6). The branch is reached only when `answer`'s subshell exits with a code other than 0, 1 or 3 and nothing has moved, or with 3 and nothing moved: an unmodelled errexit inside `answer`. It is rare, but it is exactly the case the mapping exists for.

---

## Claim 1: "`scripts/board.sh` (161 lines at base) … `scripts/lib/board-answer.sh` (239) … `scripts/lib/board-collect.sh` (198)"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:10-12`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three line counts at base ad2dcd30; does not establish the descriptive prose on those lines beyond what Claims 2-3 check.
**Legibility-target:** for-orchestrator-synthesis

E8 printed `161`, `239`, `198` for `git show main:<file> | wc -l` of the three files.

**Evidence:** E8; `git show main:scripts/board.sh`, `main:scripts/lib/board-answer.sh`, `main:scripts/lib/board-collect.sh`

---

## Claim 2: "FP-118 and FP-159 (errexit surprises around status and read) are the relevant family"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both IDs exist and are errexit patterns; does not establish that the design in fact avoided that family (Claim 34b shows one path that did not).
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:260`: `- **FP-118** 2026-08-19 symptom:exit-5-dead-code-pipeline-status-kills-shell-under-errexit`; `docs/failure-patterns.md:301`: `- **FP-159** 2026-09-12 symptom:read-at-eof-under-errexit-kills-script-before-abort-message`.

**Evidence:** `docs/failure-patterns.md:260`, `docs/failure-patterns.md:301`

---

## Claim 3: "a `WANT_SLUG` input checked inside `answer` against the slug from the same `open_rows` read the write uses … It runs after the route checks, so an absent or watch entry keeps its own, clearer refusal."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the ordering of the slug guard against the watch, open-entry and route checks, and that the slug and the rewritten file come from one `read_main`; does not establish that a listing's printed slug always byte-equals `open_rows`' slug after the scrub (the scrub removes control characters only, so it can differ only for a slug holding one).
**Legibility-target:** for-orchestrator-synthesis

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

## Claim 4: "`local -` restores the caller's options, so the file's loop can call it under `set +e` and read a 1."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the path where `answer` itself exits 1 (`nope`) and `run_answer` returns it; does not establish that every not-written outcome reaches the caller as a 1 (the rc>1 branch kills the caller instead, Claim 34b).
**Legibility-target:** for-orchestrator-synthesis

E4 case `r1` printed the NOT WRITTEN block and then `AFTER run_answer rc=1 opts=ehuB`, with shell exit 0. The caller's `set -e` was restored and the 1 did not trip it.

**Evidence:** `scripts/lib/board-answer.sh:173-184`, E4 (`$SCR/probe-run.out`)

---

## Claim 5: "`--dry-run`: a `DRY` input that stops `answer` after its last check and before `git hash-object -w`, so a dry run reports the real verdicts and writes no object …; `log_run` writes nothing on a dry run."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stop position, the absence of new objects, commits and run-log lines; does not establish that the dry run's verdict always equals the real run's. The checks that can only run after a write (the new commit's diff-tree post-condition, the cycle reader's re-read of the new commit, the compare-and-swap `update-ref`, the in-place `mv`) are not run.
**Legibility-target:** for-author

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

## Claim 6: "An `IGNORED LINE`, or a file with no answered line, makes the exit 1"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit when no line earned a 3; does not establish the outcome when a 3 coexists (3 wins, by design).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/board-answer-file.sh:83-85
  # The most severe code wins: 3 (written, a checkout behind) > 1 > 0.
  [[ $st -eq 3 ]] || [[ $nw -eq 0 && $ig -eq 0 && ${#lns[@]} -gt 0 ]] || st=1
  [[ ${#lns[@]} -gt 0 ]] || echo "board: $AFILE holds no answered line (an entry line with : TEXT after its slug, below a == PATH header)"
```
(excerpt ends :85; enclosing answer_file() continues to :94 — read). Test 829 asserts both cases (`exit 1` with 4 ignored lines; `holds no answered line … exit 1`) and passed in E1.

**Evidence:** `scripts/lib/board-answer-file.sh:47-94`, `test/scripts/board.bats:829-843`, E1

---

## Claim 7: "a slug with a blank, single blanks, or a missing colon after a slug followed by text is IGNORED, never a silent skip. A slug holding `:` would mis-split, and then the stale guard refuses it (fail closed)."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers answered lines of each named shape. It does not establish what happens to *unanswered* listing lines with such slugs. The claim does not speak to them, but the guide does (Claim 12): an untouched entry whose slug holds a blank is IGNORED (exit 1), and an untouched entry whose slug holds `:` is parsed as an answer and comes back NOT WRITTEN, so neither entry can ever be answered through `answer-file`.
**Legibility-target:** for-orchestrator-synthesis

E3: `pick a name: [1]` gives `rc=2` (IGNORED). `pick-a-name [1]` and single-blank columns give rc 2 (also test 829). `a:b` gives `rc=0 slug=[a] text=[b]`. The guard compares `WANT_SLUG` with `oslug` by equality (`scripts/lib/board-answer.sh:218`). A slug split at its first `:` is a strict prefix of the real slug, so it can never be equal, and the line fails closed. `questions.sh` keeps whatever follows ` · ` in the heading as the slug (`scripts/questions.sh:228-230`: `split(line, parts, " · ")` … `slug = parts[2]`), and `check` only refuses an empty one (`:418`). Blanks and colons in slugs therefore pass check.

**Evidence:** `scripts/lib/board-answer-file.sh:33-45`, `scripts/lib/board-answer.sh:218-219`, `scripts/questions.sh:213-233`, `scripts/questions.sh:418`, E3

---

## Claim 8: "The answers file is read by its real path, resolved before `cd /`; an unreadable path is exit 2."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a missing path and a non-file path (both refused with exit 2), resolved at `board.sh:75` before `cd /` at `:84`; does not establish behaviour if the file changes between resolution and read (not claimed).
**Legibility-target:** for-orchestrator-synthesis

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

## Claim 9: "See the commit log on this branch for the test runs (touched suite, hermeticity lint, health check, confinement probe)."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:45`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the content of both commit messages on `main..HEAD`; does not establish whether those runs happened (only that the cited place does not record them).
**Legibility-target:** for-author

`git log main..HEAD` holds two commits, e69bb568 and 54b7b020. Their bodies are a summary paragraph, `Confidence:`/`Notes:` lines and trailers. Neither mentions a suite run, `hermeticity-lint`, `health-check.sh` or `confine-tests.sh` (paraphrased — no quote available because the claim is about absence; the full bodies are short and were read in full via `git log --format=%B main..HEAD`). The brief requires these runs (`docs/working/briefs/2026-11-24-board-answer-file.md:20`). As written, the Verification section points to nothing. Fix: record the runs and their exits in the doc or in a commit body. The E2 run in this check passed 51/51 for `board.bats`. The lint, health check and confinement probe were not run here.

**Evidence:** `git log main..HEAD`, `docs/working/research-2026-11-24-board-answer-file.md:43-45`, `docs/working/briefs/2026-11-24-board-answer-file.md:20`

---

## Claim 10: "… `lib/board-answer.sh` (writing an answer) and `lib/board-answer-file.sh` (reading an answers file) it needs beside it; with any of them missing it refuses to run (exit 2)"

**Location:** `guides/cross-project-board.md:5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the missing-file refusal for the listing, `answer` and `answer-file` modes; does not establish the rest of that paragraph (unchanged prose about hardening).
**Legibility-target:** for-orchestrator-synthesis

`scripts/board.sh:53-55` loops over `"$QS" "$LIB" "$HF" "$COLLECT" "$ANSWER" "$AFILE_LIB"` with `[[ -f "$f" ]] || die "refusing to run: $f is missing …"`, before any argument check. Test 162 removes each lib in turn and asserts exit 2 for `list`, `answer` and `file`. It passed in E2. E1 did not run it, because its name does not contain "answer-file".

**Evidence:** `scripts/board.sh:51-55`, `test/scripts/board.bats:162-182`, E2

---

## Claim 11: "`2`: … arguments other than the `answer` and `answer-file` forms below (or an answers file that is not a readable file) …" and "`3` (`answer` and `answer-file` only): the answer is on main, but the checkout … could not be brought level"

**Location:** `guides/cross-project-board.md:62-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the argument and file refusals and that both modes can exit 3; does not establish the 3 > 1 ordering in `answer-file` (Claim 18).
**Legibility-target:** for-orchestrator-synthesis

The usage test (lines 147-150) and test 885 (`""`, `--wet`, `--dry-run x`, `none.txt`) assert exit 2, and test 885 asserts exit 3. All passed in E2.

**Evidence:** `scripts/board.sh:56-58`, `test/scripts/board.bats:142-160`, `test/scripts/board.bats:885-901`, E2

---

## Claim 12: "Skipped, with nothing printed: blank lines, an entry with no `: TEXT`, and every other line the board prints (…)" / "Anything else prints `IGNORED LINE N: …`, so a typo (…) is never dropped silently."

**Location:** `guides/cross-project-board.md:113-114`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every line shape `render_text`, `collect_repo`, `harness-feedback.py pending` and the footer print, checked against `board_line` in both directions; does not establish stderr lines (not in a `> file` capture).
**Legibility-target:** for-author

Every line the listing prints to stdout is skipped or read as a header. `main DATE · 1 open watch` / `… watches`, `feedback: …`, `feedback UNREADABLE/NOT COMPARED …`, `weekly: …`, `UNREADABLE …`, `no questions doc on main: …`, `REGISTRY LINE …`, the footer, `To answer: …`, `feedback not compared: …` and `board: the registry … lists no project` all matched in E3 or in test 808. Two residues remain:
1. *An unanswered entry is not always skipped.* `entry_line` returns 1 (skip) only when the slug matches `^[^[:space:]]+$` (`scripts/lib/board-answer-file.sh:41`: `[[ "$rest" =~ ^[^[:space:]]+$ ]] && return 1 || return 2`). An untouched entry whose slug holds a blank therefore prints IGNORED and makes the exit 1. An untouched entry whose slug holds `:` is sent as an answer and comes back NOT WRITTEN (E3: `a:b` gives `rc=0 slug=[a] text=[b]`). `questions.sh check` accepts both slug shapes (Claim 7).
2. *Some lines the board does not print are skipped silently.* The patterns are prefixes (`scripts/lib/board-answer-file.sh:24`: `[[ "$l" =~ ^(feedback|weekly)[\ :] ]] && return 0`, and `UNREADABLE*`). E3 shows `feedback typo Q-001: x`, `UNREADABLEx` and `weekly:whatever` all skipped. No `Q-NNN` entry line can match these prefixes, so no answer is lost this way.

Precise version: "an entry with no `: TEXT` whose slug has no blank or colon".

**Evidence:** `scripts/lib/board-answer-file.sh:19-45`, `scripts/board.sh:110-127`, `scripts/board.sh:162-173`, `scripts/lib/board-collect.sh:92-130`, `scripts/harness-feedback.py:584-621`, E3

---

## Claim 13: "Each answer goes through `answer` itself, with every check above, and prints its `WRITTEN` or `NOT WRITTEN` lines (a `NOT WRITTEN` with the line to paste)."

**Location:** `guides/cross-project-board.md:115`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers non-duplicate answered lines; does not hold for duplicate lines, which never reach `answer` and print a NOT WRITTEN with no paste line.
**Legibility-target:** for-author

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

## Claim 14: "**Stale file:** the slug on the line must be the entry's slug on main, or the line is refused (`NOT WRITTEN … slug differs`)."

**Location:** `guides/cross-project-board.md:116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal and its paste line; does not establish detection of a stale file whose ID was reused with the *same* slug (equality is the only test).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer.sh:218-219` (quoted in Claim 3). Test 845 asserts `NOT WRITTEN to alpha: slug differs: the line says old-name, Q-001 on main is pick-a-name`, the paste line and `still alpha`. It passed in E1.

**Evidence:** `scripts/lib/board-answer.sh:217-219`, `test/scripts/board.bats:845-853`, E1

---

## Claim 15: "**Twice:** the same project (by its registry line) and ID answered on two lines refuses both; the other lines still run."

**Location:** `guides/cross-project-board.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers duplicate detection by registry line (name and path forms) and that other lines run in the normal case; does not establish that other lines run when an earlier line takes `run_answer`'s abort path (Claim 34b).
**Legibility-target:** for-orchestrator-synthesis

The key is built from `project_line`'s `P` when `M -eq 1` (`scripts/lib/board-answer-file.sh:60-62`). Test 855 (`== alpha` and `== $BATS_TEST_TMPDIR/alpha`, both Q-001) asserts both NOT WRITTEN lines, `lines 2 and 4`, Q-002 written and Q-001 still `open`. It passed in E1.

**Evidence:** `scripts/lib/board-answer-file.sh:59-72`, `test/scripts/board.bats:855-867`, E1

---

## Claim 16: "`--dry-run` runs every check and prints `WOULD WRITE to …` for each line that would be written: no commit, no git object and no run-log line."

**Location:** `guides/cross-project-board.md:118`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the WOULD WRITE output and that nothing is committed, written as an object or logged; does not establish "every check". The post-write checks are skipped (Claim 5).
**Legibility-target:** for-author

The writes-nothing half was verified in test 869 (E1). Before the stop, `answer` writes only under `$TMP`: `mkdir "$d"`, `$TMP/wts`, `$TMP/r` (paraphrased — no quote available because the writes are spread across `answer`, `wt_scan` and `read_main`; all were read and every redirect targets `$TMP` or `$d`). Precise version: "runs every check that can run before a write".

**Evidence:** `scripts/lib/board-answer.sh:61-96`, `scripts/lib/board-answer.sh:186-241`, `scripts/lib/board-collect.sh:40-59`, E1

---

## Claim 17: "A footer counts the lines: `W written, N not written, I ignored lines; exit X` … The run log gets one `answer-file` line beside each answer's own."

**Location:** `guides/cross-project-board.md:120`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the footer format and the run-log line in normal runs; does not hold on the abort path, where neither is written.
**Legibility-target:** for-author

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

## Claim 18: "`3`: at least one answer is on main while its checkout could not be brought level …, whatever else happened."

**Location:** `guides/cross-project-board.md:124`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the abort path, where a later line's `answer` exits with a code other than 0, 1 or 3 and nothing moved; does not dispute the normal path, where 3 does win (test 885).
**Legibility-target:** for-author

In E6, alpha's line came first and earned a 3 (stub: `: > "$TMP/moved"; exit 3`). Beta's line then exited 2 with nothing moved. The run printed beta's `NOT WRITTEN … the board stopped (exit 2) before moving beta's main` and then the process exited **1**, with no footer. The 3 was lost while alpha's main had moved. Cause: Claim 34b. A reader acting on the bullet would conclude no checkout was left behind and would skip the repair. For that alpha line, the repair text came from `behind` before the abort in a real run. In the stub it did not, because `answer` was stubbed.

**Evidence:** `scripts/lib/board-answer.sh:173-184`, `scripts/lib/board-answer-file.sh:74-85`, E6 (`$SCR/probe-af2.out`)

---

## Claim 19: "`1`: otherwise, at least one line was not written or ignored, or the file holds no answered line." / "`0`: every answered line was written (on a dry run: would be)." / "`2`: the run refused before reading any repo, as for the listing."

**Location:** `guides/cross-project-board.md:125-127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three codes as computed at `board-answer-file.sh:84` and the exit-2 refusals; does not establish the abort path (which exits 1 too, but without the footer, Claim 17).
**Legibility-target:** for-orchestrator-synthesis

`:84` quoted in Claim 6. Tests 808 (0), 829/845/855 (1), 869 (dry 1 and 0) and 885 (2) passed in E1. The "moved, then stopped" branch of `run_answer` returns 0 (`scripts/lib/board-answer.sh:177-178`) and counts as written, matching the old single-answer `exit 0`.

**Evidence:** `scripts/lib/board-answer-file.sh:76-85`, `scripts/lib/board-answer.sh:177-179`, E1

---

## Claim 20: Usage block: "board.sh", "board.sh answer PROJECT Q-NNN TEXT", "board.sh answer-file FILE [--dry-run]", and the argument checks

**Location:** `scripts/board.sh:16-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three accepted forms and the refusals tested (no FILE, `--wet`, an extra argument, the old usage cases, a bad Q-ID); does not establish `answer-file --dry-run FILE` (refused by usage, consistent with the stated form) beyond static reading.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/board.sh:56-58
[[ $# -eq 0 || ( $# -eq 4 && "$1" == answer ) || ( "$1" == answer-file && ( $# -eq 2 || ( $# -eq 3 && "$3" == --dry-run ) ) ) ]] \
  || die "usage: board.sh, board.sh answer PROJECT Q-NNN TEXT, or board.sh answer-file FILE [--dry-run]"
[[ $# -ne 4 || "$3" =~ ^Q-[0123456789]+$ ]] || die "not a question ID (Q- and digits): $3"
```
Under `set -u`, every `$1`/`$3` reference is guarded by an earlier `$#` test. Usage and Q-ID tests passed in E2.

**Evidence:** `scripts/board.sh:52-58`, `test/scripts/board.bats:142-160`, `test/scripts/board.bats:885-901`, E2

---

## Claim 21: "Exit: 0 every project read (answer: written …); 1 … (answer: not written …); 3 (answer only) written to main, but the checkout … is behind it"

**Location:** `scripts/board.sh:24-30`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header's exit paragraph; does not affect the usage line at :18-19, which does name answer-file's codes.
**Legibility-target:** for-author

`answer_file` can `exit "$st"` with `st=3` (`scripts/lib/board-answer-file.sh:80,93`), so "3 (answer only)" no longer holds. The guide was updated to "(`answer` and `answer-file` only)" (`guides/cross-project-board.md:63`). This header was not.

**Evidence:** `scripts/board.sh:24-30`, `scripts/lib/board-answer-file.sh:76-93`, `guides/cross-project-board.md:63`

---

## Claim 22: "DRY and WANT_SLUG are set here, never inherited, so a single answer is never a dry run."

**Location:** `scripts/board.sh:70-73`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the environment, `scrub_reexec`'s parent and child, and the order of the assignment against every reader of `DRY`/`WANT_SLUG`; does not establish that the exported attribute is dropped (an inherited exported `DRY` stays exported, with value "").
**Legibility-target:** for-orchestrator-synthesis

`scrub_reexec` (`scripts/lib/dev-cycle-read.sh:142-147`) re-runs the script and exits in the parent (`exit "${PIPESTATUS[0]}"`), so only the child runs on. The child reaches `DRY="" WANT_SLUG="" AFILE=""` at `scripts/board.sh:73` before any `log_run`, `run_answer` or `answer_file` call (`:132`, `:135`). `DRY=1` is set only inside `if [[ "${1:-}" == answer-file ]]` (`:74-77`), and `WANT_SLUG` only in `answer_file` (`board-answer-file.sh:67`).

**Evidence:** `scripts/board.sh:69-78`, `scripts/board.sh:129-135`, `scripts/lib/dev-cycle-read.sh:142-147`, `scripts/lib/board-answer-file.sh:66-67`

---

## Claim 23: "if [[ -n "$AFILE" ]]; then answer_file; fi  # it exits"

**Location:** `scripts/board.sh:135`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every exit of `answer_file` (its final `exit "$st"`, or the errexit abort of Claim 34b); does not establish which code it exits with on the abort path.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer-file.sh:93`: `exit "$st"`. There is no `return` in `answer_file` (paraphrased — no quote available because the claim is the absence of a return; the 47-94 unit was read in full).

**Evidence:** `scripts/lib/board-answer-file.sh:47-94`

---

## Claim 24: "This file only parses: every answered line goes through lib/board-answer.sh's run_answer, with all of answer's checks, so the board keeps one write path (S3)."

**Location:** `scripts/lib/board-answer-file.sh:5-7`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one-write-path claim (no repo write outside `run_answer`); does not hold for "only parses" or "every answered line", because the file also refuses duplicates itself, prints the footer and writes the `answer-file` run-log line.
**Legibility-target:** for-author

The only repo-touching call in the file is `run_answer` (`:75`). Its other side effects are `mkdir -- "$TMP"` (`:73`) and `log_run` (`:90`). Duplicate lines are refused at `:69-72` (quoted in Claim 13) and never reach `run_answer`. Precise version: "every answered line that is not a duplicate goes through run_answer".

**Evidence:** `scripts/lib/board-answer-file.sh:47-94`

---

## Claim 25: "Sourced, never run, by board.sh from its own directory, after lib/board-answer.sh (run_answer, project_line, log_run) and lib/board-collect.sh (trim). board.sh sets AFILE (the file's real path) and DRY (non-empty for --dry-run)."

**Location:** `scripts/lib/board-answer-file.sh:9-12`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the source order and the two inputs; does not establish that `TMP`, `REG` and `PROJ`/`QID` (also consumed) are listed, which they are not.
**Legibility-target:** for-orchestrator-synthesis

`scripts/board.sh:64-68` sources `"$COLLECT"`, `"$ANSWER"`, then `"$AFILE_LIB"`, and `:73-77` sets `AFILE` and `DRY`. The file also reads `TMP` (`:48`) and, through `project_line`, `REG` (paraphrased — no quote available because this is an omission from the header, not a line).

**Evidence:** `scripts/board.sh:61-78`, `scripts/lib/board-answer-file.sh:47-48`

---

## Claim 26: "Skipped: blank lines, an entry line with no `: TEXT`, and every other line the listing prints. Anything else prints `IGNORED LINE N: ...`." (and `board_line`: "Whether $1 … is a line the listing prints that answers nothing")

**Location:** `scripts/lib/board-answer-file.sh:14-20`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 12: listing lines are all skipped, but an unanswered entry with a blank or `:` in its slug is not skipped, and prefix patterns skip some non-listing lines.
**Legibility-target:** for-author

See Claim 12 for the quotes and E3 results.

**Evidence:** `scripts/lib/board-answer-file.sh:19-45`, E3

---

## Claim 27: "sets E_ID, E_SLUG and E_TEXT and returns 0 for an answer; returns 1 for an entry with no `: TEXT` (skipped); returns 2 for a line that is neither."

**Location:** `scripts/lib/board-answer-file.sh:30-32`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each return path, run on crafted lines; does not hold as written for `slug:` with empty text, or for an unanswered slug containing `:`. Both return 0.
**Legibility-target:** for-author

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

## Claim 28: "The same project (by its registry line, when exactly one matches) and ID."

**Location:** `scripts/lib/board-answer-file.sh:59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the key built from `P` when `M -eq 1`, else `?`+header text; does not establish matching of header forms the registry rejects (they get distinct keys and `answer` refuses them anyway).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/board-answer-file.sh:60-62
    PROJ="$proj"; project_line
    k="$([[ $M -eq 1 ]] && printf '%s' "$P" || printf '?%s' "$proj") $E_ID"
    seen["$k"]="${seen["$k"]:+${seen["$k"]} and }$n"
```
(excerpt ends :62; enclosing answer_file() continues to :94 — read). Test 855 passed (E1).

**Evidence:** `scripts/lib/board-answer-file.sh:47-94`, E1

---

## Claim 29: "Not under if or ||, which would switch errexit off inside answer."

**Location:** `scripts/lib/board-answer-file.sh:74`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `run_answer` is a plain command in a context where errexit is not suppressed (`answer_file` is called from an `if` *body* at `board.sh:135`, not its condition); does not establish that the call is safe for the caller (Claim 34b).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer-file.sh:75`: `set +e; run_answer; rc=$?; set -e`; `scripts/board.sh:135`: `if [[ -n "$AFILE" ]]; then answer_file; fi`.

**Evidence:** `scripts/lib/board-answer-file.sh:74-76`, `scripts/board.sh:135`

---

## Claim 30: "The most severe code wins: 3 (written, a checkout behind) > 1 > 0."

**Location:** `scripts/lib/board-answer-file.sh:83`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the function's exit as a whole; the expression at `:84` is itself correct when reached, but on the abort path it is never reached.
**Legibility-target:** for-author

E6: a 3 followed by an aborting line exits 1. Cause and quotes are in Claim 34b. Fix direction (stated, not prescribed): make the rc>1 branch of `run_answer` return 1 instead of exiting, e.g. by not running the `( nope … )` subshell under the re-enabled `set -e`.

**Evidence:** `scripts/lib/board-answer-file.sh:73-85`, `scripts/lib/board-answer.sh:176-182`, E6

---

## Claim 31: "the design and trust notes are board.sh's header, and board.sh runs answer in a subshell and maps its exit."

**Location:** `scripts/lib/board-answer.sh:4-6`
**Type:** Architectural
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers who runs and maps `answer`; does not cover the design-notes pointer, which is still true.
**Legibility-target:** for-author

The subshell and mapping moved into this file's `run_answer` (`:173-184`, `( set -e; answer )`). `board.sh` now calls `run_answer` (`scripts/board.sh:132`), and so does `answer_file` (`board-answer-file.sh:75`).

**Evidence:** `scripts/lib/board-answer.sh:1-9`, `scripts/lib/board-answer.sh:173-184`, `scripts/board.sh:129-133`

---

## Claim 32: "One run-log line, $1 after the time; none on a dry run (DRY, answer-file)."

**Location:** `scripts/lib/board-answer.sh:11-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `log_run` caller (`nope`, `behind`, the WRITTEN path, `answer_file`'s footer); does not cover the listing's own log write, which is separate and not reachable on a dry run.
**Legibility-target:** for-orchestrator-synthesis

`:14`: `[[ -z "${DRY:-}" ]] || return 0`. Test 869's dry run includes a NOT WRITTEN line (beta) and asserts `[ ! -e "$HOME/.local/state/claude-board/runs.log" ]`. It passed (E1).

**Evidence:** `scripts/lib/board-answer.sh:11-27`, `test/scripts/board.bats:869-883`, E1

---

## Claim 33: "sets P to it and M to the number of lines that match" / "return 0  # the loop's status is its last test's, which a caller under set -e must not see"

**Location:** `scripts/lib/board-answer.sh:155-165`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers matching identical to the loop it replaced (base `board-answer.sh:164-167`, same `trim`, comment skip, `x="${l%/}"` last-part rule) and the need for `return 0`; does not establish anything about `P` when `M>1` (last match, as before).
**Legibility-target:** for-orchestrator-synthesis

The body is token-for-token the base loop with `p`/`m` renamed `P`/`M` (base `:164-167` vs new `:160-163`). E7: `alpha` gives `M=2` (two `…/alpha` lines), `/x/alpha/` gives `M=1`, and `/x/alpha` gives `M=0` (as before). The control function without `return 0`, whose last test fails, gave `rc 1` under `set -e`. The comment's premise holds.

**Evidence:** `scripts/lib/board-answer.sh:155-165`, `git show main:scripts/lib/board-answer.sh` `:164-167`, E7 (`$SCR/probe-pl.out`)

---

## Claim 34a: "its exit mapped: 0 written (or, on a dry run, would be), 1 not written, 3 written with the checkout behind … the caller runs it under set +e (local - gives the options back on return, so a 1 never trips its errexit)"

**Location:** `scripts/lib/board-answer.sh:167-172`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paths where `answer` exits 0, 1 or 3-with-moved, and the moved-then-stopped path (returns 0); does not cover the rc>1-not-moved path (34b).
**Legibility-target:** for-orchestrator-synthesis

E4: `r0` gives `AFTER … rc=0`, `r1` gives `AFTER … rc=1`, and `moved5` prints `board: alpha's main has the answer, but the board stopped after writing it (exit 5)` then `AFTER … rc=0`. All end with caller opts `ehuB` and shell exit 0.

**Evidence:** `scripts/lib/board-answer.sh:173-184`, E4

---

## Claim 34b: (same comment) the rc>1, nothing-moved path returns 1 ("1 not written"), under the stated caller contract

**Location:** `scripts/lib/board-answer.sh:180-182`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `answer` exiting 2, 4+ or 3-without-moved; for `board.sh answer` the end result (exit 1, paste line) matches the old code, so the harm is confined to `answer-file`.
**Legibility-target:** for-author

```bash
# scripts/lib/board-answer.sh:174-184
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
`set -e` at `:176` re-enables errexit inside the function. The subshell `( nope … )` always exits 1 (`nope` ends `exit 1`, `:26`), and that trips errexit, so the whole shell exits 1. `return 1` is never reached. E4 `r2`/`r3nomove` printed the NOT WRITTEN block and then no `AFTER` line, with shell exit 1. In `answer_file` (E5/E6), the remaining lines did not run, and the footer, the `answer-file` log line and an earned exit 3 were all lost. At abort `TMP` still pointed at the per-line subdirectory (`TRAP TMP=…/tmp-af/f4`), so `board.sh`'s `trap 'rm -rf -- "$TMP"' EXIT` (`board.sh:105`) removes only that subdirectory and leaves the base temp dir behind.

**Evidence:** `scripts/lib/board-answer.sh:23-27`, `scripts/lib/board-answer.sh:173-184`, `scripts/lib/board-answer-file.sh:73-76`, `scripts/board.sh:104-105`, E4, E5, E6

---

## Claim 35: "every check passed; the first write is next"

**Location:** `scripts/lib/board-answer.sh:237`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** "the first write is next" is verified: nothing before `:237` writes to the repo, its checkout, its objects or the run log on a dry run. "every check passed" holds only for the pre-write checks.
**Legibility-target:** for-author

Before `:237` the code writes only `$TMP/wts`, `$TMP/r`, `$d/*` and `$d/new`, plus `log_run` (a no-op on a dry run). `:241` is the first write to the repo (`git hash-object -w`). The checks at `:248-254` follow it (quoted in Claim 5).

**Evidence:** `scripts/lib/board-answer.sh:186-254`

---

## Claim 36: The six `answer-file` test names (lines 808, 829, 845, 855, 869, 885)

**Location:** `test/scripts/board.bats:808-901`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each test's assertions match its name and pass; does not establish coverage of the abort path (no test makes `answer` exit >1 unmoved inside `answer-file`), of an unanswered slug with a blank or `:`, or of 3 *followed* by a not-written line (test 885 orders beta's not-written line first).
**Legibility-target:** for-orchestrator-synthesis

All six passed in E1 and E2. Each asserts what its name says. For example, 869 checks `count-objects -v` equality, `still` on both repos and the absence of `runs.log`, and 885 checks status 3 with `1 written, 1 not written … exit 3`.

**Evidence:** `test/scripts/board.bats:796-901`, E1, E2

---

## Claim 37: "a board library missing beside the script refuses the listing and the answer (exit 2), and writes nothing"

**Location:** `test/scripts/board.bats:162`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three modes the loop now runs (`list answer file`) and the new lib; the name mentions only "the listing and the answer" but is not false.
**Legibility-target:** for-orchestrator-synthesis

The loop is `for gone in lib/board-collect.sh lib/board-answer.sh lib/board-answer-file.sh` × `for mode in list answer file`. It passed in E2.

**Evidence:** `test/scripts/board.bats:162-182`, E2

---

## Claim 38a: "WANT_SLUG (the stale-file guard, compared with the entry's slug on main in the same read as the write) … Duplicates are refused by project (its registry line) and ID"

**Location:** commit 54b7b020 message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claims 3, 14 and 15.
**Legibility-target:** for-orchestrator-synthesis

See Claims 3 (one `read_main` for slug and rewrite), 14 and 15 (tests 845 and 855 passed in E1).

**Evidence:** `scripts/lib/board-answer.sh:203-219`, `scripts/lib/board-answer-file.sh:59-72`, E1

---

## Claim 38b: "DRY (stop after every check, before the first object is written) … any other line prints IGNORED LINE N"

**Location:** commit 54b7b020 message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** "before the first object is written" is verified. "after every check" omits the post-write checks (Claim 5), and "any other line" omits the skipped lines and the unanswered-slug cases (Claim 12).
**Legibility-target:** for-author

See Claims 5 and 12.

**Evidence:** `scripts/lib/board-answer.sh:235-254`, `scripts/lib/board-answer-file.sh:19-45`, E1, E3

---

## Claim 38c: "Exit 3 > 1 > 0."

**Location:** commit 54b7b020 message
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 30: fails on the abort path; holds otherwise.
**Legibility-target:** for-author

See Claims 30 and 34b (E6: 3 then abort gives exit 1).

**Evidence:** `scripts/lib/board-answer.sh:180-182`, E6

---

## Claim 39: "Notes: an IGNORED line, or a file with no answered line, counts as not written (exit 1), so a typo never passes as a clean run."

**Location:** commit 54b7b020 message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Exit 1 is verified (Claim 6). "counts as not written" is imprecise: the footer counts IGNORED lines separately (`ig`), not in "not written" (`nw`).
**Legibility-target:** for-author

`scripts/lib/board-answer-file.sh:57-58` increments `ig`, never `nw`, for IGNORED lines. Test 829's footer is `1 written, 0 not written, 4 ignored lines; exit 1` (E1).

**Evidence:** `scripts/lib/board-answer-file.sh:56-58`, `test/scripts/board.bats:829-843`, E1

---

## Claim 40: "Notes: exit order 3 > 1 > 0 written down as the spec asks."

**Location:** commit e69bb568 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the spec asks for the order to be written in the guide and that the guide does so; does not establish that the code honours it in every case (Claim 18).
**Legibility-target:** for-orchestrator-synthesis

The spec says: "When several conditions hold, the most severe code wins (3 > 1 > 0); write that order down in the guide." (`docs/working/design-2026-11-23-board-html-and-answers-file.md`, Unit 2, section line 11 of the excerpt from :18). The guide does: `guides/cross-project-board.md:122` "**Exit code**, the most severe that holds: `3` > `1` > `0`."

**Evidence:** `docs/working/design-2026-11-23-board-html-and-answers-file.md:18-30`, `guides/cross-project-board.md:122`

---

## Claims Requiring Attention

### Incorrect
- **Claim 9** (`docs/working/research-2026-11-24-board-answer-file.md:45`): The Verification line points to the commit log for the test, lint, health-check and confinement runs, and neither commit records any. Record the runs.
- **Claim 18** (`guides/cross-project-board.md:124`): "3 … whatever else happened" fails when a later line takes `run_answer`'s abort path. The exit becomes 1, with no footer (E6).
- **Claim 30** (`scripts/lib/board-answer-file.sh:83`): "most severe code wins" is never reached on the abort path.
- **Claim 34b** (`scripts/lib/board-answer.sh:180-182`): `( nope … ); return 1` runs under the `set -e` that `run_answer` turned back on. The subshell's exit 1 kills the caller, so `answer-file` stops part-way, with no footer and no log line, an earned 3 lost, and the base `$TMP` leaked.
- **Claim 38c** (commit 54b7b020): "Exit 3 > 1 > 0" has the same defect as Claim 30.

### Stale
- **Claim 21** (`scripts/board.sh:24-30`): the header Exit paragraph still says "3 (answer only)". `answer-file` exits 3 too.
- **Claim 31** (`scripts/lib/board-answer.sh:4-6`): says "board.sh runs answer in a subshell and maps its exit", but that is now `run_answer` in this file.

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-11-24-board-answer-file.md:27`): the dry run stops after every *pre-write* check. The post-write checks are not run.
- **Claim 12** (`guides/cross-project-board.md:113-114`): an unanswered entry whose slug holds a blank is IGNORED, and one whose slug holds `:` is NOT WRITTEN, so neither is skipped. Prefix patterns also skip some lines the board does not print.
- **Claim 13** (`guides/cross-project-board.md:115`): duplicates do not go through `answer` and print no paste line.
- **Claim 16** (`guides/cross-project-board.md:118`): "runs every check" should be "every check before a write".
- **Claim 17** (`guides/cross-project-board.md:120`): the footer says "line" when one line is ignored, and on the abort path neither the footer nor the log line is written.
- **Claim 24** (`scripts/lib/board-answer-file.sh:5-7`): "only parses / every answered line": duplicates are refused here, and the file also writes the footer and a log line.
- **Claim 26** (`scripts/lib/board-answer-file.sh:14-20`): same as Claim 12.
- **Claim 27** (`scripts/lib/board-answer-file.sh:30-32`): `slug:` with empty text, and an unanswered `a:b` slug, both return 0. Return 1 needs a slug with no blank.
- **Claim 35** (`scripts/lib/board-answer.sh:237`): "every check passed" holds only for the pre-write checks.
- **Claim 38b** (commit 54b7b020): "after every check" and "any other line prints IGNORED" carry the residues of Claims 5 and 12.
- **Claim 39** (commit 54b7b020 Notes): IGNORED lines are counted as ignored, not as not written. The exit 1 is right.

### Unverifiable
- (none)

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/skill-out/code-fact-check-report-r3.md, structured per the code-fact-check skill.
- Answered: yes. All 12 brief items were checked, executed where runtime behaviour was claimed (bats answer-file subset and full suite, plus 5 probes).
- Out of scope: hermeticity lint, health-check and confinement probe were not run (they are not claims about this code; Claim 9 notes only that they are unrecorded). The research doc's branch name `feat/board-answer-file` vs the reviewed `work` was not checked.
- Escalate: Claim 34b (`run_answer`'s rc>1 path exits the caller, so `answer-file` aborts part-way and loses exit 3, the footer and the log line) to the code-review synthesis as a real defect, not a doc fix.
- Decisions I made: I counted the abort path as refuting the "3 > 1 > 0" and "whatever else happened" claims although it needs an unmodelled exit inside `answer`, because that path is exactly what the mapping exists for. I treated the unanswered-slug-with-blank/colon cases as Mostly accurate rather than Incorrect, because they are loud (exit 1), not silent.
