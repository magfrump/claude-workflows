# Security Review — branch `work` (board.sh answer-file)

**Scope:** `git diff main...HEAD` (main ad2dcd30 → work e69bb568), 6 files, in the clone `q377/target-skill`
**Date:** 2026-11-25
**Based on:** `skill-out/code-fact-check-report.md` (Stage 1, three runs merged) and the threat-model lines H1/S1 from `git show main:docs/constraints.md` as pasted in the brief

Commit: e69bb568

## Trust Boundary Map

```
B1 (new): [owner's answers file, S1]        → [realpath -e + -f/-r check (board.sh:75); parser board_line/entry_line] → [PROJ/QID/TEXT/WANT_SLUG globals]
B2 (new): [header text `== PATH`, S1]       → [project_line against the registry S2]                                → [registry line p that answer cds to]
B3:       [repo-controlled main content, S3] → [questions.sh check grammar; open_rows; scrub]                       → [listing text the owner saves as S1]
B4:       [answer TEXT from S1]             → [answer's one-line / UTF-8 / control-char checks]                   → [LINE committed to the repo's main under the owner's identity]
B5 (moved): [answer's exit status]           → [run_answer exit mapping (was board.sh)]                            → [answer_file's counters and final exit code]
B6:       [environment, S4]                 → [DRY="" WANT_SLUG="" AFILE="" reset (board.sh:73)]                 → [answer's dry-run and stale-guard switches]
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | answers file (path given on the command line, owner-edited, but its content is largely a copy of the board's own listing) | request-time | Owner-authored text: trusted for intent of the lines the owner edits; **untrusted** for the lines copied from the listing (they carry repo text, S3) toward the "write an owner answer" sink |
| S2 | registry (`BOARD_REGISTRY` / `~/.config/claude-board/repos`) | deploy-time (owner config) | trusted for choosing which repo is written |
| S3 | each repo's main: `questions.md` headings, Needs routes, other listing text | runtime-mutable (agent sessions write it) | **untrusted** toward exec and toward "becomes an owner answer"; read only as git objects |
| S4 | environment (`DRY`, `WANT_SLUG`, `TMPDIR`, PATH) | request-time | PATH/TMPDIR trusted (owner's shell, as board.sh's header states); `DRY`/`WANT_SLUG` untrusted (must not leak in), and reset |

What enters: one owner-named file whose lines decide which registered repo and which entry gets an answer committed under the owner's git identity. The new trust question is B3→B1: the file is mostly the board's own listing, so repo-controlled text sits in it, and any unedited listing line that parsed as an answer would let repo text become an owner answer. The diff also moves the exit-mapping (B5) into a shared function and adds two behaviour switches (B6) that must not be environment-settable.

## Findings

#### 1. The abort path in `run_answer` ends an `answer-file` run part way: exit 3 becomes 1, later lines are never tried, and the run's temp dir (repo file copies, index, commit message) is left behind

**Severity:** Low
**Location:** `scripts/lib/board-answer.sh:176-181`, `scripts/lib/board-answer-file.sh:73-76`, `scripts/board.sh:104-105`
**Evidence:**
> `  set +e; ( set -e; answer ); rc=$?; set -e` (board-answer.sh:176)
> `    ( nope "the board stopped (exit $rc) before moving $PROJ's main" ); return 1` (board-answer.sh:181)
> `    TMP="$base/f${lns[i]}"; mkdir -- "$TMP"` (board-answer-file.sh:73)
> `trap 'rm -rf -- "$TMP"' EXIT` (board.sh:105)
**Boundary:** B5
**Move:** 3 (error path)
**Confidence:** High (executed)
**Legibility-target:** for-author

`run_answer` turns errexit back on (line 176) before the `( nope … )` subshell, which always exits 1, so when `answer` stops unmoved with a code above 1 (an unmodelled git failure, say) the whole board process exits right there. It does not `return 1` (this is the fact-check's escalation E1). Under `answer-file` that means the remaining lines are never attempted, no footer and no `answer-file` run-log line are written, and an earlier line's exit 3 is reported as 1. Exit 3 is the signal that a checkout sits behind main and needs its repair; its repair text was already printed, but anything that reads the code loses it. Specific to this diff: the EXIT trap expands `$TMP` at exit time, and at that moment `TMP` is the per-line subdirectory, so only that subdirectory is removed. The `mktemp -d` base, holding earlier lines' copies of each repo's `questions.md`, `questions-archive.md`, `watching.md`, the temporary index and the commit message, stays in `$TMPDIR`. This fails closed: nothing extra is written, and the leftover dir is mode 0700 under the owner's uid, holding data the owner can already read. That is why it is Low (resource lifecycle and a weakened integrity signal) rather than a confidentiality breach. The single `answer` path is unaffected (TMP is the base there, and exit 1 is its intended code).

Reproduction (executed; the probe is `skill-scratch/security/probe.bats`, test P4): `onmain alpha` with the existing `mv` shim (alpha ends up written behind, exit 3), plus a `git` shim that exits 128 on `hash-object` only when `$PWD` is `*/beta`; a file answering alpha Q-001, beta Q-001 and beta Q-002. Observed: `status=1`; alpha's `WRITTEN … but its checkout … is behind` and beta's `NOT WRITTEN … the board stopped (exit 128)`; no footer; beta Q-002 never tried; `claude-board.XXXXXX/f2/{a/questions.md,index,moved,msg,…}` left in `$TMPDIR`.

**Recommendation:** In `run_answer`, keep the `nope` subshell from tripping errexit (`( nope … ) || :; return 1`, or drop the `set -e` on line 176 now that `local -` restores the caller's options), and add the test the fact-check found missing (an `answer` exit above 1, unmoved, inside `answer-file`, after an exit-3 line). Independently, have the trap remove a variable that never changes (`BASE_TMP`) rather than `$TMP`.

#### 2. `--dry-run`'s `WOULD WRITE` is not the same check set as a real run (convergence note)

**Severity:** Informational
**Location:** `scripts/lib/board-answer.sh:237-238`
**Evidence:**
> `  if [[ -n "${DRY:-}" ]]; then  # every check passed; the first write is next`
**Boundary:** B6
**Move:** 4 (check vs use)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

The dry run stops before `hash-object`, so the post-conditions that come after it never run: the one-file `diff-tree` check, the reader's re-read of the new commit, the compare-and-swap `update-ref` and the in-place `w_check` write. A `WOULD WRITE` is a forecast, and the real run re-checks everything (it is not a gate that something else trusts), so this is not a security weakness. It overlaps fact-check claims 8, 9, 27, 28 and 54/55 (the guide's and the comment's "runs every check"). No fix is needed on security grounds; the doc wording belongs to the correctness and documentation lane.

## Untested bypass candidates

Every bypass candidate enumerated for the three guards the diff adds (stale-slug guard, duplicate refusal, the `DRY`/`WANT_SLUG` reset) was traced or executed (see Endorsement Claims). One candidate for the B3→B1 property remains only partly traced:

- **A newline injected into a non-entry listing line** (an `UNREADABLE`, `feedback` or `weekly` record), which would print a forged `   Q-NNN  you: …  <real-slug>: TEXT` line under a real header. The slug guard would not catch that, because the slug would be the real one. Traced: every record that carries repo text is cut to its first line (`first_refusal` uses `grep -m1`/`head -n1`, `feedback` uses `${out%%$'\n'*}`, `entry_why` replaces `\n` with a blank, `weekly` names pass `isweekly`'s date regex). Not traced: every `check_answer` `skip …` message variant that reaches `rec unreadable "UNREADABLE $id (check_answer: $r)"` (board-collect.sh:155), and the full output paths of `oddwhy`. If one of those can carry a raw newline from repo content, an unedited saved listing could carry a line that `answer-file` commits as the owner's answer. That is an outside-text injection chain, so in scope under S1.

## Endorsement Claims

- **Claim:** An unedited listing entry line cannot parse as an answer in a way that passes the stale-slug guard, because `questions.sh check` (run on main by both the listing and `answer`) refuses any heading whose slug is not `[a-z0-9-]+`, so a repo slug can never hold the `:` the parser splits on.
  **Location:** `scripts/questions.sh:396`, `scripts/lib/board-answer-file.sh` `entry_line`, `scripts/lib/board-answer.sh:218-219`
  **Evidence:** executed
  **Verified:** probe P2: a committed heading `### Q-005 · pick: [1] yes` makes the fixture fail `check` (`malformed entry heading`), so the repo is UNREADABLE and no entry line is listed; the route column is checked against the route list (the existing test "an unknown route is refused by name") and cannot hold two blanks, since `open_rows` splits on them.
  **Not verified:** the newline-in-other-records path listed under Untested bypass candidates.
  **route: code-fact-check**
- **Claim:** An inherited `DRY=1` or `WANT_SLUG` in the environment does not turn a single `answer` into a dry run or a stale-guarded one.
  **Location:** `scripts/board.sh:73`
  **Evidence:** executed
  **Verified:** probe P1: `DRY=1 WANT_SLUG=wrong-slug board.sh answer alpha Q-001 '[1]'` exits 0 and moves alpha's main by one commit.
  **Not verified:** the same environment with `answer-file` without `--dry-run` (reset by the same line 73, not executed).
  **route: code-fact-check**
- **Claim:** A `== PATH` header in the answers file only selects among registry lines; a header naming a repo missing from the registry is refused and that repo's main does not move.
  **Location:** `scripts/lib/board-answer.sh:157-165`, `:196-198`
  **Evidence:** executed
  **Verified:** probe P3: a header naming an existing but unregistered repo gives `no registry line is …`, exit 1, and its main is unchanged.
  **Not verified:** two registry lines that reach one repo by different paths (a symlink path). Traced statically: the keys differ, so the duplicate refusal does not fire, but the second write is refused by `check_answer` as already answered.
- **Claim:** Each answered line runs with its own `$TMP` subdirectory, so one line's `moved` marker cannot make a later line's failure read as "main has the answer".
  **Location:** `scripts/lib/board-answer-file.sh:73-76`
  **Evidence:** executed
  **Verified:** probe P4: after alpha's line left `f2/moved`, beta's later failure was reported as `NOT WRITTEN … before moving` (it read `f4`, which has no marker).
  **Not verified:** a run in which line numbers collide (not possible with distinct `n`, but not exercised).
- **Claim:** The new code passes file-derived text to `printf` only as arguments, never as the format string, and has no `eval`, `sh -c` or re-parsed shell string.
  **Location:** `scripts/lib/board-answer-file.sh:57-91`
  **Evidence:** read-static
  **Verified:** grep and reading of every `printf`/`echo` in the new lib; `IGNORED LINE` output still passes through `scrub_reexec`'s scrub.
  **Not verified:** `trim`'s behaviour on bytes the scrub later removes (board-collect.sh:176).

## Primitive sweep

Primitive: file read / path construction (new call sites in the diff)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/board.sh:75` `realpath -e -- "$2"` | S1 path argument | `--`, `-f` and `-r` after resolution, before `cd /` | cleared: the owner names the file; a FIFO or directory is refused (exit 2) |
| `scripts/lib/board-answer-file.sh:64` `done < "$AFILE"` | S1 | resolved absolute path | cleared: read once, line by line (a change between check and read is the owner's own file; out of scope) |
| `scripts/lib/board-answer-file.sh:73` `mkdir -- "$TMP"` with `$base/f${lns[i]}` | integer line counter | none needed (an integer under the 0700 `mktemp -d`) | cleared; its cleanup gap is Finding 1 |
| `scripts/lib/board-answer.sh:200` `cd -- "$p"` (reached from the file now) | S2 via B2 | `project_line` exact or last-part match, `M -eq 1`, absolute directory | cleared: the header text never becomes the path; probe P3 |

Primitive: subprocess arguments carrying file text

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/board-answer.sh:191` perl on `TEXT` via stdin | S1 (E_TEXT) | stdin, static perl body | cleared: unchanged path, now reached per line |
| `scripts/lib/board-answer.sh:233-236` awk with `LINE` via `ENVIRON` | S1 | env, not `-v` | cleared: unchanged |
| `scripts/lib/board-answer.sh:218-219` `WANT_SLUG` in `nope` text | S1 (E_SLUG) | `printf %s` argument, scrubbed output | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Abort path ends an answer-file run part way: exit 3 lost, later lines skipped, base temp dir left | Low | B5 | `scripts/lib/board-answer.sh:176-181` | High |
| 2 | Dry run omits the post-write checks (convergence with fact-check) | Informational | B6 | `scripts/lib/board-answer.sh:237` | High |

## Overall Assessment

The change keeps the board's one write path: every answered line goes through the unchanged `answer` checks, under the owner's identity read before `git_harden`, into a registry-selected repo, with no new exec or shell re-parse. The trust question this feature adds (whether repo-controlled text in a saved listing can become an owner answer) is closed for entry lines, by `questions.sh check`'s slug grammar together with the new stale-slug guard (executed). It stays partly open only for the newline-in-other-records path listed under Untested bypass candidates. The one real defect is the errexit abort in `run_answer` (fact-check E1). Its security angle is minor: it fails closed, but it loses exit 3 and leaves a 0700 temp dir. It is fixable in place in two lines and does not point to an architectural problem. Address Finding 1 first. No findings above Low within the code paths read; the endorsement claims marked `route: code-fact-check` await execution verification there (they are executed here, by the scratch probe).

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/skill-out/security-review-2026-11-25.md, structured per the security-reviewer skill.
- Answered: yes — the full branch diff, reviewed for security with executed probes for the new guards.
- Out of scope: fact-check E2 (a typo like `slug[2]` silently skipped) is a fail-loud/H2 correctness gap with no security consequence (nothing is written), left to the correctness critics; the doc inaccuracies (claims 14, 17, 23, 30, 33, 46) are the fact-check's; install.sh packaging (not in the diff).
- Escalate: Finding 1 is the same mechanism as fact-check E1. The orchestrator should merge the two into one fix item and not file them twice.
- Decisions I made: rated the temp-dir leak Low, not Medium, because no security property is violated (a 0700 dir under the owner's uid holding data the owner can read); treated the answers file's listing-copied lines as untrusted (S3-derived) and not as owner-authored.
