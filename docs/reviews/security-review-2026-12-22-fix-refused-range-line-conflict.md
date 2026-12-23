Commit: dc0a1cb9

# Security Review: fix/refused-range-line-conflict (full branch, final pass)

**Scope:** `git diff main...HEAD` at dc0a1cb9 (docs/reviews/ excluded as pass-1 records), plus `check_answer`, `answers_index`, `line_commit`, `entry_at`, `main_entry`, `ANSWER_AWK`, `ANSWERS_FILE_AWK` and `approval()`, each read whole
**Date:** 2026-12-22
**Based on:** the Stage 1 fact-check summary (three replicates at dc0a1cb9), including its two escalations
**Threat model:** S1 (honest author); H2 (a gate fails closed and loudly)

**Verdict on the two escalations**
- **The skip-to-keep change is a real regression.** An owner's retraction that main refuses reads `keep` on this branch (Finding 1).
- **The symlink-at-K case is a real leftover of the hole this branch set out to close, and main has it too.** It also applies to a symlinked parent directory, which the fact-check did not name (Finding 2).
- Small fixes for both, tried together on a scratch copy, gave the right result in every case I re-ran.

## Trust Boundary Map

```
B1: [owner's answers file on main]       → [ANSWERS_FILE_AWK → check_answer rows 16-26] → [keep/drop/done/skip line]
B2: [questions files at historical K]    → [entry_at: 0 / 1 / 2] (new third result)     → [does the line count for this entry?]
B3: [git blame of the line]              → [line_commit]                                → [K, or "undated"]
B4: [check_answer's printed line]        → [approval(), ges_baseline, board, rubric]    → [merge / baseline write / listing]
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | Range line text in `docs/human-author/answers-*` | runtime-mutable (owner edits) | Trusted as the owner's words. UNTRUSTED for shape: it may be malformed or ambiguous. |
| S2 | Questions files at commit K | historical, runtime-mutable | Honest, but may be unreadable or not a regular file. UNTRUSTED as proof that an entry was absent. |
| S3 | `git blame` output | runtime | Format-checked as a full object ID. Failure is handled as "unknown". |
| S4 | Questions files at MAIN_SHA | runtime-mutable | Checked by `main_entry` (modes and parent directories) before being read. |

The branch adds a decision on B2: whether an old commit shows that a range line reached an entry. The safe rule is that "cannot be told" may only refuse. Finding 1 is where it approves. Finding 2 is where "cannot be told" is reported as "known not to be there".

## Findings

#### 1. A range line whose reach cannot be told now confirms a recorded approval, so a retraction main refuses reads `keep`

**Severity:** Medium
**Location:** `scripts/lib/dev-cycle-read.sh:1649` (effect at the row 20 match, where `cl=1` is set, later in the same loop)
**Boundary:** B2, then B4
**Move:** #3 (error path), #5 (invert the access model)
**Confidence:** High on the mechanism (executed); low likelihood (needs an unreadable questions file at K)
**Legibility-target:** for-author

For an answered entry, `entry_at`'s result 2 now lets a plain range line through to every later row. The comment there gives only the refusing purpose ("so a conflict refuses (row 19)"). But when the line holds the same option as the record, it also satisfies row 20's check that a line in the cited file still supports the close. An unknown is then used as evidence for an approval.

Executed scenario, with honest slips only:
1. The answers file holds `Q-1..2: [1]`. Q-1 is not filed yet, and the questions file at that commit has an unclosed fence.
2. The fence is repaired. Q-1 is filed, answered by its own line `Q-1: [1]`, and closed citing that file.
3. The owner takes the approval back by deleting `Q-1: [1]`.

| Code | `--check-answer Q-1` after step 3 |
|---|---|
| main | `skip Q-1: its entry … records "Q-1: [1] (from …:3)", but no line of that answers file … reads that option for Q-1 now (deleted, changed, or the file gone)` |
| this branch | `keep Q-1` |
| this branch, same end state but the questions file readable at K | the same `skip` as main |

The third row shows the `keep` is wrong: the range line never reached Q-1, and only the unreadable file hides that. `approval()` accepts exactly `keep ID` with the right heading, so for a merge entry this is an approval standing after its retraction.

It also contradicts the research doc's invariant that the new reading "only turns `keep`, `drop` or `done` into `skip`, or rewords a skip". No test covers it.

**Recommendation:** Let result 2 through only when the options differ. At :1649:
```
entry_at "$k" "$a" || [[ $? == 2 && "$hit" != open && "$res" != "$hit" ]] || { … continue; }
```
- Row 19's conflict still refuses, and a same-option line is again no line for the entry, as on main.
- Add the scenario above as a bats case, with the readable-K control.
- Say in the Terms paragraph (:1400) and the comment at :1647-1648 that such a line can only refuse.

On a scratch copy this restored main's `skip`.

#### 2. `entry_at` reports "known not to be there" when a questions file at K is behind a symlink, so an owner's `[2]` is still dropped in silence

**Severity:** Medium
**Location:** `scripts/lib/dev-cycle-read.sh:1561-1571` (contract at :1556-1560)
**Boundary:** B2
**Move:** #2 (implicit sanitization assumption), #11 (guardrail bypass)
**Confidence:** High on the mechanism (executed); low likelihood
**Legibility-target:** for-author

`check_answer` reads the current questions files only after `main_entry` confirms a regular file under plain directories. `entry_at` reads the same paths at K without that check. Two shapes then return 1 ("known not to be") when the truth is "cannot be told":

| Shape at K | Why it returns 1 | Refused `[2]` vs recorded `[1]` | Plain `[2]` vs recorded `[1]` |
|---|---|---|---|
| `questions.md` is a symlink | `git cat-file blob` returns the link's target text, which holds no entry | `keep Q-1` | `keep Q-1` |
| `docs/working` is a symlink | `cat-file` fails, and `ls-tree` on the path below it prints nothing, read as "missing" | `keep Q-1` | `keep Q-1` |
| `questions.md` is a directory | `ls-tree` prints a row, so the result is 2 | `skip` (right) | not run |

Main prints `keep` in all four executed symlink cases, so this is not a regression. It is the silent loss this branch says it closes, left open for two kinds of unreadable file. In the main-branch history I listed, neither questions file was ever stored as a symlink (every mode is 100644 or 100755).

**Recommendation:** Reuse the existing check (S3) at the top of the loop in `entry_at`:
```
case "$(MAIN_SHA="$1"; main_entry "$f")" in absent) continue ;; blob) ;; *) no=2; continue ;; esac
```
- On a scratch copy, both cases I re-ran then printed a `skip`: file symlink with a refused `[2]`, and directory symlink with a plain `[2]`.
- The later `ls-tree` fallback can then become a plain `no=2`.
- It adds one `ls-tree` per file per call.
- Add the two symlink shapes to the test's `bad` loop.
- If you would rather not fix it here, correct the "known not to be" comment and list it under the known limits.

#### 3. The research doc says an open rubric row refuses a self-merge; that check is advisory

**Severity:** Low
**Location:** `docs/working/research-2026-12-22-refused-range-line-conflict.md:88`
**Boundary:** B4
**Move:** #5
**Confidence:** High (fact-check, all three replicates; `scripts/build-loop.sh:1962` and :604 also call it advisory)
**Legibility-target:** for-author

The Callers table credits the new skip with stopping a self-merge through the rubric gate. The rubric lines are printed and the merge still lands. A later change could rely on a stop that does not exist. The code itself is unaffected.

**Recommendation:** Reword to "the row is printed as open; the check is advisory, so a self-merge still lands".

#### 4. Row 24's printed reason can be false for an open entry

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1649`
**Boundary:** B2
**Move:** #3
**Confidence:** High (fact-check; confirmed by reading)
**Legibility-target:** for-author

When `entry_at` returns 2 for an open entry, the skip says the entry "was not in a questions file". The truth is that the file could not be read. The result is still a refusal and it names a working remedy, so it fails closed. The text is the same on main.

**Recommendation:** Optional: when the result is 2, print row 26's "a questions file cannot be read" wording.

#### 5. Other retraction shapes that stay silent

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1506-1525` (known limits)
**Boundary:** B1
**Move:** #11
**Confidence:** High (executed)
**Legibility-target:** for-orchestrator-synthesis

Each of these left a recorded `[1]` as `keep` on both main and this branch:
- **No option at the start of the text, by the reader's rule:** `Q-1..2: drop it`, `2 please`, `(2) hold`, `option 2`, `_[2]_ x`, and `Q-1..2:: [2]`.
- **Not read as a range line:** two leading spaces, a `* ` bullet, `Q-1..2 : [2]`, and a number over 6 digits.

These are the option rule's existing grammar and the look-alike shapes already acknowledged in the override log (rubric A2). The brief puts new range shapes out of scope, so I do not count them against this branch. `drop it` and `2 please` are the likeliest for an owner to type.

**Recommendation:** None here. If the roadmap item for look-alike ranges is taken up, include `drop it` and `2 please`.

## Untested bypass candidates

- The questions file at K is a gitlink (submodule). Expected to return 2 through `ls-tree`; not run.
- `git cat-file` fails partway through a blob at K. `pipefail` should turn this into 2; not run.
- Finding 1 end to end through `build-loop.sh --merge --approved`. I ran `--check-answer` and read `approval()`; I did not run the merge.

One tested case is by design. If the questions file did not exist at K at all (deleted, later restored), a refused `[2]` reads `keep`. Row 24's rule treats that as "not there", which is literally true.

## Endorsement Claims

- **Claim:** With the entry on main at K, a refused range line starting with `[2]` or `[3]` turns a recorded `[1]` into a `skip` for the shapes run: text after the option, text under it (CRLF included), swapped ends, a bold option, and a `- ` prefix with `Q-A..Q-B`.
  **Location:** `scripts/lib/dev-cycle-read.sh:1653-1664`
  **Evidence:** executed
  **Verified:** `--check-answer` on old and new code in throwaway repos.
  **Not verified:** the over-20 and undated causes in my own probes. The branch's `dev-cycle.bats` case covers both; I ran it only against my patched copy, where it passed.
  **route: code-fact-check**
- **Claim:** An open entry spanned by a refused range line returns `skip` before the row 26 code is reached.
  **Location:** `scripts/lib/dev-cycle-read.sh:1650-1651`
  **Evidence:** read-static
  **Verified:** the branch order in the whole of `check_answer`.
  **Not verified:** `--file-answered` run on such a line.
- **Claim:** `approval()` maps any `skip ID: …` line to a refusal that quotes it.
  **Location:** `scripts/build-loop.sh:1989-2010`
  **Evidence:** read-static
  **Verified:** the whole function read. I did not run it, and I rest Finding 1's merge impact on this reading.
  **Not verified:** the `--merge --approved` caller. The branch's new `build-loop-merge.bats` case targets it; I did not run that case.
  **route: code-fact-check**
- **Claim:** The board listing shows a `skip` for an answered entry as `UNREADABLE ID (…)`.
  **Location:** `scripts/lib/board-collect.sh:212-219`
  **Evidence:** read-static
  **Verified:** the case statement.
  **Not verified:** the rendered board page.

`entry_at` as a reach guard is left out on purpose: Finding 2 bypasses it.

## Primitive sweep

Primitive: reading a repo path at a commit (a symlink or a missing parent can pass as content or as absence)

| Call site (`scripts/lib/dev-cycle-read.sh`) | Source | Guard | Disposition |
|---|---|---|---|
| :1564 `entry_at`, `cat-file blob "$1:$f"` | S2 | none on mode or parent directory | Finding 2 |
| :1565 `entry_at`, `ls-tree … "$f"` | S2 | none: empty output is read as "missing" | Finding 2 (directory symlink) |
| :1587 `check_answer`, `cat-file blob "$MAIN_SHA:$f"` | S4 | `main_entry` first; a failed read is a skip | cleared |
| :1328 `line_commit`, `git blame` | S1, S3 | `--` before the path, ID format check, failure returned | cleared: failure leads to `skip` in row 26 |
| :1366 `answers_index`, through `main_file` (:611) | S1 | `isanswers` mode check first | cleared; `main_file`'s own body not read in full |

The diff adds no `eval`, `sh -c` or unquoted expansion of repo text. The diff changes no dependency manifest.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Unknown reach confirms a recorded approval (skip becomes keep) | Medium | B2, B4 | `scripts/lib/dev-cycle-read.sh:1649` | High |
| 2 | Symlink at K read as "entry not there"; `[2]` dropped in silence | Medium | B2 | `scripts/lib/dev-cycle-read.sh:1561-1571` | High |
| 3 | Doc says the advisory rubric check refuses a self-merge | Low | B4 | `docs/working/research-2026-12-22-refused-range-line-conflict.md:88` | High |
| 4 | Row 24's reason can be false (still refuses) | Informational | B2 | `scripts/lib/dev-cycle-read.sh:1649` | High |
| 5 | Other silent retraction shapes, same on main | Informational | B1 | `scripts/lib/dev-cycle-read.sh:1506-1525` | High |

## Overall Assessment

The branch's main change works: a refused range line with another option is now a loud `skip` in the refused shapes I ran. Finding 1 should be fixed before landing. It is new on this branch, it goes from refusing to approving, and it is the exact failure the threat model names. The cause is that one new result was wired to serve both refusal and confirmation, and one extra condition separates them. Finding 2 completes the "cannot be told" result and reuses an existing helper. If it is deferred, it needs an override-log row and a corrected comment.

Both fixes are local and do not point to an architectural problem. With both applied to a scratch copy, the four existing range-line and closing-line cases in `dev-cycle.bats` that I selected passed; I did not run the full suites. This is not a categorical all-clear: endorsement claims marked read-static are pending execution verification.

Probes ran only under the `c2` scratch directory, nothing was written to the checkout, and no probe process is left running. The patched copy is `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-refused-range-line-conflict/c2/JNmtc9/fx/scripts/lib/dev-cycle-read.sh`; the scenario script is `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-refused-range-line-conflict/c2/JNmtc9/p2.sh`.

## Goal-Alignment Note
- Success criterion (restated verbatim): a security review in the skill's format, returned whole in your final message, with `Commit: dc0a1cb9` as its first line, every finding with severity, file:line, evidence and a fix.
- Answered: yes; both escalations assessed by execution and confirmed. Findings 4 and 5 are Informational; 5 needs no fix here.
- Out of scope: hostile authors (S1); new range shapes and prose retractions (the brief); pass-1 review records.
- Escalate: Finding 1 is a regression against main and should block landing until fixed; the research doc's "only turns … into `skip`" invariant is false until then.
- Decisions I made: put the `Commit:` line above the title, as you asked, where the skill puts the title first; rated Findings 1 and 2 Medium under the skill's floor rule, with their low likelihood stated under Confidence.
