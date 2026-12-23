Commit: 1ed1641f
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-14-override-log-prefilter (branch feat/override-log-prefilter)
**Scope:** `git diff ec0556357c5f899e3a90b0b3120805c1e119889f...1ed1641f`, full branch (review reports under docs/reviews excluded as records; the branch rubric `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md` included), plus the messages of the seven branch commits
**Replication:** k=3 replicate (final pass)
**Checked:** 2026-12-14 (executions 2026-12-15T00:57Z to 01:04Z UTC)
**Total claims checked:** 56
**Summary:** 46 verified, 4 mostly accurate, 2 stale, 2 incorrect, 2 unverifiable

Execution outputs are in the scratch dir `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-override-log-prefilter/fcg1/` (written `F/` below). Every executed command ran with cwd `/workspace/.worktrees/wt-2026-12-14-override-log-prefilter` unless stated, under `timeout`; python 3.11.2 (`re._MAXCACHE` 512). `F/pf-<sha>.py` is `git show <sha>:scripts/override-log-prefilter.py`. Mutation runs copy `test/lib/` and the bats file into `F/mut/<name>/` beside a changed or older script, so `REPO_ROOT` resolves to the copy. Hallucination-pattern log read: no claim matches a logged fabrication pattern (the two Stale and two Incorrect verdicts are count drift, not invented symbols), so nothing is appended. Claim 32's 12 config probes found no exit-0 loss of read input.

---

## Claim 1: "R2 ... new bats case ... fails on 7f10210e and passes after" / "R3 ... Fixed in 5789b3ff ... the golden test runs under `diff.noprefix=true` (fails on 437f11fe)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:19-20`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the binary/rename case at its 437f11fe text against 7f10210e's script, and 5789b3ff's golden case against 437f11fe's script; does not establish diff config beyond the keys probed in Claim 32.
**Legibility-target:** for-orchestrator-synthesis

`bats F/mut/h3/...` (437f11fe bats, 7f10210e script) exit 1, 01:00Z: `not ok 4 binary files and both sides of a rename count as changed paths`; `F/mut/h4` (437f11fe bats and script) passes 6/6. `F/mut/h1` (5789b3ff bats, 437f11fe script): `not ok 1 golden...`; `F/mut/h2` (5789b3ff bats and script) passes 6/6.

**Evidence:** F/mut-h1.txt, F/mut-h2.txt, F/mut-h3.txt, F/mut-h4.txt; `test/scripts/override-log-prefilter.bats:73-77`

---

## Claim 2: "R4 ... the content diff passes `--text`; the golden test runs with `*.sh -diff` ... and fails without `--text`" / "R5 ... headers are read only before a file's first hunk; the golden fixture's research line starts `++ ` and fails without the fix"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:21-22`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers removing each fix alone from HEAD's script against HEAD's bats; does not establish other binary-making attributes than `-diff` and `diff.<driver>.binary` (the latter probed in Claim 32).
**Legibility-target:** for-orchestrator-synthesis

`scripts/override-log-prefilter.py:195`: `diff = git(["diff", "--no-color", "--no-ext-diff", "--no-textconv", "--text", "-M",`; `:84`: `if not in_hunk and line.startswith(("--- ", "+++ ")):  # file header, not "-- x"`. Mutant m1 (sed removes `"--text", `) and m2 (removes `not in_hunk and `), 00:59Z, each exit 1 with `not ok 1 golden...` and summary `7 of 12 rows` instead of 8.

**Evidence:** F/mut-m1.txt, F/mut-m2.txt; `scripts/override-log-prefilter.py:84`, `:195`

---

## Claim 3: "A6 ... 5789b3ff refuses it (exit 2) with a bats case" / "A12 ... a range without `..` is now refused with a bats case" / "A13 ... Any line starting `|` above the header exits 2; the bats case uses ` |2026-1-1|`"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:35`, `:41`, `:42`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal cases at 5789b3ff and HEAD, and that HEAD's A13 case fails on 3a725bde's script; does not establish handling of tables placed before the `## Entries` heading (outside the parsed region, see Claim 32).
**Legibility-target:** for-orchestrator-synthesis

`scripts/override-log-prefilter.py:137-138`: `elif line.lstrip().startswith("|"):  # any table line, dated or not` / `raise PrefilterError(f"{log_path}:{i + 1} is a row above the table header")`. `F/mut/h2` (5789b3ff bats+script) passes test 5 ("...one-revision range...") and test 6 ("...misplaced-row..."). `F/mut/m3` (HEAD bats, 3a725bde script): `not ok 6 refuses: ... misplaced-row ...`.

**Evidence:** F/mut-h2.txt, F/mut-m3.txt, F/bats.txt; `scripts/override-log-prefilter.py:131-146`

---

## Claim 4: "A10 ... past Python's 512-pattern cache, 520 idents took 45 s and an 8,000-ident diff timed out ... One `[\w-]+` token set per row, the same match; a `scripts/` directory move now finishes in seconds"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:39`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cache size, a `git mv scripts scripts-moved` timing old vs new, and the match equivalence (Claim 38); the 520-ident/45 s and 8,000-ident figures are the pass-2 performance review's measurements, quoted, not re-run.
**Legibility-target:** for-orchestrator-synthesis

`python3 -c "import re;print(re._MAXCACHE)"` → `512`. In a `--shared` scratch clone at 1ed1641f with `git mv scripts scripts-moved` committed (76 changed paths, `F/mv/c`, 01:01Z): `F/pf-5789b3ff.py` real 38.5 s, `F/pf-3a725bde.py` 0.166 s, HEAD script 0.169 s, all exit 0. The perf review states `| 520 | 45.4 s |` and `(8,000 idents): killed by timeout 300` (`docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:54`, `:21`).

**Evidence:** F/mv-5789b3ff.txt, F/mv-3a725bde.txt, F/mv-head.txt; `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:21`, `:54`

---

## Claim 5: "A15 | Pass-3 doc fixes: the C15 recall row exists (31 counted, 30 printed) ... | Fixed | Corrected in the script header, SKILL.md, research doc and this rubric."

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:44`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the research doc's recall-check section and DD table rows B/D, which were corrected; does not hold for two research-doc sentences that still carry the pre-C15 denominator (Claims 13, 21b).
**Legibility-target:** for-author

The recall section now reads `31 citations, all counted:` / `- 30 printed.` (`docs/working/research-2026-12-14-override-log-prefilter.md:82-84`), and the D row `30 of 31 cited rows` (`:46`). But `:103` still says `the recall check (29 of 30 cited rows printed, none of the 29 by \`nopath\`)` and `:43` `16 of the 30 citations below`. Precise status: fixed in the recall section and table rows B/D; the open question and option A still need the 31/30 count.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:43`, `:46`, `:82-84`, `:103`

---

## Claim 6: "Scan: pre-filter, 357 of 1052 rows (Run from this branch's script by hand, `--range ec055635...3a725bde` ...)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:75-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at 3a725bde with today's log; does not establish which two rows the reviewer chose (a judgment).
**Legibility-target:** for-orchestrator-synthesis

`python3 scripts/override-log-prefilter.py --range ec0556357c5f899e3a90b0b3120805c1e119889f...3a725bde --branch feat/override-log-prefilter` (00:58Z, exit 0): `# override-log-prefilter: 357 of 1052 rows (log 469397 bytes, rows below 177307 bytes); ... 12 changed paths, 6 commits`. At HEAD the same command gives 357 rows, 19 paths, 7 commits.

**Evidence:** command output recorded above (paraphrased — no quote available because the run was printed to the terminal, not captured; reproducible with the stated command)

---

## Claim 7: "under 10 files and 500 lines by pr-prep step 1a's count, 526 lines by `git diff --stat` without the review reports"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:88`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the `git diff --stat` count without docs/reviews at 3a725bde and HEAD; does not establish step 1a's own count (its command was not run).
**Legibility-target:** for-author

`git diff --numstat ec055635...3a725bde -- . ':!docs/reviews'` gives 132+226+4+4+161+2 = 529 insertions and 3 deletions (532 changed lines); at HEAD also 529/3. No combination gives 526. The conclusion (over 500 by `--stat`) holds; the number should read 529 insertions (532 lines).

**Evidence:** `git diff --numstat` output (paraphrased — no quote available because it was printed to the terminal; six per-file lines summed above)

---

## Claim 8: "the log is 469,397 bytes, 1,052 rows, read whole at `skills/code-review/SKILL.md:173` (cite: ec055635 ...)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:3`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers size, row count and the base line; does not establish the log at later main commits.
**Legibility-target:** for-orchestrator-synthesis

`wc -c docs/reviews/override-log.md` → `469397`; `read_rows` returns 1052 rows. `git show ec055635:skills/code-review/SKILL.md | sed -n 173p` → `Read \`docs/reviews/override-log.md\` in full **before** rendering any findings.` The log is unchanged on the branch.

**Evidence:** `docs/reviews/override-log.md`; `skills/code-review/SKILL.md:173` at ec055635

---

## Claim 9: "`docs/roadmap.md` ... holds this item itself (line 54 ...) and eight token-saving Ideas filed 2026-12-09 (lines 142-149; the roadmap's intro line says seven)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers line numbers and the count; does not assess the overlap analysis (judgment).
**Legibility-target:** for-orchestrator-synthesis

`docs/roadmap.md:54`: `- **Agent: pre-filter the override log instead of reading it whole** (filed 2026-12-14, triage A6)`; `:140`: `Seven token-saving Ideas, filed 2026-12-09`; lines 142-149 are eight `(owner, 2026-12-09, token brainstorm)` items. The roadmap is unchanged on the branch.

**Evidence:** `docs/roadmap.md:54`, `:140-149`

---

## Claim 10: "Line 73 and the Important Reminders bullet restate 'read on every run'" / "not strictly reverse-chronological (2026-11-26 rows at the top, 2026-12-09 at the bottom). 16 rows have more than six cells ... (11 escaped, 5 bare) ... Three rows hold no path-like token at all; 405 more name no path outside their PR ref"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:19-21`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts against today's log using the script's own `PATH_RE`/`read_rows`; does not establish that "bare" `|` rows are 5 by any definition other than 16 minus 11.
**Legibility-target:** for-orchestrator-synthesis

A python run importing the script (00:58Z): `>6 cells 16 with escaped 11`; first dates `2026-11-26`, last `2026-12-09`; `nopath 3 prref-only 405 bytes 157830`. Base `SKILL.md:73` reads `Read \`docs/reviews/override-log.md\` during Step 3.5`.

**Evidence:** `docs/reviews/override-log.md`; `scripts/override-log-prefilter.py:42-46`, `:123-146` (paraphrased — no quote available because the counting script was inline in the Bash call; its printed results are quoted)

---

## Claim 11: "(`test/skills/code-review-assurance-contract.bats:235` still passes)" / "Both deliverables still cite matching rows or the sentinel (`test/skills/code-review-format.bats`)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:26-27`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three code-review format/contract bats files at HEAD; does not establish other suites.
**Legibility-target:** for-orchestrator-synthesis

`test/skills/code-review-assurance-contract.bats:235`: `grep -qE 'read-only with respect to the log\*\* during the run, with one exception.*Accepted-immutable' "$SKILL"`. `timeout 600 bats test/skills/code-review-format.bats test/skills/code-review-assurance-contract.bats test/skills/code-review-format-contract.bats` (01:02Z) exit 0, 60 ok, no `not ok`.

**Evidence:** F/bats-format.txt; `test/skills/code-review-assurance-contract.bats:230-238`

---

## Claim 12: "`scripts/canon-instance.py` and its bats suite: the git-fixture pattern" / "Step 3 of the same skill ... already intersects review reports with the changed-file list"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:32-33`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers existence and Step 3's text; does not compare fixture styles in detail.
**Legibility-target:** for-orchestrator-synthesis

`scripts/canon-instance.py` and `test/scripts/canon-instance.bats` exist. `skills/code-review/SKILL.md:169`: `intersect those reports' \`Location:\` paths with the changed-file list`.

**Evidence:** `skills/code-review/SKILL.md:167-169`; `scripts/canon-instance.py`; `test/scripts/canon-instance.bats`

---

## Claim 13: "A. Date window ... Fails: 16 of the 30 citations below are rows from September or October"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:43`
**Type:** Reference
**Verdict:** Stale
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the denominator against the doc's own recall section; the 16 count rests on the uncommitted cases list and is not re-derived.
**Legibility-target:** for-author

The recall section now counts `31 citations, all counted` (`:82`) after the C15 row (`override-log.md:1122`, dated `2026-12-09`) was found. That row is December, so the September/October count is unaffected but the denominator should read 31: "16 of the 31 citations".

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:43`, `:82-86`

---

## Claim 14: rule list: `mention` ("the `answers-2026-09-20` rows in the 2026-12-03 design review were reached only this way"), `ident` ("this repo sets no diff driver"; "`land`, `check` and `names` ... each matched 36 to 116 rows"), `nopath` ("3 rows", "405 rows, 158 KB")

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:53-58`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the design-review merge ab327abf with the log as its branch left it, the repo's `.gitattributes`/config, and whole-word counts in today's log; does not establish the rules' recall beyond these.
**Legibility-target:** for-orchestrator-synthesis

`--range ab327abf^1...ab327abf^2 --branch docs/git-hooks-config-writes-design --log F/log-gh.md` (exit 0): six `answers-2026-09-20` rows printed, each tagged only `mention` (e.g. `L116 mention | 2026-09-21 | \`answers-2026-09-20\` | iter2 N2: ...`). `.gitattributes`: `* text=auto eol=lf` / `docs/working/** linguist-generated`, and `git config --get-regexp '^diff\.'` prints nothing. Whole-word row counts: `land 36`, `check 89`, `names 116`. PR-ref-only rows: 405, 157,830 bytes.

**Evidence:** F/gh.txt; `.gitattributes:1-2`

---

## Claim 15: measurement table (29eb7c4b 184 rows/96,032 B/20.5%; 7cbad4ec 108/52,866/11.3%; 7c60c192 262/133,965/28.5%; this branch at 7f10210e 326/162,531/34.6%)

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:73-76`
**Type:** Performance / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four rows with HEAD's script and the brief's command (merged branch as `--branch`), and the 7f10210e row also with 7f10210e's own script; does not establish token figures (estimates).
**Legibility-target:** for-orchestrator-synthesis

`python3 scripts/override-log-prefilter.py --range <m>^1...<m>^2 --branch <branch>` (00:57Z, exit 0 each): `184 of 1052 rows (... rows below 96032 bytes) ... 19 changed paths`; `108 ... 52866 ... 17 changed paths`; `262 ... 133965 ... 66 changed paths`. `--range ec055635...7f10210e` with both `F/pf-7f.py` and HEAD: `326 of 1052 rows (... 162531 bytes) ... 5 changed paths`. Shares 20.46%, 11.26%, 28.54%, 34.63%.

**Evidence:** F/meas-29eb7c4b.txt, F/meas-7cbad4ec.txt, F/meas-7c60c192.txt

---

## Claim 16: "the c62c12bc diff, 11 paths including `scripts/build-loop.sh` and `scripts/dev-cycle.sh`: 259 rows tagged `path`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:78`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count with the log as that branch left it (the doc's stated method); with today's log the count is 260.
**Legibility-target:** for-orchestrator-synthesis

With `--log F/log-c62.md` (`git show c62c12bc^2:docs/reviews/override-log.md`): `457 of 1005 rows ... 11 changed paths`, `grep -c '^L[0-9]* path'` → 259; both named scripts are in `--name-only`. With today's log: 260.

**Evidence:** F/c62b.txt, F/c62.txt

---

## Claim 17: "Over the 14 reviews of the recall check ...: median 33.5%, mean 31.2%, range 11.3% to 51.9%" / "31 citations, all counted: 30 printed. Eight of them only by `mention`, `ident` or `subsystem`" (also DD rows B "8 of 31", D "30 of 31")

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:78`, `:82-84`
**Type:** Performance / Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The 14-case list and per-citation tallies are not committed (rubric C6, C16); spot checks in Claim 18 agree; does not establish the aggregates.
**Legibility-target:** for-orchestrator-synthesis

Paraphrased — no quote available because the inputs are named only as `Scratch inputs (cases list, outputs) were in the session scratchpad` (`:88`). Needed: the 14 merge/rubric pairs and the 31 citation-to-row mappings.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:78-88`

---

## Claim 18: "1 not printed: `feat/run-tests-jobs` 2026-09-30 (install.sh's `/proc` scan), which the 2026-12-08 test-run-resume rubric listed and marked 'Not applicable'" / C15 row `override-log.md:1122` "which the script prints on 29eb7c4b by `path` and `mention`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:85-86`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these two named citations; does not establish the other 29.
**Legibility-target:** for-orchestrator-synthesis

`docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:96`: `| \`feat/run-tests-jobs\` / 2026-09-30 | install.sh \`/proc\` scan under \`--jobs\` | ... | Not applicable. |`. On merge f975ba97 with that branch's log: `343 of 1012 rows`, the row absent (grep count 0). On 29eb7c4b: `L1122 path,mention | 2026-12-09 | \`feat/first-open-host-tool\` | ...`.

**Evidence:** F/f975.txt, F/meas-29eb7c4b.txt; `docs/reviews/override-log.md:1122`

---

## Claim 19: "over the last 40 merges the output median is 25.6% of the log ... Excluding those sources would bring the median to about 7% (the performance review's estimate ...)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:94`
**Type:** Performance / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers attribution to the perf review; does not re-run its 40-merge counterfactual.
**Legibility-target:** for-author

The perf review: `dropping \`mention\` input from files under \`docs/working/\` and from \`docs/roadmap.md\` cuts the median from 25.6% to 6.7%` (`docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:101`). The research sentence's "those sources" also includes `bare file names (\`SKILL.md\`) and \`docs/\` tokens`, which the 6.7% counterfactual did not exclude, and does not list `docs/roadmap.md`, which it did. Precise version: "excluding `mention` input from docs/working/ and docs/roadmap.md would bring the median to about 7%".

**Evidence:** `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:17`, `:101`

---

## Claim 20: Gotchas: installed path "(a link to the root-owned `/opt/claude-workflows/scripts`) ... until then the missing file exits non-zero"; "`git rev-list A...B` ... needs `--right-only`"; "The default `git diff` hunk header names a function only when the hunk starts below its definition line"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:95-99`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the symlink, the missing-file exit, and the script's use of `--right-only`; root ownership of /opt was not checked.
**Legibility-target:** for-orchestrator-synthesis

`ls -ld ~/.claude/scripts` → `/home/node/.claude/scripts -> /opt/claude-workflows/scripts`; `python3 ~/.claude/scripts/override-log-prefilter.py --range main...HEAD` → `can't open file ... No such file or directory`, exit 2. `scripts/override-log-prefilter.py:198`: `side = ["--right-only"] if "..." in args.rng else []`. The bats fixture's do_thing case (Claim 46) shows the hunk-header behavior.

**Evidence:** `scripts/override-log-prefilter.py:197-199`; F/bats.txt

---

## Claim 21a: "405 of today's 1,052 rows are like that (about 145 mention a fact-check and 48 a commit message ...)" and option [2] "about 158 KB (40k tokens)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:103`, `:108`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts by case-insensitive `fact.check` and `commit message` matches; the token figure is an estimate (about 4 bytes/token).
**Legibility-target:** for-orchestrator-synthesis

Inline count (00:58Z): `prref 405 factcheck 145 commit message 48`, `bytes 157830`.

**Evidence:** `docs/reviews/override-log.md` (paraphrased — no quote available because the counting script was inline; printed counts quoted)

---

## Claim 21b: "the recall check (29 of 30 cited rows printed, none of the 29 by `nopath`)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:103`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the doc's own updated recall section; the "none by nopath" part is not re-derived.
**Legibility-target:** for-author

1ed1641f changed the recall section to `31 citations, all counted:` / `- 30 printed.` (`:82-84`) and the C15 row is printed by `path,mention` (Claim 18), but this sentence kept the pre-C15 count. It should read "30 of 31 cited rows printed, none of the 30 by `nopath`".

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:82-86`, `:103`

---

## Claim 22: "Step 3.5 of skills/code-review/SKILL.md runs this instead of reading the log whole; it never writes the log."

**Location:** `scripts/override-log-prefilter.py:4-5`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's only file access to the log (read mode) and the golden case's hash check; does not establish that every Step 3.5 run uses the script (it falls back by design).
**Legibility-target:** for-orchestrator-synthesis

`:125`: `with open(log_path, encoding="utf-8") as fh:` (read mode; no other open). Golden case `[ "$(git hash-object docs/reviews/override-log.md)" = "$before" ]` passes (`bats test/scripts/override-log-prefilter.bats`, 00:57Z, exit 0, 6/6).

**Evidence:** F/bats.txt; `scripts/override-log-prefilter.py:123-146`; `skills/code-review/SKILL.md:173`

---

## Claim 23: "Usage: override-log-prefilter.py --range A..B|A...B [--log PATH] [--branch NAME] / Each row printed is verbatim after `L<line> <rules> `."

**Location:** `scripts/override-log-prefilter.py:8-9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the argparse options and the output format; does not establish argparse's own usage line wording (it prints `--range RANGE [--log LOG]`).
**Legibility-target:** for-orchestrator-synthesis

`:211`: `out = [f"L{n} {','.join(tags)} {row}" for n, row, tags in tagged if tags]`; the golden expected block matches rows byte-for-byte after the prefix.

**Evidence:** `scripts/override-log-prefilter.py:171-220`; F/bats.txt

---

## Claim 24: "path names a changed file (a rename as both names), a trailing part of its path or a directory holding it (Step 3.5's location rule)"

**Location:** `scripts/override-log-prefilter.py:10-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `names_any` and rename handling; does not establish the ±20-line part of Step 3.5 (left to the model).
**Legibility-target:** for-orchestrator-synthesis

`:119-120`: `return any(p == b or p.endswith("/" + b) or p.startswith(b + "/") ...`. Config probe repo: `L7 path ... lib/old_name.txt:3` and `L8 path ... lib/new_name.txt:3` after `git mv`; bats `L12 path ... bare name tool.sh:9`.

**Evidence:** F/config-probes.txt; `scripts/override-log-prefilter.py:117-120`

---

## Claim 25: "subsystem names a file in a changed file's directory (the category rule), other than directly in docs/working/, its briefs/ or docs/reviews/"

**Location:** `scripts/override-log-prefilter.py:12-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tokens with a `/`; bare names never count for `subsystem`; does not establish the category half of Step 3.5's rule.
**Legibility-target:** for-orchestrator-synthesis

`:204`: `dirs = {os.path.dirname(p) for p in paths} - RECORD_DIRS - {""}`; `:156`: `elif any("/" in t.rstrip("/") and os.path.dirname(t) in dirs for t in tokens):`. Golden: `L13 subsystem ... scripts/other.sh:1` kept, `docs/working/other.md:2` (L20) dropped.

**Evidence:** F/bats.txt; `scripts/override-log-prefilter.py:39`, `:149-168`, `:204`

---

## Claim 26: "mention names a path a changed line names, outside docs/reviews/"

**Location:** `scripts/override-log-prefilter.py:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers + and - lines (not hunk headers) in files not under docs/reviews/; does not establish behavior for changed paths (removed from mentions, reached by `path`).
**Legibility-target:** for-orchestrator-synthesis

`:93-96`: `elif line[:1] in ("+", "-"): text = line[1:]; if not review_record: mentions |= clean_paths(PATH_RE.findall(text))`. Golden: `L15 mention ... hooks/guard.py:10` kept; `far/away.sh:3` (only in docs/reviews/rubric.md) dropped.

**Evidence:** F/bats.txt; `scripts/override-log-prefilter.py:74-102`, `:201`

---

## Claim 27: "ident names a distinctive name (with _, -, a digit or inner capital) from a code file: defined or a snake/SCREAMING_CASE word on a changed line, or in a hunk header (git's funcname line, or a diff driver's; not always the enclosing function)"

**Location:** `scripts/override-log-prefilter.py:15-18`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the code-file gate, the name sources and `distinctive()`; the residue is two unstated qualifiers, not a wrong mechanism.
**Legibility-target:** for-author

`:109-110`: `return (len(name) >= 4 and name not in COMMON_IDENTS and bool(re.search(r"[_\-0-9]|.[A-Z]", name)))`, with `COMMON_IDENTS = {"setup", "teardown", "setup_file", "teardown_file", "main", "usage"}` (`:54`). The parenthetical omits the 4-character minimum and the excluded names (`setup_file` and `teardown_file` qualify otherwise). Sources and code-file gate match (`:99-101`: `if not prose: idents.update(...)`; probe `L5 ident ... my_func_two`). Precise version: "(at least 4 characters, with _, -, a digit or inner capital; not setup/teardown/main/usage names)".

**Evidence:** `scripts/override-log-prefilter.py:47-54`, `:99-110`; F/config-probes.txt

---

## Claim 28: "branch has the branch under review as its PR ref (earlier loop passes)"

**Location:** `scripts/override-log-prefilter.py:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exact match of cell 2 after stripping backticks; does not establish rows whose PR ref cell holds extra text.
**Legibility-target:** for-orchestrator-synthesis

`:162`: `if branch and len(cells) > 2 and cells[2].strip().strip("`") == branch:`. Bats test 2 with `--branch other` drops `L16 branch`.

**Evidence:** F/bats.txt; `scripts/override-log-prefilter.py:162-163`, `:189-190`

---

## Claim 29: "commit names a commit in the range (Accepted-immutable rows)"

**Location:** `scripts/override-log-prefilter.py:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lowercase hex of 7-40 chars as a prefix of a range commit, right side only for `...`; does not establish uppercase SHAs (not matched).
**Legibility-target:** for-orchestrator-synthesis

`:164`: `if any(c.startswith(sha) for sha in SHA_RE.findall(row) for c in commits):`; `:198-199` takes `rev-list --right-only` for `...`. Golden `L17 commit` kept.

**Evidence:** F/bats.txt; `scripts/override-log-prefilter.py:46`, `:164-165`, `:197-199`

---

## Claim 30: "nopath holds no path-like token. A row whose only path is its PR ref (405 of 1052 on 2026-12-14) is reached by the other rules or not at all"

**Location:** `scripts/override-log-prefilter.py:21-23`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rule and the 405 count; does not establish the recall cost (Claim 17).
**Legibility-target:** for-orchestrator-synthesis

`:166-167`: `if not tokens: tags.append("nopath")`. Count via the script's `PATH_RE` on today's log: 3 rows with no token, 405 whose only token is in cell 2.

**Evidence:** `scripts/override-log-prefilter.py:149-168`; Claim 10's run

---

## Claim 31: "Exit 0: a `#` summary line (and `# no row reaches...` if none), the table header, the rows; --help also exits 0. Exit 2 (bad arguments or range, git failed, an empty diff, an unreadable log, a table line above the header, an undated table line): a stderr line names the gap; the caller reads the log in full, as on exit 1 (a crash)."

**Location:** `scripts/override-log-prefilter.py:24-28`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `PrefilterError` raise site and the bats refusals; the missing-`## Entries` and missing-header cases are read as "an unreadable log" (both exit 2 with their own stderr line).
**Legibility-target:** for-orchestrator-synthesis

`:206-208`: `except PrefilterError as exc: print(f"override-log-prefilter: {exc}", file=sys.stderr); return 2`; `:217-219` prints the no-row line before `body`. `--help` → argparse usage, `help exit 0`. Bats tests 5-6 pass with `[ -z "$output" ]` and the named stderr for: empty diff, `nosuchref...HEAD` (`exited`), option-like and one-revision range, no arguments, missing, headless, tableless, non-UTF-8, misplaced-row and undated logs.

**Evidence:** F/bats.txt; `scripts/override-log-prefilter.py:58-71`, `:123-146`, `:171-220`; `test/scripts/override-log-prefilter.bats:131-163`

---

## Claim 32: "Unread input is never 'no rows' (FP-070, FP-120)."

**Location:** `scripts/override-log-prefilter.py:28`
**Type:** Invariant / Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the entries region after `## Entries` (any non-blank, non-`|---` line not a dated row exits 2) and the diff read under 12 config probes; does not establish lines before the `## Entries` heading (outside the parsed table by design) or a planted `xfuncname` driver narrowing `ident` (rubric C12, S1).
**Legibility-target:** for-orchestrator-synthesis

`:139-142`: `elif line.strip() and not line.startswith("|---"): if not ROW_RE.match(line): raise PrefilterError(...)`. In a scratch repo with an ident-only, a mention-only, both rename-name and a non-ASCII-name row, each of `diff.noprefix=true`, `diff.mnemonicPrefix=true`, a `textconv` for the file's driver, `diff.renames=false`, `core.quotepath=true/false`, `color.ui=always`, `diff.external=/bin/true`, `diff.<driver>.binary=true`, `diff.relative=true`, `diff.suppressBlankEmpty=true` (via `GIT_CONFIG_COUNT` env) gave `5 of 5 rows`, exit 0, same tags as no config (12/12).

**Evidence:** F/config-probes.txt; `scripts/override-log-prefilter.py:123-146`, `:191-199`

---

## Claim 33: "A path: a token with a slash, or a bare file name with a known extension."

**Location:** `scripts/override-log-prefilter.py:43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `PATH_RE`'s two alternatives; does not list the extension set.
**Legibility-target:** for-orchestrator-synthesis

`:44-45`: `((?:[\w.~-]+/)+[\w.-]*|[\w.-]+\.(?:sh|py|md|bats|bash|json|txt|ya?ml|toml|js|ts|tsx|jsx|cfg|conf|ini|lock|env))`.

**Evidence:** `scripts/override-log-prefilter.py:44-45`

---

## Claim 34: "Definitions in python, bash and bats, and snake_case or SCREAMING_CASE words."

**Location:** `scripts/override-log-prefilter.py:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four regexes; does not establish other languages' definitions (not matched unless snake_case).
**Legibility-target:** for-orchestrator-synthesis

`:48-51`: `(?:def|class)\s+(...)`, `function\s+(...)`, `^\s*([A-Za-z_][\w-]*)\s*\(\)\s*\{`, and `([A-Za-z][A-Za-z0-9]*_[A-Za-z0-9_]*[A-Za-z0-9])`.

**Evidence:** `scripts/override-log-prefilter.py:48-51`

---

## Claim 35: "Paths the changed lines name, and identifiers (from code files only ...). Changed paths come from --name-only, which also lists binary, mode-only and quoted names."

**Location:** `scripts/override-log-prefilter.py:75-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers binary (bats test 4), mode-only (probe) and non-ASCII names (`-z`, probe); does not establish names with newlines.
**Legibility-target:** for-orchestrator-synthesis

Mode probe (`chmod +x a.sh`, commit): `git diff --name-only -z --no-renames HEAD~1...HEAD` → `a.sh`. Config probe: `L9 path ... lib/café.py:1` under `core.quotepath=true`. `:192`: `names = git(["diff", "--name-only", "-z", "--no-renames", args.rng, "--"], top)`.

**Evidence:** F/config-probes.txt; F/bats.txt; `scripts/override-log-prefilter.py:191-193`

---

## Claim 36: "file header, not '-- x'" / "git quotes unusual names"

**Location:** `scripts/override-log-prefilter.py:84-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers header parsing only before the first hunk of each file (reset on `diff --git`); does not establish escaped bytes inside quoted names (only the extension is read).
**Legibility-target:** for-orchestrator-synthesis

`:81-82`: `if line.startswith("diff --git "): prose, review_record, in_hunk = True, False, False`; `:92`: `text, in_hunk = m.group(1), True`. Mutant m2 fails the golden case (Claim 2).

**Evidence:** F/mut-m2.txt; `scripts/override-log-prefilter.py:74-102`

---

## Claim 37: "Plain words such as `land` or `check` name functions here too, but each matches dozens of rows' prose, so a name needs _, -, a digit or an inner capital."

**Location:** `scripts/override-log-prefilter.py:106-108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and the necessary condition stated ("needs"); the 4-char minimum and exclusion list are covered in Claim 27.
**Legibility-target:** for-orchestrator-synthesis

Whole-word row counts in today's log: `land 36`, `check 89`. `:110`: `bool(re.search(r"[_\-0-9]|.[A-Z]", name))`.

**Evidence:** `scripts/override-log-prefilter.py:105-110`

---

## Claim 38: "whole-word match, one pass per row" (`idents & set(re.findall(r"[\w-]+", row))`, replacing the per-ident `(?<![\w-])name(?![\w-])` search)

**Location:** `scripts/override-log-prefilter.py:160`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers equivalence for idents made only of `[\w-]` characters, which all four `NAME_RES` captures are; does not establish idents from other sources (none exist).
**Legibility-target:** for-orchestrator-synthesis

Every capture group in `NAME_RES` (`:48-51`) is `\w`/`[\w-]` only, so a lookaround-bounded match equals a maximal `[\w-]+` run. Differential (01:01Z): idents from five real merges (66, 15, 79, 25, 0) × 1052 rows, old vs new predicate: `compared 5260 mismatches 0`. Three measured merges: 5789b3ff and 3a725bde outputs byte-identical.

**Evidence:** F/cmp-29eb7c4b-5789b3ff.txt, F/cmp-29eb7c4b-3a725bde.txt (and 7cbad4ec, 7c60c192 pairs); `scripts/override-log-prefilter.py:160-161`

---

## Claim 39: "--no-renames: a renamed file is its old and its new path." / "Diff config is input: fixed prefixes, no textconv, all text; -M: a move is no edit."

**Location:** `scripts/override-log-prefilter.py:191`, `:194`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both commands; "no edit" holds for pure moves (100% similarity) only, an edited move shows its edited lines.
**Legibility-target:** for-orchestrator-synthesis

Probe after `git mv lib/old_name.txt lib/new_name.txt`: both `L7 path` and `L8 path`, also under `diff.renames=false`. `scripts/` move: 3a725bde/HEAD give 304 rows vs 654 with 5789b3ff's `--no-renames` content diff, the move's lines no longer read as changed.

**Evidence:** F/config-probes.txt, F/mv-head.txt, F/mv-5789b3ff.txt; `scripts/override-log-prefilter.py:191-196`

---

## Claim 40: "A...B lists both sides' commits unless asked for the right side only."

**Location:** `scripts/override-log-prefilter.py:197`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rev-list's symmetric-difference semantics as used; does not establish `A..B` (no flag needed).
**Legibility-target:** for-orchestrator-synthesis

Golden summary `1 commits` on `main...HEAD` with `--right-only`; the measured merges report 7, 6, 21 commits on the right side.

**Evidence:** F/bats.txt, F/meas-*.txt; `scripts/override-log-prefilter.py:197-199`

---

## Claim 41: "Scan `docs/reviews/override-log.md` during Step 3.5 ... (through its pre-filter script)" / "(the rows its pre-filter prints, or the whole file when the pre-filter cannot run)"

**Location:** `skills/code-review/SKILL.md:73`, `:1331-1332`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with Step 3.5 at `:173`; does not establish agent compliance.
**Legibility-target:** for-orchestrator-synthesis

`:173` defines both paths: pre-filter output, or `Read \`docs/reviews/override-log.md\` in full instead when ...`.

**Evidence:** `skills/code-review/SKILL.md:73`, `:173`, `:1331-1332`

---

## Claim 42: "get the candidates from the installed copy, `python3 ~/.claude/scripts/override-log-prefilter.py --range <scope> --branch <branch under review>` ... a missing installed copy fails the same way"

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Configuration / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the link and the missing-file exit today; does not establish the future image contents.
**Legibility-target:** for-orchestrator-synthesis

`~/.claude/scripts -> /opt/claude-workflows/scripts`; the file is absent; `python3` on it exits 2 with a stderr line and no stdout, so both fallback triggers (non-zero, first line not the summary) fire.

**Evidence:** `skills/code-review/SKILL.md:173`; command output quoted in Claim 20

---

## Claim 43: "It prints a `#` summary line, the table header, and each row its mechanical rules tie to the diff (...), verbatim after `L<line> <rules>`, below its summary line (and a `# no row reaches this diff by any rule` line when none does); the script's header lists the rules and the rows they cannot reach ... It never writes the log."

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output layout and rule summary against the script; the parenthetical rule summary is a paraphrase of Claims 24-30.
**Legibility-target:** for-orchestrator-synthesis

`scripts/override-log-prefilter.py:213-219` prints the summary, then `# no row reaches this diff by any rule` when `not out`, then `body` (header, separator, rows). The literal string matches `:218`.

**Evidence:** `scripts/override-log-prefilter.py:209-220`; F/bats.txt

---

## Claim 44: fallback and scope: "Step 1's scope as a git range (`main...HEAD` by default, `<sha>..HEAD` on a loop pass, or the `--range` value) ... in full instead when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary ... `Scan: pre-filter, <N> of <M> rows` ... or `Scan: full read (...)`" and "about 470 KB"

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the named flags and default ranges exist in Step 1 and the summary prefix matches the script; does not establish agent compliance.
**Legibility-target:** for-orchestrator-synthesis

`SKILL.md:100`: `git diff main...HEAD`; `:104-107`: `--files`, `--pr 42`, `--range abc123..def456`, `--staged`; `:119`: `the scope is \`<sha>..HEAD\``. Script summary starts `# override-log-prefilter: ` (`:213`), with `{len(out)} of {len(rows)} rows`. Log size 469,397 bytes.

**Evidence:** `skills/code-review/SKILL.md:100-125`, `:173`; `scripts/override-log-prefilter.py:213-216`

---

## Claim 45: "The `Scan:` line stays either way and has exactly two forms: `Scan: pre-filter, <N> of <M> rows` from its summary line, or `Scan: full read (<its stderr line, or the scope>)` (SKILL.md Step 3.5)" (and the example `Scan: pre-filter, 41 of 1052 rows`, mirrored in the golden fixture)

**Location:** `skills/code-review/references/rubric.md:120`, `:131-132`; `test/skills/code-review/rubric-current-format.md:48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers word-for-word agreement with SKILL.md and the fixture passing the format-contract suite; no test asserts the `Scan:` line itself (rubric C13).
**Legibility-target:** for-orchestrator-synthesis

The two forms match `SKILL.md:173` verbatim apart from `<the stderr line ...>` vs `<its stderr line ...>`. `test/skills/code-review-format-contract.bats` passes (Claim 11 run).

**Evidence:** F/bats-format.txt; `skills/code-review/references/rubric.md:118-133`

---

## Claim 46: bats comments: header "the golden case pins each rule's kept and dropped rows; the refusals exit 2. Nothing networked runs."; setup "do_thing's body changes below its own line, so only the hunk header names it; check() is new, a plain word the ident rule must not use."; "A changed line starting '++ ' is content, not a file header."; "Checkout diff config (noprefix, a -diff attribute) must not change what is read."; "Each refusal exits 2 with nothing on stdout and a stderr line naming the gap"

**Location:** `test/scripts/override-log-prefilter.bats:4-5`, `:30-31`, `:33`, `:73`, `:129-130`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each comment against the run and the mutants; "nothing networked" covers commands invoked (python3, git), not hermeticity-lint output.
**Legibility-target:** for-orchestrator-synthesis

The do_thing change is at line 7 of 8, so the hunk (3 context lines) starts at line 4 and git's funcname is `do_thing() {`; `L14 ident` is the only tag on the `do_thing` row, and the `check` row (L23) is dropped. Mutants m1/m2 fail the golden case, so the `-diff` attribute and `++ ` line are live (Claim 2). `refuses()` asserts `[ -z "$output" ]` and the stderr prefix.

**Evidence:** F/bats.txt, F/mut-m1.txt, F/mut-m2.txt; `test/scripts/override-log-prefilter.bats:25-38`, `:70-98`, `:131-137`

---

## Claim 47: test names: "golden: each rule keeps its row and drops the rest; the log is unchanged", "--branch, --log and a two-dot range", "a diff no row names leaves only the row that names no file", "binary files and both sides of a rename count as changed paths", "refuses: an empty diff, a bad, option-like or one-revision range, no arguments", "refuses: a missing, headless, tableless, misplaced-row, undated or non-UTF-8 log"

**Location:** `test/scripts/override-log-prefilter.bats:70`, `:100`, `:109`, `:119`, `:139`, `:149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each body asserts what its name says; test 4 asserts both rename sides only through the `3 changed paths` count plus `L13 path` (old name), not a row naming the new name.
**Legibility-target:** for-orchestrator-synthesis

Test 2 runs `--range main..HEAD --branch other --log "$BATS_TEST_TMPDIR/copy.md"`; test 3 expects `1 of 12 rows` and `L18 nopath`; tests 5-6 each call `refuses` once per named case. All 6 pass at HEAD.

**Evidence:** F/bats.txt; `test/scripts/override-log-prefilter.bats:70-163`

---

## Claim 48: commit b94b69ca message ("an edited function ... or no file")

**Location:** commit `b94b69ca`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Already recorded as Accepted-immutable (rubric A5); not re-analysed.
**Legibility-target:** for-author

Rubric A5: `Commit b94b69ca's message repeats the rule descriptions refuted in R1, A1 ... | Accepted-immutable`. No new action.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:34`

---

## Claim 49: commit 0ec43acb message ("Path A on the filter design (option D); the indexed weak tier (E) is left as a follow-up that needs a live recall check")

**Location:** commit `0ec43acb`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the research doc; no code claim.
**Legibility-target:** for-orchestrator-synthesis

Research doc `:46-47` and `:49`: option D `In`, E `Not chosen`, `E is the follow-up ... it needs a live recall check first.`

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:41-49`

---

## Claim 50a: commit 7f10210e message "Same selection on the measured diffs (184 of 1052 rows on 29eb7c4b)"

**Location:** commit `7f10210e`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 29eb7c4b with 7f10210e's and b94b69ca's scripts; does not establish the other two merges at those commits.
**Legibility-target:** for-orchestrator-synthesis

`F/pf-7f.py` and `F/pf-b94.py` on `29eb7c4b^1...29eb7c4b^2` (01:03Z, exit 0): both `184 of 1052 rows (... 96032 bytes)`.

**Evidence:** F/7f-29eb.txt

---

## Claim 50b: commit 7f10210e message "step 1a count 399"

**Location:** commit `7f10210e`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Step 1a's count excludes paths named in pr-prep; that command was not run at 7f10210e.
**Legibility-target:** for-orchestrator-synthesis

Paraphrased — no quote available because pr-prep says only `step 1a's size gate runs its own count` (`workflows/pr-prep.md:43`) and the count command was not located and run. Needed: run step 1a's counter against `ec055635...7f10210e`.

**Evidence:** `workflows/pr-prep.md:43`, `:155`

---

## Claim 51: commit 437f11fe message ("a row whose only path is its PR ref (408 of 1052) is reached by branch, commit or ident or not at all")

**Location:** commit `437f11fe`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Already recorded as Accepted-immutable (rubric A16): 405, and `mention` too.
**Legibility-target:** for-author

Rubric A16 records it; Claim 30 confirms 405. No new action.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:45`

---

## Claim 52: commit 5789b3ff message (fixed prefixes and `--no-textconv`; golden under noprefix; dated row above header and range without ".." refused with bats cases; installed copy; first-line check; `--help` prints the whole header; fixture Scan: line; 405/259 counts)

**Location:** commit `5789b3ff`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet against 5789b3ff's tree and runs; "one revision, which diffs the working tree" is git semantics, not re-run.
**Legibility-target:** for-orchestrator-synthesis

5789b3ff bats+script pass 6/6 (`F/mut-h2.txt`); its golden fails on 437f11fe (Claim 1). `--help | grep -c "Unread input is never"` → 1 at HEAD (description is `__doc__`, `RawDescriptionHelpFormatter`). Counts in Claims 16 and 30.

**Evidence:** F/mut-h1.txt, F/mut-h2.txt; `scripts/override-log-prefilter.py:172-173`

---

## Claim 53: commit 3a725bde message ("past Python's 512-pattern cache a large diff took 45 s to minutes. A [\w-]+ token set per row is the same whole-word match. The content diff uses -M ... The three measured merges give the same rows and bytes as before.")

**Location:** commit `3a725bde`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cache size, equivalence, and byte-identical output on the three merges; the 45 s figure is the perf review's.
**Legibility-target:** for-orchestrator-synthesis

`cmp` of 5789b3ff vs 3a725bde outputs on 29eb7c4b, 7cbad4ec, 7c60c192: `identical` ×3 (HEAD also identical). Equivalence: Claim 38. Old script on a `scripts/` move: 38.5 s here, 60.7 s in the perf review (`:32`).

**Evidence:** F/cmp-*-5789b3ff.txt, F/cmp-*-3a725bde.txt

---

## Claim 54: commit 1ed1641f message (`--text`; headers only before a hunk; "The golden test pins both ... each fails without its fix"; any table line above the header refused; Step 3.5 passes --branch; rubric.md two Scan: forms; "C15 recall row found: 30 of 31 printed; 48 commit-message rows")

**Location:** commit `1ed1641f`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed fix at HEAD and the two mutants; the message's "research doc corrections" is accurate for what it names, though two stale research-doc sentences remain (Claims 13, 21b).
**Legibility-target:** for-orchestrator-synthesis

Mutants m1/m2 fail golden (Claim 2); m3 fails the misplaced-row case (Claim 3); `SKILL.md:173` has `--branch <branch under review>`; `rubric.md:131-132` has both forms; 48 commit-message rows (Claim 21a); C15 row printed (Claim 18).

**Evidence:** F/mut-m1.txt, F/mut-m2.txt, F/mut-m3.txt; `skills/code-review/SKILL.md:173`; `skills/code-review/references/rubric.md:131-132`

---

## Claims Requiring Attention

### Incorrect
- **Claim 48** (commit `b94b69ca`): old rule wording; already Accepted-immutable (rubric A5), no action.
- **Claim 51** (commit `437f11fe`): "408" and missing `mention`; already Accepted-immutable (rubric A16), no action.

### Stale
- **Claim 13** (`docs/working/research-2026-12-14-override-log-prefilter.md:43`): "16 of the 30 citations" should be "of the 31" after C15 was counted.
- **Claim 21b** (`docs/working/research-2026-12-14-override-log-prefilter.md:103`): "29 of 30 cited rows printed, none of the 29" should be "30 of 31 ... none of the 30".

### Mostly Accurate
- **Claim 5** (`docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:44`): A15 "Fixed ... research doc" missed the two stale sentences above.
- **Claim 7** (`docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:88`): "526 lines" by `git diff --stat` is 529 insertions (532 lines).
- **Claim 19** (`docs/working/research-2026-12-14-override-log-prefilter.md:94`): "about 7%" is the perf review's counterfactual for docs/working + roadmap.md `mention` input, not for the doc's listed source set.
- **Claim 27** (`scripts/override-log-prefilter.py:15-18`): `ident`'s "distinctive" omits the 4-character minimum and the COMMON_IDENTS exclusions.

### Unverifiable
- **Claim 17** (`docs/working/research-2026-12-14-override-log-prefilter.md:78-84`): 14-review aggregates and 31/30/8 tallies need the uncommitted cases list (rubric C6/C16).
- **Claim 50b** (commit `7f10210e`): "step 1a count 399" needs pr-prep step 1a's counter run at 7f10210e.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved at the OUTPUT path given with this brief (a new, untracked file; do not write any other path), first line `Commit: 1ed1641f`, with header line `**Replication:** k=3 replicate (final pass)`, every claim verdicted per the skill.
- Answered: yes. All 7 focus areas checked, mostly by execution: bats at HEAD, mutants for each 1ed1641f fix, historical bats/script pairs for R2/R3/A6/A13, 12 git-config probes, the 3 measured merges plus 7f10210e, c62c12bc, f975ba97 and ab327abf, a `scripts/` move timing, and an old-vs-new ident differential.
- Out of scope: review reports under docs/reviews other than the branch rubric (records, per brief); Won't-Fix/Deferred rubric judgments (C4, C8, C9, C12, C14, C15), which are decisions, not factual claims.
- Escalate: nothing blocking. The 1ed1641f fixes hold, and no exit-0 loss of read input was found. Only doc drift is left (Claims 13, 21b, 5, 7, 19, 27).
- Decisions I made: I counted the immutable commit messages b94b69ca and 437f11fe as Incorrect claims already recorded, with no new action. I read the header's "an unreadable log" as covering the missing-heading and missing-header refusals (Claim 31). I treated lines above `## Entries` as outside the "unread input" invariant, because the log's table is defined to start there.
