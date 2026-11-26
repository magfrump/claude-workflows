Commit: e69bb568

# Architecture Review — branch `work` (board.sh answer-file)

**Scope:** `git diff main...HEAD` (ad2dcd30..e69bb568) in the clone `q377/target-skill`: `scripts/board.sh`, `scripts/lib/board-answer-file.sh` (new), `scripts/lib/board-answer.sh`; tests, guide and research doc read for context only.
**Date:** 2026-11-25
**Based on:** the Stage 1 code-fact-check (`skill-out/code-fact-check-report.md`, as summarised in `shared-block-stage2.md`), escalations E1 to E3.

**Scope check:** in scope. Module structure (a new sourced lib, a new mode in the composition root `board.sh`), public surface (a new CLI form and a new lib function, `run_answer`, now the entry point for both answer modes), a data model (the saved listing becomes an input format the owner edits) and a cross-cutting concern (exit-code mapping and the run log, shared by both modes). Tests, the guide and the research doc are out of scope, read only for context.

**Security cross-reference:** the scan found `docs/reviews/security-review-*.md`. The newest, `docs/reviews/security-review-2026-11-18-roadmap-staleness.md` (Commit: `969e8227`), has a Trust Boundary Map (B1 to B4) that covers the roadmap digest, not the board. None of its labels coincide with a finding below. It predates this diff, so any boundary it describes may be stale. No finding here moves a trust-boundary crossing.

## Dependency Map

- **`scripts/board.sh`** is the composition root. It validates argv, sources four libs in a fixed order (`dev-cycle-read.sh` → `board-collect.sh` → `board-answer.sh` → `board-answer-file.sh`) and sets the process-wide globals (`DRY WANT_SLUG AFILE IDENT REG TMP`). It owns the `EXIT` trap that removes `$TMP`, then dispatches to `run_answer` (single answer), `answer_file` (the new mode, which exits) or the listing (`render_text`, defined in `board.sh`).
- **`lib/board-answer-file.sh`** (new, 94 lines) depends downward on `board-answer.sh` (`run_answer`, `project_line`, `log_run`) and `board-collect.sh` (`trim`), and on the globals `board.sh` sets (`AFILE DRY TMP REG IDENT`). It writes `PROJ QID TEXT WANT_SLUG TMP` for `answer` to read, and reads `P M` back from `project_line`. Nothing sources or calls it except `board.sh`, so it adds no cycle.
- **`lib/board-answer.sh`** (275 lines) is the write core. It now holds `run_answer` (the exit mapping moved here from `board.sh`) and `project_line` (extracted from `answer`). It also reads two new inputs, `DRY` and `WANT_SLUG`, which exist only for `answer-file`. That is the one place where knowledge points upward: the core now branches on a flag its newest caller defines.
- **The listing format** is a new de facto contract. Its producers are `render_text` (`board.sh:110-127`) and the strings in `board-collect.sh`. The HTML page brief (`docs/working/briefs/2026-11-24-board-html.md:31`) adds a template of it. Its only parser is `board_line` and `entry_line` in the new lib.

Direction is mostly sound: the new module is a leaf that sits above the write core, and the write path stays single (S3, the constraint "one code path per job, one source of truth per rule or grammar"). The weak points are two pieces of shared mutable state, `TMP` and the listing grammar, not the import graph.

## Findings

#### 1. Per-line scratch isolation rebinds the global `TMP` that the process's EXIT trap reads, so an abort mid-loop leaks the run's temp dir and skips the footer and the run-log line

**Severity:** Coupling
**Location:** `scripts/lib/board-answer-file.sh:73-76`, `scripts/board.sh:104-105`, `scripts/lib/board-answer.sh:176-182`
**Evidence:**
> `    TMP="$base/f${lns[i]}"; mkdir -- "$TMP"` (board-answer-file.sh:73)
> `    set +e; run_answer; rc=$?; set -e` (board-answer-file.sh:75)
> `    TMP="$base"` (board-answer-file.sh:76)
> `trap 'rm -rf -- "$TMP"' EXIT` (board.sh:105)
> `    ( nope "the board stopped (exit $rc) before moving $PROJ's main" ); return 1` (board-answer.sh:181)
**Move:** 7 (coupling surface), 3 (module boundary)
**Confidence:** High (the mechanism was reproduced in a model, below; the real code path was not triggered end to end)
**Legibility-target:** for-author

`answer` talks to its caller through fixed file names under one global directory (`$TMP/a`, `$TMP/r`, `$TMP/index`, `$TMP/moved`, …). To run it N times, `answer_file` does not hand `run_answer` a directory. It overwrites the process-wide `TMP` and restores it afterwards. The same variable is the one `board.sh`'s single-quoted EXIT trap expands at exit. Any exit while `TMP` points at `$base/fN` therefore removes only the subdirectory and leaves `$base` (the `mktemp -d` dir) behind. That is content coupling: `answer_file` relies on `answer`'s internal file layout and on the trap's late binding. One such exit is real today. On the "stopped before moving main" path, `run_answer` turns errexit back on, and the bare `( nope … )` subshell (status 1) then aborts the whole process. This is escalation E1, which the correctness critics own. A `mkdir` failure at :73 would do the same. Besides the leak, the abort skips the footer and the `answer-file` run-log line, and drops a 3 already earned, because the caller has no chance to finish. Reproduction (model of the three cited lines, 10 lines): `answer() { exit 5; }`, `run_answer` as at board-answer.sh:174-183, the loop as at board-answer-file.sh:73-76, and `trap 'rm -rf -- "$TMP"' EXIT`. Output: "NOT WRITTEN", exit 1, no line-2 or footer output, and the base dir still present (`skill-scratch/architecture/probe.sh`).

**Recommendation:** Make the scratch directory an explicit input of `run_answer` (for example `run_answer DIR`, setting `local TMP="$1"` inside it), and give the trap its own variable that is never reassigned (`BOARD_TMP`). Then no caller mutates the trap's target, and `answer`'s file layout stays private to `board-answer.sh`. Fix E1 so that `run_answer` returns instead of exiting, which keeps the loop, the footer and the 3 > 1 > 0 rollup in `answer_file`'s control.

#### 2. The listing grammar is restated in a second module: printed by `render_text` and `board-collect.sh`, re-parsed by hand-written patterns in `board_line` and `entry_line`

**Severity:** Coupling
**Location:** `scripts/lib/board-answer-file.sh:20-27`, `scripts/board.sh:116-122`
**Evidence:**
> `  [[ "$l" =~ ^main\ [0123456789]{4}-[0123456789]{2}-[0123456789]{2}\ ·\ [0123456789]+\ open\ watch(es)?$ ]] && return 0` (board-answer-file.sh:23)
> `  [[ "$l" == UNREADABLE* || "$l" == "no questions doc on main: "* || "$l" == "REGISTRY LINE "* ]] && return 0` (board-answer-file.sh:25)
> `        printf '   main %s · %d open watch%s\n' "$id" "$v" "$([[ $v -eq 1 ]] || echo es)" ;;` (board.sh:119)
> `        printf '   %s  %-16s  %s\n' "$id" "$route" "${v#*$'\t'}" ;;` (board.sh:121)
**Move:** 3 (module boundary), 7 (coupling)
**Confidence:** High
**Legibility-target:** for-author

The saved listing is now a data format the owner edits and the board reads back. Its grammar has no single definition. The `printf` formats in `render_text` (board.sh), the `WHY`/`rec` strings in `board-collect.sh` (for example `board-collect.sh:47`, "no questions doc on main: …"), the footer and "To answer:" lines in `board.sh:171-173`, and the HTML page's planned answers-file template all produce it. Separately, eight literal patterns in a different file parse it. S3 asks for "one source of truth per rule or grammar, never restated". Any wording change to a listing line, which the parallel HTML loop is likely to make in `board.sh`, now has to be mirrored in `board-answer-file.sh`, and nothing points from the producer to the parser. The failure direction is mostly loud: an unrecognised line becomes `IGNORED LINE` with exit 1. So the cost is churn and confusing exit 1s on a clean saved listing, not silent loss. The exception is E2: an entry line whose slug has no blank and no colon is skipped silently. The first answer-file test round-trips a real listing, which partly guards this. But the `feedback`, `weekly`, `REGISTRY LINE` and "not compared" lines in that test are typed by hand (`board.bats`, "Other lines the listing can print"), not rendered, so drift in those producers is not caught.

**Recommendation:** Keep the grammar's patterns next to the code that prints them: one small block of named formats and skip patterns in a shared lib that both `render_text` and `board_line` use, or at least a comment on each producer naming `board_line` as its parser. Extend the round-trip test to render the feedback, weekly and UNREADABLE lines from real records instead of typing them.

#### 3. The write core now branches on caller-specific mode flags (`DRY`, `WANT_SLUG`) read as ambient globals, and `log_run` goes quiet for every caller in dry-run mode

**Severity:** Minor
**Location:** `scripts/lib/board-answer.sh:11-16`, `scripts/lib/board-answer.sh:217-219`, `scripts/lib/board-answer.sh:237-239`
**Evidence:**
> `# One run-log line, $1 after the time; none on a dry run (DRY, answer-file).` (board-answer.sh:11)
> `  [[ -z "${DRY:-}" ]] || return 0` (board-answer.sh:14)
> `  # answer-file's stale-file guard: the line's slug is the entry's on main.` (board-answer.sh:217)
> `  if [[ -n "${DRY:-}" ]]; then  # every check passed; the first write is next` (board-answer.sh:237)
**Move:** 7 (control coupling), 2 (responsibility)
**Confidence:** Medium
**Legibility-target:** for-author

`answer` and `log_run` now take two control flags that only `answer-file` sets. They arrive through globals rather than arguments, and the core's own comments name the caller ("answer-file's stale-file guard", "DRY, answer-file"). This is deliberate and keeps one write path and one read of main (research doc, "Where the stale-slug guard runs"), which is the right trade. The cost is that the flags act at a distance. `log_run`'s dry-run suppression applies to every log line in the module (`nope`, `behind`, the success line). A future caller that logs from a dry-run context would be silenced without seeing why, and a third mode would add a third ambient flag to `answer`. `board.sh:73` resets both flags at startup, so leakage from the environment is already handled (fact-check Claim 34).

**Recommendation:** Pass the mode explicitly: `run_answer` takes `--dry-run` and an optional wanted slug, and sets them as `local` for `answer`'s dynamic scope. That way the flags exist only for the duration of one call. Phrase the core's comments in terms of its contract ("an optional expected slug") instead of naming its caller.

#### 4. The cross-file global contract is implicit and the module headers now under-describe it

**Severity:** Informational
**Location:** `scripts/lib/board-answer-file.sh:9-12`, `scripts/lib/board-answer.sh:2-6`, `scripts/board.sh:27-28`
**Evidence:**
> `# lib/board-collect.sh (trim). board.sh sets AFILE (the file's real path) and` / `# DRY (non-empty for --dry-run).` (board-answer-file.sh:11-12)
> `# are board.sh's header, and board.sh runs answer in a subshell and maps its` / `# exit.` (board-answer.sh:5-6)
> `# with the reason); 3 (answer only) written to main, but the checkout with` (board.sh:27)
**Move:** 3 (module boundary)
**Confidence:** High
**Legibility-target:** for-author

The three files share about 15 globals. The new lib's header lists 2 of the inputs it reads (it also reads `TMP REG IDENT`, writes `PROJ QID TEXT WANT_SLUG TMP`, and reads `P M`). `board-answer.sh`'s header still says `board.sh` maps the exit, though `run_answer` in that file now does (fact-check Claim 46, Stale). `board.sh`'s header still says exit 3 is "answer only" (Claim 33, Stale). In bash, the header is the only interface declaration a reader gets, so these headers are the module boundary. Their drift makes the next split or edit, including the HTML loop's, rely on reading every function body.

**Recommendation:** Give each lib one "Inputs / Outputs" header block listing the globals it reads, the globals it sets and its exit or return contract. Fix the two stale sentences when you write it.

#### 5. The listing and the single answer now refuse to run when `board-answer-file.sh` is missing

**Severity:** Informational
**Location:** `scripts/board.sh:53-54`
**Evidence:**
> `for f in "$QS" "$LIB" "$HF" "$COLLECT" "$ANSWER" "$AFILE_LIB"; do`
**Move:** 1 (dependency direction)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Every mode sources every lib up front, so the read-only listing now depends on the answers-file parser being installed. This matches the existing pattern: the listing already required `board-answer.sh`. It is tested ("a board library missing beside the script …"), and it fails closed with exit 2, so this is a note, not a defect. If the lib count keeps growing (the HTML unit may add one), per-mode sourcing would keep the listing independent of the write-side libs.

## What Looks Good

- The parser is its own leaf module. It depends only downward on `board-answer.sh` and `board-collect.sh`, and nothing but `board.sh` references it, so no cycle is introduced. [unverified — submitted as claim] (`scripts/lib/board-answer-file.sh:9-11`; `rg -l answer_file` in the clone hits only `board.sh` and the lib among scripts)
- Moving the exit mapping into `run_answer` puts the single answer and the file run on the same code, keeping one write path (S3), and shrinks `board.sh`'s answer branch to three lines. [unverified — submitted as claim] (`scripts/board.sh:129-133`, `scripts/lib/board-answer.sh:173-184`)
- Extracting `project_line` gives the duplicate check and `answer` one registry-matching rule rather than two. route: code-fact-check (Claims 48 and 49 rated Verified) (`scripts/lib/board-answer.sh:157-165`, `scripts/lib/board-answer-file.sh:60-61`)
- The stale-slug guard sits inside `answer` against the same `read_main` the write uses, so there is no second reader and no check-to-write window. route: code-fact-check (Claim 5 and Claim 53 rated Verified) (`scripts/lib/board-answer.sh:204-205`, `:217-219`)
- File sizes stay under S8's ~400-line cap (174 / 94 / 275 lines). [unverified — submitted as claim] (`wc -l` at e69bb568)

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Rebinding global `TMP` per line couples `answer_file` to `answer`'s file layout and the EXIT trap; an abort leaks the base temp dir and skips footer, log and the 3 | Coupling | `scripts/lib/board-answer-file.sh:73-76` | High |
| 2 | Listing grammar restated in a second module (S3); no shared definition between producers and parser | Coupling | `scripts/lib/board-answer-file.sh:20-27` | High |
| 3 | Write core branches on caller-specific ambient flags `DRY` and `WANT_SLUG`; `log_run` suppression is global | Minor | `scripts/lib/board-answer.sh:14,217-219,237` | Medium |
| 4 | Implicit cross-file global contract; lib headers incomplete or stale | Informational | `scripts/lib/board-answer-file.sh:9-12` | High |
| 5 | Listing now requires the answers-file lib (eager sourcing) | Informational | `scripts/board.sh:53-54` | High |

## Overall Assessment

The change keeps the board's structure healthy where it matters most. The new mode is a leaf module above a single write path, the exit mapping is shared rather than copied, and registry matching has one implementation. Both Coupling findings are fixable in place without restructuring. The most important structural concern is Finding 1: per-call isolation is done by mutating a process-wide global that the cleanup trap also reads. Together with E1's errexit abort, a single bad line can end the whole run without its footer, run-log line or exit-3 rollup, and leave the temp dir behind. Making the scratch dir an argument of `run_answer` and the trap's variable immutable fixes both the coupling and the leak. Finding 2 is worth doing before the parallel HTML loop changes the listing's wording, since that loop is the most likely source of producer/parser drift.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/skill-out/architecture-review-2026-11-25.md, structured per the architecture-review skill.
- Answered: yes. Covers the new module, the exit mapping moved into `run_answer`, and the globals the three files share.
- Out of scope: correctness of the E1 errexit abort and the E2 silent skip (correctness critics own them; cited only for their structural consequence), the tests, guide and research doc (read for context), and `install.sh` packaging (no `install.sh` in the clone root).
- Escalate: E1 is the trigger for Finding 1's leak and lost footer and exit 3. Route its fix together with Finding 1's recommendation so `run_answer` returns rather than exits.
- Decisions I made: I treated the saved listing as a data model (trigger category 3), which brings S3's "one grammar" rule into scope. I used a 10-line model probe instead of driving the real abort path, which needs `answer` to fail with an unmodelled exit.
