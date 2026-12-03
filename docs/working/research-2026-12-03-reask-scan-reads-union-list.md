# Research: the re-ask scan reads the gate's union list again

Brief: docs/working/briefs/2026-12-03-reask-scan-reads-union-list.md (dispatched at 80ac03bb).
Workflow: research-plan-implement (no plan gate), then pr-prep's Step 0 and review-fix loop.

## Reproduction

Reproduction: `bats test/scripts/approval-reask-scan.bats` at 80ac03bb.

17 of the file's 18 cases fail, as the brief counted; case 18 (bad usage and
`--help`) passes because it exits before the list is read. The first failure is case 1,
"a resolved conflict in an ordinary file, research doc appended: would-carry", at
`[ "$status" -eq 0 ]`. The script's stderr, run on this repo:

    approval-reask-scan.sh: no UNION_LOGS=(...) line in .../scripts/build-loop.sh

Cause: `scripts/approval-reask-scan.sh:85` found the list with
`^UNION_LOGS=\(([A-Za-z0-9._/-]+( [A-Za-z0-9._/-]+)*)?\)$`, literal paths only.
The failure-pattern union (merged at 36da6539) rewrote the gate's line to
`UNION_LOGS=(docs/reviews/override-log.md "$FP_LIB")` with
`FP_LIB=docs/failure-patterns.md` the line before (`scripts/build-loop.sh:1370-1371`).
The scan failed closed and loudly, as H2 asks; it just could no longer run.

## Failure-pattern lookup

Failure-pattern grep: `rg -n -i 'parser|regex|drift|source of truth' docs/failure-patterns.md` — closest are the `incomplete-regex` cause and `extend-regex` fix categories, and FP-197 (a parser's shape check); none names a second reader of a gate line drifting from it.

Failure-pattern skip: the scan already failed closed and named the file (H2 held); the cause is the existing incomplete-regex category, and the new test that reads the real gate file's lines is the guard, so no new pattern earns an entry (an entry would also put this self-merge on the owner's floor for no new lesson).

## Design

One viable option, so no divergent design (one-line notes):

- Read the line as text and resolve `"$NAME"` from one plain `NAME=path` line: chosen.
- Source or `eval` the line in bash: ruled out by CLAUDE.md's code rule (no re-parsed text) and H1 (gate file is input, not logic to run here).
- Ask build-loop.sh for the list (a new mode): needs an edit to `scripts/build-loop.sh`, out of scope (gate code, self-merge floor).
- Hard-code the list in the scan: breaks S3 (one source of truth).

Rules the reader applies (all refusals exit 1 naming the file and the gap, and the line when there is one, H2):

- exactly one line (whole-line comments aside) names `UNION_LOGS` as a bare word or as `${UNION_LOGS=...}` / `${UNION_LOGS:=...}` (subscripted or not), so `=`, `+=`, `[i]=`, `declare`, `read`, `mapfile`, `printf -v`, `for`, `unset` all count, and it is `UNION_LOGS=(...)` on one line;
- each item is a plain path (`[A-Za-z0-9._/-]+`) or `"$NAME"` / `"${NAME}"`;
- NAME is named on exactly one such line, above the list, as plain `NAME=path`.
- Not seen (residual): a name that never appears literally: set through `source`, or through `eval`, `printf -v` or a nameref whose name is computed from another variable's value. The gate file and the libs it sources use none of these for either name today, and the list line is pinned verbatim by a test.

Review pass 1 (fact-check) found the first version counted only lines with `NAME=` text, so `read NAME`, `${NAME:=x}`, `printf -v`, `for`, `mapfile` and `unset` passed silently; the detector now matches the bare word, and each form has a test case. The first commit's body says "its whole suite went red" (17 of 18, as above) and "refuses any other shape" (still short after pass 1's fix: pass 2's fact-check and security critic found `${NAME[i]=...}` unseen, now matched and tested; what remains is the residual above); commit bodies are not rewritten.

Review pass 2 also had the refusals say "names" (as the header does) rather than "sets", since a comment or string that mentions the name also refuses, and the item refusal names both accepted forms.

The `union-able` class stays: it fires only when the list lacks
`docs/failure-patterns.md` (now a harness fixture). Keeping it keeps the counts
line's six columns, which watch Q-413 and the owner read.

## Verification

- `bats test/scripts/approval-reask-scan.bats`: 21 of 21 pass. New cases: the
  failure-pattern list conflict reads `union-log` against the real
  `scripts/build-loop.sh`; the real file's `FP_LIB=` and `UNION_LOGS=` lines,
  copied into a harness, read both logs (and the `UNION_LOGS` line is asserted
  verbatim, so its next rewrite fails this suite); a list without the file reads
  `union-able` (and `${NAME}` reads); twenty-one unreadable shapes each exit 1 naming the
  file and the gap.
- `--since 2026-11-20 .` on this repo prints the same five pairs as at 559e42c5,
  except Q-349/Q-361 now reads `union-log` (was `union-able`):
  `counts: code-changed=2 union-log=2 union-able=0 floor-path=1 would-carry=0 cannot-tell=0`.
  Why: its only conflicted path is `docs/failure-patterns.md`, which the gate's
  list now holds, so the gate would union it. Checked by running the 559e42c5
  script beside the 559e42c5 build-loop.sh, which still prints `union-able`.
- shellcheck (script and suite) and `scripts/hermeticity-lint --root .` pass;
  `scripts/health-check.sh` on the branch at 8b726e1e: "All checks passed." (rc 0);
  re-run after the review fixes, result in the review-fix commit's body.

## For the dev cycle

- Q-361 now reads `union-log`, not `union-able`: watch Q-413's tallies shift by one between the two classes.
- `union-able` is reachable only with a list lacking the failure-pattern file; retire it if the counts line's format is ever free to change.
- The suite now fails when the gate's `UNION_LOGS` line changes form, so a future rewrite of that line meets this suite in its own branch's health check.
