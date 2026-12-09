# Security Review — fix/counts-refusal-tests-and-comment (final confirming pass)

**Scope:** `git diff main...HEAD -- scripts test docs/failure-patterns.md docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md`
**Date:** 2026-12-09
**Based on:** the k=3 merged final code-fact-check results in the brief; earlier passes `docs/reviews/security-review-2026-12-09-counts-refusal-p1.md`, `-p2.md` (context only)

Commit: 4cdad66f

## Trust Boundary Map

```
B1: [docs/working/questions.md, questions-archive.md (agent-written text)] → [parse_entries awk → TAB rows]        → [cmd_counts fields: id route opened status slug]
B2: [TAB rows from parse_entries]                                           → [\037 refusal + tab→\037 + IFS=$'\037' read] (moved) → [field regexes, slug check, ask_class]
B3: [parsed id / route / ID part of a heading]                              → [die / echo to stderr]             → [operator terminal, digest paste]
B4: [git history of the archive (archive_dates, HARDEN)]                    → [IFS=$'\t' read id date commit]   → [dated[], sha[] maps] (comment-only change)
```

Input-source classification:

```
S1: questions.md / questions-archive.md text — runtime-mutable (agent sessions write it)
      — UNTRUSTED for field splitting, exec args, terminal output; it is trusted
        for nothing beyond what the per-field regexes check
S2: parse_entries row format (TAB-joined fields) — code-constant
      — trusted as a format; its field contents carry S1's classification
S3: --since / --until arguments — request-time (operator CLI)
      — validated by regex + `date -d` before use (unchanged)
S4: archive git history (author dates, commit SHAs) — runtime-mutable
      — read under the lib's HARDEN; unchanged code, comment-only edit
S5: LC_ALL=C set at script top — code-constant — trusted
```

What the diff changes: the move from TAB IFS (whitespace class, so empty fields collapse) to `\037` IFS (non-whitespace, so empty fields keep their place) at B2, plus a fail-closed refusal of any `\037` already in the rows. Every field still passes the same post-read gates (`^Q-[0-9]+$` id, `ROUTES` route, `OPEN|ANSWERED` status, date-shaped and `date -d`-valid Opened, non-empty slug) before reaching any sink. The diff assumes S1 holds no tab inside a parsed field; it does not enforce that (the residual below, unchanged from main).

## Findings

#### Tab inside Status still re-classes an entry silently (pre-existing residual, now documented)

**Severity:** Low
**Location:** `scripts/questions.sh:961-975` (comment at 966-967, read at 974-975); research doc :20
**Boundary:** B1, B2
**Move:** #11 (bypass enumeration of the new separator guard), #2
**Confidence:** High (executed)
**Legibility-target:** the cycle operator reading `counts` output and the shared-row-contract follow-up

Evidence (executed, scratch fixture): `**Status:** OPEN<TAB>merge-x` under heading `### Q-034 · pick` gives `| merge | 1 | ...` and exit 0 on both HEAD and main. The tab becomes a `\037`, the read splits Status into `OPEN` and `merge-x`, and `merge-x` lands in `slug`, so `ask_class` counts a "real choice" ask as a merge. The comment states it verbatim: "Not covered, as on main: a tab inside a field still splits it, and a tab in Status passes `check` too." This is an honest-slip mechanism (S1 in scope), but the property it violates is the integrity of a digest statistic, not access control, confidentiality or a gate's decision. It is not introduced by the branch, is disclosed in code and research doc, and the fix belongs in the shared parse_entries row contract (research doc :13, :17), out of this branch's scope. Pass-2 finding 1 (the comment claimed `check` caught this) is resolved at HEAD.

**Recommendation:** No change on this branch. Make sure the shared-row-contract follow-up the research doc names gets filed (roadmap item), so the residual has a home beyond a code comment.

#### File text echoed raw to stderr in refusal messages

**Severity:** Informational
**Location:** `scripts/questions.sh:972` (new message), `:979` (pre-existing)
**Boundary:** B3
**Move:** #2
**Confidence:** High (executed)
**Legibility-target:** none needed; for the record

Evidence: the new refusal prints `${r%%$'\t'*}`, the heading's ID part, which is not regex-validated at that point. Probe `### Q-033 x\037 · pick` gives `Q-033 x: a \037 byte, counts' field separator, ...`; probe with `\033[31m` in the ID part reaches stderr unescaped through the pre-existing malformed-Needs `die` (`Q-036 [31mRED: malformed Needs line ...`). The source is agent-written S1 text and the sink is the operator's own terminal; the same pattern already exists on main for `route`/`status`. A terminal-escape chain from outside text would need that text to land in a question heading first. Proportionate per S1: not worth a sanitiser.

**Recommendation:** None for this branch.

## Untested bypass candidates

None. Every candidate for the new `\037` guard (move #11) was tested; see the table below.

| Bypass candidate | How tested | Outcome |
|---|---|---|
| `\037` in Status (`OPEN\037merge-x`) | bats case at test:193 + scratch probe | refused by ID, exit 1 (main: refused as malformed Needs, since main never split on `\037`) |
| `\037` in slug (`merge-\037x`) | scratch probe | refused, `Q-035: a \037 byte ...`, exit 1 |
| `\037` in the heading's ID part (`Q-033 x\037`) | scratch probe | refused; the message names `Q-033 x`, not a bare ID (matches the fact-check's "mostly accurate") |
| `\037` in a third heading part / past the 110-byte summary cut | scratch probe | not in the rows, not refused, counted normally; the field never reaches the read, so nothing shifts (harmless) |
| `\037` in the summary only | scratch probe | refused though it shifts nothing (documented over-refusal, pass-2 finding 2); main counts it |
| NUL in Status (`OPEN\0merge-x`) | scratch probe | bash drops the NUL, giving `OPENmerge-x`, which fails the Status regex: refused |
| CRLF line endings | scratch probe | `OPEN\r` fails the Status regex: refused (same as main) |
| TAB in Status | scratch probe | **not refused**, counted as merge: Finding 1 (pre-existing) |
| Empty slug + summary `merge-y summary.` | scratch probe | HEAD: `Q-035: no slug in its heading`, exit 1; main: counted as a merge, exit 0 (the bug this branch fixes) |

## Endorsement Claims

- **Claim:** At HEAD, an entry with an empty slug is refused by ID whether or not it has a summary, where main counted it (as a merge when the summary began `merge-`).
  **Location:** `scripts/questions.sh:974-981`; `test/scripts/questions-counts.bats:176-191`
  **Evidence:** executed
  **Verified:** scratch probe run against HEAD's and main's script (main run with main's `scripts/lib` beside it) on the same fixture; `scripts/run-tests.sh test/scripts/questions-counts.bats`: 16 ok, 0 not ok.
  **Not verified:** the other `IFS=$'\t'` readers of parse_entries rows (`check`, `index`, `open`, `migrate`), which keep the collapse; out of scope here.
  **route: code-fact-check**

- **Claim:** Any `\037` byte in the parsed rows of either file stops the count with exit 1 before any field is read, so no `\037`-shifted field reaches `ask_class`.
  **Location:** `scripts/questions.sh:970-973`
  **Evidence:** executed
  **Verified:** probes with `\037` in Status, slug, ID part and summary all exit 1 with nothing counted; the guard runs per file inside the `for file in "$LIVE" "$ARCHIVE"` loop, before the substitution at :974.
  **Not verified:** a run with a non-C locale forced after the script's `export LC_ALL=C` (:84); no caller overrides it in the code read.
  **route: code-fact-check**

- **Claim:** The branch adds no new process-exec, eval or path sink fed by S1. The fields that reach `date -u -d` (Opened) and `awk -v id=` (id) still pass the same regexes first, short-circuited by `||`.
  **Location:** `scripts/questions.sh:975-1013`
  **Evidence:** read-static
  **Verified:** read the whole of `cmd_counts`, `ask_class`, `days_between` and `parse_entries`. The diff to `archive_dates` is comment-only (lines removed and added are all `#`).
  **Not verified:** the body of `ANSWER_AWK` in `scripts/lib/dev-cycle-read.sh`, which receives the validated id; unchanged by this branch.

- **Claim:** The refusal path's cost stays modest at large sizes: about 1.2 s total for a 743 KB live file with 5,001 entries and a trailing `\037`.
  **Location:** `scripts/questions.sh:970-972`
  **Evidence:** executed
  **Verified:** timed run under `timeout 60` in the scratch fixture; no process left afterwards (`ps` checked).
  **Not verified:** the time of the `%%`/`##` expansions alone, separate from `parse_entries` (the fact-check measured the substitution at 3-5 ms).

- **Claim:** The new bats cases are hermetic in the same way as the file's existing cases: they inherit `setup()`'s `GIT_CONFIG_GLOBAL=/dev/null`, `GIT_CONFIG_NOSYSTEM=1` and unset git local env vars, and spawn only `bash`, `cp`, `printf` and the script itself.
  **Location:** `test/scripts/questions-counts.bats:10-15, 176-215`
  **Evidence:** read-static
  **Verified:** read `setup()`, `entry`, `live`, `commit` and `counts`, and the three new `@test` bodies.
  **Not verified:** `scripts/confine-tests.sh` ground truth; the research doc reports no confinement primitive is available in this container.

H1: nothing in the diff sources gate or reviewer logic from agent-writable git config, hooks or attributes. `archive_dates` keeps HARDEN, and the test fixture isolates git config. H2: the change adds fail-closed refusals (empty slug, `\037`) and removes none. The diff does not touch `docs/constraints.md`.

## Primitive sweep

Engaged primitive: field splitting of S1 text with `read`, plus process exec with S1-derived arguments.

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/questions.sh:975` `IFS=$'\037' read` | S1 via S2 | `\037` refusal :970 | Finding 1 (TAB residual); otherwise cleared |
| `scripts/questions.sh:978` `date -u -d "$opened"` | S1 Opened | date regex, short-circuit | cleared (unchanged) |
| `scripts/questions.sh:1007` `awk -v id="$id"` | S1 id | `^Q-[0-9]+$` :977 | cleared (unchanged) |
| `scripts/questions.sh:972, 979, 981, 1013` `die` messages | S1 ID part / fields | none (stderr) | Finding 2 (Informational) |
| `scripts/questions.sh:953` `IFS=$'\t' read id date commit` | S4 | HARDEN in archive_dates | cleared: fields are an id, a date and a SHA from git; untouched by the diff |
| `check`/`index`/`open`/`migrate` TAB readers | S1 via S2 | none | not in scope (not in the diff); research doc names them for follow-up |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Tab inside Status still re-classes an entry silently (pre-existing, documented) | Low | B1, B2 | `scripts/questions.sh:961-975` | High |
| 2 | File text echoed raw to stderr in refusal messages | Informational | B3 | `scripts/questions.sh:972, 979` | High |

## Overall Assessment

The change narrows a silent miscount into fail-closed refusals, consistent with H2. It adds no exec, path or deserialisation sink and leaves every field gate in place. I enumerated and executed bypasses of the new `\037` guard: every shifting case is refused, and the non-refused cases never reach the read. The one remaining silent path is the TAB-in-Status residual. It exists unchanged on main, it is disclosed in the comment and the research doc, and its fix belongs to the shared row contract. No finding blocks the merge. The executed endorsements back that, and the read-static ones name their unread hop. The thing most worth doing is filing the shared-row-contract follow-up so Finding 1 gets fixed in one place.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to docs/reviews/security-review-2026-12-09-counts-refusal-final.md (Commit: 4cdad66f at top), structured per the security-reviewer skill."
- **Answered:** a security design review of the full branch diff at 4cdad66f. New-guard bypasses were enumerated and executed, main and HEAD were compared on the same fixtures, and the tests ran (16/16 ok).
- **Out of scope:** the other `IFS=$'\t'` readers in `check`/`index`/`open`/`migrate`; commit-body history inaccuracies (15b761a0, 83bf05d8) and the stale research-doc quote at :11, which are fact-check items with no security bearing.
- **Escalate:** nothing. No HALT pattern matched.
