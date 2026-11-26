# Code Fact-Check Report

Commit: e69bb568

**Repository:** /tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/target-skill (branch `work` at e69bb568, base `main` ad2dcd30)
**Scope:** Submitted claims only (the fourteen critic assertions in `submitted-claims.md`, numbered from 66); no harvested claims
**Checked:** 2026-11-25 (probe timestamps are UTC, 2026-11-26T07:50Z to 07:57Z)
**Total claims checked:** 15 (14 submitted; claim 3 split into 68a/68b on verdict divergence)
**Summary:** 10 verified, 3 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. None of the claims below matches a logged pattern, and neither Incorrect verdict is a fabricated symbol or API, so nothing qualifies for the log. (This run writes nothing inside the clone in any case.)

**Execution provenance (shared).** The probe files sit in the scratch dir `S=/tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/skill-scratch/submitted-claims`. `helpers.bats`, `perf.bats` and `p14.bats` are board.bats's own `setup()`, `board()`, `mkrepo`, `offmain`, `ident` and `entry` helpers with every `@test` removed, `REPO_ROOT` pinned to the clone, and the probe cases appended. They keep the suite's network-tool shims and sentinel.

| Run | Command | cwd | Exit | UTC start | Output |
|---|---|---|---|---|---|
| E1 | `timeout 600 bats -f answer-file test/scripts/board.bats` | clone | 0 (6/6 ok) | 2026-11-26T07:50:57Z | `$S/bats-answer-file.log` |
| E2 | `timeout 600 bats helpers.bats` (P1, P2, P8, P6) | `$S` | 0 (4/4 ok) | 2026-11-26T07:53:56Z | `$S/probes-1.log`, `$S/p1-listing.out`, `$S/p1-af.out`, `$S/p2.out`, `$S/p8.out`, `$S/p6.out` |
| E3 | `timeout 600 bats perf.bats` (P3 timing by K, P3b packed vs loose) | `$S` | 0 (2/2 ok) | 2026-11-26T07:54:30Z | `$S/probes-perf.log`, `$S/p3.out` |
| E4 | `timeout 300 bash -c '<gitdir_link timing>'` in a fresh `mktemp -d "$S/gl.XXXXXX"` | `$S/gl.*` | 0 | 2026-11-26T07:55:14Z (end) | `$S/p3c.out` |
| E5 | `timeout 300 bats p14.bats` (core.worktree newline forgery) | `$S` | 0 (1/1 ok) | 2026-11-26T07:56:05Z | `$S/probes-p14.log`, `$S/p14.out` |
| E6 | `timeout 600 bats test/scripts/board.bats` (full suite) | clone | 0 (51/51 ok) | 2026-11-26T07:56:49Z | `$S/bats-board-full.log` |
| E7 | `wc -l scripts/board.sh scripts/lib/board-answer-file.sh scripts/lib/board-answer.sh` | clone | 0 | 2026-11-26T07:50Z | inline (174 / 94 / 275); re-runnable |

No probe process is left running. `ps` after E6 showed only the container's own init `sleep`.

---

## Submitted Claims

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

## Claims Requiring Attention

### Incorrect
- **Claim 68b** (`scripts/lib/board-answer-file.sh:65-82`): growth is not limited to doc size. Each answer adds loose objects, and every later answer's `gitdir_link` (`scripts/lib/board-answer.sh:46-54`) forks one `realpath` per `objects/??` directory: 11 ms with none, 274 ms with 256.
- **Claim 79** (`scripts/lib/board-collect.sh:166-169`): a repo-local `core.worktree` holding a newline reaches the listing through the `weekly` line's `$TOP`. That forged a real-slug `Q-001 …: TEXT` line, which `answer-file` wrote to main from an unedited saved listing (E5).

### Mostly Accurate
- **Claim 68a** (`scripts/lib/board-answer-file.sh:65-82`): reproduced 209 → 263 ms per answer (+26% by K = 40). The cost rises with loose-object directories up to about +260 ms per answer, so "roughly flat" needs that bound stated.
- **Claim 72** (`scripts/lib/board-answer-file.sh:68-75`): duplicate lines never reach `answer`. Their `NOT WRITTEN` line has no paste block and no run-log entry. Say "every non-duplicate answered line".
- **Claim 74** (`scripts/lib/board-answer-file.sh:9-12`): a leaf by calls and sourcing, but it reads the globals `board.sh` sets (`AFILE`, `DRY`, `TMP`, and `REG` through `project_line`). "Only downward" needs that qualifier.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/skill-out/code-fact-check-submitted-claims.md, structured per the code-fact-check skill's "Submitted claims" section.
- Answered: yes. All fourteen submitted claims have verdicts (numbered 66-79, with 68 split into 68a/68b); the runtime claims were executed.
- Out of scope: harvested claims from the diff (Stage 1's); the hallucination log (no fabrication found, and nothing may be written inside the clone).
- Escalate: Claim 79 is a real path for repo-controlled text to become an owner answer: `core.worktree` → `$TOP` → `weekly` line → forged entry → `answer-file` writes it. Whether a writer of the repo's `.git/config` is in scope (board.sh's H1 says the repos are container-writable; memory S1 puts a hostile author out of scope for review briefs) is the orchestrator's call. Claim 68b's `gitdir_link` cost belongs to the performance synthesis.
- Decisions I made: I split claim 3 into its measurement (68a) and its mechanism (68b) because they earn different verdicts. I verdicted claim 79's security premise as a fact, independent of the threat-model scope question.
