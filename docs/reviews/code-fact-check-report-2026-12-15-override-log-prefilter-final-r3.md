Commit: aa3530c3
# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-14-override-log-prefilter`)
**Scope:** `git diff refs/heads/main...HEAD` on `feat/override-log-prefilter` at aa3530c3: the 8 files under review (`docs/reviews/override-log.md` rows added on the branch, `docs/working/research-2026-12-14-override-log-prefilter.md`, `scripts/override-log-prefilter.py`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `test/scripts/override-log-prefilter.bats`, `test/skills/code-review/rubric-current-format.md`, `workflows/review-fix-loop.md`) plus the messages of `git log refs/heads/main..HEAD`; earlier passes' review reports under `docs/reviews/` are context only
**Replication:** k=3 replicate r3 (iteration 5 of 5, final confirming pass)
**Checked:** 2026-12-15
**Total claims checked:** 65
**Summary:** 60 verified, 3 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Provenance note for executed verdicts: this replicate may write only this report into the repo, so the
captured outputs are in the session scratchpad, not under `docs/reviews/execution-logs/`. Every
command ran between 2026-12-15T18:42Z and 18:52Z. Repo-side commands ran in
`/workspace/.worktrees/wt-2026-12-14-override-log-prefilter`. Probes ran in temp repos under
`/tmp/claude-1000/s/019119643728/scratchpad/fcr3/` with `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`.
Captured files:
- `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/bats.txt`: `bats test/scripts/override-log-prefilter.bats`, exit 0, 6/6 ok, 18:42:07Z.
- `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/mut/{none,textmode,splitlines,notext,headers_anywhere,noprefix}.out`: the bats suite run against copies of the script with one fix removed each.
- `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/p1-out.txt`: the R6 diff-shape probe.
- `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/measure.txt`: the measurement re-runs and the 40-merge table.
- `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/m/big.out`: the very large range run.
- `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/m/c62.out`: the c62c12bc run.
- `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/crash.out`: the crash probe.
- `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/help.txt`: the `--help` run.
- `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/*.bats.out` and `blc.out`: the rubric-format and contract suites.

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 8 patterns). The nearest
family is count claims in commit messages (e.g. "fast suite (2481 ok)"). Every count claim below was
re-derived, and none matches a logged pattern.

Not re-litigated (recorded Accepted-immutable, override-log rows :1136 and :1137): the messages of
b94b69ca ("an edited function", "or no file") and 437f11fe ("408 of 1052"). Claims 1 and 2 below check
only that those two rows describe the messages and the code correctly.

---

## Claim 1: A5 row: "Commit b94b69ca's message says the pre-filter prints rows that name "an edited function" or "no file"; the `ident` and `nopath` rules ... are narrower"

**Location:** `docs/reviews/override-log.md:1136`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted words in b94b69ca's message and the narrower `ident`/`nopath` code; does not re-verdict the old message (Accepted-immutable).
**Legibility-target:** for-orchestrator-synthesis

b94b69ca's body reads "a path the changed lines name, an edited function, the branch or its commits, or no file". The code is narrower on both counts. `ident` keeps only names that pass `distinctive()` and only from non-prose files (`if not prose:` at `scripts/override-log-prefilter.py:99`). `nopath` is `if not tokens:` (`:166`), so a row whose only path is its PR ref is not `nopath`.

**Evidence:** `git log -1 b94b69ca`, `scripts/override-log-prefilter.py:99-101`, `scripts/override-log-prefilter.py:166-167`

---

## Claim 2: A16 row: "Commit 437f11fe's message says 408 of 1052 rows ... reached by branch, commit or ident; the count is 405 and `mention` reaches them too"

**Location:** `docs/reviews/override-log.md:1137`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 405 count on the log at ec055635 and the mention reach; does not establish the full set of rules that reach these rows (see Claim 19: `subsystem` reaches 3 of them as well).
**Legibility-target:** for-orchestrator-synthesis

Command, run in the worktree at 18:45Z, exit 0: a python3 harness that imports the script and calls `read_rows`/`PATH_RE`/`clean_paths` on `git show ec055635:docs/reviews/override-log.md`. It printed `rows 1052`, `nopath 3 prref_only 405 bytes 157830`. 437f11fe's body does say "(408 of 1052) is reached by branch, commit or ident or not at all". `mention` reaches such a row: `names_any(tokens, mentions)` at `:158` applies to every row token, the PR ref included.

**Evidence:** `scripts/override-log-prefilter.py:152-159`; harness output quoted above (inline, re-run in Claim 15)

---

## Claim 3: A11 row: "`mention` takes paths from changed lines under `docs/working/` and in `docs/roadmap.md`, `scripts/override-log-prefilter.py:96` (diff_facts); without that input the median output over 40 merges falls from 25.6% to 6.7%"

**Location:** `docs/reviews/override-log.md:1138`
**Type:** Reference / Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the `:96` citation and a re-derivation of both medians over the last 40 first-parent merges at ec055635; does not reproduce the pass-2 figures to the decimal (the current script gives 25.7% and 7.0%; the 0.1 and 0.3 point gaps are consistent with the script changes after pass 2: `--text`, the headers-before-hunk change and `-M`).
**Legibility-target:** for-orchestrator-synthesis

`:96` is `mentions |= clean_paths(PATH_RE.findall(text))`. Command: for each of `git log --first-parent --merges -40 ec055635`, I ran the script with `--range <m>^1...<m>^2 --log <ec055635 log> --branch <merged branch>`. I then ran a copy whose `review_record` also covers `docs/working/` and `docs/roadmap.md`. All 40 runs exited 0. Result: `40 median 25.7 max 46.0 | cf median 7.0`.

**Evidence:** `scripts/override-log-prefilter.py:95-96`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/measure.txt` (40-merge table)

---

## Claim 4: C4 row: "`skills/code-review/references/override-log.md:58` "The orchestrator MUST read the log before rendering findings, on every run" does not mention the pre-filter"

**Location:** `docs/reviews/override-log.md:1139`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted text at :58-59; does not judge the Won't-Fix reason.
**Legibility-target:** for-orchestrator-synthesis

`:58` reads "- **Mandatory read in Step 3.5.** The orchestrator MUST read the log before" and `:59` reads "rendering findings, on every run." The file is unchanged on the branch and does not mention the pre-filter.

**Evidence:** `skills/code-review/references/override-log.md:58-59`

---

## Claim 5: C6 row: "The recall check's tallies ... rest on a cases list that was never committed"

**Location:** `docs/reviews/override-log.md:1140`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the research doc's own statement that the inputs were not kept; does not establish the tallies (Claim 17).
**Legibility-target:** for-orchestrator-synthesis

Research doc `:88`: "Scratch inputs (cases list, outputs) were in the session scratchpad and were not kept". No cases list is in the diff.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:88`

---

## Claim 6: C8 row: "Bare file names (`SKILL.md`, `install.sh`) and directory tokens (`docs/`) in a row match any changed path with that name or under that directory, `scripts/override-log-prefilter.py:117` names_any"

**Location:** `docs/reviews/override-log.md:1141`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the matching rule at :117-120; does not measure how many rows it adds.
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:117-120
def names_any(tokens, paths):
    """A token is one of paths, a trailing part of one, or a directory of one."""
    return any(p == b or p.endswith("/" + b) or p.startswith(b + "/")
               for b in (t.rstrip("/") for t in tokens) if b for p in paths)
```

`SKILL.md` matches any `*/SKILL.md` by `endswith`. `docs/` becomes `docs` and matches any `docs/...` by `startswith`.

**Evidence:** `scripts/override-log-prefilter.py:117-120`

---

## Claim 7: C9 row: "Exit codes are reversed against `scripts/canon-instance.py`, there is no `--repo` flag, ... `scripts/override-log-prefilter.py:171` main"

**Location:** `docs/reviews/override-log.md:1142`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the exit-code mapping and flag sets of both scripts; does not judge the Won't-Fix.
**Legibility-target:** for-orchestrator-synthesis

canon-instance.py `:6`: "It refuses with a named reason (exit 1)". `:13`: "Usage errors exit 2". The pre-filter refuses with 2 (`:206-208`). canon-instance.py takes `--repo` (`:231`); the pre-filter defines only `--range`, `--log` and `--branch` (`:174-176`). `:171` is `def main(argv):`.

**Evidence:** `scripts/canon-instance.py:6`, `scripts/canon-instance.py:13`, `scripts/canon-instance.py:231`, `scripts/override-log-prefilter.py:171-176`

---

## Claim 8: C12 row: "A diff driver's `xfuncname` ... narrows `ident` with exit 0, `scripts/override-log-prefilter.py:90` ... this repo sets no driver, and the header says a driver's funcname line is used"

**Location:** `docs/reviews/override-log.md:1143`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the :90 citation, the repo's attributes and config, and the header wording; does not measure narrowing on real diffs.
**Legibility-target:** for-orchestrator-synthesis

`:90` is `m = HUNK_RE.match(line)`. `.gitattributes` has no `diff=` line (`grep -i diff .gitattributes`: no output). `git config --get-regexp '^diff\.'` printed nothing. Header `:17`: "hunk header (git's funcname line, or a diff driver's; not always". In a probe with `diff.up.xfuncname=^NEVER` (temp repo p4), the changed-line ident `CONV_IDENT_X` was still found. Only the hunk-header source narrows.

**Evidence:** `scripts/override-log-prefilter.py:17`, `scripts/override-log-prefilter.py:90`, `.gitattributes`

---

## Claim 9: C13 row: "The rubric's `Scan:` line has no contract test like the one `Fact-check runs:` has, `skills/code-review/references/rubric.md:118`"

**Location:** `docs/reviews/override-log.md:1144`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the absence of a `Scan:` test and the cited line; does not affect the Defer.
**Legibility-target:** for-author

The finding is right. `rubric_parse` has a test on the `Fact-check runs:` line (`test/scripts/build-loop-check.bats:1751`), and no test greps `Scan:`. The citation is two lines off, though. `rubric.md:118` is `## ↩️ Considered Overrides`, and the `Scan:` line is `:120` (`Scan: pre-filter, 41 of 1052 rows`). Both are within Step 3.5's ±20-line window. The precise citation is `rubric.md:120`.

**Evidence:** `skills/code-review/references/rubric.md:118-120`, `test/scripts/build-loop-check.bats:1751`

---

## Claim 10: C14 row: "On a range of about 1,500 commits the output (484 KB) is larger than the log (469 KB), `scripts/override-log-prefilter.py:211`"

**Location:** `docs/reviews/override-log.md:1145`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sizes and the commit count of the range the performance review used; does not affect the Won't-Fix.
**Legibility-target:** for-author

Command: `python3 scripts/override-log-prefilter.py --range 3a725bde~1500..3a725bde --log <ec055635 log> --branch feat/override-log-prefilter`, exit 0, 18:48Z. It printed `1048 of 1052 rows (log 469397 bytes, rows below 483938 bytes); ... 5818 changed paths, 4845 commits`. The sizes match. The range is 1,500 *first-parent* commits deep, but `git rev-list --count 3a725bde~1500..3a725bde` is 4845, so "about 1,500 commits" understates it about threefold. Precise form: "a range 1,500 first-parent commits deep (4,845 commits)". `:211` is the `out = [...]` line.

**Evidence:** `scripts/override-log-prefilter.py:211`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/m/big.out`; `docs/reviews/performance-review-2026-12-14-override-log-prefilter-final.md:20`

---

## Claim 11a: C15 row (mechanism): "`names_any` scans every changed path for each row token ..., `scripts/override-log-prefilter.py:117`"

**Location:** `docs/reviews/override-log.md:1146`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the unindexed loop; does not cover the timing (11b).
**Legibility-target:** for-orchestrator-synthesis

`any(... for b in (...tokens) if b for p in paths)` (`:119-120`) is a nested scan, called for `paths` and `mentions` on every row (`:154`, `:158`).

**Evidence:** `scripts/override-log-prefilter.py:117-120`, `scripts/override-log-prefilter.py:154-158`

---

## Claim 11b: C15 row (figure): "35.7 s at 5,818 changed paths"

**Location:** `docs/reviews/override-log.md:1146`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers one re-run on this host; does not establish the original host's timing.
**Legibility-target:** for-orchestrator-synthesis

The same range (5,818 paths) took 13.2 s wall here (date-stamp difference, exit 0, 18:48Z). The 35.7 s figure is one host's record, and its raw run is not committed. The Won't-Fix reason (a timeout prints no summary, so Step 3.5 reads in full) does not depend on the figure.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/m/big.out`

---

## Claim 12: C16 row: "Rubric A10's timings and commit 3a725bde's (45 s for 520 idents) could not be reproduced: a replicate measured 12.4 s"

**Location:** `docs/reviews/override-log.md:1147`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the attributions; does not attempt the timing again.
**Legibility-target:** for-orchestrator-synthesis

Rubric A10 (`code-review-rubric-2026-12-14-feat-override-log-prefilter.md:42`) says "520 idents took 45 s". 3a725bde's body says "a large diff took 45 s to minutes"; the "520 idents" figure is A10's alone, so the parenthetical describes A10. The 12.4 s is in `code-fact-check-report-2026-12-14-override-log-prefilter-final2-r2.md:186`.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:42`, `docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-final2-r2.md:186`

---

## Claim 13: "Default branch at ec055635; the log is 469,397 bytes, 1,052 rows, read whole at `skills/code-review/SKILL.md:173`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:3`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figures at ec055635; does not describe the log at HEAD (1,068 rows, 475,915 bytes after the main merge and the 12 new rows).
**Legibility-target:** for-orchestrator-synthesis

`git show ec055635:docs/reviews/override-log.md | wc -c` gave 469397. `read_rows` gave 1052 rows. `git show ec055635:skills/code-review/SKILL.md | sed -n 173p` begins "Read `docs/reviews/override-log.md` in full **before** rendering any findings".

**Evidence:** `skills/code-review/SKILL.md:173` (at ec055635); command outputs inline

---

## Claim 14: "`docs/roadmap.md` (search "token") holds this item itself (line 54 ...) and eight token-saving Ideas filed 2026-12-09 (lines 142-149; the roadmap's intro line says seven)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the roadmap at ec055635, the doc's stated anchor; does not hold for the line numbers at HEAD, where the main merge moved them to 53 and 151-158 (intro at 149).
**Legibility-target:** for-orchestrator-synthesis

At ec055635: `54:- **Agent: pre-filter the override log instead of reading it whole**`, eight `(owner, 2026-12-09, token brainstorm)` items at 142-149, and `140:Seven token-saving Ideas`.

**Evidence:** `docs/roadmap.md:54`, `docs/roadmap.md:140-149` (at ec055635)

---

## Claim 15: "The log: 1,052 dated rows ..., one table with no blank lines; not strictly reverse-chronological (2026-11-26 rows at the top, 2026-12-09 at the bottom). 16 rows have more than six cells ... (11 escaped, 5 bare) ... Three rows hold no path-like token at all; 405 more name no path outside their PR ref"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:21`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every count on the ec055635 log using the script's own regexes; does not cover the log at HEAD.
**Legibility-target:** for-orchestrator-synthesis

Harness output: `rows 1052`, `nopath 3 prref_only 405`, `wide 16 escaped 11 bare 5`, first row date 2026-11-26, last 2026-12-09. After the header at line 78, the only blank line is the file's trailing line (1131 of 1132).

**Evidence:** command outputs inline (harness over `scripts/override-log-prefilter.py:123-146`)

---

## Claim 16: "Step 3.5's append text is unchanged (`test/skills/code-review-assurance-contract.bats:235` still passes)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test at :231-239 and its suite passing; does not establish other contract tests.
**Legibility-target:** for-orchestrator-synthesis

`:235` is inside the test "Accepted-immutable is a valid override verdict and is marked machine-written" and greps `read-only with respect to the log\*\* during the run, with one exception.*Accepted-immutable`. `bats test/skills/code-review-assurance-contract.bats` exited 0 with 0 `not ok`, 18:48:46Z.

**Evidence:** `test/skills/code-review-assurance-contract.bats:231-239`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/code-review-assurance-contract.bats.out`

---

## Claim 17: Recall tallies: "16 of the 31 citations ... September or October", "8 of 31 citations were reached only by the other rules", "30 of 31 cited rows", "median 33.5%, mean 31.2%, range 11.3% to 51.9%", "Fourteen December 2026 rubrics"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:43-46`, `:78`, `:82-84`
**Type:** Reference / Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the internal consistency of the tallies; does not establish them, because the cases list was not committed (C6, Deferred).
**Legibility-target:** for-orchestrator-synthesis

Re-deriving these needs the 14 merge/rubric pairs and the 31 citations, which the doc says were not kept (`:88`). The 11.3% minimum equals the 7cbad4ec row of the measurement table (Claim 20). The numbers agree across `:43`, `:46`, `:84` and `:108`.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:43-46`, `docs/working/research-2026-12-14-override-log-prefilter.md:78-88`

---

## Claim 18: "Plain lowercase words are dropped: `land`, `check` and `names` are function names here too, and each matched 36 to 116 rows"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:56`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the whole-word row counts on the ec055635 log using the `ident` rule's `[\w-]+` tokens; does not check where these functions are defined.
**Legibility-target:** for-orchestrator-synthesis

Counts: `land 36`, `check 89`, `names 116`. `distinctive()` rejects all three (`:109-110`: no `_`, `-`, digit or inner capital).

**Evidence:** `scripts/override-log-prefilter.py:105-110`; command output inline

---

## Claim 19: "A row whose only path-like token is its PR ref (405 rows, 158 KB) ... They are reached by `branch`, `commit`, `ident` or `mention`" (`:58`); "unless another rule ties it to the diff (the branch under review, a commit in the range, a changed name, or a path a changed line names)" (`:108`)

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:58`, `docs/working/research-2026-12-14-override-log-prefilter.md:108`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 405/158 KB figures and which rules can reach these rows on the ec055635 log; does not change the open question's pick (the omission widens reach, it never narrows it).
**Legibility-target:** for-author

405 rows and 157,830 bytes are both right. The list of rules is one short, though: `subsystem` also reaches PR-ref-only rows. Its test is `"/" in t.rstrip("/") and os.path.dirname(t) in dirs` (`scripts/override-log-prefilter.py:156`), and a PR ref such as `docs/relax-referenced-prose-stops` has dirname `docs`. `docs` is in `dirs` whenever a file directly under `docs/` changes (e.g. `docs/roadmap.md`), because `RECORD_DIRS` does not exclude it. My harness found that PR ref on 3 log rows. No PR-ref-only token is reachable by `path` against the ec055635 tree. The script header (`:22-23`, "reached by the other rules") is exact. The doc's two lists should add `subsystem`.

**Evidence:** `scripts/override-log-prefilter.py:39`, `scripts/override-log-prefilter.py:156`, `scripts/override-log-prefilter.py:204`; harness output inline (`subsystem-reachable: ['docs/relax-referenced-prose-stops']`)

---

## Claim 20: Measurement table: 29eb7c4b 19 paths 184 rows 96,032 B 20.5%; 7cbad4ec 17 / 108 / 52,866 / 11.3%; 7c60c192 66 / 262 / 133,965 / 28.5%; this branch at 7f10210e 5 / 326 / 162,531 / 34.6%

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:73-76`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four rows with the HEAD script and the ec055635 log; does not cover the 14-review median (Claim 17).
**Legibility-target:** for-orchestrator-synthesis

All four reproduced byte for byte. One example: `184 of 1052 rows (log 469397 bytes, rows below 96032 bytes); range 29eb7c4b^1...29eb7c4b^2, 19 changed paths`. For 7f10210e: `326 of 1052 rows (... rows below 162531 bytes); range ec055635...7f10210e, 5 changed paths`. Each share is the bytes over 469,397.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/measure.txt`

---

## Claim 21: "At about 117k tokens ... a run reads about 39k at the median, saving about 78k"; "the c62c12bc diff, 11 paths including `scripts/build-loop.sh` and `scripts/dev-cycle.sh`: 259 rows tagged `path`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:78`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic from 33.5% and the c62c12bc counts with the log as that branch left it; does not establish the token count of the log (117k is about 4 bytes per token).
**Legibility-target:** for-orchestrator-synthesis

117 × 0.335 = 39.2 and 117 − 39 = 78. Run on `c62c12bc^1...c62c12bc^2` with `git show c62c12bc^2:docs/reviews/override-log.md`: `457 of 1005 rows ...; 11 changed paths`. 259 printed rows carry a `path` tag. Both scripts are in the changed list.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/m/c62.out`

---

## Claim 22: "1 not printed: `feat/run-tests-jobs` 2026-09-30 (install.sh's `/proc` scan), which the 2026-12-08 test-run-resume rubric listed and marked "Not applicable""

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric citation; does not re-run the script on that merge to confirm it was not printed.
**Legibility-target:** for-orchestrator-synthesis

`code-review-rubric-2026-12-08-feat-test-run-resume.md:96`: "| `feat/run-tests-jobs` / 2026-09-30 | install.sh `/proc` scan under `--jobs` | 🟡 → Acknowledged | measured | Not applicable. |".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:96`

---

## Claim 23: "its row (`override-log.md:1122`, PR ref `feat/first-open-host-tool`, "rubric C15"), which the script prints on 29eb7c4b by `path` and `mention`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:86`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers line 1122 and its tags with the log at 29eb7c4b^2 and at ec055635; does not cover the original keyword search.
**Legibility-target:** for-orchestrator-synthesis

Line 1122 is the same `feat/first-open-host-tool` row at ec055635, main, HEAD and 29eb7c4b^2, and it contains "rubric C15". Both runs printed `L1122 path,mention | 2026-12-09 | \`feat/...`.

**Evidence:** `docs/reviews/override-log.md:1122`; command output inline

---

## Claim 24: "Failure-pattern grep: FP-039, FP-070, FP-120" / "Failure-pattern skip: the fix commits repeat known patterns ..."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:92-93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the three IDs exist with the symptoms the doc gives them, and that no failure pattern is added; does not judge whether a new pattern was warranted.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:181` `FP-039 ... symptom:missing-helper-swallowed-tempts-hallucinated-fallback`. `:212` `FP-070 ... symptom:gate-failed-open-missing-sentinel-recorded-skip`. `:262` `FP-120 ... symptom:empty-observation-judged-ok-dead-proxy-passes-preflight`. `docs/failure-patterns.md` is not in the branch diff, which matches "skip".

**Evidence:** `docs/failure-patterns.md:181`, `docs/failure-patterns.md:212`, `docs/failure-patterns.md:262`

---

## Claim 25: "over the last 40 merges the output median is 25.6% of the log ... Dropping that `mention` input alone would bring the median to 6.7% (the performance review's counterfactual; its filter is not committed)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:94`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Same re-derivation as Claim 3 (25.7% / 7.0% with the HEAD script); does not reproduce the pass-2 script's exact decimals.
**Legibility-target:** for-orchestrator-synthesis

The figures are attributed correctly (`performance-review-...-pass2.md:17`, `:101`) and reproduce within 0.3 points.

**Evidence:** `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:17`, `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:101`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/measure.txt`

---

## Claim 26: "The installed skill reaches the script at `~/.claude/scripts/` (a link to the root-owned `/opt/claude-workflows/scripts`), so the saving starts only once an image built after this merge is installed; until then the missing file exits non-zero and Step 3.5 reads the log in full"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:95`
**Type:** Architectural / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container's link, the image copy path and the missing-file exit; does not establish when an image is built.
**Legibility-target:** for-orchestrator-synthesis

`ls -la ~/.claude/scripts` shows `-> /opt/claude-workflows/scripts`. That directory is `root 555`, and `override-log-prefilter.py` is absent there. `devcontainer-config/Dockerfile:508` has `COPY claude-home/ /opt/claude-workflows/`. `install.sh:146` stages `scripts` (`CLAUDE_HOME_SRC=(... hooks scripts)`), and `link-claude-home.sh:50` links it (`ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)`). `python3 <missing path>/override-log-prefilter.py --range main...HEAD` exited 2 with "can't open file" on stderr and nothing on stdout.

**Evidence:** `devcontainer-config/Dockerfile:508`, `devcontainer-config/install.sh:146`, `devcontainer-config/link-claude-home.sh:50`; command outputs inline

---

## Claim 27: "`git diff A...B` and `git rev-list A...B` differ: rev-list needs `--right-only`, or it lists the base side's commits too"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's symmetric-difference semantics and the script's use; does not cover ranges with several merge bases.
**Legibility-target:** for-orchestrator-synthesis

`side = ["--right-only"] if "..." in args.rng else []` (`scripts/override-log-prefilter.py:198`). In the golden test, `main...HEAD` reports `1 commits` (bats `:81`). In temp repo p3 (a merge of main into the branch), `main...HEAD` and `main..HEAD` both reported 5 commits.

**Evidence:** `scripts/override-log-prefilter.py:197-199`, `test/scripts/override-log-prefilter.bats:81`

---

## Claim 28: "The default `git diff` hunk header names a function only when the hunk starts below its definition line; a definition inside the context lines is seen only if that line changed"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:102`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's default funcname rule and the parser's skipping of context lines; does not cover diff drivers (C12).
**Legibility-target:** for-orchestrator-synthesis

Context lines fall to `else: continue` (`:97-98`), so only `@@` text and `+`/`-` lines feed `NAME_RES`. The golden fixture's `do_thing` reaches `ident` only through the hunk header (bats `:30-31`, row L14 `ident`), and the suite passes.

**Evidence:** `scripts/override-log-prefilter.py:90-101`, `test/scripts/override-log-prefilter.bats:30-31`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/bats.txt`

---

## Claim 29: "Each row printed is verbatim after `L<line> <rules> `"

**Location:** `scripts/override-log-prefilter.py:9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers logs whose rows hold no Unicode line separator; does not hold exactly for a row that *ends* in `\f`, `\x1c`-`\x1e`, `\x85`, U+2028/U+2029, `\v` or a lone `\r`. `read_rows` splits on those (`fh.read().splitlines()`, `:126`), so the trailing separator is not printed and every later `L<n>` is one higher than its `\n` line number (probe p2: `trailFF`/`trailLS` printed `L9` for the row on line 8). No row is dropped, and the live log holds none of these characters (all counts 0, 1147 `\n` lines = 1147 splitlines).
**Legibility-target:** for-orchestrator-synthesis

`out = [f"L{n} {','.join(tags)} {row}" ...]` (`:211`) prints the row as read. A separator *inside* a row splits it, and the tail fails `ROW_RE`, so the script exits 2. Probe p2: `midFF`, `midLS` and `crmid` all gave "log.md:8 is not a dated table row; read the log in full". CRLF line ends are read correctly.

**Evidence:** `scripts/override-log-prefilter.py:123-146`, `scripts/override-log-prefilter.py:211`; probe outputs inline (temp repo `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/p2`)

---

## Claim 30: "path names a changed file (a rename as both names), a trailing part of its path or a directory holding it" / "subsystem names a file in a changed file's directory ..., other than directly in docs/working/, its briefs/ or docs/reviews/"

**Location:** `scripts/override-log-prefilter.py:10-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `names_any` against `paths` and the `dirs` set; does not cover `subsystem` being suppressed when `path` already fired (`elif`, `:156`), which does not change whether a row prints.
**Legibility-target:** for-orchestrator-synthesis

`paths` comes from `--name-only --no-renames` (`:192-193`), so a rename lists both names (bats case 4: 3 changed paths, L13 `path`). `dirs = {os.path.dirname(p) for p in paths} - RECORD_DIRS - {""}` (`:204`) with `RECORD_DIRS = {"docs/working", "docs/working/briefs", "docs/reviews"}` (`:39`). The golden test keeps L11/L12 (`path`) and L13 (`subsystem`) and drops L20 (`docs/working/other.md`).

**Evidence:** `scripts/override-log-prefilter.py:39`, `scripts/override-log-prefilter.py:154-157`, `scripts/override-log-prefilter.py:192-204`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/bats.txt`

---

## Claim 31: "mention names a path a changed line names, outside docs/reviews/"

**Location:** `scripts/override-log-prefilter.py:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `+`/`-` lines of files outside `docs/reviews/`; does not cover hunk-header text, which does not feed `mention` (consistent with "changed line").
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:93-96
        elif line[:1] in ("+", "-"):
            text = line[1:]
            if not review_record:
                mentions |= clean_paths(PATH_RE.findall(text))
```
(excerpt ends :96; enclosing diff_facts() continues to :102 — read)

The golden test keeps L15 (`hooks/guard.py` from a `docs/working/` line) and drops L21 (`far/away.sh`, named only in `docs/reviews/rubric.md`).

**Evidence:** `scripts/override-log-prefilter.py:84-102`, `scripts/override-log-prefilter.py:158`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/bats.txt`

---

## Claim 32: "ident names a name that passes distinctive() below, from a code file: defined or a snake/SCREAMING_CASE word on a changed line, or in a hunk header (git's funcname line, or a diff driver's; not always the enclosing function)"

**Location:** `scripts/override-log-prefilter.py:15-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `NAME_RES` applied to `+`/`-` and `@@` text of files whose `---`/`+++` name does not end in a `PROSE_EXT`; does not define "code file" beyond that (e.g. `.rst` or `.csv` count as code).
**Legibility-target:** for-orchestrator-synthesis

`if not prose: idents.update(n for rx in NAME_RES for n in rx.findall(text) if distinctive(n))` (`:99-101`). Golden: L14 `do_thing` comes from the hunk header, and L22 `check` is dropped. Probe p1: all 12 SCREAMING_CASE words on changed `.sh` lines were tagged `ident`.

**Evidence:** `scripts/override-log-prefilter.py:48-55`, `scripts/override-log-prefilter.py:99-110`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/p1-out.txt`

---

## Claim 33: "branch has the branch under review as its PR ref" / "commit names a commit in the range"

**Location:** `scripts/override-log-prefilter.py:19-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers cell-2 equality and SHA-prefix matching of 7-40 lowercase hex; does not cover uppercase or shorter SHAs in a row.
**Legibility-target:** for-orchestrator-synthesis

`cells[2].strip().strip("`") == branch` (`:162`) and `any(c.startswith(sha) for sha in SHA_RE.findall(row) for c in commits)` (`:164`). Golden L16 is `branch` and L17 is `commit`. Bats case 2 (`--branch other`) drops L16 and keeps L17.

**Evidence:** `scripts/override-log-prefilter.py:46`, `scripts/override-log-prefilter.py:162-165`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/bats.txt`

---

## Claim 34: "nopath holds no path-like token. A row whose only path is its PR ref (405 of 1052 on 2026-12-14) is reached by the other rules or not at all"

**Location:** `scripts/override-log-prefilter.py:21-23`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rule and the 405 count on the ec055635 log; does not cover the recall claim ("the research doc's recall check covers that gap", Claim 17).
**Legibility-target:** for-orchestrator-synthesis

`if not tokens: tags.append("nopath")` (`:166-167`). The count is 405 (Claim 15). Golden L18 `nopath` is kept, and bats case 3 prints only L18.

**Evidence:** `scripts/override-log-prefilter.py:152`, `scripts/override-log-prefilter.py:166-167`

---

## Claim 35: "Exit 0: a `#` summary line (and `# no row reaches...` if none), the table header, the rows; --help also exits 0"

**Location:** `scripts/override-log-prefilter.py:24-25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output order and `--help`; does not cover a stdout write failure (BrokenPipe would be a crash).
**Legibility-target:** for-orchestrator-synthesis

`:213-219` print the summary, then `# no row reaches this diff by any rule` if `not out`, then `body` (the header pair and the rows). `if exc.code == 0: return 0` (`:180-181`). `python3 scripts/override-log-prefilter.py --help` exited 0 (18:46Z). The p4 `HEAD~1..HEAD` run showed the empty-output layout.

**Evidence:** `scripts/override-log-prefilter.py:177-183`, `scripts/override-log-prefilter.py:209-220`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/help.txt`

---

## Claim 36: "Exit 2 (bad arguments or range, git failed, an empty diff, an unreadable log, a table line above the header, an undated table line): a stderr line names the gap; ... as on exit 1 (a crash). Unread input is never "no rows" (FP-070, FP-120)."

**Location:** `scripts/override-log-prefilter.py:25-28`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `PrefilterError` raise, the crash path, and the diff and log shapes probed (Claims 29, 38); does not cover git output shapes beyond those, and "unreadable log" also includes the missing `## Entries` heading and the missing `| Date |` header, which the header folds in.
**Legibility-target:** for-orchestrator-synthesis

The raises are at `:67`, `:70`, `:128`, `:130`, `:138`, `:141`, `:145`, `:186` and `:203`, all caught at `:206-208` and returned as 2. Bats cases 5 and 6 exercise every refusal with empty stdout. Crash probe: `read_rows` monkeypatched to raise `RuntimeError` exited 1 (`crash.out`). I found no shape that loses input with exit 0: control and separator characters inside changed lines, invalid UTF-8, NUL, quoted names, names with spaces, CRLF, a missing newline at EOF, a merge commit inside the range, a gitlink change, and the configs `diff.noprefix`, `diff.mnemonicPrefix`, `diff.suppressBlankEmpty`, `diff.submodule=log|diff`, `diff.relative`, `core.quotePath`, a textconv driver and a `-diff` attribute.

**Evidence:** `scripts/override-log-prefilter.py:62-71`, `scripts/override-log-prefilter.py:123-146`, `scripts/override-log-prefilter.py:184-208`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/crash.out`, `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/bats.txt`, `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/p1-out.txt`

---

## Claim 37: "# Bytes: text mode would turn a stray \r inside a line into a newline."

**Location:** `scripts/override-log-prefilter.py:64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stdout path; does not apply to the stderr decode at `:69`, which is used only for the message.
**Legibility-target:** for-orchestrator-synthesis

`text=True` uses universal newlines, which turns `\r` into `\n`. Mutation `textmode` (`text=True`, no `.decode`) failed bats tests 1 and 2 (`mut/textmode.out`). The fixture line `++ The\f design reads\r \`hooks/guard.py\`` then loses L15.

**Evidence:** `scripts/override-log-prefilter.py:62-71`, `test/scripts/override-log-prefilter.bats:33-34`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/mut/textmode.out`

---

## Claim 38: "for line in diff_text.split("\n"):  # not splitlines(): \f or \r inside a line" (R6's fix)

**Location:** `scripts/override-log-prefilter.py:80`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `split("\n")` against every `str.splitlines()` separator plus invalid UTF-8 and NUL in a changed line; does not cover combined (`diff --cc`) output, which a two-endpoint range never produces (probe p3: a merge in the range gave 0 `diff --cc` headers).
**Legibility-target:** for-orchestrator-synthesis

Mutation `splitlines` failed bats tests 1 and 2. Probe p1 used one changed `.sh` line per shape: `\f`, `\x1c`, NEL (`\xc2\x85`), U+2028, lone `\r`, `\xff`, `\v` and NUL, plus files with a space, a `"` in the name, CRLF and no EOL. It printed `24 of 24 rows`. Every `mention` row and every SCREAMING_CASE `ident` was tagged (`12 ident,nopath`, `12 mention,ident`), unchanged under mnemonicPrefix, suppressBlankEmpty and submodule=log. `decode(errors="replace")` (`:71`) maps bad bytes to U+FFFD in place and never removes a `\n`.

**Evidence:** `scripts/override-log-prefilter.py:71`, `scripts/override-log-prefilter.py:80`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/mut/splitlines.out`, `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/p1-out.txt`

---

## Claim 39: diff_facts docstring: "Changed paths come from --name-only, which also lists binary, mode-only and quoted names."

**Location:** `scripts/override-log-prefilter.py:75-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers binary and quote-worthy names (executed) and mode-only changes (git semantics, static); with `-z`, the names are listed unquoted.
**Legibility-target:** for-orchestrator-synthesis

Bats case 4 counts `blob.bin` among 3 changed paths. Probe p1 counted 6 changed paths, including `src/my file.sh` and `src/we"ird.sh`.

**Evidence:** `scripts/override-log-prefilter.py:192-193`, `test/scripts/override-log-prefilter.bats:119-127`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/p1-out.txt`

---

## Claim 40: "# file header, not "-- x"" and "# git quotes unusual names"

**Location:** `scripts/override-log-prefilter.py:84-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers header parsing only before a file's first hunk, and quote stripping; does not cover headers whose name keeps an escape (e.g. `\"`), which still end in the true extension.
**Legibility-target:** for-orchestrator-synthesis

Mutation `headers_anywhere` (drop `not in_hunk and`) failed bats tests 1 and 2. Probe p1's quoted `we"ird.sh` and space-named file were read as code (`QUOTE_IDENT_TEN`, `SPACE_IDENT_NINE` tagged).

**Evidence:** `scripts/override-log-prefilter.py:84-89`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/mut/headers_anywhere.out`

---

## Claim 41: distinctive() docstring: "a name needs 4+ characters, one of _, -, a digit or an inner capital, and to be outside COMMON_IDENTS"

**Location:** `scripts/override-log-prefilter.py:106-108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the predicate; does not cover the regexes that feed it.
**Legibility-target:** for-orchestrator-synthesis

`return (len(name) >= 4 and name not in COMMON_IDENTS and bool(re.search(r"[_\-0-9]|.[A-Z]", name)))` (`:109-110`). `.[A-Z]` requires a capital after the first character.

**Evidence:** `scripts/override-log-prefilter.py:54`, `scripts/override-log-prefilter.py:105-110`

---

## Claim 42: names_any docstring: "A token is one of paths, a trailing part of one, or a directory of one."

**Location:** `scripts/override-log-prefilter.py:118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same code as Claim 6; does not cover token cleaning (`clean_paths`).
**Legibility-target:** for-orchestrator-synthesis

The three disjuncts are `p == b`, `p.endswith("/" + b)` and `p.startswith(b + "/")` (`:119`).

**Evidence:** `scripts/override-log-prefilter.py:117-120`

---

## Claim 43: "# --no-renames: a renamed file is its old and its new path."

**Location:** `scripts/override-log-prefilter.py:191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `--name-only` list; does not apply to the content diff, which uses `-M`.
**Legibility-target:** for-orchestrator-synthesis

Bats case 4 (`git mv scripts/other.sh scripts/moved.sh` plus `blob.bin`) reports `3 changed paths` and `L13 path` (the old name). The test passes.

**Evidence:** `scripts/override-log-prefilter.py:191-193`, `test/scripts/override-log-prefilter.bats:119-127`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/bats.txt`

---

## Claim 44: "# Diff config is input: fixed prefixes, no textconv, all text; -M: a move is no edit."

**Location:** `scripts/override-log-prefilter.py:194`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four flags against the configs probed; does not cover `diff.<driver>.xfuncname` (C12).
**Legibility-target:** for-orchestrator-synthesis

Mutation `noprefix` (drop `--src-prefix/--dst-prefix`) and mutation `notext` (drop `--text`) each failed golden test 1. Probe p4 used `diff.up.textconv='tr a-z A-Z <'` on `*.sh` and still found lowercase `p/conv_ref.py` (`L8 mention,ident`). The same probe renamed `s/a.sh` to `s/b.sh` with its content naming `p/moved_ref.py`, and that row was not tagged.

**Evidence:** `scripts/override-log-prefilter.py:195-196`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/mut/noprefix.out`, `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/mut/notext.out`

---

## Claim 45: "# A...B lists both sides' commits unless asked for the right side only."

**Location:** `scripts/override-log-prefilter.py:197`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 27.
**Legibility-target:** for-orchestrator-synthesis

See Claim 27: `--right-only` is added only for `...`, and the golden test reports `1 commits`.

**Evidence:** `scripts/override-log-prefilter.py:197-199`

---

## Claim 46: "Scan `docs/reviews/override-log.md` during Step 3.5 of "Before You Begin" (through its pre-filter script)"

**Location:** `skills/code-review/SKILL.md:73`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that Step 3.5 scans through the script by default; does not repeat Step 3.5's full-read fallback, which this line delegates to Step 3.5 (the reminder bullet at :1348-1350 does name it).
**Legibility-target:** for-orchestrator-synthesis

Step 3.5 (`:173`) calls the installed script and names the full-read cases.

**Evidence:** `skills/code-review/SKILL.md:73`, `skills/code-review/SKILL.md:173`

---

## Claim 47: Step 3.5: "It prints a `#` summary line, the table header, and each row its mechanical rules tie to the diff (...), verbatim after `L<line> <rules>`, below its summary line (and a `# no row reaches this diff by any rule` line when none does); the script's header lists the rules and the rows they cannot reach ... It never writes the log."

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers output order, the rule summary and read-only behaviour; "a path or a name on a changed line or hunk header" is loose (paths come only from changed lines, names from both), and the rule summary omits nothing that prints.
**Legibility-target:** for-orchestrator-synthesis

Output order: Claim 35. The script opens the log only with `open(log_path, encoding="utf-8")` (read mode, `:125`). The golden test asserts that `git hash-object` of the log is unchanged.

**Evidence:** `scripts/override-log-prefilter.py:125`, `scripts/override-log-prefilter.py:213-219`, `test/scripts/override-log-prefilter.bats:72-78`

---

## Claim 48: Step 3.5: "get the candidates from the installed copy, `python3 ~/.claude/scripts/override-log-prefilter.py --range <scope> --branch <branch under review>` (run from the repository root; never the reviewed branch's own `scripts/` copy, which that branch could change)"

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the install chain (repo `scripts/` → image `claude-home/` → `/opt/claude-workflows/scripts`, root-owned 0555 → `~/.claude/scripts` link) and the flags; does not establish that the current image already ships the script (it does not yet; Claim 26).
**Legibility-target:** for-orchestrator-synthesis

See Claim 26. Both flags exist (`:174`, `:176`). The script takes the repo from `git rev-parse --show-toplevel` in its cwd (`:187`), so "run from the repository root" works from any subdirectory of the checkout.

**Evidence:** `devcontainer-config/Dockerfile:508-528`, `devcontainer-config/install.sh:146`, `devcontainer-config/link-claude-home.sh:50`, `scripts/override-log-prefilter.py:174-187`

---

## Claim 49: Step 3.5: "with Step 1's scope as a git range (`main...HEAD` by default, `<sha>..HEAD` on a loop pass, or the `--range` value)" / "when the scope is not a git range (`--files`, `--staged`, `--pr`)"

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Step 1's scope forms and the loop-pass rule; does not cover `--full`.
**Legibility-target:** for-orchestrator-synthesis

`:100` `git diff main...HEAD`. `:104-107` list `--files`, `--pr`, `--range abc123..def456` and `--staged`. `:118-121`: "the scope is `<sha>..HEAD`". `workflows/pr-prep.md:237` runs `/code-review --loop-pass --range <sha>..HEAD`.

**Evidence:** `skills/code-review/SKILL.md:100-107`, `skills/code-review/SKILL.md:118-121`, `workflows/pr-prep.md:237`

---

## Claim 50: Step 3.5: read in full "when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary (do not pipe it or drop its stderr ...; a missing installed copy fails the same way)"

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's and python3's exit behaviour; does not establish that the orchestrating model applies the check.
**Legibility-target:** for-orchestrator-synthesis

Every refusal exits 2 with empty stdout (bats `refuses()`, `:129-137`). A missing file exits 2 (Claim 26). A crash exits 1 (Claim 36). On success the first line always starts `# override-log-prefilter:` (`:213`).

**Evidence:** `scripts/override-log-prefilter.py:206-216`, `test/scripts/override-log-prefilter.bats:129-137`

---

## Claim 51: Important Reminders: "Step 3.5 reads `docs/reviews/override-log.md` before any findings are rendered (the rows its pre-filter prints, or the whole file where Step 3.5 says to read it in full)"

**Location:** `skills/code-review/SKILL.md:1348-1350`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Step 3.5; does not cover the bullet's unchanged "must be read on every run" heading beyond that.
**Legibility-target:** for-orchestrator-synthesis

This matches Step 3.5's "Read the log's candidate rows **before** rendering any findings" and its full-read cases (`:173`).

**Evidence:** `skills/code-review/SKILL.md:173`, `skills/code-review/SKILL.md:1348-1350`

---

## Claim 52: "The `Scan:` line stays either way and has exactly two forms: `Scan: pre-filter, <N> of <M> rows` from its summary line, or `Scan: full read (<its stderr line, or the scope>)` (SKILL.md Step 3.5)."

**Location:** `skills/code-review/references/rubric.md:131-132`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Step 3.5 and with the template example at `:120`; does not establish enforcement (no test reads `Scan:`; C13, Deferred).
**Legibility-target:** for-orchestrator-synthesis

Step 3.5 gives the same two forms. The summary line supplies `<N> of <M> rows` (`scripts/override-log-prefilter.py:213`).

**Evidence:** `skills/code-review/references/rubric.md:120`, `skills/code-review/references/rubric.md:131-132`, `skills/code-review/SKILL.md:173`

---

## Claim 53: Fixture `Scan: pre-filter, 41 of 1052 rows` stays compatible with the tests that read the rubric fixture

**Location:** `test/skills/code-review/rubric-current-format.md:48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the suites that read the fixture or the section; does not establish a `Scan:` contract (none exists).
**Legibility-target:** for-orchestrator-synthesis

`bats test/skills/code-review-format-contract.bats` (reads the fixture, `:18`), `code-review-format.bats`, and `bats -f "rubric_parse reads the Fact-check runs line" test/scripts/build-loop-check.bats` (reads the fixture, `:1751-1752`) all exited 0 with 0 `not ok`, 18:48-18:50Z.

**Evidence:** `test/skills/code-review-format-contract.bats:18`, `test/scripts/build-loop-check.bats:1751-1752`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/code-review-format-contract.bats.out`, `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/blc.out`

---

## Claim 54: Bats header ("the golden case pins each rule's kept and dropped rows; the refusals exit 2. Nothing networked runs.") and the six case names

**Location:** `test/scripts/override-log-prefilter.bats:4-5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each case's name against its assertions; does not cover `--help` or the crash path, which have no case.
**Legibility-target:** for-orchestrator-synthesis

The golden test keeps L11-L18 (one per rule) and drops L19-L22: unrelated, record dir, review-dir mention, plain word. Cases 5 and 6 assert exit 2. The only subprocesses are git and python3. Each case name matches its body: two-dot range (`:100`), lone row L18 (`:109`), rename plus binary (`:119`), the refusal lists (`:139`, `:149`). `bats test/scripts/override-log-prefilter.bats`: `1..6`, all ok, exit 0.

**Evidence:** `test/scripts/override-log-prefilter.bats:4-5`, `test/scripts/override-log-prefilter.bats:70-163`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/bats.txt`

---

## Claim 55: Fixture comments: "do_thing's body changes below its own line, so only the hunk header names it; check() is new, a plain word the ident rule must not use" (:30-31), "A changed line starting "++ " is content, not a file header; \f and \r do not end it" (:33), "Checkout diff config (noprefix, a -diff attribute) must not change what is read" (:73), "Each refusal exits 2 with nothing on stdout and a stderr line naming the gap" (:129)

**Location:** `test/scripts/override-log-prefilter.bats:30-33`, `test/scripts/override-log-prefilter.bats:73`, `test/scripts/override-log-prefilter.bats:129`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each comment against a mutation or assertion; does not cover diff configs outside the probed set.
**Legibility-target:** for-orchestrator-synthesis

Each comment's fix, when removed, fails the golden test: `headers_anywhere`, `textmode` and `splitlines` for `:33`; `noprefix` and `notext` for `:73`. `refuses()` asserts `status 2`, `-z "$output"` and the stderr prefix (`:132-136`). The `do_thing` hunk starts at file line 4, below `do_thing() {` at line 2.

**Evidence:** `test/scripts/override-log-prefilter.bats:30-34`, `test/scripts/override-log-prefilter.bats:73-75`, `test/scripts/override-log-prefilter.bats:129-137`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/mut/*.out`

---

## Claim 56: "the `code-review` skill (which reads `docs/reviews/override-log.md` before rendering findings on every run)"

**Location:** `workflows/review-fix-loop.md:223`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Step 3.5 after "in full" was removed; does not cover the loop's own scan of new findings (unchanged).
**Legibility-target:** for-orchestrator-synthesis

Step 3.5 reads candidate rows or the whole log "**before** rendering any findings" (`skills/code-review/SKILL.md:173`).

**Evidence:** `workflows/review-fix-loop.md:223`, `skills/code-review/SKILL.md:173`

---

## Claim 57: Commit aa3530c3: "Size: 402 code lines against main (the workflow sentence adds 2)"

**Location:** `git log -1 aa3530c3` (commit message)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pr-prep's size-gate count against `refs/heads/main` as of 2026-12-15; does not cover main moving after this check.
**Legibility-target:** for-orchestrator-synthesis

pr-prep's formula (`workflows/pr-prep.md:91`) gave `refs/heads/main...aa3530c3`: 402 and `refs/heads/main...77169d2f`: 400. `workflows/review-fix-loop.md` is `1 1` in numstat (2 lines).

**Evidence:** `workflows/pr-prep.md:91`; command output inline

---

## Claim 58: Commit aa3530c3 body: the doc drift fixed (header `ident` points at `distinctive()`, whose docstring names the minimum and COMMON_IDENTS; research doc 31 / 30 of 31, crash exits 1, the 6.7% scope, option [2], scratch inputs; SKILL.md reminder; review-fix-loop "in full"), "twelve override-log rows ... A5, A16 (Accepted-immutable), A11, C6, C8, C13 (Defer), C4, C9, C12, C14, C15, C16 (Won't-Fix)", "No behavior change in the script"

**Location:** `git log -1 aa3530c3` (commit message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed change against the diff; does not cover the brief's scope claim in Notes.
**Legibility-target:** for-orchestrator-synthesis

`git diff 36a87982 aa3530c3 -- scripts/override-log-prefilter.py` touches only header `:15-18` and the `distinctive` docstring `:106-108`. The 12 rows at `override-log.md:1136-1147` carry exactly those IDs and verdicts. The rubric mentions Q-463.

**Evidence:** `scripts/override-log-prefilter.py:15-18`, `scripts/override-log-prefilter.py:106-108`, `docs/reviews/override-log.md:1136-1147`

---

## Claim 59: Commit 36a87982: "git output is now read as bytes and split on \n only; the golden fixture's research line holds \f and \r, and removing either half of the fix fails the golden test ... Size: 400 code lines against main."

**Location:** `git log -1 36a87982` (commit message)
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both mutations and the size at 36a87982 against its base ec055635; does not cover its "Notes" drift list, which aa3530c3 resolved.
**Legibility-target:** for-orchestrator-synthesis

Mutation `textmode` (bytes half removed) failed tests 1-2. Mutation `splitlines` (split half removed) failed tests 1-2. Fixture `:34` holds `\f` and `\r`. The count at `ec055635...36a87982` is 400.

**Evidence:** `test/scripts/override-log-prefilter.bats:34`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/mut/textmode.out`, `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/mut/splitlines.out`

---

## Claim 60: Commit 1ed1641f: "--text ... and headers read only before a file's first hunk ... The golden test pins both ... (each fails without its fix)"; "any table line above the header is refused"; "Step 3.5 passes --branch"; "48 commit-message rows"

**Location:** `git log -1 1ed1641f` (commit message)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two mutations, `:137`, Step 3.5's `--branch`, and the count of 48 rows matching "commit message" among the 405; does not cover "30 of 31" (Claim 17).
**Legibility-target:** for-orchestrator-synthesis

Mutations `notext` and `headers_anywhere` each fail the golden test. `:137` is `elif line.lstrip().startswith("|"):  # any table line, dated or not`. Of the 405 PR-ref-only rows, 48 match `commit message` (case-insensitive).

**Evidence:** `scripts/override-log-prefilter.py:137-138`, `skills/code-review/SKILL.md:173`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/mut/notext.out`, `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/mut/headers_anywhere.out`

---

## Claim 61: Commit 5789b3ff: "--src-prefix=a/ --dst-prefix=b/ and --no-textconv ... The golden test now runs under diff.noprefix=true"; "--help prints the whole header"; a one-revision range is refused

**Location:** `git log -1 5789b3ff` (commit message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these items at HEAD; does not cover the "405 PR-ref-only rows, 259 path rows" corrections beyond Claims 15 and 21.
**Legibility-target:** for-orchestrator-synthesis

Bats `:75-76` sets `GIT_CONFIG_KEY_0=diff.noprefix GIT_CONFIG_VALUE_0=true`. `--help` prints `description=__doc__` raw (`:172-173`; `help.txt`). Bats `:145` refuses `--range HEAD~1`.

**Evidence:** `scripts/override-log-prefilter.py:172-173`, `test/scripts/override-log-prefilter.bats:75-76`, `test/scripts/override-log-prefilter.bats:145`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/help.txt`

---

## Claim 62: Commit 3a725bde: "A [\w-]+ token set per row is the same whole-word match. The content diff uses -M so a moved file's lines are not changed lines (changed paths still list both names). The three measured merges give the same rows and bytes as before."

**Location:** `git log -1 3a725bde` (commit message)
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `-M`, the token set and the three merges' output at HEAD; does not cover "45 s to minutes" (host timing; C16, Won't-Fix).
**Legibility-target:** for-orchestrator-synthesis

The three merges reproduce the research table exactly with the HEAD script (Claim 20). The `-M` probe is in Claim 44. `idents & set(re.findall(r"[\w-]+", row))` is at `:160`.

**Evidence:** `scripts/override-log-prefilter.py:160`, `scripts/override-log-prefilter.py:195`; `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/measure.txt`

---

## Claim 63: Commit 7f10210e: "Same selection on the measured diffs (184 of 1052 rows on 29eb7c4b); ... step 1a count 399."

**Location:** `git log -1 7f10210e` (commit message)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 184 rows (HEAD script) and the count at `ec055635...7f10210e`; does not run the 7f10210e script itself.
**Legibility-target:** for-orchestrator-synthesis

The 29eb7c4b run gives 184 of 1052. pr-prep's formula at `ec055635...7f10210e` gives 399.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/measure.txt`; command output inline

---

## Claim 64: Handoff markers 1ac03417 / d1a1f380: "about 470 KB", "about a quarter to a third of the log on recent merges", "Any failure exits non-zero and the skill falls back to the full read", "the brief's Status line is still "open"", "This marker replaces d1a1f380, an earlier marker whose body had lines over 300 bytes"

**Location:** `git log -1 1ac03417`, `git log -1 d1a1f380` (commit messages)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these facts; does not re-judge the cap decision or the "Each fix has a test that fails without it" claim beyond the five mutations in Claims 37-44.
**Legibility-target:** for-orchestrator-synthesis

The log was 469,397 bytes. The 40-merge median is 25.7% and the 14-review median 33.5%. The brief at 1ac03417 reads `Status: open`. `awk 'length>300'` counts 3 such lines in d1a1f380's body and 0 in 1ac03417's.

**Evidence:** `docs/working/briefs/2026-12-14-override-log-prefilter.md:1` (at 1ac03417); command outputs inline

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 9** (`docs/reviews/override-log.md:1144`): the C13 row cites `rubric.md:118`, which is the `## ↩️ Considered Overrides` heading; the `Scan:` line is `:120`.
- **Claim 10** (`docs/reviews/override-log.md:1145`): the C14 row's "a range of about 1,500 commits" is a range 1,500 first-parent commits deep, holding 4,845 commits.
- **Claim 19** (`docs/working/research-2026-12-14-override-log-prefilter.md:58`, `:108`): the lists of rules that reach PR-ref-only rows leave out `subsystem`. It reaches the 3 rows with PR ref `docs/relax-referenced-prose-stops` whenever a file directly under `docs/` changes. The script header's "the other rules" is exact.

### Unverifiable
- **Claim 11b** (`docs/reviews/override-log.md:1146`): 35.7 s is one host's timing; the same range took 13.2 s here.
- **Claim 17** (`docs/working/research-2026-12-14-override-log-prefilter.md:43-46`, `:78`, `:82-84`): the recall tallies and the 14-review median need the uncommitted cases list (C6, Deferred).

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved at the output path below, structured per the code-fact-check skill, with a `Commit: aa3530c3` line at the top and a Goal-Alignment Note at the end.
- Answered: yes. All 9 claim groups from the brief were checked, and R6's fix was executed against 12 diff shapes, 6 git configs, merges and gitlinks with no exit-0 input loss. All five fix mutations fail the suite.
- Out of scope: the earlier passes' review reports, and the Accepted-immutable messages of b94b69ca and 437f11fe (rows checked, messages not re-litigated).
- Escalate: nothing
- Decisions I made: I treated the log-side `splitlines()` drift (a row *ending* in a Unicode line separator shifts later `L<n>` numbers; a mid-row separator exits 2) as a Scope residue of Claim 29, not a finding, because no row is dropped and the live log has none of these characters. I wrote captured outputs to the session scratchpad because this replicate may write only this report.
