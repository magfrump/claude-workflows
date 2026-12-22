# Security Review — feat/git-exec-state-answer-filter (final confirming pass 2, after the merge of main's range-line reader)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (17 files), plus the enclosing units read in `scripts/lib/dev-cycle-read.sh` (`check_answer`, `answer_word`, `ans_names`, `entry_at`, the contract table and the range-line comments) and `scripts/d6.sh`
**Date:** 2026-12-15
**Based on:** Stage 1 merged code-fact-check at fe2dd03c (k=3, `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`); shared brief `…/2026-12-15-git-exec-state-answer-filter/shared.md`; override-log rows 1144-1158

Commit: fe2dd03c

## Trust Boundary Map

```
B1: [questions files on the default branch (entry Status, heading, answer lines)] → [check_answer: ANSWER_AWK, rows 1-22] → [ges_baseline case match → baseline write]
B2 (new via merge): [owner's answers files on main: range lines Q-A..B: [N] and the next line] → [ANSWERS_FILE_AWK + check_answer rows 23-25 (and row 17 against a recorded answer)] → [printed line → ges_baseline]
B3: [main checkout's git state + container global config/attributes] → [git_exec_snapshot tag mode (reads only) → GES_PERL hash/filter] → [digest section 7c, baseline file]
B4: [baseline file cw-git-exec-state in the common git dir (agent-writable)] → [ges_section header check, ges_split, cmp] → [unchanged / changed verdict]
B5: [image copy /opt/claude-workflows via d6.sh] → [ges_ok / ges_load: regular file, not a link, parses] → [sourced lib and scan code (H1)]
```

| Label | Source | Mutability | Trust (per sink class) |
|---|---|---|---|
| S1 | questions files at MAIN_SHA (Status, heading, `Q-NNN:` lines) | runtime-mutable (cycle and owner commits) | UNTRUSTED toward the baseline-write decision; read only through `check_answer` |
| S2 | answers files `docs/human-author/answers-*` at MAIN_SHA, range lines included | runtime-mutable (owner text) | UNTRUSTED toward the write decision; honest-slip and change-of-mind text in scope |
| S3 | `check_answer`'s printed line and `ANSWER_HEADING` | derived from S1/S2 | trusted only as matched whole (`case` exact strings, anchored regex) |
| S4 | main checkout's git config, hooks, attributes, worktrees | runtime-mutable (any session) | UNTRUSTED for exec (never run: H1); data for the hash |
| S5 | `$HOME/.gitconfig`, XDG git config and attributes | runtime-mutable | as S4 |
| S6 | baseline file `cw-git-exec-state` | runtime-mutable, agent-writable | input to the comparison only (header-checked); hostile edits out of scope (S1) |
| S7 | `--git-exec-baseline` argv | request-time | validated `^Q-[0-9]+$`, exactly one argument |
| S8 | lib/scan code under `/opt/claude-workflows` | deploy-time (root-owned image) | trusted for source/exec when reached through d6 |
| S9 | cycle records `docs/working/cycles/cycle-*.md` (working tree, `rawfile`) | runtime-mutable | trusted for availability only (missing baseline reads as "changed") |
| S10 | `GES_PERL`, `GES_DATA`, `GES_ALLOW`, `GES_DEFAULTS` | code-constant | trusted |

What enters from outside is owner and cycle text on the default branch (S1, S2), which decides the one write, and the checkout's git state (S4, S5), which is hashed and never executed. The merge added B2's range-line shapes to what reaches `ges_baseline`; the branch's statements assume every new shape either prints a ` from` line for an open entry or a `skip`. That holds (executed, below), but one range shape against an already-answered entry reads as the recorded answer rather than a conflict (Finding 1).

## Findings

#### 1. A later range-line `[2]` with any text after its option or on the next line does not refuse a recorded `[1]`; the baseline is written

**Severity:** Medium
**Location:** `scripts/lib/dev-cycle-read.sh:1612-1616` (range branch of `check_answer`, from main), `:1636`, `:1642`; claims that now overstate: `skills/dev-cycle/SKILL.md:452`, `docs/working/research-2026-12-07-git-exec-state-c2.md:297`, `:305`
**Boundary:** B2, B1
**Move:** 11 (bypass enumeration), 2 (implicit sanitization assumption)
**Confidence:** High on the mechanism (executed); Medium on how often an owner writes this shape
**Legibility-target:** the owner reading override-log row A14 and the skill's 7c refusal sentence

Evidence (verbatim):
```
      elif [[ "$hit" == open ]]; then
        echo "skip $a: $p:$l, a range line, $why, so it is not read for $a"; return
      else
        res=unrecognized; rw=" (a range line that $why)"
```
```
  if [[ -n "$src" && "$hit" != open && "$hit" != "$fr" && "$fr" != unrecognized ]]; then echo "skip $a: its entry in $where reads $hit but $src reads $fr"; return; fi
```
(excerpt; the unit continues to the row-20 check and `echo "$hit $a"` at :1642)

For an entry marked ANSWERED with a recorded `Q-001: [1]`, an answers-file line `Q-001..002: [2]` followed by any text (`Thanks, both look wrong.` on the next line, or `(both wrong)` after the option) is a `noted`/`unrecognized` range, which against an answered entry becomes `res=unrecognized` "as a prose line has"; `:1636` lets an unrecognized reading pass, so `check_answer` prints bare `keep Q-001` and `ges_baseline` writes. Executed in a scratch copy of the bats harness (`…/crit/sec/probe3.bats`): range `[2]` + note → `baseline written: 31a906c5…`; range `[2] (both wrong)` → `baseline written`; the single-line controls `Q-001: [2]` + note and `Q-001: [2] (wrong)` → `refuse baseline: its entry … reads keep but …:1 reads drop`. So the owner's change of mind to "not accepted", written as a batch range with a comment (the shape main's own docs say is where an exception goes), is ignored and the changed git exec state becomes the baseline. No attacker is involved: it is an honest owner answer, in scope under S1.

This is the class of override-log row A14 (prose retraction after a recorded `[1]`, Acknowledged), but the merge changed its premise: A14's reasoning and the c2 doc (:297, :305) and the skill (:452, "one that disagrees with the entry's recorded answer, such as a later `[2]`") rest on "a later `[2]` does refuse". After the merge that holds only for a `Q-NNN:` line or a plain range; a range `[2]` with any text does not. Re-filed under A14 for that reason; A14's revisit trigger itself has not fired. The filter property of this branch still holds (the rule wrote only where `check_answer` printed `keep Q-001`); the fault is the reader's reading, shared with every caller (`approval()` on merge entries).

**Recommendation:** In the reader (a main-side change, for every caller): against an answered entry, a range row that was refused but whose leading option differs from H should be a conflict `skip`, as a single line's is. If this unit may not change the reader, update A14's row and the three claims to say a range `[2]` with text does not refuse, and add a range-line case set to the t20 corpus so the residual is pinned.

#### 2. The t20 differential corpus has no range-line case

**Severity:** Informational
**Location:** `test/scripts/git-exec-state.bats:147-218`
**Boundary:** B2
**Move:** 11
**Confidence:** High
**Legibility-target:** whoever next edits the range reader or `ges_baseline`

Evidence: every `afile` call in the test writes a `Q-001:` line or prose (`entry ANSWERED "$h"; afile 12-9-26 'Q-001: [1]'; both "a file line that agrees" w` … `afile 12-9-26 'Q-001: [2]'; both "the file line changed after the close" r`); none writes `Q-A..B:`. The filter property is the branch's main security claim and main's reader now has rows 23-25 whose outputs reach `ges_baseline`. My 18 executed range cases (probe2/probe3) all kept the property, so this is hardening, not a defect.

**Recommendation:** Add the range cases from `…/crit/sec/probe2.bats` (open entry: plain, `[2]`, text after option, noted, near, wide; answered: agreeing, `[2]`, noted; closed from a range line, then noted, then `[3]`) to the corpus.

## Untested bypass candidates

Guardrail: `ges_baseline`'s accept rule (B1/B2). Tested candidates (executed in `…/crit/sec/probe2.bats`, `probe3.bats`; all kept the filter property):
- Open entry + range `[1]` / `[2]` → `keep|drop Q-001 from …:1` → refuse (answers-file branch via `answer_word`). Tested.
- Open entry + range with text after option, noted, wide, near (`Q-001...002`) → `skip` → refuse. Tested.
- Answered + agreeing range → write; + range `[2]` → conflict refuse; + noted range then own `Q-001: [2]` line → conflict refuse. Tested.
- Closed from a range line (`Q-001: [1] (from …:1)`) → write; the range then noted or changed to `[3]` → refuse (row 20 / conflict). Tested.
- Answered + range `[2]` with text → write (Finding 1). Tested.
- Multi-line or unknown-shape output from `check_answer` → falls to `*`, `answer_word` returns it unchanged → "no known shape" refuse. Traced (`git-exec-state.sh:144-147`).

Not tested:
- A range line in an answers file added before the entry's Opened: date and changed after it, against an answered entry (traced: compared, not read; the outcome then follows Finding 1's path). Not executed for lack of time.
- A heading ending in CR (CRLF questions file): `check_answer` documents dropping CR before setting `ANSWER_HEADING`; the anchored regex at `git-exec-state.sh:137` would refuse otherwise. Not executed.
- A range in `Q-A..Q-B:` form and leading-zero IDs (`Q-1..2` reaching `Q-001`): `ans_names` drops leading zeros; not executed against `ges_baseline`.

## Endorsement Claims

- **Claim:** For the 18 range-line histories run, `--git-exec-baseline` wrote the baseline only where `--check-answer` on the same commit printed `keep Q-001`, and every ` from PATH:LINE` line came from an entry still OPEN.
  **Location:** `scripts/lib/git-exec-state.sh:130-157`, `scripts/lib/dev-cycle-read.sh:1642`
  **Evidence:** executed
  **Verified:** `both()` from the branch's test harness, copied to `…/crit/sec/probe2.bats` and `probe3.bats`, run against this worktree's `scripts/dev-cycle.sh` at fe2dd03c (2 + 1 tests passing; 4 writes in probe2, 2 in probe3).
  **Not verified:** the untested candidates above (pre-Opened files, CRLF headings, `Q-A..Q-B` form).
  **route: code-fact-check**
- **Claim:** The baseline is replaced by `mktemp` beside it then `mv -f`, so an existing link at the baseline path is renamed over, not followed; a directory there refuses.
  **Location:** `scripts/lib/git-exec-state.sh:155-156`
  **Evidence:** read-static
  **Verified:** read `ges_baseline` to its last line and `ges_base`.
  **Not verified:** `mv` behaviour when `$b.XXXXXX` and `$b` are on different filesystems (both in the common git dir here).
- **Claim:** `--git-exec-baseline` takes exactly one argument matching `^Q-[0123456789]+$` before any read.
  **Location:** `scripts/dev-cycle.sh:154-155`
  **Evidence:** read-static
  **Verified:** the option parse and its `exit 1`; the existing test's `'Q-001 x'` case.
  **Not verified:** the d6.sh wrapper's own argv handling beyond `"$@"` pass-through.

## Primitive sweep

Primitive: source / process exec
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/dev-cycle.sh:244` `source "$GES_LIB"` | S8 | regular file, not a link, `bash -n` | cleared — image copy via d6 (B5, H1) |
| `scripts/lib/git-exec-state.sh:20` `source "$GES_SCAN"` | S8 | physical `../..`, regular, not a link, parses | cleared — same |
| `git-exec-state.sh:64` `git_exec_snapshot … config "$HOME/.gitconfig" …` | S5 | `_snap_extra` reads with `git config --file --no-includes` under `cd /` | cleared — reads only (existing test "the reads run nothing") |
| `git-exec-state.sh:67` `perl -e "$GES_PERL" "$GES_DATA"` | S10 code, S4/S5 on stdin | static code; data on stdin | cleared |
| `git-exec-state.sh:70,74` `awk -v re="$GES_ALLOW"` | S10 | constant | cleared |
| `cc-exit-scan.sh` `_snap_config` `git config --file "$f"` (now also for S5 files) | S4, S5 | argv, `--` absent but `--file "$f"` is an option value | cleared — unchanged call, new inputs are paths, not options |

Primitive: file write / delete
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh:155-156` mktemp + `mv -f` to `$b` | S1/S2 decision, S6 path | heading pin, hash match, not a dir | Finding 1 (decision), write path cleared |
| `git-exec-state.sh:161` `rm -rf -- "$d"` | `mktemp -d` | own temp dir | cleared |
| `devcontainer-config/install.sh:510-511` mkdir + `extract_commit` | staged commit | `|| exit 1` | cleared — host installer, owner-run |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Later range `[2]` with text does not refuse a recorded `[1]`; baseline written | Medium | B2, B1 | `scripts/lib/dev-cycle-read.sh:1612-1616, 1636` | High (mechanism) / Medium (frequency) |
| 2 | t20 corpus has no range-line case | Informational | B2 | `test/scripts/git-exec-state.bats:147-218` | High |

## Overall Assessment

The branch's own code keeps its stated property after the merge: across 18 executed range-line histories, `ges_baseline` wrote only where `check_answer` printed bare `keep Q-001`, every range shape on an open entry printed a ` from` line or a `skip` (both refuse), and `answer_word` classified every ` from` line. The claims in `dev-cycle-read.sh:1434-1437` and above `ges_refuse` hold. The one new exposure comes in through the merge: main's range reader treats a refused range as prose against an answered entry, so a later range `[2]` with any comment does not conflict with a recorded `[1]`, and a state the owner turned down becomes the baseline. That breaks the premise of override row A14 ("a later `[2]` does refuse") and three statements on this branch. The fix belongs in the reader, for every caller; the cheapest thing in this unit is to correct A14 and those three statements and pin the cases in t20. No findings beyond these within the code paths read; endorsement claims pending execution verification.

## Considered overrides

Rows 1144-1158 read. A14 (prose retraction after recorded `[1]`) is re-filed as Finding 1 because the merge changed its premise (a later `[2]` in range form with text no longer refuses); its own revisit trigger has not fired. The related probe "answered + range `[1]` + `except Q-001: [2]` on the next line" writes too, as does the single-line control `Q-001: [1]` + `except Q-001: [2]`; that pair is plain A14 and not re-filed. C5 (value hashes), C8 (untested token candidates), A7 (copied layout rule), C31 (worktree re-walk) and the rest: premises unchanged by the merge; not re-filed.

## Goal-Alignment Note

- **Success criterion (verbatim):** a markdown report saved to docs/reviews/security-review-2026-12-15-git-exec-state-answer-filter-final2.md, structured per the security-reviewer skill.
- **Answered:** whether the branch's statements about `check_answer` and `ges_baseline`'s rule hold with range lines in the reader: they hold for the filter property and output shapes (executed); one reader reading (Finding 1) undercuts the A14 premise and three prose claims.
- **Out of scope:** hostile-branch or planted-config mechanisms (constraints S1); doc tense staleness in the c2 doc's section 9 beyond its security claim (fact-check's Stale rows cover it); performance and API consistency.
- **Escalate:** none (no HALT pattern).
- **Decisions:** re-filed A14's class as Finding 1 at Medium (floor rule: a concrete, executed mechanism by which an owner's not-accept still writes), citing the changed premise rather than the trigger.
