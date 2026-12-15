# Security Review — feat/git-exec-state-answer-filter (pass 2, fix round)

**Scope:** `git diff c74f03ff..HEAD -- . ':!docs/reviews'` (8 files) plus the seven override-log rows and the rubric's Status cells; enclosing functions read whole: `ges_baseline` and `ges_load` (`scripts/lib/git-exec-state.sh`), `check_answer` and `answer_word` (`scripts/lib/dev-cycle-read.sh`), `file_cleared` (`scripts/build-loop.sh`), the 7c block and mode parsing of `scripts/dev-cycle.sh`, step 7 of `skills/dev-cycle/SKILL.md`
**Date:** 2026-12-15
**Based on:** this pass's code-fact-check (`fc-summary.md`, 66 claims, 0 Incorrect); pass 1's security review (`docs/reviews/security-review-2026-12-15-git-exec-state-answer-filter-p1.md`)

Commit: 2b75de53

Partial scope: the fix round only; the rest of the branch is context. Threat model: constraints H1 and S1 as pasted in the brief (gates defend against honest slips by a same-uid loop, not a hostile one).

## Trust Boundary Map

```
B1: [owner answer text: in session, questions files, answers files on main] → [cycle's reading (skill :447) → check_answer → ges_baseline "keep ID" + heading pin] → [baseline write: <common git dir>/cw-git-exec-state]
B2 (moved): [check_answer's printed line for an open entry, "OPTION ID from PATH:LINE"] → [ges_baseline *) arm: answer_word, ${out/ "$1" / }] → [refusal text → digest/cycle agent → final message / skill action]
B3: [checkout's git exec state (agent-writable)] → [ges_run ges_section + new elapsed line] → [digest 7c verdict / NOT checked]
B4: [repo files: ges_load, install.sh, GATE_CODE] → [new tie test] → [CI signal that the scan is checked, staged and gated]
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | Owner's answer lines (questions files, `docs/human-author/answers-*` on main) | runtime-mutable | the accept authority only through `check_answer`'s option rule plus the cycle's reading; UNTRUSTED for any other sink |
| S2 | `check_answer`'s output line (`out`) | derived from S1 per call | data: compared whole, printed in a refusal; never a write authority except the exact `keep ID` |
| S3 | CLI `Q-NNN` (`$1`) | request-time | validated `^Q-[0123456789]+$` at `scripts/dev-cycle.sh:147` before `ges_run`; used as a quoted pattern |
| S4 | `SECONDS` | process | trusted (availability/printing only) |
| S5 | Repo files the tie test greps | code-constant per commit | trusted as test input only |

The fix round moves no write and adds no new sink: the write at `scripts/lib/git-exec-state.sh:151-152` is still reached only from the `"keep $1")` arm. What changed is the text around the authority: a new route (`you: judgment`, `[1] accept` / `[2] not accepted`), a skill sentence that makes the cycle the only filter for text after the option, and new refusal wording that tells the cycle what to do next. The question for B1 is therefore whether the skill text and the refusal text together steer an honest cycle away from closing a caveated answer; they do not fully.

## Findings

#### 1. A caveated answers-file accept still reaches the baseline: the tool output the skill calls "an option alone" is identical for `Q-NNN: [1], but revert …`, and the new refusal tells the cycle to close it

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:447`; `scripts/lib/git-exec-state.sh:141`; `scripts/lib/dev-cycle-read.sh:1490`; `scripts/build-loop.sh:3056-3063`
**Boundary:** B1, B2
**Move:** 11 (bypasses of the accept guardrail), 2 (assumed sanitization: the skill assumes the cycle reads the raw line)
**Confidence:** High for the mechanism (executed); Medium that an honest cycle takes the path
**Legibility-target:** for-author

**Evidence:**
- `skills/dev-cycle/SKILL.md:447`: "an answer that says more than its option (`[1], but revert the hook first`), in session or in an answers file, is not recorded or closed, and the mode is not run on it. Quote it in the final message and leave the entry open, as for `seen` or prose, which pick no option. When `--check-answer` reads the open entry from an answers file as an option alone (`keep Q-NNN from PATH:LINE`, or `drop`), close it as step 7 closes a file answer (under the same image guard) and land it with `--file-answered`"
- `scripts/lib/git-exec-state.sh:141`: `"keep $1"|"drop $1"|"done $1") ges_refuse "$b: an answers file answers it (${out/ "$1" / }), and the cycle closes the entry first" ;;`
- `scripts/lib/dev-cycle-read.sh:1490`: `if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi`
- `scripts/build-loop.sh:3062-3063`: `r="$1: [$n] (from ${raw#"$r from "})"` / `[[ "$3" == "$r" ]] || { echo "refuse docs/working/$2: $1's closing line \"$3\" is not \"$r\", which --check-answer's \"$raw\" on the default branch gives"; return 1; }`

Executed at 2b75de53 (scratch probe built from the test file's own `setup`/`entry`/`afile`/`ans` helpers): entry OPEN, answers file `Q-001: [1], but revert the hooksPath change first` → `--check-answer`: `keep Q-001 from docs/human-author/answers-12-9-26.txt:1`; baseline mode: `refuse baseline: … an answers file answers it (keep from docs/human-author/answers-12-9-26.txt:1), and the cycle closes the entry first`. After the step-7 close `Q-001: [1] (from docs/human-author/answers-12-9-26.txt:1)`: `--check-answer`: `keep Q-001`; baseline mode: `baseline written: e9f1fcc2…`. Same in session: `ans 'Q-001: [1], but revert the hook first'` → `baseline written`.

The skill's new sentence is the right rule, but the text an honest cycle actually acts on contradicts it. The skill's own example of "an option alone" is the printed line `keep Q-NNN from PATH:LINE`, which `check_answer` prints for the caveated line too (it reads the leading token, row 21); nowhere does the skill say to open PATH:LINE and read the rest of it. The refusal at `:141`, new in this round, then says "the cycle closes the entry first" for that exact case (fact-check Claim 49), and `--file-answered`'s gate (`file_cleared`) rebuilds the closing line from `check_answer`'s reading, so no tool notices the caveat. Result: a 7c state the owner asked to change becomes the baseline, and section 7c then prints "unchanged" for the hook or config the owner objected to. This is an honest-slip path (owner writes a qualified accept; cycle follows the printed instruction), so it is in scope under S1 at normal severity. The `[2] not accepted` route does bound the case where the owner objects with an option word (probe: recorded `[1]` then file `Q-001: [2]` → `refuse baseline: … reads keep but … reads drop`), so the residual is narrower than pass 1's.

**Recommendation:** Make the skill's test mechanical where it can be: for a 7c entry, "open PATH:LINE and close only when that line, after an optional `- `, is exactly `Q-NNN: [1]`, `Q-NNN: keep` or `Q-NNN: [2]`; otherwise quote it and leave the entry open", and drop the `keep Q-NNN from PATH:LINE` example as the definition of "option alone". Change `:141`'s wording to "the cycle closes the entry when that line holds the option alone" so the refusal no longer instructs the close. The durable fix remains the research doc's candidate f (`check_answer` reports "option, then text" for every caller).

#### 2. A prose retraction after a recorded `[1]` still writes the baseline (unchanged residual; the fix round's skill sentence does not reach it)

**Severity:** Medium
**Location:** `scripts/lib/dev-cycle-read.sh:1365`; `skills/dev-cycle/SKILL.md:446`
**Boundary:** B1
**Move:** 4 (check/use gap between the close and the next iteration's baseline run), 11
**Confidence:** High for the mechanism (executed); Low-to-Medium that an honest owner writes prose rather than `[2]`
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- `scripts/lib/dev-cycle-read.sh:1365`: `# 22 | otherwise: H with every file line agreeing, or R1 unrecognized against a recorded H | H ID | t1 t2 t3 t4 t7`
- `skills/dev-cycle/SKILL.md:446`: "ANSWERED on main: run `dev-cycle.sh --git-exec-baseline Q-NNN` with its ID through d6 from WT (one answer line, exit 0)."

Executed: entry ANSWERED `[1]`, then answers file `Q-001: no, revert it` → `baseline written: e9f1fcc2…`. The skill's 7c close happens in one iteration and the baseline runs at the next ("so it runs at the next iteration"), which leaves a window in which an owner's second thought, written as prose, is read as `unrecognized` and ignored (row 22). The new skill sentence governs what the cycle records or closes; for an ANSWERED entry the cycle runs the mode without looking at answers files, so the sentence does not apply. The research doc records this residual (section 9, "What still reads as accept, after d"), and an option-shaped retraction (`[2]`) does refuse; filed because it is a concrete honest-owner path and the floor rule keeps it at Medium.

**Recommendation:** In the ANSWERED arm of the skill, have the cycle run `--check-answer` first only as it already does, and additionally quote in the final message any answers-file line for the ID dated after the close before running the mode; or accept it explicitly as a residual with its revisit trigger pointing at candidate f. Either way the rubric should not mark pass 1's Finding 1 fully resolved.

#### 3. Refusal and decline text state the option rule more widely than the reader applies it

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:134,142`
**Boundary:** B2
**Move:** 3 (error path: what the message tells the next actor)
**Confidence:** High (executed)
**Legibility-target:** for-author

**Evidence:**
- `scripts/lib/git-exec-state.sh:142`: `*) ges_refuse "$b, and its answers file line (${out/ "$1" / }) picks no option, so the cycle leaves the entry open: a line that leads with [1], 1 or keep accepts" ;;`

Executed: open entry, file line `Q-001: keep it` → `unrecognized Q-001 from …`, and the refusal says "a line that leads with [1], 1 or keep accepts", which that line already does (fact-check Claims 47, 50b). Fails safe (no write), but it teaches the owner a wrong rule and invites a reworded line that may carry a caveat after a token the reader does take (`keep, but …`), which then feeds Finding 1. No security weight on its own.

**Recommendation:** Say "a line that is `Q-NNN: [1]` or `Q-NNN: keep`" in both messages, matching the exact-line rule recommended in Finding 1.

#### 4. The new tie test does not hold `ges_load`'s check of the scan itself

**Severity:** Informational
**Location:** `test/scripts/git-exec-state.bats:260`
**Boundary:** B4
**Move:** 5 (invert what the check prevents)
**Confidence:** High (read; fact-check Claim 61)
**Legibility-target:** for-automated-gate

**Evidence:**
- `test/scripts/git-exec-state.bats:260`: `grep -qF -- "/$f" <(grep -B1 -A3 '^ges_load()' "$top/scripts/lib/git-exec-state.sh") || { echo "ges_load does not check $f"; return 1; }`

The `-B1` window includes the `GES_SCAN=…/devcontainer-config/cc-exit-scan.sh` definition line (`scripts/lib/git-exec-state.sh:13`), so `/cc-exit-scan.sh` matches even if `"$GES_SCAN"` were dropped from `ges_load`'s regular-file/not-a-link loop (`:16`). Test 10 still catches a scan beside a link to `scripts/`, so the H1 load guard is not unguarded; the tie test is weaker than its title.

**Recommendation:** Grep only the `for f in` line of `ges_load` (or start the window at `^ges_load()` with no `-B`).

## Untested bypass candidates

- **Multi-line `out` in the `*)` arm** (`scripts/lib/git-exec-state.sh:137-143`): read only. Every inner arm returns before the write, so a second line cannot write; unlike the skip arm (`:136`) this arm does not flatten newlines, so it could print a two-line refusal. Not exercised: no reachable `check_answer` branch was found that prints two lines (each `echo` is followed by `return`; `src` comes from one `read -r` of an index row).
- **An answers-file path containing ` from `**: `answer_word` cuts at the first ` from ` (`dev-cycle-read.sh:1414`), so the word is still `OPTION ID`; refusal only. Not executed (answers files are named `answers-*` under one directory).
- **The cycle's reading of "more than its option" in session**: no tool is behind it, so it cannot be executed; the probe shows the in-session caveat writes once recorded (Finding 1).
- **Pass 1's carried candidates** (token in an existing made-local path; git's error text in `GES_WHY`): deferred by override-log row C8; the ENOSPC case is claimed checked there (mawk exits 2), not re-run here.

## Endorsement Claims

- **Claim:** At 2b75de53 the baseline write (`:151-152`) is reached only from the `"keep $1")` arm; every arm of the new inner `case` in `*)` ends in `ges_refuse` followed by an unconditional `return`.
  **Location:** `scripts/lib/git-exec-state.sh:127-154`
  **Evidence:** executed
  **Verified:** read `ges_baseline` whole; `timeout 600 bats test/scripts/git-exec-state.bats` 12/12, including test 6's differential corpus (116 cases); probes P1, P5 (both refuse in the `*)` arm).
  **Not verified:** `check_answer` output under a failing `$2/answer` write (read: empty `out` falls to the `"$out"` arm, "no known shape").
  **route: code-fact-check**
- **Claim:** `$1` reaching `${out/ "$1" / }` and the `case` patterns is a quoted literal and has passed `^Q-[0123456789]+$` at `scripts/dev-cycle.sh:147`.
  **Location:** `scripts/dev-cycle.sh:146-147`, `scripts/lib/git-exec-state.sh:138-142`
  **Evidence:** read-static
  **Verified:** the mode parser and the only call `ges_run ges_baseline "${CHECK_ARGS[0]}"` (`:239`).
  **Not verified:** a caller sourcing the lib and calling `ges_baseline` directly (none found in the diff).
  **route: code-fact-check**
- **Claim:** The elapsed-time line adds output after `ges_run` and does not alter its exit path: `ges_run` prints NOT checked and returns 0 on a death, and the `|| true` was already present at c74f03ff.
  **Location:** `scripts/dev-cycle.sh:812-814`, `scripts/lib/git-exec-state.sh:156-158`
  **Evidence:** executed (test 1 asserts the line; test 12 asserts NOT checked on a failed comparison)
  **Verified:** the diff and `ges_run`.
  **Not verified:** a consumer that took the `Entry heading:` line as the section's last line (none found by grep in `scripts/` and `skills/`).
  **route: code-fact-check**

## Primitive sweep

Primitive: file write (the baseline) — no new call site in this round.

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/git-exec-state.sh:151-152` mktemp + `mv -f` | S1 via S2 | `"keep $1"` whole-line, heading regex, hash prefix | Findings 1, 2 (authority, via the cycle); mechanics unchanged |

Primitive: printing derived repo text (`ges_refuse` with `out`) — `:136`, `:141`, `:142`: S2 is `check_answer`'s own wording plus a validated ID and an answers-file path from `git ls-tree`; printed to the digest/stdout only, never executed. Cleared.

No exec, source, eval or deserialization call site was added by the fix round.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Caveated file accept reaches the baseline; skill example and refusal text steer the close | Medium | B1, B2 | `skills/dev-cycle/SKILL.md:447`; `scripts/lib/git-exec-state.sh:141` | High (mechanism) / Medium (likelihood) |
| 2 | Prose retraction after a recorded `[1]` writes (unchanged residual) | Medium | B1 | `scripts/lib/dev-cycle-read.sh:1365` | High (mechanism) / Low-Medium (likelihood) |
| 3 | Messages state the option rule wider than the reader | Informational | B2 | `scripts/lib/git-exec-state.sh:142` | High |
| 4 | Tie test does not hold ges_load's scan check | Informational | B4 | `test/scripts/git-exec-state.bats:260` | High |

## Pass 1 resolution

| Pass 1 finding | Status at 2b75de53 | Note |
|---|---|---|
| 1 (Medium) objection beside/after accept writes; skill dropped the exact-line close | Partially resolved | `[2] not accepted` gives the owner an option the reader honours (a later file `[2]` refuses, executed). The skill sentence states the right rule but its example and the new refusal text steer the close; no tool backs it (Finding 1). Post-close prose retraction unchanged (Finding 2). Stale research bullet fixed (section 8 note). |
| 2 (Info) opaque, capped listing | Resolved for the hint | The entry body now points to `git config --show-origin --get-all KEY` on the host (`SKILL.md:446`); 50-line cap unchanged. |
| 3 (Low) unsalted value hashes | Deferred, not fixed | Override-log row C5 with a revisit trigger (publication or second author); acceptable under S1. |
| 4 (Info) comment claimed parity with `approval()` | Resolved | `scripts/lib/git-exec-state.sh:116-118` now says "without its answers-file acceptance". |
| 5 (Info) baseline integrity by convention | No action needed | Out of scope (constraints S1), unchanged. |

## Overall Assessment

The fix round adds no new write path and no new primitive; the `*)` arm's rewrite refuses on every branch, the ID is validated before it is used as a (quoted) pattern, and the elapsed-time line does not touch the fail-closed path. The security question is all on B1: the route change genuinely narrows pass 1's finding for an owner who objects with `[2]`, but for a caveated `[1]` the only barrier is a skill sentence whose own example (`keep Q-NNN from PATH:LINE`) and the new refusal text ("the cycle closes the entry first") point an honest cycle the other way, and a prose retraction after the close is still ignored. Both are fixable in place with wording (skill and `:141`) at no cost to the lib; the structural fix is candidate f in `check_answer`. No findings beyond these within the code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter/docs/reviews/security-review-2026-12-15-git-exec-state-answer-filter-p2.md, structured per the security-reviewer skill.
- Answered: yes
- Out of scope: a deliberately hostile loop writing the baseline file or planting answers (constraints S1); the whole-branch review (the final pass).
- Escalate: Finding 1's wording fix (skill `:447` example and `git-exec-state.sh:141`) before the rubric marks pass 1's A1 resolved; whether Finding 2 is accepted as a recorded residual is the author's call.
- Questions I would have asked: none
- Decisions I made: kept Finding 2 separate from Finding 1 at Medium under the floor rule, though it is a pre-existing residual the round did not touch; probes ran in my scratch dir from a copy of the test file's helpers.
