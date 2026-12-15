Commit: 3797b4fa

# Security Review — feat/git-exec-state-accept-rule (accept rule, pass 1)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (c0072034, 3797b4fa); focus on 3797b4fa's accept rule, `scripts/lib/git-exec-state.sh:109-240`
**Date:** 2026-12-10
**Based on:** docs/reviews/code-fact-check-report.md at 3797b4fa (k=1, via the shared context file); project threat model H1/S1 from `docs/constraints.md` on main as pasted in the brief

## Trust Boundary Map

```
B1: owner / cycle text in the questions entry on main   → GES_ENTRY_AWK + GES_ADDED_AWK (added lines must read ok) → accept / decline
B2: questions-file history on main (filing commit) (new) → ges_filed: git log -S, ls-tree, cat-file, rev-parse   → "as filed" text B1 diffs against
B3: owner answers files docs/human-author/answers-* on main → answers_index (ANS_BAD) + GES_FILE_AWK            → decline / refuse
B4: agent-writable git config, hooks, attributes in the checkout → hardened git env + cc-exit-scan snapshot (no exec) → hash → baseline file in the common git dir
B5: CLI argument Q-NNN                                    → dev-cycle.sh regex ^Q-[0-9]+$                        → awk BEGIN id / -v id
```

| Label | Source | Mutability | Trust classification (per sink) |
|---|---|---|---|
| S1 | questions entry text on main (owner and cycle lines) | runtime-mutable (any commit to main) | UNTRUSTED as to meaning: the accept decision must fail closed on any line it cannot read as acceptance; data only toward exec sinks (only awk reads it) |
| S2 | questions-file history (commits, parents, blobs) | runtime-mutable | trusted for identifying the filing commit only against honest slips (S1); a forged filing commit is out of scope (S1) |
| S3 | answers files on main | runtime-mutable (owner-written) | UNTRUSTED as to meaning; must only be able to decline or refuse |
| S4 | checkout git config / hooks / attributes, global config | runtime-mutable (agent-writable) | UNTRUSTED toward exec sinks (H1): must never configure the reading git |
| S5 | `Q-NNN` argument | request-time (the cycle's command line) | validated by regex before reaching awk program text |
| S6 | GES_SCAN path (physical dir of the lib) | deploy-time (image copy when run through d6) | trusted for source (H1 interim exception applies when run from WT's own scripts/) |

Owner text (S1, S3) enters only as data to awk; the decision it drives is whether the snapshot is written to the baseline. The diff's trust assumption is that objection text appears in the ID's own entry or in an answers-file line naming that ID; findings 2 and 3 are about routes where an honest cycle puts owner disagreement somewhere the rule does not read or reads as assent.

## Findings

#### 1. A crashed or killed `ges_files` reads as "no answers-file objection" and the baseline is written

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:224-226` (with `ges_files`, `:181-191`)
**Boundary:** B3
**Move:** 3 (error path)
**Confidence:** Medium on the mechanism (probed), Low on likelihood
**Legibility-target:** the author of `ges_baseline`; one-line fix

Evidence:
```
  l="$(ges_files "$1")" && rc=0 || rc=$?
  [[ "$rc" -ne 2 ]] || { ges_refuse "the owner's answers files could not be read: ${l//$'\n'/ }"; return; }
  [[ "$rc" -ne 0 ]] || { ges_decline "$1 is named in the owner's answers files at $l, not as seen, [1] or keep"; return; }
```
Only exit 2 refuses and only exit 0 declines; every other status falls through to the hash check and the write. Exit 1 is both `ges_files`'s "no line flagged" and bash's status for a runtime abort in the `$(...)` subshell (an unbound variable under the inherited `set -u`), and a signal kill gives 128+N. Probe (`set -euo pipefail`; `l="$(f)" && rc=0 || rc=$?`): an unbound variable gave `rc=1`, `kill -9 $BASHPID` gave `rc=137`; both would proceed to `baseline written`. No unbound variable is reachable in the current code as read, so today's route is a kill of that subshell alone (OOM killer, a stray PID kill from another session), but the mapping is fault-to-accept, the opposite of the H2 fail-closed rule the file states at line 7 and of the brief's "faults refuse".

**Recommendation:** have `ges_files` print an explicit sentinel (e.g. `none`) on its no-flag path and accept only `rc == 1` with that exact output; treat any other status or output as `refuse baseline`.

#### 2. The decline remedy lets `seen` on a new entry write the baseline while the owner's objection on the earlier entry still stands

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:200-235` (every read keyed on `GES_ID` alone); `skills/dev-cycle/SKILL.md:447`
**Boundary:** B1, B3
**Move:** 5 (invert the access-control model: what does keying on one ID not cover)
**Confidence:** Low (depends on how the explanation entry is worded and on the cycle choosing "explain" after a "revert" answer)
**Legibility-target:** the skill author (7c step) and the owner, who decides whether a later `seen` supersedes an earlier objection

Evidence (skill): `a ... declined: line is one agent work item unless one names that entry (for declined: revert the change, or file the explanation as a new you: fyi entry carrying the hash line).` Evidence (code): `local a="" af="" f out l h b t rc hs; GES_ID="$1"` and `main_file "$p" "$(printf 'BEGIN { id = "%s" }' "$1")$GES_OK_AWK$GES_FILE_AWK"`.
Route an honest cycle produces: Q-A carries hash H; the owner answers `Q-A: [2] revert this` (or the same in an answers file); `--git-exec-baseline Q-A` declines; the cycle, misjudging the answer as a question, takes the skill's "explain" branch and files Q-B, a `you: fyi` carrying H; the owner acknowledges the fyi with `seen` (the word the protocol uses for "I read it"); the cycle runs `--git-exec-baseline Q-B` (the newest entry carrying H), every read is keyed on Q-B, and the baseline is written. Q-A's objection and any answers-file line naming Q-A are on main and never read. The rule's per-entry guarantee holds; the cross-entry one does not.

**Recommendation:** key objections on the hash, not only the ID: read every entry in both questions files carrying the same hash line (and answers-file lines naming any of those IDs) and decline if any holds a non-ok added line; or, if a later `seen` is meant to supersede, require the explanation entry to quote the earlier objection and say that `seen` accepts the state despite it, and state that residual in research section 8.

#### 3. `[1]` accepts whatever option [1] says in the entry being read

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:115-116` (`GES_OK_AWK`); `skills/dev-cycle/SKILL.md:446-447`
**Boundary:** B1, B3
**Move:** 2 (implicit sanitization assumption: that [1] means "accept")
**Confidence:** Low
**Legibility-target:** the owner (Q-434 [2] chose the `[1]` word) and the skill author

Evidence: `gsub(/^[ \t]+|[ \t]+$/, "", l); l = tolower(l); return l == "seen" || l == "[1]" || l == "keep" }`
The rule assumes the entry's option [1] is "accept the state", but nothing pins that: the skill's 7c text asks for a `you: fyi` entry with no options table, and the baseline mode runs on "the newest entry carrying its `Git exec state hash:` line", whatever its route. The global questions protocol pushes options tables onto every entry, so an honest cycle that files the 7c entry (or the explanation entry of finding 2) as a judgment with `[1] revert the hooksPath change · [2] keep it` turns the owner's `[1]`, meaning revert, into a written baseline. The owner chose `[1]` (Q-434 [2]); the residual is not stated in research section 8's Residuals.

**Recommendation:** state in the skill's 7c step that an entry carrying the hash line has either no options table or `[1]` = accept the recorded state, and add the residual to research section 8; or drop `[1]` from the ok words and keep `seen` / `keep`.

#### 4. Answers-file ID spellings that are not folded are not read

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:117-118` (`ges_ids`, `ges_names`)
**Boundary:** B3
**Move:** 11
**Confidence:** High (read-static)
**Legibility-target:** research section 8 Residuals

Evidence: `gsub(/\342\200[\220-\225]|\342\210\222|\357\271[\230\243]|\357\274\215/, "-", l)` and `while (match(s, /Q-[0123456789]+/))`. `Q451: [2]`, `Q 451: revert`, `Q-0451: [2]` and a soft hyphen (U+00AD, fact-check (a)) are not the ID, so such a line neither declines nor refuses. Acceptance still needs an ok line added in the entry, so this matters only when the owner (or the cycle on the owner's behalf) also wrote `seen` there; `check_answer` reads none of these forms either. Residual, not a fix round.

#### 5. Objections outside the entry and answers files are not read

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:200-235`
**Boundary:** B1
**Move:** 5
**Confidence:** High (read-static)
**Legibility-target:** research section 8 Residuals

Evidence (global protocol): `The user writes Q-NNN: <answer> anywhere — a reply, a file, a commit`. A commit-message answer, a note inside another entry, or an answers-file paragraph after a blank line that does not name the ID is not read; the research doc already lists the last. Acceptance still requires an ok line in the entry on main, and the cycle records chat replies into the entry, so this is the stated design (main is the record), not a bypass.

#### 6. CR is stripped before `fence()`, so a CRLF questions file is read rather than refused

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:125`, `:149`
**Boundary:** B1, B2
**Move:** 3
**Confidence:** High (fact-check (d))
**Legibility-target:** research section 8 ("An odd questions file at the filing commit (a fence never closed, a CR) refuses")

Evidence: `{ sub(/\r$/, ""); f = fence($0) }`. Both sides of the comparison are stripped the same way, so no objection is lost; only the doc's claim is wrong.

## Untested bypass candidates

- An actual end-to-end run of finding 2's two-entry route (traced through the code only).
- `ges_files`'s subshell killed in situ during `--git-exec-baseline` (only bash's exit-status semantics were probed).
- An entry whose filing reaches main only through an evil merge commit (`git log -S` skips merges by default, fact-check (c)); traced: the result is an older filing or "no commit files", which adds lines or refuses, but not run.
- An answers-file continuation line that starts with another question ID but carries the objection (`Q-452 aside: revert the git change`, after `Q-451: seen`): ends the continuation by design; not run.

Traced (not untested): a fenced `Q-451: [2]` in an answers file declines (fenced lines are read); an unclosed fence, CR, NUL or multi-line HTML comment in any answers file refuses via `ANS_BAD`/`main_file`; a 100755, symlink or directory `answers-*` entry refuses via `ANS_BAD`; a filed line rewritten, a duplicated filed line, a hash line changed, a Status line with trailing text, and an objection committed before the status change all appear as added lines and decline; `check_answer`'s conflict rows 17-19 proceed but every `Q-NNN:` answers line they come from names the ID, so `GES_FILE_AWK` declines it.

## Endorsement Claims

- **Claim:** the new history reads in `ges_filed` disable textconv and external diff for the pickaxe walk.
  **Location:** `scripts/lib/git-exec-state.sh:170`
  **Evidence:** read-static
  **Verified:** `git log --no-textconv --no-ext-diff --format=%H -S"### $GES_ID" "$MAIN_SHA" -- ...`; `dev-cycle.sh:157` calls `git_harden` (hooksPath=/dev/null, fsmonitor=false, attributesFile=/dev/null, no global/system config, `GIT_ALLOW_PROTOCOL=none`) before any git call; `ges_entry` uses `ls-tree` and `cat-file blob` without `--filters`.
  **Not verified:** that no repo-local key other than those pinned makes `git log -S` or `rev-parse "$c^@"` spawn a process (the bats test "the reads run nothing" covers hook, fsmonitor and filter only).
  **route: code-fact-check**
- **Claim:** the `Q-NNN` interpolated into awk program text in `ges_files` is constrained to `Q-` and digits.
  **Location:** `scripts/dev-cycle.sh` (`--git-exec-baseline` arm), `scripts/lib/git-exec-state.sh:187`
  **Evidence:** read-static
  **Verified:** `[[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { ...; exit 1; }` precedes `ges_run ges_baseline "${CHECK_ARGS[0]}"`.
  **Not verified:** any other caller of `ges_baseline` or `ges_files` (none found in the diff by name).
- **Claim:** every read fault in `ges_baseline` other than finding 1's prints `refuse baseline:` and does not reach the write.
  **Location:** `scripts/lib/git-exec-state.sh:202-234`
  **Evidence:** read-static
  **Verified:** the `check_answer` default arm, `ges_entry`/`ges_at`/`ges_filed` returns, the `filed`/`cur`/awk chain, `ges_files` rc 2, the hash-line checks, `ges_load`/`ges_snapshot`, `ges_hash`, `mktemp` and `mv` each return through `ges_refuse` before line 233; `ges_run` reports a nonzero subshell as NOT checked.
  **Not verified:** the exit statuses `check_answer` and `main_entry` give under a killed child (`check_answer`'s output is matched by text, and an empty output takes the refuse arm).
  **route: code-fact-check**
- **Claim:** the baseline write replaces a symlink at the baseline path rather than following it.
  **Location:** `scripts/lib/git-exec-state.sh:233-234`
  **Evidence:** read-static
  **Verified:** `mktemp -- "$b.XXXXXX"` then `mv -f -- "$t" "$b"` (rename onto the link); `[[ ! -d "$b" ]]` refuses a directory or a link to one.
  **Not verified:** behaviour when the common git dir is on a filesystem where `mktemp` and the target differ (same directory, so rename is expected to be atomic).

## Primitive sweep

Primitive: process exec / program text (git, awk)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh:157` `git ls-tree --full-tree "$1" -- "$2"` | S2 | git_harden; fixed paths | cleared — read only |
| `git-exec-state.sh:160` `git cat-file blob` + awk `-v id` | S1, S2, S5 | no `--filters`; id as -v | cleared |
| `git-exec-state.sh:170` `git log -S` | S2, S5 | `--no-textconv --no-ext-diff`, git_harden | cleared (Endorsement 1, pending) |
| `git-exec-state.sh:174` `git rev-parse "$c^@"` | S2 | hash from git log | cleared |
| `git-exec-state.sh:184` `git ls-tree -z` (answers dir) | S3 | git_harden | cleared |
| `git-exec-state.sh:187` awk program with `BEGIN { id = "%s" }` | S5 | regex in dev-cycle.sh | cleared (Endorsement 2) |
| `git-exec-state.sh:220` awk `-v id` over filed/cur | S1 | data only | cleared |
| `git-exec-state.sh:19,230` `source "$GES_SCAN"` / snapshot | S6, S4 | physical path, not a link, `bash -n`; scan reads config with `--file --no-includes` from `/` | cleared (carried over from c0072034's reviewed code) |

Primitive: file write
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh:219` `$2/filed`, `$2/cur` | S1 | private temp dir from `ges_run` | cleared |
| `git-exec-state.sh:233-234` baseline write | S4 (snapshot) | hash match; mktemp + rename | cleared (Endorsement 4); gated by findings 1-3 |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Crashed/killed `ges_files` reads as no objection; baseline written | Medium | B3 | `scripts/lib/git-exec-state.sh:224-226` | Medium (mechanism) / Low (likelihood) |
| 2 | `seen` on a new explanation entry accepts over an objection on the earlier entry with the same hash | Medium | B1, B3 | `scripts/lib/git-exec-state.sh:200-235`; `skills/dev-cycle/SKILL.md:447` | Low |
| 3 | `[1]` accepts whatever option [1] means in the entry | Medium | B1, B3 | `scripts/lib/git-exec-state.sh:115-116` | Low |
| 4 | Unfolded ID spellings in answers files not read | Informational | B3 | `scripts/lib/git-exec-state.sh:117-118` | High |
| 5 | Objections outside entry/answers files not read | Informational | B1 | `scripts/lib/git-exec-state.sh:200-235` | High |
| 6 | CR stripped before `fence()`; doc says CRLF refuses | Informational | B1, B2 | `scripts/lib/git-exec-state.sh:125,149` | High |

## Overall Assessment

Within a single entry the added-lines allowlist does what the redesign intended: every route I traced for an honest owner objection inside the ID's own entry or an answers-file line naming the ID (rewritten, duplicated or fenced lines, earlier-commit objections, conflict rows, bad answers files) declines or refuses, and the new history reads run under the existing hardened git with textconv and external diff off. The issues are fixable in place, not architectural. The most important one is finding 1: the `ges_files` exit status maps faults other than its own "unreadable" code to "no objection", the one fault-to-accept path in the function. Mark its no-flag result with a sentinel and refuse anything else. Findings 2 and 3 are routes across entries and about what option numbers mean, where an honest cycle's filing choices can turn the owner's disagreement into acceptance. Each needs a skill-text or residual decision more than code. No findings in the code paths read beyond these; endorsement claims pending execution verification.

## Goal-Alignment Note

The goal is to review the branch before merge, with this pass focused on whether the accept rule can write a baseline over owner text that objects, whether faults fail closed, and whether the reads run nothing. All three are answered: (1) not within the ID's own entry and answers-file lines as traced, but yes across entries sharing a hash (finding 2) and where [1] means something else (finding 3); (2) faults refuse except a crashed or killed `ges_files` (finding 1); (3) the new reads add `git log -S` with `--no-textconv --no-ext-diff` under `git_harden`, with no exec route found (Endorsement 1, pending execution). The review went no further than the brief: the exit scan carried over from 82c52102 was not re-reviewed beyond its call sites, and threats from a hostile author (S1) were not pursued.
