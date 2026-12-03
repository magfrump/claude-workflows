# Research: the re-ask scan reads the gate's union list again

Brief: docs/working/briefs/2026-12-03-reask-scan-reads-union-list.md (dispatched at 80ac03bb).
Workflow: research-plan-implement (no plan gate), then pr-prep's Step 0 and review-fix loop.

## Reproduction

Reproduction: `bats test/scripts/approval-reask-scan.bats` at 80ac03bb.

17 of the file's 18 cases fail (the brief counted 17 and called them the whole file); case 18 (bad usage and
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

Failure-pattern grep: `rg -n -i 'parser|regex|drift|source of truth' docs/failure-patterns.md` — closest are the `incomplete-regex` cause and `extend-regex` fix categories, and FP-197 (a parser's shape check); `parser-quote-unaware` matches the residual below (lines read one at a time, open-quote continuations unseen); none names a second reader of a gate line drifting from it.

Failure-pattern skip: the scan already failed closed and named the file (H2 held); the cause is the existing incomplete-regex category, and the new test that reads the real gate file's lines is the guard, so no new pattern earns an entry (an entry would also put this self-merge on the owner's floor for no new lesson).

## Design

One viable option, so no divergent design (one-line notes):

- Read the line as text and resolve `"$NAME"` from one plain `NAME=path` line: chosen.
- Source or `eval` the line in bash: ruled out by CLAUDE.md's code rule (no re-parsed text) and H1 (gate file is input, not logic to run here).
- Ask build-loop.sh for the list (a new mode): needs an edit to `scripts/build-loop.sh`, out of scope (gate code, self-merge floor).
- Hard-code the list in the scan: breaks S3 (one source of truth).

Rules the reader applies (all refusals exit 1 naming the file and the gap, and the line when there is one, H2):

- exactly one line (whole-line comments aside) names `UNION_LOGS`, and it is `UNION_LOGS=(...)` on one line;
- each item is a plain path (`[A-Za-z0-9._/-]+`) or `"$NAME"` / `"${NAME}"`;
- NAME is named on exactly one such line, above the list, as plain `NAME=path`;
- a line names a name when it stands there as a whole word, or ending a word made of one leading `-` then letters (`-vNAME`), anywhere but in a plain read (`$NAME`, `${NAME}`, `${NAME[@]}`, `${NAME[*]}`, `${#NAME}`, `${#NAME[@]}`, `${#NAME[*]}`). So every setter that spells the name on a line not led by `#` counts (any assignment, `declare`, `read`, `mapfile`, `printf -v`, `wait -p`, `for`, `unset`, `{NAME}>` redirections, `${NAME...=...}` with any subscript), and so do expansions with an operator, and strings and trailing comments holding the name other than as plain-read text (`$NAME` there is stripped like any plain read and passes, which sets nothing), which refuse rather than pass (fail closed).
- Not seen (residual): a name never spelled out on one line: split by a backslash-newline, quotes or escapes (`NA''ME`, `$'\x4e'`), built from other text by `eval`, a nameref or any builtin handed the name in a variable (`declare`, `read`, `printf -v` with `"$x"`), or set in a file the gate sources; or a name on a `#`-led line that continues the line before it (after a backslash-newline or inside an open quote), or an unindented `NAME=` or `UNION_LOGS=` line that never runs at top level (inside an `if`, a function or a heredoc body), which is read as if it ran (an indented one refuses); all because the reader takes lines one at a time rather than parsing bash. Catching the open-quote case needs a bash parser, which S8 (small, stdlib units) argues against for a read-only report. The gate file and the libs it sources set neither name in such a way today, and the list line is pinned verbatim by a test.

How the rule got here (review-fix loop): the first version counted only lines with `NAME=` text, and pass 1's fact-check found `read`, `${NAME:=x}`, `printf -v`, `for`, `mapfile` and `unset` passing silently. Pass 1's fix matched bare words; pass 2's fact-check and security critic found `${NAME[i]=x}` unseen; pass 3 found `{NAME}>` redirections and subscripts holding `]` still unseen. Each pass enumerated more setters, so the rule was inverted: any whole-word mention counts unless it is one of the plain read forms (six then; `${#NAME}`, which the pattern always allowed, is now listed as a seventh), which leaves only names never spelled out on one line, plus `#`-led continuation lines (pass 4's fact-check), now named in the residual. Pass 4 (api-consistency, security, fact-check) found the reader's `perl -n` exits 0 on a file it cannot open, so the fallback was dead; perl now opens the file itself (3-arg open) and an unread file stops the scan with `cannot read ... (the gate's UNION_LOGS list)`, tested with a perl shim. The two count refusals (expected one line that names ...) end their gloss with `see --help`; the other refusals carry no gloss. Pass 5's fact-check found names glued to an option (`printf -vF`, `read -aF`, `wait -pF`) unseen; they now count, and quote- or escape-split spellings joined the residual. Pass 6 anchored that option form to a word start (so `a-bF` no longer counts) and named builtins handed a name in a variable in the residual. The final confirming pass's fact-check found lines that never run at top level (an `if`, function or heredoc body) read as if they ran; they joined the residual, and perl's second role (the list reader) is now named in the header and the needs-perl refusal. The first commit's body says "its whole suite went red" (17 of 18, as above) and "refuses any other shape" (true only of the final rule, within the residual); commit bodies are not rewritten. Pass 2 also had the refusals say "names", and pass 3 glossed it as "any mention but a plain read", since a string or trailing comment that mentions the name (other than as plain-read text) refuses too (whole-line comments are skipped).

The `union-able` class stays: it fires only when the list lacks
`docs/failure-patterns.md` (now a harness fixture). Keeping it keeps the counts
line's six columns, which watch Q-413 and the owner read.

## Verification

- `bats test/scripts/approval-reask-scan.bats`: 23 of 23 pass. New cases: the
  failure-pattern list conflict reads `union-log` against the real
  `scripts/build-loop.sh`; the real file's `FP_LIB=` and `UNION_LOGS=` lines,
  copied into a harness, read the failure-pattern log through `$FP_LIB` (and the `UNION_LOGS` line is asserted
  verbatim, so its next rewrite fails this suite); a list without the file reads
  `union-able` (and `${NAME}` reads); twenty-eight unreadable shapes each exit 1 naming the
  file and the gap; plain reads of both names elsewhere in the file, and a
  whole-line comment naming them, are allowed; a gate file the reader cannot read through refuses, named.
- `--since 2026-11-20 .` on this repo prints the same five pairs as at 559e42c5,
  except Q-349/Q-361 now reads `union-log` (was `union-able`):
  `counts: code-changed=2 union-log=2 union-able=0 floor-path=1 would-carry=0 cannot-tell=0`.
  Why: its only conflicted path is `docs/failure-patterns.md`, which the gate's
  list now holds, so the gate would union it. Checked by running the 559e42c5
  script beside the 559e42c5 build-loop.sh, which still prints `union-able`.
- shellcheck (script and suite) and `scripts/hermeticity-lint --root .` pass;
  `scripts/health-check.sh` on the branch at 8b726e1e: "All checks passed." (rc 0);
  the re-run on the final code is recorded in the commit that sets the brief to done.

## For the dev cycle

- Q-361 now reads `union-log`, not `union-able`: watch Q-413's tallies shift by one between the two classes.
- `union-able` is reachable only with a list lacking the failure-pattern file; retire it if the counts line's format is ever free to change.
- The suite now fails when the gate's `UNION_LOGS` line changes form, so a future rewrite of that line meets this suite in its own branch's health check.
