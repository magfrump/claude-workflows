Commit: 01a51fe6

# Security Review: feat/git-exec-state-accept-rule (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 01a51fe6 (commits c0072034, 3797b4fa, e898d91d), focused on `scripts/lib/git-exec-state.sh` `ges_baseline` and its readers
**Date:** 2026-12-10
**Based on:** the k=3 code fact-check summary in the pass's shared brief (at 01a51fe6); pass 1 rubric `docs/reviews/code-review-rubric-2026-12-10-feat-git-exec-state-accept-rule.md`
**Threat model:** `docs/constraints.md` on main as pasted in the brief (H1, S1; a hostile author is out of scope)

## Trust Boundary Map

```
B1: [owner/cycle text in the questions entry on main]   → [ges_entry + GES_ENTRY_AWK, GES_ADDED_AWK vs the filed copy] → [baseline write decision]
B2: [owner answers files docs/human-author/answers-* on main] → [answers_index (ANS_BAD), GES_FILE_AWK]          → [baseline write decision]
B3: [main's history of the questions files]             → [ges_filed: git log -G, parent test]                      → [the "as filed" copy B1 compares against]
B4: [check_answer's one-line output]                    → [ges_baseline's case arms :208-214]                         → [proceed / refuse]
B5: [agent-writable git config, hooks, attributes]      → [image copy of cc-exit-scan.sh snapshot, GES_PERL, ges_hash] → [hash vs entry hash; baseline file in the common git dir]
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | entry lines in `docs/working/questions*.md` on main | runtime-mutable (owner, cycle) | untrusted as text for the accept decision; the entry is the trust root for *who answered* (shared with check_answer) |
| S2 | answers files on main | runtime-mutable (owner) | untrusted text; any line naming the ID must read ok |
| S3 | main's commit history | runtime-mutable (appends) | trusted for "which commit filed it" (H4-style re-checkable key); hostile forgery out of scope (S1) |
| S4 | check_answer output | code-derived from S1/S2 | trusted for its row wording (matched by string) |
| S5 | git exec state (config, hooks, attributes) | runtime-mutable, agent-writable | UNTRUSTED for exec sinks; read as data only by the image's scan (H1 holds: run through d6, image copy) |
| S6 | `Q-NNN` argv | request-time | validated `^Q-[0-9]+$` at `scripts/dev-cycle.sh` arg parse before any awk/regex use |

What enters: owner and cycle text (S1, S2) decides whether the baseline is written; the state itself (S5) only supplies the hash that must match the filed hash line. The diff assumes every answer-bearing owner text about the ID lives either inside the entry's span or on an answers-file line naming it (or continuing one). Findings 1 and 2 are places where honest owner text sits outside both.

## Findings

#### 1. A filed heading line rewritten to object is not compared

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:130` (GES_ENTRY_AWK), consumed by `GES_ADDED_AWK` `:140-148`
**Boundary:** B1
**Move:** 11 (bypass enumeration of the added-lines guard)
**Confidence:** Medium (executed; an owner objecting in the heading is an uncommon but honest shape)
**Legibility-target:** for-author

The design says a rewritten filed line counts as added (research section 8 rule 2; pre-mortem family 3), but GES_ENTRY_AWK emits no `L` record for the entry's own heading, so a heading edit is never compared. Probe (throwaway repo in the scratch dir): entry filed OPEN with the hash line; then in one commit the heading becomes `### Q-001 · x — NO, revert this, not mine`, Status ANSWERED, and `Q-001: seen` added: `--check-answer` printed `unrecognized Q-001` and `--git-exec-baseline Q-001` printed `baseline written: 45821e28…`. The heading change also makes that commit a `git log -G` candidate, but its parent holds the entry, so ges_filed correctly passes over it; only the comparison misses it.

Evidence (verbatim):
```
!f && substr($0, 1, 4) == "### " { h = substr($0, 5); inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1); heads += inside; next }
```

**Recommendation:** Emit the heading as an `L` record too (before `next` when `inside` becomes 1); the filed copy holds the same heading, so an unchanged heading cancels in the multiset and a rewritten one declines. Add the heading case to the added-lines bats test.

#### 2. Owner text naming the ID outside the entry's span in the questions files is not read

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:130-132` (entry end), `:186-196` (ges_files reads answers files only)
**Boundary:** B1, B2
**Move:** 5 (invert: what does the guard not cover)
**Confidence:** Medium (executed; general form of pass 1's acknowledged A3)
**Legibility-target:** for-author

Answers files are scanned for any line naming the ID, but the questions files are read only within the entry's span, which ends at the next `### ` heading or any `#`/`##` heading. Two executed probes, both `baseline written:` with `check_answer` reading `unrecognized Q-001`: (a) `Q-001: seen`, a blank, then `## Owner note` / `No: revert the hook, it is not mine.` added below it (the `## ` line ends the entry); (b) `Q-001: seen` in the entry and, in another entry, `Q-002: seen. Re Q-001: I changed my mind, revert the hook first.` The recorded residual covers only "an objection on another entry carrying the same hash line"; neither probe carries a hash line, and the asymmetry with the answers-file name scan (research section 8 rule 3) is not stated. An honest owner answering several entries in questions.md and cross-referencing one is a plausible route.

Evidence (verbatim):
```
!f && /^(#|##) / { inside = 0; next }
!inside { next }
```
and research section 8, Residuals: "The rule reads one entry: an objection on another entry carrying the same hash line is not read."

**Recommendation:** Either scan lines added to the questions files since the filing commit that name the ID (ges_names) outside the entry, excluding the `<!-- index:` regions questions.sh generates, and decline on any that does not read ok; or widen the residual to "any line outside the entry, in either questions file, is not read, even one naming the ID" with a revisit trigger, and tell the owner in the 7c entry template to object on the entry itself or in an answers file.

#### 3. check_answer's row 17 lets an entry still marked OPEN through

**Severity:** Low
**Location:** `scripts/lib/git-exec-state.sh:212`; `scripts/lib/dev-cycle-read.sh` row 17 (`:1362` table)
**Boundary:** B4
**Move:** 3 (error/edge path), 5
**Confidence:** High (executed; confirms fact-check r1)
**Legibility-target:** for-author

Row 17 fires before any open/answered test, and the arm passes it on with no Status check. Probe: entry filed OPEN, `Q-001: seen` added with Status still OPEN, answers files `Q-001: [1]` and `Q-001: seen`: `--check-answer` printed `skip Q-001: docs/human-author/answers-12-8-26.txt:1 reads keep but docs/human-author/answers-12-9-26.txt:1 reads unrecognized`, then `baseline written: 0092d2ee…`. Not rated higher: every answer-bearing line (the added entry line and every file line naming the ID) still has to read seen, [1] or keep, so no objection is overridden and no baseline is written without an owner answer; what breaks is the documented precondition ("once Q-NNN is ANSWERED", `scripts/dev-cycle.sh:91`; lib `:197`; research rule 1).

Evidence (verbatim):
```
    "skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;
```

**Recommendation:** After the entry loop, require the current entry's Needs line to read `**Status:** ANSWERED` (the `L` record GES_ADDED_AWK already normalises), refusing otherwise, so rows 17 to 19 cannot skip the status test.

#### 4. A `(from docs/human-author/answers-...:N)` close on seen or keep is stripped without checking the cited line

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:117`
**Boundary:** B1
**Move:** 2 (implicit validation assumption)
**Confidence:** High (executed)
**Legibility-target:** for-orchestrator-synthesis

`Q-001: seen (from docs/human-author/answers-12-9-26.txt:9)` with no such file accepted (`baseline written: 4b1e4d71…`). No security effect: the rest of the line must read ok on its own, and a bare `Q-001: seen` is accepted too; only the gate's `[N] (from …)` form is verified (check_answer row 20, build-loop.sh `file_cleared`). The suffix gives false provenance, nothing more.

Evidence (verbatim):
```
  sub(/[ \t]*\(from docs\/human-author\/answers-[^)]*:[0123456789]+\)[ \t]*$/, "", l)
```

**Recommendation:** Optional: strip the suffix only after `[1]`, the one form the gate writes.

## Untested bypass candidates

- An entry filed only inside a hand-edited merge resolution while an older filing of the same ID exists (fact-check: ges_filed would count from the older one). Not run: needs a crafted conflict history; the older filing holding fewer lines makes the rule stricter, not looser, unless it held the later objection text verbatim.
- An answers-file objection written in a paragraph after a blank line (`Q-001: [1]`, blank, `Actually, revert first.`): read from GES_FILE_AWK `:154` (a blank ends the continuation), not executed; already a recorded residual.

## Endorsement Claims

- **Claim:** A fault in the answers-file read refuses rather than reading as no objection (pass 1 A1 fix).
  **Location:** `scripts/lib/git-exec-state.sh:186-196, 229-230`
  **Evidence:** read-static (fact-check executed exits 1, 3, 137, empty output, unbound variable)
  **Verified:** rc must be 0 and the output non-empty; ges_files returns 0 only after `echo none` or a `PATH:LINE`; an ANS_BAD entry (mode 100755, a directory, no adding commit) returns 2.
  **Not verified:** a `main_file` that prints partial output and exits 0 on a truncated blob.
  **route: code-fact-check**
- **Claim:** The baseline written is the exact snapshot whose hash matched the entry's hash (no check/use gap).
  **Location:** `scripts/lib/git-exec-state.sh:235-239`
  **Evidence:** read-static
  **Verified:** `$2/now` is hashed, compared, and copied into the temp file renamed over the baseline; the state is not re-read in between.
  **Not verified:** a concurrent session's `mv` of a different baseline between two runs (last writer wins).
- **Claim:** Pass 1 A2's close-line suffix matches the gate's `ID: [N] (from SRC)` and executed probes show objection shapes in the entry (A19 shapes, rewritten Needs line, earlier-commit objection) decline.
  **Location:** `test/scripts/git-exec-state.bats:124-190`
  **Evidence:** read-static (the tests), fact-check executed
  **Verified:** test bodies read in full.
  **Not verified:** the heading-line and outside-span shapes (Findings 1, 2), which these tests do not hold.
- **Claim:** The `Q-NNN` argument reaches the awk program text built by `printf 'BEGIN { id = "%s" }'` only after `^Q-[0-9]+$` validation.
  **Location:** `scripts/dev-cycle.sh` (`--git-exec-baseline` arm), `scripts/lib/git-exec-state.sh:192`
  **Evidence:** read-static
  **Verified:** the arg-parse arm exits 1 unless `$# -eq 2` and the regex matches; ges_baseline is reached only through it.
  **Not verified:** any other caller sourcing the lib and calling `ges_files` directly (none found in the diff).

## Primitive sweep

Primitive: program text built from input (awk/perl/regex)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh:192` `printf 'BEGIN { id = "%s" }' "$1"` | S6 | `^Q-[0-9]+$` at arg parse | cleared: validated ID |
| `git-exec-state.sh:175` `-G"^### $GES_ID(...)"` | S6 | same | cleared |
| `git-exec-state.sh:164, 225` `awk -v id=` | S6 | same; `-v` data | cleared |
| `git-exec-state.sh:66` `perl -e "$GES_PERL" "$GES_DATA"` | code constants; S5 on stdin as data | none needed | cleared |

Primitive: file write
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh:238-239` mktemp + `mv -f` to `cw-git-exec-state` | path from `git rev-parse --git-common-dir`; content S5 snapshot | `! -d "$b"`, mktemp beside it | cleared: the mode's only repo write; its accept decision is Findings 1-3 |
| `git-exec-state.sh:224, 88` scratch files under the ges_run temp dir | code | `mktemp -d` per run | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Rewritten heading line not compared | Medium | B1 | `git-exec-state.sh:130` | Medium |
| 2 | Owner text naming the ID outside the entry span not read | Medium | B1, B2 | `git-exec-state.sh:130-132, 186-196` | Medium |
| 3 | Row 17 passes an OPEN entry | Low | B4 | `git-exec-state.sh:212` | High |
| 4 | `(from …)` close on seen/keep unverified | Informational | B1 | `git-exec-state.sh:117` | High |

## Overall Assessment

The allowlist redesign holds where it reads: every shape tried inside the entry's body and on answers-file lines naming the ID declines, faults refuse (pass 1's A1 and A2 fixes confirmed), the written baseline is the snapshot that was hashed, and the logic runs from the image copy (H1). The remaining gaps are about *where* the rule reads, not *what* it accepts: a rewritten heading (Finding 1, a small fix in place: emit the heading as an `L` record) and owner text naming the ID elsewhere in the questions files (Finding 2, fix or state it as a residual alongside A3). Neither needs a hostile author; both need an honest owner writing in an unusual place. Finding 3 breaks a documented precondition without overriding an owner answer. Most important single fix: Finding 1, because the design explicitly claims rewritten filed lines decline. No findings within the other code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/security-review-2026-12-10-git-exec-state-accept-rule-final.md in that worktree (first line "Commit: 01a51fe6"), structured per the security-reviewer skill, every finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with the Goal-Alignment Note.
- Answered: yes: accept-rule routes probed (5 executed scenarios), faults and pass 1 fixes checked.
- Out of scope: cc-exit-scan.sh snapshot completeness (predecessor branch's reviews); hostile forgery of history or the baseline file (S1).
- Escalate: Findings 1 and 2 as fix-or-residual decisions for the author.
- Decisions I made: rated Finding 2 Medium (floor rule, honest-owner route) rather than folding it into the acknowledged A3 residual; rated Finding 3 Low because no owner objection or missing answer is involved, rather than Medium for the broken precondition.
