Commit: 3a725bde
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-14-override-log-prefilter (branch feat/override-log-prefilter)
**Scope:** `git diff ec0556357c5f899e3a90b0b3120805c1e119889f...3a725bde`, full branch (review reports under docs/reviews excluded as records; the branch rubric `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md` included), plus the messages of the six branch commits
**Replication:** k=3 replicate (final pass)
**Checked:** 2026-12-14 (executions 2026-12-15T00:38Z to 00:47Z UTC)
**Total claims checked:** 53
**Summary:** 41 verified, 5 mostly accurate, 3 stale, 3 incorrect, 1 unverifiable

Execution outputs live in the scratch dir `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-override-log-prefilter/fcf1/` (abbreviated `FCF1/` below). All executed commands ran with cwd `/workspace/.worktrees/wt-2026-12-14-override-log-prefilter` unless stated; python 3.11.2 (`re._MAXCACHE` 512), git 2.39.5. `pf-<sha>.py` is `git show <sha>:scripts/override-log-prefilter.py`. Hallucination-pattern log read; no claim below matches a logged pattern's fabrication shape (Claims 21 and 26 are count/absence errors, the nearest family to the logged miscounts, but not fabricated symbols), so no entry is appended.

---

## Claim 1: "R3 ... Fixed in 5789b3ff: content diff passes `--src-prefix=a/ --dst-prefix=b/ --no-textconv`; the golden test runs under `diff.noprefix=true` (fails on 437f11fe)" (and header "fixed in 5789b3ff")

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:18`, `:6`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the flags at HEAD, the golden test's noprefix env, and that HEAD's bats golden case fails against 437f11fe's script; does not establish behavior under diff config other than the six probed keys (see Claim 35).
**Legibility-target:** for-orchestrator-synthesis

`scripts/override-log-prefilter.py:197-198`: `diff = git(["diff", "--no-color", "--no-ext-diff", "--no-textconv", "-M", "--src-prefix=a/", "--dst-prefix=b/", args.rng, "--"], top)`. `test/scripts/override-log-prefilter.bats:73-74`: `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=diff.noprefix GIT_CONFIG_VALUE_0=true \ run --separate-stderr python3 "$PF" --range main...HEAD`. Running HEAD's bats with `scripts/` replaced by `pf-437f11fe.py` (command: `timeout 300 bats FCF1/bats-437f11fe/test/scripts/override-log-prefilter.bats`, exit 1, 00:41Z): `not ok 1 golden...`; the printed rows lack `L14 ident` and add `L21 mention`, i.e. the noprefix parse failure.

**Evidence:** `scripts/override-log-prefilter.py:197-198`; `test/scripts/override-log-prefilter.bats:73-74`; FCF1/bats-old-437f11fe.txt

---

## Claim 2: "R2 ... new bats case 'binary files and both sides of a rename count as changed paths' fails on 7f10210e and passes after"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:17`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case at both its 437f11fe and HEAD text against 7f10210e's script and HEAD's; does not establish the mode-only path claim (Claim 36).
**Legibility-target:** for-orchestrator-synthesis

`timeout 300 bats FCF1/bats-7f10210e/test/scripts/b437.bats` (437f11fe's bats vs 7f10210e's script, 00:41Z): `not ok 4 binary files and both sides of a rename count as changed paths`; HEAD's bats against 7f10210e also fails case 4; HEAD's bats at HEAD passes all 6 (`timeout 300 bats test/scripts/override-log-prefilter.bats`, exit 0, 00:38:46Z).

**Evidence:** FCF1/bats-old-7f10210e.txt; FCF1/bats.txt; `test/scripts/override-log-prefilter.bats:117-125`

---

## Claim 3: A1 status: "Script header, SKILL.md and research doc now say 'defined on a changed line or named by a hunk header (git's nearest definition above)'."

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:26`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted wording against HEAD texts; does not judge the current wording (Claim 32).
**Legibility-target:** for-author

That wording was 437f11fe's (`git show 437f11fe:scripts/override-log-prefilter.py`: `ident names a function defined on a changed line or named by a hunk header (git's nearest definition above, maybe the previous one)`). HEAD's header says `a name in a hunk header (git's nearest line above that starts with a letter, not always the enclosing function)` (`scripts/override-log-prefilter.py:16-18`), and SKILL.md says `a path or a name on a changed line or hunk header` (`skills/code-review/SKILL.md:173`). A12 records the rewording, but A1's status still quotes the superseded text.

**Evidence:** `scripts/override-log-prefilter.py:16-19`; `skills/code-review/SKILL.md:173`

---

## Claim 4: A3/A4 statuses: research counts corrected; case name and measurement row updated "(326 rows, 162,531 bytes at 7f10210e)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:28-29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the corrected texts and the 326/162,531 figure; the research doc's numbers themselves are Claims 14, 18-19.
**Legibility-target:** for-orchestrator-synthesis

Research doc `:21` now reads `Three rows hold no path-like token at all` and `16 rows ... (11 escaped, 5 bare)`; `:25` cites `bats case "golden: each rule keeps its row and drops the rest; the log is unchanged"`, which is `test/scripts/override-log-prefilter.bats:69`. `python3 FCF1/pf-7f10210e.py --range ec055635...7f10210e --branch feat/override-log-prefilter` (exit 0, 00:40Z): `326 of 1052 rows (log 469397 bytes, rows below 162531 bytes)`.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:21,25,76`; FCF1/self-7f-7f10210e.txt

---

## Claim 5: A6 "5789b3ff refuses it (exit 2) with a bats case"; A12 "a range without `..` is now refused with a bats case"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:31`, `:37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both refusals at HEAD and their bats cases failing on 437f11fe; does not cover other misplaced-text shapes beyond those in Claim 35.
**Legibility-target:** for-orchestrator-synthesis

`scripts/override-log-prefilter.py:139-140`: `elif ROW_RE.match(line): raise PrefilterError(f"{log_path}:{i + 1} is a row above the table header")`; `:187-188`: `if args.rng.startswith("-") or ".." not in args.rng: raise PrefilterError(...)`. Bats cases at `:143` (`--range HEAD~1`) and `:157-158` pass at HEAD and fail (cases 5, 6) against 437f11fe's script.

**Evidence:** `scripts/override-log-prefilter.py:139-140,187-188`; `test/scripts/override-log-prefilter.bats:143,157-158`; FCF1/bats-old-437f11fe.txt; FCF1/bats.txt

---

## Claim 6: A7/A8/A9: installed copy `~/.claude/scripts/override-log-prefilter.py` ("the root-owned image copy"), missing file exits non-zero; summary-first-line rule; golden fixture carries `Scan:`

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:32-34`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this host's link, ownership and the missing-file exit; does not establish what a future image installs.
**Legibility-target:** for-orchestrator-synthesis

`ls -la ~/.claude/scripts`: `/home/node/.claude/scripts -> /opt/claude-workflows/scripts`; `ls -ld /opt/claude-workflows/scripts`: `dr-xr-xr-x 1 root root`. `timeout 30 python3 /home/node/.claude/scripts/override-log-prefilter.py --range main...HEAD` (cwd FCF1/clone, 00:43Z): exit 2, stderr `python3: can't open file ... [Errno 2] No such file or directory`, empty stdout. `test/skills/code-review/rubric-current-format.md:48`: `Scan: pre-filter, 41 of 1052 rows`.

**Evidence:** `skills/code-review/SKILL.md:173`; `test/skills/code-review/rubric-current-format.md:48`; FCF1/missing.err

---

## Claim 7: A10 "One `[\w-]+` token set per row, the same match; a `scripts/` directory move now finishes in seconds."

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:35`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a real `git mv scripts scripts-moved` commit (76 changed paths) over today's log; does not establish timings for a large non-move diff with HEAD's code beyond the hybrid run below.
**Legibility-target:** for-orchestrator-synthesis

In a `--shared` clone (FCF1/clone, commit 3e4164d9 = 3a725bde plus the move), `python3 FCF1/pf-<v>.py --range HEAD~1..HEAD --log <worktree>/docs/reviews/override-log.md` (00:41-00:42Z, all exit 0): 3a725bde 0.26 s, 304 rows; 5789b3ff 53.26 s, 654 rows; a hybrid (HEAD's token set with 5789b3ff's `--no-renames` content diff) 1.52 s, 654 rows, byte-identical to 5789b3ff's output (`cmp` equal). So the token set alone gives the same match in seconds, and `-M` further removes the moved lines.

**Evidence:** `scripts/override-log-prefilter.py:162`; FCF1/mv-timing.txt; FCF1/mv-3a725bde.out; FCF1/mv-hybrid.out; FCF1/mv-5789b3ff.out

---

## Claim 8: C3 "`--help` exit 0 and an unexpected error's exit 1 were undocumented" — Status "Fixed (documented)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:47`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script header at HEAD; does not establish whether any caller needs exit 1 documented.
**Legibility-target:** for-author

437f11fe's header ended `--help exits 0; an unexpected error exits 1.` 5789b3ff rewrote the exit paragraph and dropped that sentence; HEAD's `scripts/override-log-prefilter.py:25-28` documents only exit 0 and exit 2 (`Exit 0: a \`#\` summary line ... Exit 2 (bad arguments or range, ...)`). `--help` still exits 0 (`:182-183`: `if exc.code == 0:  # --help return 0`), now undocumented again.

**Evidence:** `scripts/override-log-prefilter.py:25-28,179-185`

---

## Claim 9: C1, C2, C5, C7, C10, C11 statuses (roadmap eight; deeper folders documented; bats header/refuses comment; `-M`; `--help` with `RANGE`; `--no-textconv`)

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:45-55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named fix being present at HEAD; does not re-verdict the Won't-Fix/Deferred rows (C4, C8, C9, A11) beyond their text.
**Legibility-target:** for-orchestrator-synthesis

Research `:8` `eight token-saving Ideas ... (lines 142-149; the roadmap's intro line says seven)`; research `:54` `deeper folders still count`; bats `:5` `Nothing networked runs.` and `:127` `a stderr line naming the gap`; script `:197` `"-M"`; `:176` `metavar="RANGE"`, and `python3 FCF1/pf-3a725bde.py --help` (exit 0) prints `usage: ... --range RANGE` followed by the module docstring; script `:197` `"--no-textconv"`.

**Evidence:** `scripts/override-log-prefilter.py:174-176,197`; `test/scripts/override-log-prefilter.bats:5,127`; `docs/working/research-2026-12-14-override-log-prefilter.md:8,54`

---

## Claim 10: "Scan: pre-filter, 326 of 1052 rows (this branch's own script, run by hand; the installed skill still says full read)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:61`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count for the ranges the rubric names; does not establish which range the author ran.
**Legibility-target:** for-author

The rubric is `Commit: 437f11fe` with scope `7f10210e..437f11fe` (fact-check) and `ec055635...437f11fe` (critics). 326 is pass 1's range: `pf-437f11fe.py --range ec055635...7f10210e` gives `326 of 1052`, while `--range ec055635...437f11fe` gives `344 of 1052` and `--range 7f10210e..437f11fe` gives `250 of 1052` (all exit 0, 00:40-00:46Z). The line was carried from pass 1. Also, `the installed skill still says full read` is now out of date: SKILL.md Step 3.5 at HEAD names the pre-filter.

**Evidence:** FCF1/self-7f-437f11fe.txt; `skills/code-review/SKILL.md:173`

---

## Claim 11: "`review/q087` / 2026-09-28 (log line 101)", "`fix/q160-iteration-cap` / 2026-10-15 (log line 876)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:65-66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line numbers, branches, dates and that the pre-filter prints both; does not judge the treatment text.
**Legibility-target:** for-orchestrator-synthesis

`docs/reviews/override-log.md:101`: `| 2026-09-28 | \`review/q087\` | C5: Step 3.5 match rules ... do not say whether a struck override-log row still matches`; `:876`: `| 2026-10-15 | \`fix/q160-iteration-cap\` | Step 1a's count leaves out \`docs/\``. Both print as `L101 path,mention` and `L876 path,mention`.

**Evidence:** `docs/reviews/override-log.md:101,876`; FCF1/self-7f-3a725bde.txt

---

## Claim 12: "the log is 469,397 bytes, 1,052 rows, read whole at `skills/code-review/SKILL.md:173`" (and "Line 73")

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:3`, `:18`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log at ec055635 (unchanged on the branch) and SKILL.md at ec055635; does not cover main after the base.
**Legibility-target:** for-orchestrator-synthesis

`git show ec055635:docs/reviews/override-log.md | wc -c` → `469397`; the branch does not touch the log; `read_rows` returns 1052 rows. `git show ec055635:skills/code-review/SKILL.md` line 173: `Read \`docs/reviews/override-log.md\` in full **before** rendering any findings.`; line 73: `Read \`docs/reviews/override-log.md\` during Step 3.5`.

**Evidence:** FCF1/stats.py output (in-session); `skills/code-review/SKILL.md:73,173` at ec055635

---

## Claim 13: roadmap "line 54", "eight token-saving Ideas filed 2026-12-09 (lines 142-149; the roadmap's intro line says seven)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `docs/roadmap.md` at ec055635; does not judge the overlap analysis that follows.
**Legibility-target:** for-orchestrator-synthesis

`docs/roadmap.md:54` (ec055635): `- **Agent: pre-filter the override log instead of reading it whole** (filed 2026-12-14, triage A6)`; `:140`: `Seven token-saving Ideas, filed 2026-12-09`; lines 142-149 hold eight `(owner, 2026-12-09, token brainstorm)` items.

**Evidence:** `docs/roadmap.md:54,140-149` at ec055635

---

## Claim 14: log structure: "1,052 dated rows ... one table with no blank lines; not strictly reverse-chronological (2026-11-26 rows at the top, 2026-12-09 at the bottom). 16 rows have more than six cells ... (11 escaped, 5 bare) ... Three rows hold no path-like token at all; 405 more name no path outside their PR ref"; ":58 ... (405 rows, 158 KB)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:21`, `:58`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers counts computed with the script's own `PATH_RE`/`read_rows` on today's log; does not establish counts under a different path tokenizer.
**Legibility-target:** for-orchestrator-synthesis

`timeout 60 python3 FCF1/stats.py FCF1/pf-3a725bde.py docs/reviews/override-log.md` (exit 0, 00:40Z): `rows 1052`; first row `2026-11-26`, last `2026-12-09`; `blank lines inside table span 0`; `rows >6 cells 16 with escaped | 11`; `no path-like 3`; `only PR ref path 405 bytes 157830`; `sorted desc? False`.

**Evidence:** FCF1/stats.py; `scripts/override-log-prefilter.py:44-45,125-148`

---

## Claim 15: "`test/skills/code-review-assurance-contract.bats:235` still passes"; "`test/skills/code-review-format.bats`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:26-27`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these suites plus code-review-format-contract.bats at HEAD; does not cover the rest of the test suite.
**Legibility-target:** for-orchestrator-synthesis

`timeout 300 bats test/skills/code-review-assurance-contract.bats test/skills/code-review-format.bats test/skills/code-review-format-contract.bats` (exit 0, 00:43:23Z): 60 ok, none failing, including `ok 21 Accepted-immutable is a valid override verdict and is marked machine-written` (the test spanning `:230-237`, which includes `:235`).

**Evidence:** FCF1/bats-skill.txt

---

## Claim 16: recall-check and 14-review statistics: "Fourteen December 2026 rubrics ... 31 citations, 30 counted ... 29 printed. Eight of them only by `mention`, `ident` or `subsystem`"; "16 of the 30 citations ... from September or October"; "median 33.5%, mean 31.2%, range 11.3% to 51.9%"; ":103 ... none of the 29 by `nopath`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:43-47`, `:78`, `:82-84`, `:103`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers spot checks (11.3% endpoint, the one miss, the C15 citation); does not establish the 14-case list, the 30 matched citations or the median/mean.
**Legibility-target:** for-orchestrator-synthesis

The doc says the cases list was in a session scratchpad (`:88`: `Scratch inputs (cases list, outputs) were in the session scratchpad`), so the set of 14 rubrics and their citation matching cannot be reproduced exactly. Spot checks: the 11.3% endpoint is the 7cbad4ec run (52,866/469,397); the named miss reproduces (Claim 20); the "30 counted" denominator is wrong by one per Claim 21. Needed: the committed cases list.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:82-88`; FCF1/meas-7cbad4ec-3a725bde.txt

---

## Claim 17: hunk header rule "the nearest line above the hunk that starts with a letter, `_` or `$` ... this repo sets no diff driver"; "`land`, `check` and `names` ... each matched 36 to 116 rows"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:56`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's default funcname rule and whole-word counts on today's log; does not cover a checkout with a `.gitattributes` diff driver (see Claim 32).
**Legibility-target:** for-orchestrator-synthesis

Whole-word counts (`(?<![\w-])w(?![\w-])`) via FCF1/stats.py: `land 36`, `check 89`, `names 116`. Git's default hunk-header rule (paraphrased — no quote available because it is git's built-in C default, `isalpha || '_' || '$'`, not repo code) matches the doc; the golden bats case shows `do_thing` reached only via the hunk header.

**Evidence:** FCF1/stats.py; `test/scripts/override-log-prefilter.bats:30-32,87`

---

## Claim 18: measurement table: 29eb7c4b 184 rows / 96,032 B / 20.5%; 7cbad4ec 108 / 52,866 / 11.3%; 7c60c192 262 / 133,965 / 28.5%; this branch at 7f10210e 326 / 162,531 / 34.6%

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:71-76`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four rows with both 5789b3ff and 3a725bde scripts and today's log; path counts (19, 17, 66, 5) match the summaries.
**Legibility-target:** for-orchestrator-synthesis

`timeout 300 python3 FCF1/pf-<v>.py --range "<m>^1...<m>^2" --branch <branch>` (exit 0, 00:39:55Z) prints e.g. `184 of 1052 rows (log 469397 bytes, rows below 96032 bytes); ... 19 changed paths`, `108 of 1052 ... 52866 bytes ... 17 changed paths`, `262 of 1052 ... 133965 bytes ... 66 changed paths`; the self row is Claim 4. Shares: 20.46%, 11.26%, 28.54%, 34.62%.

**Evidence:** FCF1/meas-29eb7c4b-3a725bde.txt; FCF1/meas-7cbad4ec-3a725bde.txt; FCF1/meas-7c60c192-3a725bde.txt; FCF1/self-7f-7f10210e.txt

---

## Claim 19: "At about 117k tokens ... reads about 39k at the median, saving about 78k"; "the c62c12bc diff, 11 paths including `scripts/build-loop.sh` and `scripts/dev-cycle.sh`: 259 rows tagged `path`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:78`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic and the c62c12bc count with the log as that branch left it; the 117k token figure is the roadmap's estimate, not re-tokenized.
**Legibility-target:** for-orchestrator-synthesis

`pf-3a725bde.py --range "c62c12bc^1...c62c12bc^2" --branch fix/cycle-readers-answers-review-fix-loop --log <c62c12bc^2 log>` (exit 0): `457 of 1005 rows ... 11 changed paths`; rows whose tags include `path`: 259 (260 against today's log). `--name-only` lists `scripts/build-loop.sh` and `scripts/dev-cycle.sh`. 0.335 x 117k = 39.2k.

**Evidence:** FCF1/c62.txt; FCF1/log-c62.md

---

## Claim 20: "1 not printed: `feat/run-tests-jobs` 2026-09-30 (install.sh's `/proc` scan), which the 2026-12-08 test-run-resume rubric listed and marked 'Not applicable'."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:85`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this one miss on merge f975ba97 with its branch's log; does not establish that it is the only miss.
**Legibility-target:** for-orchestrator-synthesis

`docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:96`: `| \`feat/run-tests-jobs\` / 2026-09-30 | install.sh \`/proc\` scan under \`--jobs\` | ... | Not applicable. |`. `pf-3a725bde.py --range f975ba97^1...f975ba97^2 --branch feat/test-run-resume --log <f975ba97^2 log>` (exit 0): `343 of 1012 rows`; the row (`log-trr.md:199`) is absent from the output.

**Evidence:** `docs/reviews/override-log.md:199`; FCF1/trr.out

---

## Claim 21: "One citation (2026-12-09 first-open-wiring, 'C15') has no row in the log under that label; it was not counted."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:86`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the existence and printing of the row the citation names; does not re-derive the rest of the recall tally.
**Legibility-target:** for-author

The rubric cites `C15 (advisory names in a worktree under \`.claude/\`, Won't-Fix)` (`docs/reviews/code-review-rubric-2026-12-09-feat-first-open-wiring.md:84`). The log has that row, labelled: `docs/reviews/override-log.md:1122`: `| 2026-12-09 | \`feat/first-open-host-tool\` | Advisory names inside a worktree under \`.claude/\` are counted as configuration, ... (architecture final #2; rubric C15) | 🟢 Consider (Minor) | Won't-Fix |`. It exists in the log as that branch left it (`git show 29eb7c4b^2:docs/reviews/override-log.md`, line 1122) and the pre-filter prints it (`L1122 path,mention`). The citation should count: 31 counted, 30 printed. The change favors the doc's conclusion but the stated fact is wrong.

**Evidence:** `docs/reviews/override-log.md:1122`; `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-wiring.md:84`; FCF1/meas-29eb7c4b-3a725bde.txt

---

## Claim 22: "over the last 40 merges the output median is 25.6% of the log ... Excluding those sources would bring the median to about 7%"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:94`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the median, re-run with HEAD's script; the ~7% counterfactual is the perf review's 6.7% and was not re-run.
**Legibility-target:** for-orchestrator-synthesis

The last 40 first-parent merges of ec055635, each run as `pf-3a725bde.py --range "<m>^1...<m>^2" --branch <merged branch>` (all parsed, 00:46Z): median 25.7%, max 46.0%. The perf review (`performance-review-...-pass2.md:17`) reported `Output median 25.6% ... max 44.3%` with the pre-`-M` script; the 0.1-point gap fits the script change. `:101` of that review: `cuts the median from 25.6% to 6.7%`.

**Evidence:** FCF1/m40.txt; FCF1/merges40.txt; `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:17,101`

---

## Claim 23: "The installed skill reaches the script at `~/.claude/scripts/` (a link to the root-owned `/opt/claude-workflows/scripts`) ... until then the missing file exits non-zero"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:95`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 6.
**Legibility-target:** for-orchestrator-synthesis

See Claim 6: symlink to a `root root` dir; `python3` on the missing file exits 2.

**Evidence:** FCF1/missing.err

---

## Claim 24: "`git diff A...B` and `git rev-list A...B` differ: rev-list needs `--right-only`, or it lists the base side's commits too."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5 here.
**Legibility-target:** for-orchestrator-synthesis

`git rev-list --count main...3a725bde` → 12; `--right-only` → 6 (main has 6 commits past the base).

**Evidence:** in-session command output (00:46Z); `scripts/override-log-prefilter.py:199-201`

---

## Claim 25: "The default `git diff` hunk header names a function only when the hunk starts below its definition line; a definition inside the context lines is seen only if that line changed."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the default funcname and the script's changed-line-only scan; does not cover custom diff drivers.
**Legibility-target:** for-orchestrator-synthesis

`scripts/override-log-prefilter.py:92-100` takes text only from the hunk header (`m = HUNK_RE.match(line)`) or `+`/`-` lines (`elif line[:1] in ("+", "-")`); context lines hit `continue`. The golden case's `do_thing` (context-above hunk) reaches `ident` only through the header.

**Evidence:** `scripts/override-log-prefilter.py:82-104`; FCF1/bats.txt

---

## Claim 26: "405 of today's 1,052 rows are like that (143 mention a fact-check and 88 a commit message, with overlap; ...)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:103`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the sub-counts with plain regexes over the 405 rows; does not establish the exact regex the author used.
**Legibility-target:** for-author

`FCF1/stats2.py` over the 405 rows: `fact-check ci 145`, `commit message ci 48`, `message ci 80`, `commit ci 117`. The pass-2 fact-check (`...pass2.md:350-351`) got `143 contain "fact-check" and 88 contain "message" (broad regex)`. So 88 counts rows containing "message", not "a commit message" (48 do). Precise version: "about 145 mention a fact-check and 48 a commit message". The conclusion (many are ordinary Consider-tier) is unaffected.

**Evidence:** FCF1/stats2.py; `docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-pass2.md:350-351`

---

## Claim 27: open-question costs: "[2] about 158 KB (40k tokens) more per run ... the saving falls from about two thirds to about a third"; "[3] about 50 KB more per run"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:108-109`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the arithmetic on today's log; [3]'s figure is an estimate whose size depends on index format.
**Legibility-target:** for-orchestrator-synthesis

157,830 bytes at ~4.01 bytes/token (469,397/117k) ≈ 39.4k tokens; median read 33.5% + 33.6% ≈ 67%, so saving ≈ 33%. An index of date, PR ref and the first 100 characters of the rest (`FCF1/idx.py`) is 57,675 bytes for 405 rows, consistent with "about 50 KB".

**Evidence:** FCF1/stats.py; FCF1/idx.py

---

## Claim 28: "Step 3.5 of skills/code-review/SKILL.md runs this instead of reading docs/reviews/override-log.md whole. ... never writes the log."

**Location:** `scripts/override-log-prefilter.py:4-6`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's only file access (read-only open) and the golden hash check; does not establish installation.
**Legibility-target:** for-orchestrator-synthesis

`:127`: `with open(log_path, encoding="utf-8") as fh:` is the only open (read mode); the golden test checks `[ "$(git hash-object docs/reviews/override-log.md)" = "$before" ]` (bats `:76`), passing. SKILL.md `:173` invokes it.

**Evidence:** `scripts/override-log-prefilter.py:125-130`; `test/scripts/override-log-prefilter.bats:71-76`; FCF1/bats.txt

---

## Claim 29: "Each row printed is verbatim after `L<line> <rules> `."

**Location:** `scripts/override-log-prefilter.py:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers row lines; the extra no-match line is Claim 34.
**Legibility-target:** for-orchestrator-synthesis

`:213`: `out = [f"L{n} {','.join(tags)} {row}" for n, row, tags in tagged if tags]`; golden expected output (bats `:84-91`) passes.

**Evidence:** `scripts/override-log-prefilter.py:211-214`; FCF1/bats.txt

---

## Claim 30: path rule "names a changed file (a rename as both names), a trailing part of its path or a directory holding it"; subsystem rule "names a file in a changed file's directory ... other than directly in docs/working/, its briefs/ or docs/reviews/"

**Location:** `scripts/override-log-prefilter.py:11-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `names_any`, the subsystem test and RECORD_DIRS; `subsystem` is tagged only when `path` is not (elif), which the "printed if" wording permits.
**Legibility-target:** for-orchestrator-synthesis

`:121`: `p == b or p.endswith("/" + b) or p.startswith(b + "/")`; `:158`: `elif any("/" in t.rstrip("/") and os.path.dirname(t) in dirs for t in tokens)`; `:206`: `dirs = {os.path.dirname(p) for p in paths} - RECORD_DIRS - {""}`. Golden rows L11 (full), L12 (bare `tool.sh`), L13 (sibling) and the dropped L20 (`docs/working/other.md`) pass; the rename case lists `L13 path` via the old name.

**Evidence:** `scripts/override-log-prefilter.py:119-122,151-170,206`; FCF1/bats.txt

---

## Claim 31: "mention names a path a changed line names, outside docs/reviews/"; diff_facts docstring "Paths the changed lines name"

**Location:** `scripts/override-log-prefilter.py:15`, `:77-79`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers changed lines in the patch; does not establish the frequency of the miss in real diffs.
**Legibility-target:** for-author

The file-header test runs before the changed-line branch, so a changed line whose diff form starts `--- ` or `+++ ` (a removed line beginning `-- `, an added line beginning `++ `) is skipped, not scanned:

```python
# scripts/override-log-prefilter.py:86-91
        if line.startswith(("--- ", "+++ ")):
            name = line[4:].strip().strip('"')  # git quotes unusual names
            if name != "/dev/null" and name[:2] in ("a/", "b/"):
                prose = name.endswith(PROSE_EXT)
                review_record = name[2:].startswith(REVIEW_DIR)
            continue
```

(excerpt ends :91; enclosing `diff_facts()` continues to :104 — read). Probe (`timeout 60 bash FCF1/dashprobe.sh`, exit 0, 00:44Z): removing `-- see \`hooks/guard.py\` for the check` from a .md and adding `++ special_name` to a .py give `0 of 2 rows`, exit 0, though the rows name `hooks/guard.py` and `special_name`. A line starting `--- a/` or `+++ b/` would also flip `prose`/`review_record`. Lines like this exist in the repo (e.g. `runs/review-arms/q377-2026-11-25/skill-pass/shared-block.md:91`), so it is real but rare. Precise version: "paths named by changed lines, except lines whose diff form begins `--- ` or `+++ `". This exits 0 on input the script read but dropped, which is the H2 family.

**Evidence:** `scripts/override-log-prefilter.py:76-104`; FCF1/dashprobe.sh; FCF1/dashprobe.txt

---

## Claim 32: ident "names a function defined on a changed line, a name in a hunk header (git's nearest line above that starts with a letter, not always the enclosing function) or a snake_case word on a changed code line"

**Location:** `scripts/override-log-prefilter.py:16-19`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers NAME_RES, `distinctive`, and hunk headers under default and custom drivers; does not establish recall impact.
**Legibility-target:** for-author

Three omitted qualifiers: (1) every name passes `distinctive` (`:111-112`: `len(name) >= 4 and name not in COMMON_IDENTS and bool(re.search(r"[_\-0-9]|.[A-Z]", name))`), so a function such as `check()` defined on a changed line is not used (the golden bats relies on that, `:31`); (2) the regex also takes SCREAMING_CASE (`:52`); (3) git's default rule takes lines starting with a letter, `_` or `$` (the research doc `:56` says so). Also, a `diff=<driver>` attribute with `xfuncname` changes the hunk header: probe `xfunc` in FCF1/cfgprobe.txt drops `ident` from the `do_thing` row with exit 0 (a branch's own `.gitattributes` would do the same). Precise version: "...a distinctive name (4+ chars with `_`, `-`, a digit or an inner capital) ...".

**Evidence:** `scripts/override-log-prefilter.py:47-56,101-112`; FCF1/cfgprobe.txt

---

## Claim 33: branch, commit and nopath rules, and "A row whose only path is its PR ref (405 of 1052 on 2026-12-14) is reached by the other rules or not at all"

**Location:** `scripts/override-log-prefilter.py:20-24`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three tests and the 405 count; the recall-check pointer is Claim 16.
**Legibility-target:** for-orchestrator-synthesis

`:164`: `cells[2].strip().strip("\`") == branch`; `:166`: `any(c.startswith(sha) for sha in SHA_RE.findall(row) for c in commits)`; `:168-169`: `if not tokens: tags.append("nopath")`. Golden L16/L17/L18 pass; 405 per Claim 14.

**Evidence:** `scripts/override-log-prefilter.py:151-170`; FCF1/bats.txt

---

## Claim 34: "Exit 0: a `#` summary line, the table header, the rows."

**Location:** `scripts/override-log-prefilter.py:25`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stdout layout; the first-line contract SKILL.md relies on still holds.
**Legibility-target:** for-author

When no row matches, a second `#` line comes before the header: `:219-220`: `if not out: print("# no row reaches this diff by any rule")`. Observed in FCF1/dashprobe.txt (`# no row reaches this diff by any rule` on line 2). Precise version: "a `#` summary line (and, with no rows, a second `#` line), the table header, the rows".

**Evidence:** `scripts/override-log-prefilter.py:211-222`; FCF1/dashprobe.txt

---

## Claim 35: "Exit 2 (bad arguments or range, git failed, an empty diff, an unreadable log, a row above the table header, an undated table line): a stderr line names the gap ... Unread input is never 'no rows' (FP-070, FP-120)."

**Location:** `scripts/override-log-prefilter.py:25-28`
**Type:** Error-handling / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every listed case (plus no Entries heading, no table header, non-UTF-8) and six git-config probes; does not cover the changed-line misparse (Claim 31) or a custom xfuncname (Claim 32), both of which drop rows with exit 0 on input that was read.
**Legibility-target:** for-orchestrator-synthesis

Bats cases 5-6 pass at HEAD (empty diff, `nosuchref`, `--range=--output=x` with no `x` created, `HEAD~1`, no args, missing log, no heading, no header, `\xff`, row above header, undated line); `:129-130` catches `(OSError, UnicodeDecodeError)`. Config probes in a throwaway repo (`timeout 120 bash FCF1/cfgprobe.sh`, exit 0, 00:40:51Z) with `GIT_CONFIG_COUNT` set to diff.noprefix, diff.mnemonicPrefix, diff.renames=false, core.quotepath=false, color.ui=always, color.diff+color.ui=always, a `diff.<driver>.textconv`, diff.external=/bin/false, diff.relative=true and diff.srcPrefix/dstPrefix: every output matched the baseline (`4 of 5 rows`, same tags), including the non-ASCII `café` path and the rename's old name.

**Evidence:** `scripts/override-log-prefilter.py:125-148,173-210`; `test/scripts/override-log-prefilter.bats:137-161`; FCF1/cfgprobe.sh; FCF1/cfgprobe.txt; FCF1/bats.txt

---

## Claim 36: "Changed paths come from --name-only, which also lists binary, mode-only and quoted names."

**Location:** `scripts/override-log-prefilter.py:78-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers binary, rename (both names) and non-ASCII names executed; mode-only rests on git's documented `--name-only` behavior, not run.
**Legibility-target:** for-orchestrator-synthesis

`:194-195`: `names = git(["diff", "--name-only", "-z", "--no-renames", args.rng, "--"], top)`; `paths = set(names.split("\0")) - {""}`. Bats case 4 shows `3 changed paths` for a rename plus `blob.bin`; `-z` disables quoting, and the `café` file in the config probe produced the `subsystem` and `ident` tags.

**Evidence:** `scripts/override-log-prefilter.py:193-195`; FCF1/bats.txt; FCF1/cfgprobe.txt

---

## Claim 37: distinctive(): "a name needs _, -, a digit or an inner capital"

**Location:** `scripts/override-log-prefilter.py:107-110`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex; the length and COMMON_IDENTS filters are extra conditions the docstring does not name but does not deny.
**Legibility-target:** for-orchestrator-synthesis

`:111-112`: `len(name) >= 4 and name not in COMMON_IDENTS and bool(re.search(r"[_\-0-9]|.[A-Z]", name))`. Golden row L23 (`the check word`) is dropped.

**Evidence:** `scripts/override-log-prefilter.py:107-112`; FCF1/bats.txt

---

## Claim 38: names_any(): "A token is one of paths, a trailing part of one, or a directory of one."

**Location:** `scripts/override-log-prefilter.py:120`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 30.
**Legibility-target:** for-orchestrator-synthesis

`:121-122`: `any(p == b or p.endswith("/" + b) or p.startswith(b + "/") for b in (t.rstrip("/") for t in tokens) if b for p in paths)`.

**Evidence:** `scripts/override-log-prefilter.py:119-122`

---

## Claim 39: "# whole-word match, one pass per row" (`idents & set(re.findall(r"[\w-]+", row))`) equals the previous `(?<![\w-])name(?![\w-])` regex

**Location:** `scripts/override-log-prefilter.py:162`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the equivalence for every ident NAME_RES can produce; does not cover idents from another source.
**Legibility-target:** for-orchestrator-synthesis

Every NAME_RES capture is made of `[\w-]` characters (`:49-52`: `[A-Za-z_]\w*`, `[A-Za-z_][\w-]*`, `[A-Za-z][A-Za-z0-9]*_[A-Za-z0-9_]*[A-Za-z0-9]`), so a match bounded by `(?<![\w-])`/`(?![\w-])` is exactly a maximal `[\w-]+` run, which is what `findall` returns. Empirically: identical output on the three measured merges (5789b3ff vs 3a725bde, `cmp` equal) and on the 654-row `scripts/` move (hybrid vs 5789b3ff, `cmp` equal).

**Evidence:** `scripts/override-log-prefilter.py:48-53,162`; FCF1/meas-*-5789b3ff.txt; FCF1/mv-hybrid.out

---

## Claim 40: "--no-renames: a renamed file is its old and its new path." / "Fixed prefixes, no textconv (diff config is input); -M: a move is no edit."

**Location:** `scripts/override-log-prefilter.py:193`, `:196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--name-only` listing both names and `-M` suppressing pure-move hunks, also under diff.renames=false; does not establish rename detection for moves with large edits (git's similarity threshold).
**Legibility-target:** for-orchestrator-synthesis

Config probe: the row naming the old `lib/big.py` gets `path`, and the row naming `moved_helper_fn` (only in the moved file) is not printed, also under `diff.renames=false`. The `scripts/` move: 304 rows with `-M` vs 654 with `--no-renames`.

**Evidence:** `scripts/override-log-prefilter.py:193-198`; FCF1/cfgprobe.txt; FCF1/mv-timing.txt

---

## Claim 41: "A...B lists both sides' commits unless asked for the right side only."

**Location:** `scripts/override-log-prefilter.py:199`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 24.
**Legibility-target:** for-orchestrator-synthesis

`:200`: `side = ["--right-only"] if "..." in args.rng else []`; 12 vs 6 commits per Claim 24.

**Evidence:** `scripts/override-log-prefilter.py:199-201`

---

## Claim 42: "Scan `docs/reviews/override-log.md` during Step 3.5 ... (through its pre-filter script)"; Important Reminders "(the rows its pre-filter prints, or the whole file when the pre-filter cannot run)"

**Location:** `skills/code-review/SKILL.md:73`, `:1331-1332`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with Step 3.5 at `:173`; does not establish model compliance.
**Legibility-target:** for-orchestrator-synthesis

`:173` defines both paths: `get the candidates from the installed copy` and `Read \`docs/reviews/override-log.md\` in full instead when ...`.

**Evidence:** `skills/code-review/SKILL.md:73,173,1331-1332`

---

## Claim 43: Step 3.5 invocation: "about 470 KB"; "`python3 ~/.claude/scripts/override-log-prefilter.py --range <scope>` (run from the repository root; never the reviewed branch's own `scripts/` copy ...), with Step 1's scope as a git range (`main...HEAD` by default, `<sha>..HEAD` on a loop pass, or the `--range` value)"

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the size, the path, and Step 1's scope forms; does not establish that the installed copy will match the branch's script once shipped.
**Legibility-target:** for-orchestrator-synthesis

Log 469,397 bytes (Claim 12); installed path per Claim 6. Step 1: `:100` `git diff main...HEAD`, `:106` `--range abc123..def456`, `:119` `the scope is \`<sha>..HEAD\``. The script resolves the log against `git rev-parse --show-toplevel` (`script :189-190`), so any cwd inside the repo works.

**Evidence:** `skills/code-review/SKILL.md:100,106,119,173`; `scripts/override-log-prefilter.py:189-190`

---

## Claim 44: "It prints a `#` summary line, the table header, and each row its mechanical rules tie to the diff (...), verbatim after `L<line> <rules>`; the script's header lists the rules and the rows they cannot reach ... It never writes the log."

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output layout, the rule summary and the header pointer; the first-line check is unaffected.
**Legibility-target:** for-author

Same omission as Claim 34: with no matching row the script prints `# no row reaches this diff by any rule` between the summary and the header (`scripts/override-log-prefilter.py:219-220`). The rule list in parentheses and the PR-ref gap match the header (`scripts/override-log-prefilter.py:11-24`); never-writes per Claim 28. The rule summary inherits Claim 32's qualifier (`a name on a changed line` is only distinctive names).

**Evidence:** `scripts/override-log-prefilter.py:11-24,211-222`; FCF1/dashprobe.txt

---

## Claim 45: fallback: "Read ... in full instead when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary (do not pipe it or drop its stderr ...; a missing installed copy fails the same way)"; `Scan:` line forms

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's exit/first-line behavior on the failure paths; does not cover the model following the rule.
**Legibility-target:** for-orchestrator-synthesis

Every refusal leaves stdout empty (bats `refuses()` `:133`: `[ -z "$output" ]`), and the missing copy exits 2 with empty stdout (Claim 6). Piping into `head` raised `BrokenPipeError` in the script (in-session run on 29eb7c4b), which supports "do not pipe it". The summary starts `# override-log-prefilter: ` (`script :215`), and `N of M rows` matches the `Scan: pre-filter, <N> of <M> rows` form.

**Evidence:** `scripts/override-log-prefilter.py:208-210,215-218`; `test/scripts/override-log-prefilter.bats:129-135`; FCF1/missing.err

---

## Claim 46: rubric template "Scan: pre-filter, 41 of 1052 rows" and "The `Scan:` line stays either way; when the pre-filter could not run, it reads `Scan: full read (<its stderr line, or the scope>)` (SKILL.md Step 3.5)"; golden fixture line

**Location:** `skills/code-review/references/rubric.md:120`, `:131-132`; `test/skills/code-review/rubric-current-format.md:48`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers wording against SKILL.md and the format-contract suite passing; no test asserts the `Scan:` line itself (`rg 'Scan:' test` hits only the fixture).
**Legibility-target:** for-orchestrator-synthesis

SKILL.md `:173`: `` `Scan: pre-filter, <N> of <M> rows` (from the summary line), or `Scan: full read (<the stderr line, or the scope>)` ``. Fixture and template carry the identical example line; code-review-format-contract.bats passes (Claim 15).

**Evidence:** `skills/code-review/references/rubric.md:118-132`; `test/skills/code-review/rubric-current-format.md:48`; FCF1/bats-skill.txt

---

## Claim 47: bats comments: header "the golden case pins each rule's kept and dropped rows, the refusals exit 2 and the gap. Nothing networked runs."; ":30-31 do_thing's body changes below its own line, so only the hunk header names it; check() is new, a plain word the ident rule must not use"; ":40 One row per rule, then rows each rule must drop"; ":72 diff.noprefix in the checkout's config must not change what is read"; ":127-128 Each refusal exits 2 with nothing on stdout and a stderr line naming the gap"

**Location:** `test/scripts/override-log-prefilter.bats:4-5`, `:30-31`, `:40`, `:72`, `:127-128`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each comment against its code and the passing run; `:72` sets the config via `GIT_CONFIG_*` env rather than a checkout file, which git applies the same way.
**Legibility-target:** for-orchestrator-synthesis

The fixture's change sits 5 lines below `do_thing() {` (`:25` vs `:32`), so the default 3-line context starts the hunk below it; golden L14 is `ident` only; `check` (5 chars, no `_`) fails `distinctive`. `refuses()` asserts `status -eq 2`, empty `$output`, and the stderr text (`:132-134`). The file runs only `git`, `python3`, `sed`, `cp`, `printf` (no network tool).

**Evidence:** `test/scripts/override-log-prefilter.bats:1-161`; FCF1/bats.txt

---

## Claim 48: bats test names (golden; `--branch, --log and a two-dot range`; `a diff no row names leaves only the row that names no file`; `binary files and both sides of a rename count as changed paths`; the two `refuses:` lists)

**Location:** `test/scripts/override-log-prefilter.bats:69`, `:98`, `:107`, `:117`, `:137`, `:147`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each test exercises what its name says; case 2 does not distinguish `--log` from the default (the copy is identical), and case 4 checks the binary file only through the path count.
**Legibility-target:** for-orchestrator-synthesis

Each refusal list maps one-to-one onto the `refuses` calls (`:139-144`, `:150-160`); case 3 asserts `1 of 12 rows` and `L18 nopath`; all six pass.

**Evidence:** `test/scripts/override-log-prefilter.bats:69-161`; FCF1/bats.txt

---

## Claim 49: commit b94b69ca: "prints the override-log rows that name ... an edited function, the branch or its commits, or no file"

**Location:** `git log -1 b94b69ca` (message body)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rule description against HEAD's behavior; already recorded as rubric A5 (Accepted-immutable), and later texts carry the correct wording.
**Legibility-target:** for-author

`nopath` keeps only rows with no path-like token (`scripts/override-log-prefilter.py:168-169`); 405 rows that name no file outside their PR ref are not covered (Claim 14). `ident` is names in hunk headers / defined or snake_case on changed lines, not "an edited function" (Claim 32). Already recorded: rubric `:30` A5.

**Evidence:** `scripts/override-log-prefilter.py:151-170`; `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:30`

---

## Claim 50: commit 7f10210e: "Same selection on the measured diffs (184 of 1052 rows on 29eb7c4b); ... step 1a count 399."

**Location:** `git log -1 7f10210e` (message body)
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 29eb7c4b with 7f10210e's and b94b69ca's scripts and pr-prep step 1a's command at 7f10210e; the other two measured merges were not re-run against b94b69ca.
**Legibility-target:** for-orchestrator-synthesis

Both `git show b94b69ca:scripts/override-log-prefilter.py | python3 - --range '29eb7c4b^1...29eb7c4b^2' --branch feat/first-open-wiring` and `pf-7f10210e.py` print `184 of 1052 rows ... 96032 bytes`. Step 1a's command (`workflows/pr-prep.md:91`) on `ec055635...7f10210e` prints `399` (400 at 3a725bde).

**Evidence:** `workflows/pr-prep.md:88-92`; in-session command output (00:47Z)

---

## Claim 51: commit 437f11fe: "a row whose only path is its PR ref (408 of 1052) is reached by branch, commit or ident or not at all"

**Location:** `git log -1 437f11fe` (message body)
**Type:** Behavioral / Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the rule list; corrected in 5789b3ff's texts (rubric A12), so this is a record of the immutable message only.
**Legibility-target:** for-author

405 rows, not 408 (Claim 14), and `mention` also reaches them (`names_any(tokens, mentions)` at `scripts/override-log-prefilter.py:160` applies to any row token, and HEAD's header says `reached by the other rules or not at all`). The message's other claims (paths from `--name-only -z --no-renames`, a bats case that fails on the old code) hold (Claim 2).

**Evidence:** `scripts/override-log-prefilter.py:20-24,160,194`; FCF1/stats.py

---

## Claim 52: commit 5789b3ff: fixed prefixes and `--no-textconv` "so diff.noprefix or a textconv ... no longer empties the ident rule while the script exits 0. The golden test now runs under diff.noprefix=true"; misplaced row and range-without-`..` refused with bats cases; SKILL.md calls the installed copy and checks the first line; `--help` prints the whole header; counts corrected (405, 259 path rows)

**Location:** `git log -1 5789b3ff` (message body)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet (Claims 1, 5, 6, 9, 14, 19, 35); "hunk-header rule as git applies it" inherits Claim 32's minor `_`/`$` omission in the script header, though the research doc is exact.
**Legibility-target:** for-orchestrator-synthesis

Noprefix and textconv probes unchanged from baseline (FCF1/cfgprobe.txt); `git diff <one rev>` compares to the working tree (git semantics), matching "(one revision, which diffs the working tree)".

**Evidence:** FCF1/cfgprobe.txt; FCF1/bats-old-437f11fe.txt; FCF1/bats.txt

---

## Claim 53: commit 3a725bde: "past Python's 512-pattern cache a large diff took 45 s to minutes. A [\w-]+ token set per row is the same whole-word match. The content diff uses -M so a moved file's lines are not changed lines (changed paths still list both names). The three measured merges give the same rows and bytes as before."

**Location:** `git log -1 3a725bde` (message body)
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 512 cache size, a 53 s pre-fix run, equivalence, `-M`, and the three merges; the "minutes" end rests on the perf review's 8,000-ident timeout, not re-run.
**Legibility-target:** for-orchestrator-synthesis

`re._MAXCACHE` prints `512` on 3.11.2; 5789b3ff took 53.26 s on the `scripts/` move (Claim 7); the three merges give byte-identical output across 5789b3ff and 3a725bde (`cmp` equal, Claim 18); `-M` per Claim 40.

**Evidence:** FCF1/mv-timing.txt; FCF1/meas-*-3a725bde.txt; FCF1/meas-*-5789b3ff.txt

---

## Claims Requiring Attention

### Incorrect
- **Claim 21** (`docs/working/research-2026-12-14-override-log-prefilter.md:86`): the C15 citation does have a row, `override-log.md:1122` ("rubric C15"), and the pre-filter prints it. The tally should be 31 counted, 30 printed.
- **Claim 49** (commit b94b69ca): the "or no file" / "an edited function" rule wording is refuted. This is already recorded as rubric A5 (Accepted-immutable), so there is nothing new to fix.
- **Claim 51** (commit 437f11fe): the count is 405, not 408, and `mention` also reaches these rows. Later texts already carry the correction (A12), so this is a record only.

### Stale
- **Claim 3** (rubric `:26`, A1 status): it quotes 437f11fe's ident wording, which 5789b3ff replaced.
- **Claim 8** (rubric `:47`, C3 "Fixed (documented)"): 5789b3ff removed the "--help exits 0; an unexpected error exits 1" sentence, and HEAD's header does not have it.
- **Claim 10** (rubric `:61`, `Scan: ... 326 of 1052`): 326 is pass 1's range. Pass 2's ranges give 344 (critics) or 250 (fact-check). The note "installed skill still says full read" is also out of date.

### Mostly Accurate
- **Claim 26** (research `:103`): "88 a commit message" counts rows containing "message". Rows with "commit message": 48. Rows with "fact-check": 145.
- **Claim 31** (script `:15`, `:77-79`): a changed line whose diff form starts `--- `/`+++ ` (a removed `-- …` or an added `++ …` line) is skipped as a file header. Its paths and names are lost with exit 0. Repro: FCF1/dashprobe.sh ("0 of 2 rows").
- **Claim 32** (script `:16-19`): the ident description omits the `distinctive` filter (plain words like `check()` are not used), SCREAMING_CASE, and git's `_`/`$` start characters. A `diff=` attribute with `xfuncname` changes hunk-header names with exit 0.
- **Claim 34** (script `:25`): with zero matching rows a second `# no row reaches this diff by any rule` line precedes the header.
- **Claim 44** (SKILL.md `:173`): has the same layout omission as Claim 34.

### Unverifiable
- **Claim 16** (research `:43-47,78,82-84,103`): the 14-rubric recall tally and the median/mean need the uncommitted cases list. The spot checks hold, except the C15 denominator (Claim 21).

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved at the OUTPUT path below, first line `Commit: 3a725bde`, with header line `**Replication:** k=3 replicate (final pass)`, every claim verdicted per the skill.
- Answered: yes. All 7 focus areas were checked, mostly by execution (bats at HEAD and against 7f10210e/437f11fe scripts, 3 measured merges plus c62c12bc and f975ba97, 40-merge median, git-config probes, a `scripts/` move timing).
- Out of scope: the review reports under docs/reviews other than the branch rubric (records, per brief); Won't-Fix/Deferred rubric judgments (C4, C8, C9, A11), which are not factual claims.
- Escalate: Claim 31 is an H2-family gap (rows dropped with exit 0 on read-but-misparsed changed lines), in the same family as pass 2's R3. The orchestrator should weigh its severity. Rare in practice; repro in FCF1/dashprobe.sh.
- Decisions I made: I counted immutable commit messages as claims (Claims 49, 51) but marked them as already recorded or corrected. I verdicted the header's "Unread input is never 'no rows'" Verified with Claim 31 named as residue, because the misparsed line was read, not unread.
