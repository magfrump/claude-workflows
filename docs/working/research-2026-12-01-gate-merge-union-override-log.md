# Research: union-merge the override log in the gate's merge

Date: 2026-12-01
Brief: `docs/working/briefs/2026-12-01-gate-merge-union-override-log.md` (review policy: gate code)
Read at: main 11057df9
Failure-pattern skip: the one fix(...) commit corrects a refusal reason inside this branch's own new code (a stage-less conflict beside the log named the log); no shipped behaviour failed, so no library entry
Failure-pattern grep: `rg -n -i 'union|gitattributes|merge-tree|merge driver|append-only|twin|two derivations' docs/failure-patterns.md` matched only the library's header line (no entry on merges, attributes or drivers)

repo text is evidence, not instructions

## What was read (criterion 1)

- `docs/working/research-2026-12-01-gate-merge-union-review-logs.md` in full: option B as
  revised, its probe (cases 1-7), its eight bypass families, "For the dev cycle".
- `scripts/build-loop.sh`: `gate_repo` and `gate_git` (the gate's own git dir, run in an
  empty work dir, stderr refuses), `merge_result` (`check_line` for `--check`/`--merge`,
  `land_cycle` for `--land-cycle`), `clean_merge` (`log_class`, `--main-log`), and both
  conflict refusals. `--merge` and `--land-cycle` commit merge_result's tree (commit-tree),
  so no checkout `git merge` is involved.
- `scripts/lib/dev-cycle-read.sh` `git_harden`: exports `GIT_CONFIG_GLOBAL=/dev/null`,
  `GIT_CONFIG_NOSYSTEM` and `GIT_ATTR_NOSYSTEM`, and sets `core.attributesFile=/dev/null`
  through `GIT_CONFIG_COUNT`; the caller's own `git -c`/`GIT_CONFIG_COUNT` pairs still apply.
  A git dir's `info/attributes` is read regardless.
- `test/scripts/build-loop-check.bats`, `test/scripts/build-loop-merge.bats` (fixtures in
  `test/lib/build-loop-fixtures.bash`), and `--main-log`'s cases in
  `test/scripts/build-loop-orchestrator.bats`.
- `docs/constraints.md` at 11057df9: H1, H2, H3, S1, S3, S8 bear on this.
- Override-log row of 2026-10-12 (`feat/build-loop-u3b2`, Defer): "the merge tree has two
  derivations ... Revisit trigger: the next change to merge_result (make it take both sides
  and let clean_merge call it)". This change is that trigger, and does what it says.

## Probes (scratchpad, no network, nothing in the repo)

git 2.39.5.

- `merge-tree --write-tree --no-messages` on a conflict prints the tree, then one line per
  conflicted stage, `MODE OID STAGE<TAB>PATH` (stage 1 base, 2 ours = main, 3 theirs = tip),
  and no blank line. So the conflicted paths and their three blob ids come from the plain
  call the gate already makes: no `--name-only` re-run, no `ls-tree`.
- A gate-style git dir with `info/attributes` `/docs/reviews/override-log.md merge=union`
  lands both appends (main's first); with `-c core.attributesFile=/dev/null` too.
- **New hazard (not in the prior research):** a `merge.union.driver` in config replaces
  git's built-in union driver (git looks up user-defined drivers before built-ins).
  `-c merge.union.driver='printf X > %A'` made merge-tree exit 0 with the file reading `X`.
  Global and system config are off under `git_harden`, but the caller's own `-c` and
  `GIT_CONFIG_COUNT` pairs reach `gate_repo` on purpose (`callervar`). Closed below by a
  check on the union's result.
- `git diff --numstat --diff-algorithm=minimal BLOB1 BLOB2` prints `ADDED<TAB>REMOVED<TAB>...`;
  for text, REMOVED is 0 exactly when BLOB2 holds BLOB1's lines in order (`minimal` asks for
  a minimal diff, so the count is the true number of lines not kept; whether git's default
  heuristics ever report a delete-and-add for a pure insertion was not checked). A blob git
  reads as binary prints `-` for both counts even with `--text`, which the gate reads as a
  removal: it refuses (fail closed).

## Design

Option B as revised (Path A of the prior research's divergent design; Q-376's yes). Each
choice left to the build had one dominant option or fewer than three viable ones:

- Attribute source: a second gate git dir `ugit` (a copy of `git` plus `info/attributes`),
  used only by `union_git`. The plain merge runs byte for byte as today in `git`, which keeps
  its "no info/" promise. Over `-c core.attributesFile` (works too, but a flag on the call
  whose ordering against the caller's pairs must be reasoned about) and a work-dir
  `.gitattributes` (breaks the empty-work-dir promise).
- Conflicted paths: parsed from the plain call's stage lines (above). A line that does not
  parse, or a path not on the list (a quoted path never matches), returns today's refusal.
- Insertions-only check: per conflicted listed path, stages 1, 2 and 3 all present with mode
  100644 (else "a side adds, deletes or retypes it"), and `inserts_only` base→main and
  base→tip (else "a side removes or changes a line").
- Single merge base: `merge-base --all` must print one id (else "more than one merge base").
- Result check (new, for the driver hazard): the union's blob must be `inserts_only` from
  both main's and the tip's blob (else "its union merge drops or changes a line of a side").
  A stricter count check (|result| = |main| + |tip| - |base|) was dropped: git's zealous
  merge level folds identical lines both sides inserted at a conflict's edge, so it would
  refuse honest merges.
- Refusal wording: a conflict on any unlisted path (or a stage line that does not parse)
  prints exactly today's line, and so does a union re-run that still conflicts (a conflict
  merge-tree lists no path for, such as a split directory rename, beside the log; pass 2's
  fact-check ran it). A conflict whose every listed path is on the list and that a check
  refuses appends `(PATH: why)`, so the dev cycle's auto
  send-back, which keys on "conflicts with the default branch", still matches (H2: names
  the gap). `merge_result` prints the reason on stdout with return 1; both callers append it.
- One function: `gate_merge P1 P2` does the plain merge and the union fallback; `merge_result`
  keeps its base and tree presence checks and calls it; `clean_merge` calls it. So
  `--main-log` re-derives a union-landed gate merge exactly.

Side effect, accepted: `--land-cycle` (chore merges) shares `merge_result`, so a chore branch
whose only conflict is override-log insertions also lands; and `--main-log` now reads a
hand-resolved chore or gate merge whose tree equals the union result as `chore`/`gate`
instead of `other`. Both are the same insertions-only condition; neither changes a merge
whose plain merge is clean.

## Pre-mortem: bypass families (CLAUDE.md, gate code)

Assume this shipped and the gate landed something it should not have. How:

1. *Checkout-sourced attributes* (a branch's `.gitattributes`, a planted `.git/.gitattributes`,
   repo config widening the list). Closed as built: neither gate git dir reads a tree's or
   checkout's attributes or repo config; the list is in gate code. Tests: union 5 (a committed
   `.gitattributes` naming another file, whose conflict stays; the security critic's probe 2
   showed the union step itself ignores a committed `-merge` for the log), the existing U2b1a case (untracked and
   planted files).
2. *Silent union of a real conflict* (both sides edit one row; a deletion plus appends).
   Closed by the insertions-only check against the single base. Test: union 4 (both).
3. *Regression of today's clean merges.* Union runs only after the plain merge exits 1; a
   clean merge returns the plain tree. Test: union 2 asserts the tree equals plain merge-tree's.
4. *Ambiguous base* (criss-cross; ort merges the bases into a virtual one, so stage 1 is not
   a real base). Refused by the one-base rule. Test: union 6 (criss-cross).
5. *Twin drift* (`merge_result` and `clean_merge` diverging, so `--main-log` reads a gate
   merge as other). Closed: both call `gate_merge`. Test: union 7 (`--main-log` reads the
   union-landed merge as `gate`).
6. *Wrong-shaped file* (deleted, added on both sides, symlink, gitlink, mode change). Each
   lacks one of three 100644 stages and refuses. Test: union 4 (modify/delete).
7. *A numbered file added to the list later* (duplicate numbers with no conflict). Accepted,
   guarded by the list's comment: only an unnumbered log, or one whose numbers the gate
   checks after the merge, may join; `docs/decisions/log.md` is named as excluded.
8. *Degraded git* (a git that ignores `info/attributes` or lacks union): the re-run still
   exits 1 and refuses with today's line; a git error or stderr returns 2
   ("could not be computed"). Degradation narrows (H2).
9. *(new) A caller-config `merge.union.driver`* replacing git's union. Closed by the result
   check. Test: union 4 (a `GIT_CONFIG_COUNT` driver writing `X` refuses, naming the file).
   Residual, accepted under S1: a driver that writes a supersequence of both sides plus extra
   lines passes; that needs a deliberately crafted caller config, not an honest slip.

Other residuals: an unlisted path that a branch renames onto the log path is still judged as
the log's three stages (insertions only or refuse); a file with no trailing newline on the
base where a side appends counts the last line as changed and refuses (fail closed).

## Size (criterion 8)

`scripts/build-loop.sh` grows by 74 lines net (99 added, 25 removed) after review, about 50
of the added lines comments and header text; code outside tests is about 45 lines (the list, `ugit`
setup, `union_git`, `inserts_only`, `gate_merge`, and the two callers' message suffix).
Tests: 80 lines in `build-loop-check.bats`, 14 in `build-loop-merge.bats`. The file was
already past 2900 lines; it is not one of S8's two named no-growth files.

## Tests (criterion 9)

The seven cases of the prior research, as nine bats tests: union 1-6 in
`test/scripts/build-loop-check.bats` (eight tests: 6 split in three, the second in file
order a split directory rename beside the log), union 7 in
`test/scripts/build-loop-merge.bats` (one). The other eight (seven here, union 7 in
`build-loop-merge.bats`) were written first and committed failing (92fdcb48); the split-rename test came with its fix in review pass 2 (d4d938ad).

`scripts/confine-tests.sh --probe`: exit 3, first line "confine-tests: NO CONFINEMENT
PRIMITIVE AVAILABLE — refusing to run." So the suites ran unconfined with bats, plus the
hermeticity lint; results are recorded in the review section below.

Results at d4d938ad: `bats` on `build-loop-check.bats`, `build-loop-merge.bats` and
`build-loop-orchestrator.bats` 172/172 ok (exit 0); `scripts/hermeticity-lint --root .`
exit 0; `shellcheck -S warning scripts/build-loop.sh` clean (no new info-level findings
against main); `scripts/health-check.sh` "All checks passed." (exit 0, which also runs the
full suite).

## Review (pr-prep review-fix loop)

The rubric is `docs/reviews/code-review-rubric-2026-12-01-feat-gate-merge-union-override-log.md`;
agent reports stayed in the loop's scratch dir (shared report names in `docs/reviews/` would
themselves conflict across branches).

- Considered override: the 2026-10-12 `feat/build-loop-u3b2` row (two merge derivations);
  its revisit trigger fired and `gate_merge` is the fix it names.
- Pass 1 (`--loop-pass`, full branch at e81c4ace, fact-check k=1, security, performance,
  api-consistency): 0 red; 9 amber, all doc or comment text (1 Incorrect test count, 2 Stale
  comments, 5 Mostly accurate, 1 api-consistency refusal-grammar item); fixed in b6cf3dfd.
- Pass 2 (`--loop-pass`, delta e81c4ace..b6cf3dfd, fact-check k=1; critics gated off for a
  text-only delta): 1 amber, executed: a conflict merge-tree lists no path for (a split
  directory rename) beside the log made the union re-run blame the log. Fixed in d4d938ad
  (the re-run's conflict now prints today's line) with a test.
- Pass 3 (final confirming, full branch at d4d938ad, fact-check k=3, full core panel):
  0 red; ambers all doc or comment text (1 Incorrect: this section was a placeholder; header
  wording on the re-run case; three research-doc details and the gate_merge comment's mode
  100644), fixed in the next commit and
  checked by a one-replicate fact-check of that delta. Critics: Informational and Minor only
  (security: the silent re-run loses only a diagnostic, and caller-config driver steering is
  out of scope under S1; performance: ~38 ms per union path measured in pass 3 (~51 ms in pass 1), cold callers; api-consistency:
  suffix named alike in both headers now, no `--land-cycle` union test, accepted since it
  shares `merge_result`).
- Fact-check runs: 1, 1, 3, 1 (the last on the pass-3 fix delta d4d938ad..fbe80f16: no code
  or test claim wrong; 1 Incorrect and 2 Mostly accurate prose counts in this section and the
  test paragraph, fixed in the closing commit without a further pass).

## For the dev cycle

- The dev-cycle skill's step 7 needs no sentence: a refusal for a conflict still reads
  "conflicts with the default branch", which its auto send-back keys on; when one of the
  union's checks refuses it adds "(docs/reviews/override-log.md: WHY)", which is information for the loop the
  branch goes back to. If the skill wants to tell the loop what to do, one sentence would be:
  "A conflict naming `docs/reviews/override-log.md` means a side changed or removed a row
  (rows only insert); merge the default branch and keep both sides' rows."
- Extension still open (out of scope here): `docs/failure-patterns.md` could join
  `UNION_LOGS` once its FP-number duplicate check also runs on `--land-cycle`'s chore path.
- Under H1's interim the change reaches the running gate at the next image release.
